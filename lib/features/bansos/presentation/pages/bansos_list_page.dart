import 'dart:async';

import 'package:akar/core/offline/widgets/offline_status_banner.dart';
import 'package:akar/core/offline/widgets/pending_queue_bottom_sheet.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/state_views.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_detail_page.dart';
import 'package:akar/features/bansos/presentation/widgets/bansos_filter_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BansosListPage extends StatefulWidget {
  const BansosListPage({super.key});

  @override
  State<BansosListPage> createState() => _BansosListPageState();
}

class _BansosListPageState extends State<BansosListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  String get _userId {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      return authState.user.id.toString();
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BansosBloc>().add(FetchBansosProgramsEvent(userId: _userId));
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<BansosBloc>().add(
        LoadMoreBansosProgramsEvent(userId: _userId),
      );
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<BansosBloc>().add(
        SearchBansosProgramsEvent(userId: _userId, query: value),
      );
    });
  }

  Future<void> _openFilterSheet(BansosState state) async {
    final result = await BansosFilterSheet.show(
      context,
      initialStatus: state.statusFilter,
      initialSortBy: state.sortBy,
    );
    if (result != null && mounted) {
      context.read<BansosBloc>().add(
        FilterBansosProgramsEvent(
          userId: _userId,
          statusFilter: result.statusFilter,
          sortBy: result.sortBy,
        ),
      );
    }
  }

  void _openProgramDetail(BansosProgramEntity program) {
    try {
      context.pushNamed(
        'bansosDetail',
        pathParameters: {'programId': program.id.toString()},
      );
    } catch (_) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BansosDetailPage(programId: program.id),
        ),
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Bantuan Sosial'),
      body: SafeArea(
        child: BlocBuilder<BansosBloc, BansosState>(
          builder: (context, state) {
            return Column(
              children: [
                const OfflineStatusBanner(),
                if (state.pendingQueueItems.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: InkWell(
                      onTap: () => PendingQueueBottomSheet.show(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.warningLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.warningBorder),
                        ),
                        child: Row(
                          children: [
                            AkarSvgIcon(
                              AkarIconName.sync,
                              size: 18,
                              color: colors.warningDark,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${state.pendingQueueItems.length} laporan menunggu sinkronisasi · Ketuk lihat antrean',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: colors.warningDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Cari nama program bantuan...',
                              hintStyle: AppTextStyles.bodyMedium.copyWith(
                                color: colors.textMuted,
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(14),
                                child: AkarSvgIcon(
                                  AkarIconName.search,
                                  size: 20,
                                  color: colors.textSecondary,
                                ),
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: state.statusFilter != null
                            ? colors.primaryLight
                            : colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          key: const Key('bansos_filter_button'),
                          onTap: () => _openFilterSheet(state),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: state.statusFilter != null
                                    ? colors.primary
                                    : colors.border,
                              ),
                            ),
                            child: AkarSvgIcon(
                              AkarIconName.filter,
                              size: 20,
                              color: state.statusFilter != null
                                  ? colors.primaryDark
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, BansosState state) {
    final colors = context.appColors;

    if (state.listStatus == BansosLoadStatus.loading &&
        state.programs.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => Container(
          height: 104,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 16,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: 220,
                height: 16,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 150,
                height: 12,
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.listStatus == BansosLoadStatus.failure &&
        state.programs.isEmpty) {
      return ErrorStateView(
        title: 'Gagal Memuat Daftar Bantuan Sosial',
        message:
            state.errorMessage ??
            'Periksa koneksi internet Anda lalu coba muat ulang.',
        onRetry: () => context.read<BansosBloc>().add(
          FetchBansosProgramsEvent(userId: _userId),
        ),
      );
    }

    if (state.programs.isEmpty) {
      final hasFilter =
          state.searchQuery.trim().isNotEmpty || state.statusFilter != null;
      return EmptyStateView(
        icon: AkarIconName.box,
        title: hasFilter
            ? 'Program Tidak Ditemukan'
            : 'Belum Ada Program Bantuan Sosial',
        message: hasFilter
            ? 'Coba ubah kata kunci pencarian atau reset filter status.'
            : 'Program bantuan sosial yang aktif untuk wilayah Anda akan muncul di sini.',
        actionTitle: hasFilter ? 'Reset Filter' : 'Muat Ulang',
        onAction: () {
          if (hasFilter) {
            _searchController.clear();
            context.read<BansosBloc>().add(
              FilterBansosProgramsEvent(userId: _userId, statusFilter: null),
            );
          } else {
            context.read<BansosBloc>().add(
              FetchBansosProgramsEvent(userId: _userId),
            );
          }
        },
      );
    }

    return RefreshIndicator(
      color: colors.primary,
      onRefresh: () async {
        context.read<BansosBloc>().add(
          FetchBansosProgramsEvent(userId: _userId, isRefresh: true),
        );
      },
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: state.programs.length + (state.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= state.programs.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final program = state.programs[index];
          return _ProgramCard(
            program: program,
            onTap: () => _openProgramDetail(program),
          );
        },
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final BansosProgramEntity program;
  final VoidCallback onTap;

  const _ProgramCard({required this.program, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final status = program.effectiveStatus;
    final statusColors = _resolveStatusColors(colors, status);
    final periodText = _formatPeriod(program);

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        (program.category.isNotEmpty
                                ? program.category
                                : 'Bansos')
                            .toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: colors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColors.$1,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: statusColors.$2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                program.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$periodText · ${program.region.isNotEmpty ? program.region : program.organizer}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              if (status == BansosReceiptStatus.notReported &&
                  program.isActive) ...[
                const SizedBox(height: 6),
                Text(
                  'Ketuk untuk melaporkan penerimaan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatPeriod(BansosProgramEntity program) {
    final fmt = DateFormat('dd MMM yyyy');
    if (program.startDate != null && program.endDate != null) {
      return '${fmt.format(program.startDate!)} - ${fmt.format(program.endDate!)}';
    }
    if (program.endDate != null) {
      return 'Batas ${fmt.format(program.endDate!)}';
    }
    return program.status.label;
  }

  (Color bg, Color fg) _resolveStatusColors(
    AppColorScheme colors,
    BansosReceiptStatus status,
  ) {
    switch (status) {
      case BansosReceiptStatus.notReported:
        return (colors.surfaceElevated, colors.textSecondary);
      case BansosReceiptStatus.localQueued:
        return (colors.infoLight, colors.info);
      case BansosReceiptStatus.pending:
        return (colors.warningLight, colors.warningDark);
      case BansosReceiptStatus.verified:
        return (colors.successLight, colors.success);
      case BansosReceiptStatus.rejected:
        return (colors.errorLight, colors.errorDark);
    }
  }
}
