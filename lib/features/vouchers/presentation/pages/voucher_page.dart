import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/core/widgets/shimmer_loading.dart';
import 'package:akar/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:akar/features/profile/presentation/widgets/profile_points_info_sheet.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_entity.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_status.dart';
import 'package:akar/features/vouchers/presentation/bloc/redeem_voucher_bloc/redeem_voucher_bloc.dart';
import 'package:akar/features/vouchers/presentation/bloc/voucher_list_bloc/voucher_list_bloc.dart';
import 'package:akar/features/vouchers/presentation/models/voucher_catalog_models.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_card.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_catalog_card.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_detail_dialog.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_empty_view.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_error_view.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_redeem_dialog.dart';
import 'package:akar/features/vouchers/presentation/widgets/voucher_summary_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman utama katalog penukaran poin dan daftar voucher milik pengguna.
class VoucherPage extends StatefulWidget {
  final int initialPoints;
  final bool isOfficer;
  final VoucherListBloc? voucherListBloc;
  final RedeemVoucherBloc? redeemVoucherBloc;

  const VoucherPage({
    super.key,
    this.initialPoints = 0,
    this.isOfficer = false,
    this.voucherListBloc,
    this.redeemVoucherBloc,
  });

  @override
  State<VoucherPage> createState() => _VoucherPageState();
}

class _VoucherPageState extends State<VoucherPage>
    with SingleTickerProviderStateMixin {
  late final VoucherListBloc _voucherListBloc;
  late final RedeemVoucherBloc _redeemVoucherBloc;
  late final TabController _tabController;
  late final ScrollController _myVouchersScrollController;

  VoucherStatus _myVoucherFilter = VoucherStatus.active;

  @override
  void initState() {
    super.initState();
    _voucherListBloc = widget.voucherListBloc ?? sl<VoucherListBloc>();
    _redeemVoucherBloc = widget.redeemVoucherBloc ?? sl<RedeemVoucherBloc>();

    _tabController = TabController(length: 2, vsync: this);
    _myVouchersScrollController = ScrollController();

    _myVouchersScrollController.addListener(_onMyVouchersScroll);
    _tabController.addListener(_onTabChanged);

    if (widget.initialPoints > 0) {
      _voucherListBloc.add(SetInitialPointsEvent(widget.initialPoints));
    }

    _voucherListBloc.add(
      const FetchVouchersEvent(status: VoucherStatus.active),
    );
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _myVouchersScrollController.removeListener(_onMyVouchersScroll);
    _tabController.dispose();
    _myVouchersScrollController.dispose();

    if (widget.voucherListBloc == null) {
      _voucherListBloc.close();
    }
    if (widget.redeemVoucherBloc == null) {
      _redeemVoucherBloc.close();
    }
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (_tabController.index == 1) {
      _ensureBucketLoaded(_myVoucherFilter);
    }
  }

  void _ensureBucketLoaded(VoucherStatus status) {
    final bucket = _voucherListBloc.state.buckets[status];
    if (bucket == null || !bucket.hasLoaded) {
      _voucherListBloc.add(FetchVouchersEvent(status: status));
    }
  }

  void _onMyVouchersScroll() {
    if (!_myVouchersScrollController.hasClients) return;
    final pos = _myVouchersScrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      _voucherListBloc.add(LoadMoreVouchersEvent(status: _myVoucherFilter));
    }
  }

  Future<void> _handleCatalogRedeemTap(
    VoucherCatalogItem catalogItem,
    int effectivePoints,
  ) async {
    final result = await VoucherRedeemDialog.show(
      context,
      currentPoints: effectivePoints,
      catalogItem: catalogItem,
    );
    if (!mounted || result == null || !result.confirmed) return;

    final voucher = VoucherCatalogDemoStore.instance.redeemCatalogItem(
      item: catalogItem,
      currentDisplayedPoints: effectivePoints,
      notes: result.notes,
    );
    if (voucher == null) {
      AppToast.showError(
        context,
        message: 'Poin tidak mencukupi atau kuota voucher telah habis.',
      );
      return;
    }

    final remaining = (effectivePoints - catalogItem.pointsCost).clamp(0, 1 << 30);
    await VoucherDetailDialog.show(
      context,
      voucher: voucher,
      isNewlyRedeemed: true,
      remainingPoints: remaining,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final demoStore = VoucherCatalogDemoStore.instance;

    return MultiBlocProvider(
      providers: [
        BlocProvider<VoucherListBloc>.value(value: _voucherListBloc),
        BlocProvider<RedeemVoucherBloc>.value(value: _redeemVoucherBloc),
      ],
      child: BlocListener<RedeemVoucherBloc, RedeemVoucherState>(
        listener: (context, state) {
          if (state is RedeemVoucherSuccess) {
            _voucherListBloc.add(SyncVoucherAfterRedeemEvent(state.result));
            try {
              context.read<ProfileBloc>().add(GetProfileEvent());
            } catch (_) {}
            VoucherDetailDialog.show(
              context,
              voucher: state.result.voucher,
              isNewlyRedeemed: true,
              remainingPoints: state.result.remainingPoints,
            );
            _redeemVoucherBloc.add(const ResetRedeemVoucherEvent());
          } else if (state is RedeemVoucherFailure) {
            AppToast.showError(context, message: state.message);
            _redeemVoucherBloc.add(const ResetRedeemVoucherEvent());
          }
        },
        child: Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: 'Poin & Voucher',
            actions: [
              BlocBuilder<VoucherListBloc, VoucherListState>(
                builder: (context, state) {
                  return ValueListenableBuilder<int>(
                    valueListenable: demoStore.spentPointsNotifier,
                    builder: (context, spentPoints, _) {
                      final effectivePoints =
                          (state.displayedPoints - spentPoints).clamp(
                            0,
                            1 << 30,
                          );
                      return AppBarCircleButton(
                        icon: Icons.info_outline_rounded,
                        tooltip: 'Info Poin',
                        onPressed: () {
                          ProfilePointsInfoSheet.show(
                            context,
                            points: effectivePoints,
                            isOfficer: widget.isOfficer,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
          body: BlocBuilder<VoucherListBloc, VoucherListState>(
            builder: (context, listState) {
              return ValueListenableBuilder<int>(
                valueListenable: demoStore.spentPointsNotifier,
                builder: (context, spentPoints, _) {
                  final effectivePoints =
                      (listState.displayedPoints - spentPoints).clamp(
                        0,
                        1 << 30,
                      );

                  return ValueListenableBuilder<List<VoucherCatalogItem>>(
                    valueListenable: demoStore.catalogNotifier,
                    builder: (context, catalogItems, _) {
                      final availableCount = catalogItems
                          .where((item) => item.quotaRemaining > 0)
                          .length;
                      final affordableCount = catalogItems
                          .where(
                            (item) =>
                                item.quotaRemaining > 0 &&
                                effectivePoints >= item.pointsCost,
                          )
                          .length;

                      return NestedScrollView(
                        headerSliverBuilder: (context, _) => [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                              child: VoucherSummaryCard(
                                currentPoints: effectivePoints,
                                availableCatalogCount: availableCount,
                                affordableCatalogCount: affordableCount,
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: colors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: TabBar(
                                  controller: _tabController,
                                  indicator: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  dividerColor: Colors.transparent,
                                  labelColor: colors.onPrimary,
                                  unselectedLabelColor: colors.textSecondary,
                                  labelStyle: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  unselectedLabelStyle: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  tabs: const [
                                    Tab(text: 'Katalog'),
                                    Tab(text: 'Voucher Saya'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        body: TabBarView(
                          controller: _tabController,
                          children: [
                            _CatalogTabView(
                              catalogItems: catalogItems,
                              currentPoints: effectivePoints,
                              onRedeemTap: (item) => _handleCatalogRedeemTap(
                                item,
                                effectivePoints,
                              ),
                            ),
                            _MyVouchersTabView(
                              listState: listState,
                              selectedFilter: _myVoucherFilter,
                              scrollController: _myVouchersScrollController,
                              onFilterChanged: (status) {
                                setState(() => _myVoucherFilter = status);
                                _ensureBucketLoaded(status);
                              },
                              onRefresh: () async {
                                _voucherListBloc.add(
                                  FetchVouchersEvent(
                                    status: _myVoucherFilter,
                                    isRefresh: true,
                                  ),
                                );
                              },
                              onVoucherTap: (voucher) =>
                                  VoucherDetailDialog.show(
                                    context,
                                    voucher: voucher,
                                  ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CatalogTabView extends StatelessWidget {
  final List<VoucherCatalogItem> catalogItems;
  final int currentPoints;
  final ValueChanged<VoucherCatalogItem> onRedeemTap;

  const _CatalogTabView({
    required this.catalogItems,
    required this.currentPoints,
    required this.onRedeemTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: catalogItems.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: JagaPreviewBanner(
              message:
                  'Katalog voucher contoh (pratinjau lokal). Penukaran poin akan langsung masuk ke tab Voucher Saya selama sesi ini.',
            ),
          );
        }
        final item = catalogItems[index - 1];
        return VoucherCatalogCard(
          item: item,
          currentPoints: currentPoints,
          onRedeemTap: () => onRedeemTap(item),
        );
      },
    );
  }
}

class _MyVouchersTabView extends StatelessWidget {
  final VoucherListState listState;
  final VoucherStatus selectedFilter;
  final ScrollController scrollController;
  final ValueChanged<VoucherStatus> onFilterChanged;
  final Future<void> Function() onRefresh;
  final ValueChanged<VoucherEntity> onVoucherTap;

  const _MyVouchersTabView({
    required this.listState,
    required this.selectedFilter,
    required this.scrollController,
    required this.onFilterChanged,
    required this.onRefresh,
    required this.onVoucherTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bucket =
        listState.buckets[selectedFilter] ?? const VoucherListBucket();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPill(
                  label: 'Aktif',
                  isSelected: selectedFilter == VoucherStatus.active,
                  onTap: () => onFilterChanged(VoucherStatus.active),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Terpakai',
                  isSelected: selectedFilter == VoucherStatus.used,
                  onTap: () => onFilterChanged(VoucherStatus.used),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Kedaluwarsa',
                  isSelected: selectedFilter == VoucherStatus.expired,
                  onTap: () => onFilterChanged(VoucherStatus.expired),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<List<VoucherEntity>>(
            valueListenable:
                VoucherCatalogDemoStore.instance.localRedeemedNotifier,
            builder: (context, localRedeemed, _) {
              final combinedItems = selectedFilter == VoucherStatus.active
                  ? <VoucherEntity>[...localRedeemed, ...bucket.items]
                  : bucket.items;

              if (bucket.isInitialLoading && combinedItems.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ReportCardShimmerList(itemCount: 4),
                );
              }

              if (bucket.errorMessage != null && combinedItems.isEmpty) {
                return VoucherErrorView(
                  message: bucket.errorMessage!,
                  onRetry: onRefresh,
                );
              }

              return RefreshIndicator(
                color: colors.primary,
                onRefresh: onRefresh,
                child: combinedItems.isEmpty
                    ? VoucherEmptyView(status: selectedFilter)
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount:
                            combinedItems.length +
                            (bucket.isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= combinedItems.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colors.primary,
                                  ),
                                ),
                              ),
                            );
                          }
                          final voucher = combinedItems[index];
                          return VoucherCard(
                            voucher: voucher,
                            onTap: () => onVoucherTap(voucher),
                          );
                        },
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? colors.primary : colors.border,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? colors.onPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
