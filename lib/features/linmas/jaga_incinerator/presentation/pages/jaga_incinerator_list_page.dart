import 'dart:async';

import 'package:akar/core/offline/widgets/offline_status_banner.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/shimmer_loading.dart';
import 'package:akar/core/widgets/state_views.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_list_bloc/jaga_incinerator_list_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_filter_sheet.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_report_card.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_summary_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class JagaIncineratorListPage extends StatefulWidget {
  final VoidCallback? onOpenCreateForm;
  final ValueChanged<IncineratorReportEntity>? onOpenDetail;

  const JagaIncineratorListPage({
    super.key,
    this.onOpenCreateForm,
    this.onOpenDetail,
  });

  @override
  State<JagaIncineratorListPage> createState() =>
      _JagaIncineratorListPageState();
}

class _JagaIncineratorListPageState extends State<JagaIncineratorListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<JagaIncineratorListBloc>().add(
        const LoadMoreIncineratorReportsEvent(),
      );
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<JagaIncineratorListBloc>().add(
        SearchIncineratorReportsEvent(value),
      );
    });
  }

  Future<void> _openCreateForm() async {
    if (widget.onOpenCreateForm != null) {
      widget.onOpenCreateForm!();
      return;
    }
    final changed = await context.pushNamed<bool>(AppRouter.jagaIncineratorForm);
    if (mounted && changed == true) {
      context.read<JagaIncineratorListBloc>().add(
        const FetchIncineratorReportsEvent(isRefresh: true),
      );
    }
  }

  Future<void> _openDetail(IncineratorReportEntity report) async {
    if (widget.onOpenDetail != null) {
      widget.onOpenDetail!(report);
      return;
    }
    final changed = await context.pushNamed<bool>(
      AppRouter.jagaIncineratorDetail,
      extra: report.id,
    );
    if (mounted && changed == true) {
      context.read<JagaIncineratorListBloc>().add(
        const FetchIncineratorReportsEvent(isRefresh: true),
      );
    }
  }

  Future<void> _openFilterSheet(JagaIncineratorListState state) async {
    final result = await IncineratorFilterSheet.show(
      context,
      initialStatus: state.selectedStatus,
      initialCondition: state.selectedCondition,
      initialDistrictId: state.selectedDistrictId,
      availableDistricts: state.availableDistricts,
    );
    if (!mounted || result == null) return;
    context.read<JagaIncineratorListBloc>().add(
      ApplyIncineratorFilterEvent(
        status: result.status,
        condition: result.condition,
        districtId: result.districtId,
        districtName: result.districtName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocBuilder<JagaIncineratorListBloc, JagaIncineratorListState>(
      builder: (context, state) {
        final showFab =
            state.status == JagaIncineratorListStatus.loaded &&
            state.reports.isNotEmpty;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: const AppPageBar(title: 'Jaga Incinerator'),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: _openCreateForm,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  icon: AkarSvgIcon(
                    AkarIconName.add,
                    color: colors.onPrimary,
                    size: 20,
                  ),
                  label: const Text('Buat Laporan'),
                )
              : null,
          body: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: OfflineStatusBanner(margin: EdgeInsets.only(bottom: 8)),
              ),
              Expanded(child: _buildBody(context, state, colors)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    JagaIncineratorListState state,
    AppColorScheme colors,
  ) {
    if (state.status == JagaIncineratorListStatus.initial ||
        state.status == JagaIncineratorListStatus.loading) {
      return const ReportCardShimmerList(
        semanticLabel: 'Memuat laporan Jaga Incinerator...',
      );
    }

    if (state.status == JagaIncineratorListStatus.failure &&
        state.reports.isEmpty) {
      return ErrorStateView(
        message:
            state.errorMessage ??
            'Gagal memuat daftar laporan kondisi incinerator.',
        onRetry: () {
          context.read<JagaIncineratorListBloc>().add(
            const FetchIncineratorReportsEvent(),
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IncineratorSummaryCard(summary: state.summary),
              const SizedBox(height: 12),
              _SearchAndFilterRow(
                controller: _searchController,
                searchQuery: state.searchQuery,
                activeFilterCount: state.activeFilterCount,
                onChanged: _onSearchChanged,
                onClearSearch: () {
                  _searchController.clear();
                  context.read<JagaIncineratorListBloc>().add(
                    const SearchIncineratorReportsEvent(''),
                  );
                },
                onOpenFilter: () => _openFilterSheet(state),
              ),
              if (state.activeFilterCount > 0) ...[
                const SizedBox(height: 10),
                _ActiveFilterStrip(
                  state: state,
                  onReset: () {
                    _searchController.clear();
                    context.read<JagaIncineratorListBloc>().add(
                      const ResetIncineratorFilterEvent(),
                    );
                  },
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daftar Laporan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      '${state.totalCount} Laporan',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: colors.primary,
            onRefresh: () async {
              context.read<JagaIncineratorListBloc>().add(
                const FetchIncineratorReportsEvent(isRefresh: true),
              );
            },
            child: state.reports.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: state.hasActiveFilter
                        ? EmptyStateView(
                            scrollable: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 20,
                            ),
                            icon: AkarIconName.searchOff,
                            title: 'Tidak Ada Laporan Cocok',
                            message:
                                'Tidak ditemukan laporan kondisi incinerator yang sesuai dengan pencarian atau filter Anda.',
                            actionTitle: 'Reset Filter',
                            actionIcon: AkarIconName.refresh,
                            onAction: () {
                              _searchController.clear();
                              context.read<JagaIncineratorListBloc>().add(
                                const ResetIncineratorFilterEvent(),
                              );
                            },
                          )
                        : EmptyStateView(
                            scrollable: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 20,
                            ),
                            icon: AkarIconName.jagaIncinerator,
                            title: 'Belum Ada Laporan Incinerator',
                            message:
                                'Laporkan kondisi unit incinerator di wilayah Anda secara rutin atau saat menemukan kendala.',
                            actionTitle: 'Buat Laporan',
                            actionIcon: AkarIconName.add,
                            onAction: _openCreateForm,
                          ),
                  )
                : ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount:
                        state.reports.length + (state.isLoadingMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index >= state.reports.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: colors.primary,
                            ),
                          ),
                        );
                      }
                      final report = state.reports[index];
                      return IncineratorReportCard(
                        report: report,
                        onTap: () => _openDetail(report),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _SearchAndFilterRow extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final int activeFilterCount;
  final ValueChanged<String> onChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onOpenFilter;

  const _SearchAndFilterRow({
    required this.controller,
    required this.searchQuery,
    required this.activeFilterCount,
    required this.onChanged,
    required this.onClearSearch,
    required this.onOpenFilter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            style: AppTextStyles.bodyMedium.copyWith(color: colors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Cari unit, wilayah, atau kendala...',
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: colors.textHint,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.all(14),
                child: AkarSvgIcon(
                  AkarIconName.search,
                  color: colors.textSecondary,
                  size: 20,
                ),
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: onClearSearch,
                      tooltip: 'Hapus pencarian',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: AkarSvgIcon(
                        AkarIconName.close,
                        color: colors.textSecondary,
                        size: 18,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.primaryDark, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: Material(
                color: activeFilterCount > 0
                    ? colors.primaryLight
                    : colors.surface,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onOpenFilter,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: activeFilterCount > 0
                            ? colors.primaryDark
                            : colors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AkarSvgIcon(
                      AkarIconName.filter,
                      color: activeFilterCount > 0
                          ? colors.primaryDark
                          : colors.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            if (activeFilterCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$activeFilterCount',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ActiveFilterStrip extends StatelessWidget {
  final JagaIncineratorListState state;
  final VoidCallback onReset;

  const _ActiveFilterStrip({required this.state, required this.onReset});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labels = <String>[
      if (state.selectedCondition != null) state.selectedCondition!.shortLabel,
      if (state.selectedStatus != null) state.selectedStatus!.label,
      if (state.selectedDistrictName != null) state.selectedDistrictName!,
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final label in labels)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.primaryLight,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.primaryBorder),
            ),
            child: Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: colors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        TextButton(
          onPressed: onReset,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 32),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(
            'Reset',
            style: AppTextStyles.labelMedium.copyWith(color: colors.errorDark),
          ),
        ),
      ],
    );
  }
}
