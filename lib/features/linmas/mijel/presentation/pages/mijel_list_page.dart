import 'package:akar/core/offline/widgets/offline_status_banner.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/shimmer_loading.dart';
import 'package:akar/core/widgets/state_views.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_deposit_card.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_detail_sheet.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_filter_sheet.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_summary_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MijelListPage extends StatefulWidget {
  final VoidCallback? onOpenCreateForm;
  final ValueChanged<MijelDepositEntity>? onOpenEditForm;

  const MijelListPage({
    super.key,
    this.onOpenCreateForm,
    this.onOpenEditForm,
  });

  @override
  State<MijelListPage> createState() => _MijelListPageState();
}

class _MijelListPageState extends State<MijelListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<MijelBloc>();
      bloc.add(const FetchMijelDepositsEvent());
      bloc.add(const FetchMijelLocationsEvent());
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<MijelBloc>().add(const LoadMoreMijelDepositsEvent());
    }
  }

  void _openCreateForm() {
    if (widget.onOpenCreateForm != null) {
      widget.onOpenCreateForm!();
      return;
    }
    context.pushNamed(AppRouter.catatSetoranMijel);
  }

  void _openEditForm(MijelDepositEntity deposit) {
    if (widget.onOpenEditForm != null) {
      widget.onOpenEditForm!(deposit);
      return;
    }
    context.pushNamed(AppRouter.catatSetoranMijel, extra: deposit);
  }

  Future<void> _openFilterSheet(MijelState state) async {
    final result = await MijelFilterSheet.show(
      context,
      initialSortBy: state.sortBy,
      initialSortDirection: state.sortDirection,
      initialLocationId: state.selectedLocationId,
      initialLocationName: state.selectedLocationName,
      locations: state.locations,
      isLoadingLocations: state.isLoadingLocations,
    );
    if (!mounted || result == null) return;
    context.read<MijelBloc>().add(
      ApplyMijelFilterEvent(
        sortBy: result.sortBy,
        sortDirection: result.sortDirection,
        locationId: result.locationId,
        locationName: result.locationName,
        clearLocation: result.locationId == null,
      ),
    );
  }

  Future<void> _openDetailSheet(MijelDepositEntity deposit) async {
    await MijelDetailSheet.show(
      context,
      deposit: deposit,
      onEdit: () {
        Navigator.of(context).pop();
        _openEditForm(deposit);
      },
      onDelete: () async {
        final navigator = Navigator.of(context);
        final bloc = context.read<MijelBloc>();
        final confirmed = await AppDialogs.showConfirmation(
          context,
          title: 'Hapus Setoran Mijel?',
          message:
              'Apakah Anda yakin ingin menghapus setoran ini di ${deposit.locationName}? Data yang dihapus tidak dapat dikembalikan.',
          confirmText: 'Ya, Hapus',
          cancelText: 'Batal',
          isDestructive: true,
        );
        if (!mounted || confirmed != true) return;
        navigator.pop();
        bloc.add(DeleteMijelDepositEvent(deposit.id));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocConsumer<MijelBloc, MijelState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          (curr.actionStatus == MijelActionStatus.success ||
              curr.actionStatus == MijelActionStatus.failure),
      listener: (context, state) {
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
        final message = state.actionMessage;
        if (message != null && message.isNotEmpty) {
          if (state.actionStatus == MijelActionStatus.success) {
            AppToast.showSuccess(context, message: message);
          } else {
            AppToast.showError(context, message: message);
          }
        }
        context.read<MijelBloc>().add(const ClearMijelActionFeedbackEvent());
      },
      builder: (context, state) {
        final showFab =
            state.listStatus == MijelListStatus.loaded &&
            state.deposits.isNotEmpty;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: 'Laporan Mijel',
            actions: [
              AppBarCircleButton(
                icon: AkarIconName.filter,
                isActive: state.hasActiveFilter,
                tooltip: 'Filter & Urutkan',
                onPressed: () => _openFilterSheet(state),
              ),
            ],
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  heroTag: null,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  onPressed: _openCreateForm,
                  icon: AkarSvgIcon(
                    AkarIconName.add,
                    color: colors.onPrimary,
                    size: 20,
                  ),
                  label: Text(
                    'Catat Setoran',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : null,
          body: _MijelListBody(
            state: state,
            scrollController: _scrollController,
            onRefresh: () async {
              context.read<MijelBloc>().add(
                const FetchMijelDepositsEvent(isRefresh: true),
              );
            },
            onCreateTap: _openCreateForm,
            onResetFilter: () => context.read<MijelBloc>().add(
              const ResetMijelFilterEvent(),
            ),
            onRetry: () => context.read<MijelBloc>().add(
              const FetchMijelDepositsEvent(),
            ),
            onRetryLoadMore: () => context.read<MijelBloc>().add(
              const LoadMoreMijelDepositsEvent(),
            ),
            onTapDeposit: _openDetailSheet,
            onRemoveLocationFilter: () => context.read<MijelBloc>().add(
              const ApplyMijelFilterEvent(clearLocation: true),
            ),
            onResetSortFilter: () => context.read<MijelBloc>().add(
              const ApplyMijelFilterEvent(
                sortBy: MijelSortBy.date,
                sortDirection: MijelSortDirection.desc,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MijelListBody extends StatelessWidget {
  final MijelState state;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onCreateTap;
  final VoidCallback onResetFilter;
  final VoidCallback onRetry;
  final VoidCallback onRetryLoadMore;
  final ValueChanged<MijelDepositEntity> onTapDeposit;
  final VoidCallback onRemoveLocationFilter;
  final VoidCallback onResetSortFilter;

  const _MijelListBody({
    required this.state,
    required this.scrollController,
    required this.onRefresh,
    required this.onCreateTap,
    required this.onResetFilter,
    required this.onRetry,
    required this.onRetryLoadMore,
    required this.onTapDeposit,
    required this.onRemoveLocationFilter,
    required this.onResetSortFilter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    if ((state.listStatus == MijelListStatus.initial ||
            state.listStatus == MijelListStatus.loading) &&
        state.deposits.isEmpty) {
      return const Column(
        children: [
          OfflineStatusBanner(margin: EdgeInsets.fromLTRB(16, 8, 16, 8)),
          Expanded(
            child: ReportCardShimmerList(
              itemCount: 4,
              semanticLabel: 'Memuat daftar setoran mijel...',
            ),
          ),
        ],
      );
    }

    if (state.listStatus == MijelListStatus.failure && state.deposits.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const OfflineStatusBanner(),
              ErrorStateView(
                title: 'Gagal Memuat Laporan',
                message:
                    state.errorMessage ??
                    'Tidak dapat terhubung ke server untuk mengambil daftar setoran mijel. Periksa koneksi Anda lalu coba lagi.',
                retryText: 'Coba Lagi',
                scrollable: false,
                onRetry: onRetry,
              ),
            ],
          ),
        ),
      );
    }

    if (state.deposits.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const OfflineStatusBanner(),
              if (state.hasActiveFilter) ...[
                _ActiveFilterBar(
                  state: state,
                  onRemoveLocationFilter: onRemoveLocationFilter,
                  onResetSortFilter: onResetSortFilter,
                ),
                const SizedBox(height: 12),
                EmptyStateView(
                  icon: AkarIconName.searchOff,
                  title: 'Laporan Tidak Ditemukan',
                  message:
                      'Tidak ditemukan setoran mijel yang sesuai dengan filter lokasi atau pengurutan yang dipilih.',
                  actionTitle: 'Reset Filter',
                  scrollable: false,
                  onAction: onResetFilter,
                ),
              ] else
                EmptyStateView(
                  icon: AkarIconName.jerrycan,
                  title: 'Belum Ada Laporan Mijel',
                  message:
                      'Catat penyetoran minyak jelantah warga untuk memantau akumulasi volume dan nilai setoran.',
                  actionTitle: '+ Catat Setoran',
                  scrollable: false,
                  onAction: onCreateTap,
                ),
            ],
          ),
        ),
      );
    }

    final hasFooter = state.hasNextPage || state.loadMoreErrorMessage != null;
    final listCount = state.deposits.length + (hasFooter ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OfflineStatusBanner(),
              if (state.hasActiveFilter) ...[
                _ActiveFilterBar(
                  state: state,
                  onRemoveLocationFilter: onRemoveLocationFilter,
                  onResetSortFilter: onResetSortFilter,
                ),
                const SizedBox(height: 12),
              ],
              MijelSummaryCard(summary: state.summary),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daftar Setoran',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${state.summary.totalDeposits > 0 ? state.summary.totalDeposits : state.deposits.length} Laporan',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView.separated(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              itemCount: listCount,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index < state.deposits.length) {
                  final deposit = state.deposits[index];
                  return MijelDepositCard(
                    deposit: deposit,
                    onTap: () => onTapDeposit(deposit),
                  );
                }

                if (state.loadMoreErrorMessage != null) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        Text(
                          state.loadMoreErrorMessage!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: onRetryLoadMore,
                          child: const Text('Muat Ulang Halaman Berikutnya'),
                        ),
                      ],
                    ),
                  );
                }

                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveFilterBar extends StatelessWidget {
  final MijelState state;
  final VoidCallback onRemoveLocationFilter;
  final VoidCallback onResetSortFilter;

  const _ActiveFilterBar({
    required this.state,
    required this.onRemoveLocationFilter,
    required this.onResetSortFilter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasCustomSort =
        state.sortBy != MijelSortBy.date ||
        state.sortDirection != MijelSortDirection.desc;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (hasCustomSort)
          InputChip(
            label: Text('${state.sortBy.label}: ${state.sortDirection.label}'),
            onDeleted: onResetSortFilter,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            backgroundColor: colors.primaryLight,
            deleteIconColor: colors.primaryDark,
            labelStyle: AppTextStyles.labelSmall.copyWith(
              color: colors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(color: colors.primaryBorder),
          ),
        if (state.selectedLocationName != null)
          InputChip(
            label: Text('Lokasi: ${state.selectedLocationName}'),
            onDeleted: onRemoveLocationFilter,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            backgroundColor: colors.primaryLight,
            deleteIconColor: colors.primaryDark,
            labelStyle: AppTextStyles.labelSmall.copyWith(
              color: colors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(color: colors.primaryBorder),
          ),
      ],
    );
  }
}
