import 'dart:async';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/shimmer_loading.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_detail_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_form_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_complaint_card.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_complaint_filter_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman Daftar Tiket Pengaduan & Bantuan PIP (Screens 16 Kosong, 17 Terisi, & 17b Filter).
/// Menyelaraskan pola Search Bar, Filter Bottom Sheet, Shimmer Loading, Empty View, dan Extended FAB
/// dengan [LaporanInsidentilListScreen].
class PipComplaintListPage extends StatefulWidget {
  final PipStudentProfile? activeStudent;
  final String academicYear;
  final PipEligibilityStatus eligibilityStatus;
  final PipComplaintPhotoPickerCallback? pickPhotoOverride;

  const PipComplaintListPage({
    super.key,
    this.activeStudent,
    this.academicYear = '2025/2026',
    this.eligibilityStatus = PipEligibilityStatus.eligible,
    this.pickPhotoOverride,
  });

  @override
  State<PipComplaintListPage> createState() => _PipComplaintListPageState();
}

class _PipComplaintListPageState extends State<PipComplaintListPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      context.read<PipComplaintBloc>().add(const LoadMorePipComplaintsEvent());
    }
  }

  void _dispatchSearch(String query, {bool immediate = false}) {
    _debounceTimer?.cancel();
    if (immediate) {
      context.read<PipComplaintBloc>().add(SearchPipComplaintsEvent(query));
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<PipComplaintBloc>().add(SearchPipComplaintsEvent(query));
    });
  }

  Future<void> _refresh() async {
    final done = Completer<void>();
    context.read<PipComplaintBloc>().add(
      LoadPipComplaintsEvent(completer: done),
    );
    await done.future;
  }

  void _openCreateForm(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    final bloc = context.read<PipComplaintBloc>();
    final defaultCategory =
        widget.eligibilityStatus == PipEligibilityStatus.notEligible
        ? PipComplaintCategory.sanggahStatus
        : PipComplaintCategory.danaBelumCair;

    Navigator.of(context).push<PipComplaintTicket>(
      MaterialPageRoute<PipComplaintTicket>(
        builder: (_) => BlocProvider<PipComplaintBloc>.value(
          value: bloc,
          child: PipComplaintFormPage(
            activeStudent: widget.activeStudent,
            academicYear: widget.academicYear,
            initialCategory: defaultCategory,
            pickPhotoOverride: widget.pickPhotoOverride,
          ),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, PipComplaintTicket ticket) {
    FocusManager.instance.primaryFocus?.unfocus();
    final bloc = context.read<PipComplaintBloc>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<PipComplaintBloc>.value(
          value: bloc,
          child: PipComplaintDetailPage(ticket: ticket),
        ),
      ),
    );
  }

  void _openFilterSheet(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    final colors = context.appColors;
    final bloc = context.read<PipComplaintBloc>();
    final current = bloc.state;
    final initialStatus = current is PipComplaintLoaded
        ? current.activeFilter
        : null;
    final initialCategory = current is PipComplaintLoaded
        ? current.categoryFilter
        : null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PipComplaintFilterSheet(
        initialStatus: initialStatus,
        initialCategory: initialCategory,
        onApply: (status, category) {
          bloc.add(
            ApplyPipComplaintFilterEvent(status: status, category: category),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Pengaduan & Bantuan PIP'),
      floatingActionButton: BlocBuilder<PipComplaintBloc, PipComplaintState>(
        buildWhen: (prev, curr) {
          final prevHasTickets =
              prev is PipComplaintLoaded &&
              (prev.totalCount > 0 || prev.items.isNotEmpty);
          final currHasTickets =
              curr is PipComplaintLoaded &&
              (curr.totalCount > 0 || curr.items.isNotEmpty);
          return prevHasTickets != currHasTickets;
        },
        builder: (context, state) {
          if (state is! PipComplaintLoaded ||
              (state.totalCount == 0 && state.items.isEmpty)) {
            return const SizedBox.shrink();
          }
          return FloatingActionButton.extended(
            onPressed: () => _openCreateForm(context),
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            elevation: 3,
            icon: const Icon(Icons.add_rounded),
            label: Text(
              'Buat Pengaduan',
              style: AppTextStyles.button.copyWith(color: colors.onPrimary),
            ),
          );
        },
      ),
      body: BlocListener<PipComplaintBloc, PipComplaintState>(
        listenWhen: (previous, current) {
          if (current is! PipComplaintLoaded || current.errorMessage == null) {
            return false;
          }
          final prevError = previous is PipComplaintLoaded
              ? previous.errorMessage
              : null;
          return current.items.isNotEmpty && current.errorMessage != prevError;
        },
        listener: (context, state) {
          if (state is PipComplaintLoaded && state.errorMessage != null) {
            AppToast.showError(context, message: state.errorMessage!);
          }
        },
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _PipComplaintSearchBar(
                        controller: _searchController,
                        onChanged: (value) => _dispatchSearch(value),
                        onSubmitted: (value) =>
                            _dispatchSearch(value, immediate: true),
                        onClear: () {
                          _searchController.clear();
                          _dispatchSearch('', immediate: true);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    BlocBuilder<PipComplaintBloc, PipComplaintState>(
                      buildWhen: (prev, curr) {
                        final prevCount = prev is PipComplaintLoaded
                            ? prev.activeFilterCount
                            : 0;
                        final currCount = curr is PipComplaintLoaded
                            ? curr.activeFilterCount
                            : 0;
                        return prevCount != currCount;
                      },
                      builder: (context, state) {
                        final activeCount = state is PipComplaintLoaded
                            ? state.activeFilterCount
                            : 0;
                        return _PipComplaintFilterButton(
                          activeCount: activeCount,
                          onTap: () => _openFilterSheet(context),
                        );
                      },
                    ),
                  ],
                ),
              ),
              BlocBuilder<PipComplaintBloc, PipComplaintState>(
                buildWhen: (prev, curr) {
                  final prevBusy = prev is PipComplaintLoaded && prev.isFiltering;
                  final currBusy = curr is PipComplaintLoaded && curr.isFiltering;
                  return prevBusy != currBusy;
                },
                builder: (context, state) {
                  if (state is! PipComplaintLoaded || !state.isFiltering) {
                    return const SizedBox.shrink();
                  }
                  return LinearProgressIndicator(
                    minHeight: 2,
                    color: colors.primary,
                    backgroundColor: colors.primaryLight,
                  );
                },
              ),
              Expanded(
                child: BlocBuilder<PipComplaintBloc, PipComplaintState>(
                  builder: (context, state) {
                    if (state is PipComplaintInitial ||
                        state is PipComplaintLoading) {
                      return const ReportCardShimmerList(
                        semanticLabel: 'Memuat pengaduan PIP...',
                      );
                    }

                    if (state is PipComplaintError) {
                      return RefreshIndicator(
                        color: colors.primary,
                        onRefresh: _refresh,
                        child: _PipComplaintStatusView(
                          iconWidget: Icon(
                            Icons.cloud_off_rounded,
                            size: 38,
                            color: colors.error,
                          ),
                          iconBackgroundColor: colors.errorLight,
                          title: 'Gagal Memuat Pengaduan',
                          message: state.message,
                          actionLabel: 'Coba Lagi',
                          actionIcon: Icons.refresh_rounded,
                          onAction: () => context.read<PipComplaintBloc>().add(
                            const LoadPipComplaintsEvent(),
                          ),
                        ),
                      );
                    }

                    final loaded = state as PipComplaintLoaded;
                    final visibleTickets = loaded.filteredTickets;

                    if (visibleTickets.isEmpty) {
                      final isSearching = loaded.searchQuery.isNotEmpty;
                      final hasFilter = loaded.hasActiveFilter;
                      final hasConstraints = isSearching || hasFilter;

                      if (!hasConstraints) {
                        return RefreshIndicator(
                          color: colors.primary,
                          onRefresh: _refresh,
                          child: _PipComplaintStatusView(
                            iconWidget: AkarSvgIcon(
                              AkarIconName.chat,
                              style: AkarIconStyle.bulk,
                              size: 36,
                              color: colors.primaryDark,
                            ),
                            iconBackgroundColor: colors.primaryLight,
                            title: 'Belum Ada Pengaduan PIP',
                            message:
                                'Alami kendala data anak, kesalahan SK, dana belum cair, atau ingin sanggah status? Kirim pengaduan agar segera ditindaklanjuti Tim Layanan PIP.',
                            actionLabel: 'Buat Pengaduan',
                            actionIcon: Icons.add_rounded,
                            onAction: () => _openCreateForm(context),
                            footerNote:
                                'Setiap pengaduan mendapat nomor tiket resmi dan ditanggapi maks. 2×24 jam kerja.',
                          ),
                        );
                      }

                      final emptyMessage = isSearching && hasFilter
                          ? 'Tidak ada pengaduan yang cocok dengan "${loaded.searchQuery}" dan filter yang dipilih.'
                          : isSearching
                          ? 'Tidak ada pengaduan yang cocok dengan "${loaded.searchQuery}".'
                          : 'Tidak ada pengaduan yang sesuai dengan filter yang dipilih.';
                      final actionLabel = isSearching && hasFilter
                          ? 'Reset Pencarian & Filter'
                          : isSearching
                          ? 'Reset Pencarian'
                          : 'Reset Filter';

                      return RefreshIndicator(
                        color: colors.primary,
                        onRefresh: _refresh,
                        child: _PipComplaintStatusView(
                          iconWidget: Icon(
                            Icons.search_off_rounded,
                            size: 38,
                            color: colors.primaryDark,
                          ),
                          iconBackgroundColor: colors.primaryLight,
                          title: 'Pengaduan Tidak Ditemukan',
                          message: emptyMessage,
                          actionLabel: actionLabel,
                          actionIcon: Icons.close_rounded,
                          onAction: () {
                            if (isSearching) {
                              _searchController.clear();
                              _dispatchSearch('', immediate: true);
                            }
                            if (hasFilter) {
                              context.read<PipComplaintBloc>().add(
                                const ApplyPipComplaintFilterEvent(
                                  status: null,
                                  category: null,
                                ),
                              );
                            }
                          },
                        ),
                      );
                    }

                    final hasFooter =
                        loaded.isLoadingMore || loaded.loadMoreError != null;

                    return RefreshIndicator(
                      color: colors.primary,
                      onRefresh: _refresh,
                      child: ListView.separated(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: visibleTickets.length + (hasFooter ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (index >= visibleTickets.length) {
                            return _buildLoadMoreFooter(
                              context,
                              colors,
                              loaded,
                            );
                          }
                          final ticket = visibleTickets[index];
                          return PipComplaintCard(
                            ticket: ticket,
                            onTap: () => _openDetail(context, ticket),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadMoreFooter(
    BuildContext context,
    AppColorScheme colors,
    PipComplaintLoaded loaded,
  ) {
    if (loaded.isLoadingMore) {
      return const ReportCardShimmerTile();
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              loaded.loadMoreError ?? 'Gagal memuat halaman berikutnya.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(color: colors.error),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => context.read<PipComplaintBloc>().add(
              const LoadMorePipComplaintsEvent(),
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _PipComplaintSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const _PipComplaintSearchBar({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.bodyMedium.copyWith(color: colors.textPrimary),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: 'Cari judul atau kode tiket...',
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: colors.textSecondary,
        ),
        prefixIcon: Icon(Icons.search_rounded, color: colors.textSecondary),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              onPressed: onClear,
              tooltip: 'Hapus pencarian',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(
                Icons.close_rounded,
                color: colors.textSecondary,
                size: 20,
              ),
            );
          },
        ),
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _PipComplaintFilterButton extends StatelessWidget {
  final int activeCount;
  final VoidCallback onTap;

  const _PipComplaintFilterButton({
    required this.activeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasActiveFilter = activeCount > 0;

    return Tooltip(
      message: 'Filter pengaduan',
      child: Material(
        color: hasActiveFilter ? colors.primaryLight : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: hasActiveFilter ? colors.primary : colors.borderStrong,
            width: hasActiveFilter ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 50,
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: hasActiveFilter
                      ? colors.primaryDark
                      : colors.textPrimary,
                  size: 22,
                ),
                if (hasActiveFilter)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$activeCount',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: colors.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PipComplaintStatusView extends StatelessWidget {
  final Widget iconWidget;
  final Color iconBackgroundColor;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final String? footerNote;

  const _PipComplaintStatusView({
    required this.iconWidget,
    required this.iconBackgroundColor,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.footerNote,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 64).clamp(0, double.infinity),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: iconBackgroundColor,
                        shape: BoxShape.circle,
                      ),
                      child: iconWidget,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (actionLabel != null && onAction != null) ...[
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: onAction,
                        icon: Icon(actionIcon ?? Icons.refresh_rounded),
                        label: Text(actionLabel!),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: AppTextStyles.button,
                        ),
                      ),
                    ],
                    if (footerNote != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        footerNote!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textMuted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
