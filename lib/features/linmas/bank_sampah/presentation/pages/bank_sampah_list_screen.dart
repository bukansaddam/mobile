import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:akar/core/offline/widgets/offline_status_banner.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/shimmer_loading.dart';
import 'package:akar/features/linmas/bank_sampah/core/constants/bank_sampah_constants.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_location_entity.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_report_entity.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/widgets/bank_sampah_card.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/widgets/bank_sampah_detail_sheet.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/widgets/bank_sampah_search_sheet.dart';

class BankSampahListScreen extends StatefulWidget {
  const BankSampahListScreen({super.key});

  @override
  State<BankSampahListScreen> createState() => _BankSampahListScreenState();
}

class _BankSampahListScreenState extends State<BankSampahListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final bloc = context.read<BankSampahBloc>();
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (bloc.page != null && bloc.state is! BankSampahLoading) {
        bloc.add(
          GetBankSampahReportsEvent(
            jenisSampah: bloc.selectedJenisSampahFilter,
            bankId: bloc.selectedBankId,
            bankSampahNama: bloc.selectedBankSampahFilter,
            sortBy: bloc.sortBy,
            sortDirection: bloc.sortDirection,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bloc = context.watch<BankSampahBloc>();
    final state = bloc.state;
    final filteredList = bloc.displayList;
    final hasActiveFilter = bloc.hasActiveFilter;

    return BlocListener<BankSampahBloc, BankSampahState>(
      listener: (context, state) {
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
        if (state is BankSampahActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: TextStyle(color: colors.onPrimary),
              ),
              backgroundColor: colors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is BankSampahActionFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: TextStyle(color: colors.onErrorSolid),
              ),
              backgroundColor: colors.errorSolid,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppPageBar(
          title: 'Laporan Bank Sampah',
          actions: [
            AppBarCircleButton(
              icon: AkarIconName.filter,
              isActive: hasActiveFilter,
              tooltip: 'Filter & Urutkan',
              onPressed: () => _showFilterBottomSheet(context),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            context.pushNamed(AppRouter.tambahBankSampah);
          },
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          elevation: 4,
          icon: AkarSvgIcon(
            AkarIconName.add,
            color: colors.onPrimary,
            size: 22,
          ),
          label: const Text(
            'Laporan Baru',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        body: RefreshIndicator(
          color: colors.primary,
          onRefresh: () async {
            bloc.add(
              RefreshBankSampahReportsEvent(
                jenisSampah: bloc.selectedJenisSampahFilter,
                bankId: bloc.selectedBankId,
                bankSampahNama: bloc.selectedBankSampahFilter,
                sortBy: bloc.sortBy,
                sortDirection: bloc.sortDirection,
              ),
            );
          },
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: OfflineStatusBanner(
                  margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
                ),
              ),
              if (hasActiveFilter)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          if (bloc.sortBy != BankSampahSortBy.date ||
                              bloc.sortDirection !=
                                  BankSampahSortDirection.desc)
                            _buildAppliedTag(
                              label:
                                  '${bloc.sortBy.label}: ${_getDirectionContextLabel(bloc.sortDirection, bloc.sortBy)}',
                              icon:
                                  bloc.sortDirection ==
                                      BankSampahSortDirection.desc
                                  ? AkarIconName.chevronDown
                                  : AkarIconName.chevronUp,
                              onTap: () => _showFilterBottomSheet(context),
                              onRemove: () => bloc.add(
                                const SetBankSampahFilterEvent.sort(
                                  sortBy: BankSampahSortBy.date,
                                  sortDirection: BankSampahSortDirection.desc,
                                ),
                              ),
                            ),
                          if (bloc.selectedJenisSampahFilter != null) ...[
                            if (bloc.sortBy != BankSampahSortBy.date ||
                                bloc.sortDirection !=
                                    BankSampahSortDirection.desc)
                              const SizedBox(width: 8),
                            _buildAppliedTag(
                              label: 'Jenis: ${bloc.selectedJenisSampahFilter}',
                              icon: bloc.selectedJenisSampahFilter == 'Organik'
                                  ? AkarIconName.sprout
                                  : AkarIconName.delete,
                              onTap: () => _showFilterBottomSheet(context),
                              onRemove: () => bloc.add(
                                const SetBankSampahFilterEvent.jenis(null),
                              ),
                            ),
                          ],
                          if (bloc.selectedBankSampahFilter != null) ...[
                            if (bloc.sortBy != BankSampahSortBy.date ||
                                bloc.sortDirection !=
                                    BankSampahSortDirection.desc ||
                                bloc.selectedJenisSampahFilter != null)
                              const SizedBox(width: 8),
                            _buildAppliedTag(
                              label: 'Lokasi: ${bloc.selectedBankSampahFilter}',
                              icon: AkarIconName.bank,
                              onTap: () => _showFilterBottomSheet(context),
                              onRemove: () => bloc.add(
                                const SetBankSampahFilterEvent.bank(
                                  bankId: null,
                                  bankSampahNama: null,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    hasActiveFilter ? 8 : 16,
                    16,
                    4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daftar Setoran',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${bloc.total > 0 ? bloc.total : filteredList.length} Laporan',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: colors.primaryDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (state is BankSampahLoading && filteredList.isEmpty)
                SliverToBoxAdapter(child: _buildShimmerLoadingList())
              else if (state is BankSampahFailure && filteredList.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AkarSvgIcon(
                            AkarIconName.error,
                            style: AkarIconStyle.bulk,
                            size: 48,
                            color: colors.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              bloc.add(
                                RefreshBankSampahReportsEvent(
                                  jenisSampah: bloc.selectedJenisSampahFilter,
                                  bankId: bloc.selectedBankId,
                                  bankSampahNama: bloc.selectedBankSampahFilter,
                                  sortBy: bloc.sortBy,
                                  sortDirection: bloc.sortDirection,
                                ),
                              );
                            },
                            icon: AkarSvgIcon(
                              AkarIconName.refresh,
                              color: colors.onPrimary,
                              size: 20,
                            ),
                            label: const Text('Coba Lagi'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (filteredList.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: AkarSvgIcon(
                            AkarIconName.delete,
                            style: AkarIconStyle.bulk,
                            size: 48,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Belum Ada Laporan Bank Sampah',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          hasActiveFilter
                              ? 'Tidak ditemukan laporan yang sesuai dengan filter yang dipilih.'
                              : 'Catat penimbangan sampah warga untuk memantau data setoran bank sampah.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        if (hasActiveFilter)
                          OutlinedButton.icon(
                            onPressed: () {
                              bloc.add(const ResetBankSampahFilterEvent());
                            },
                            icon: AkarSvgIcon(
                              AkarIconName.close,
                              color: colors.primary,
                              size: 20,
                            ),
                            label: const Text('Reset Filter'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.primary,
                              side: BorderSide(color: colors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          )
                        else
                          ElevatedButton.icon(
                            onPressed: () {
                              context.pushNamed(AppRouter.tambahBankSampah);
                            },
                            icon: AkarSvgIcon(
                              AkarIconName.add,
                              color: colors.onPrimary,
                              size: 20,
                            ),
                            label: const Text('Catat Setoran Baru'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    hasActiveFilter ? 8 : 12,
                    16,
                    90,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index < filteredList.length) {
                          final item = filteredList[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: BankSampahCard(
                              report: item,
                              onTap: () => _openReportDetail(context, item),
                            ),
                          );
                        } else {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          );
                        }
                      },
                      childCount:
                          filteredList.length + (bloc.page != null ? 1 : 0),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openReportDetail(
    BuildContext context,
    BankSampahReportEntity report,
  ) {
    BankSampahDetailSheet.show(
      context,
      report: report,
      onEdit: () {
        Navigator.of(context).pop();
        context.pushNamed(AppRouter.tambahBankSampah, extra: report);
      },
      onDelete: () async {
        final confirmed = await AppDialogs.showConfirmation(
          context,
          title: 'Hapus Setoran Bank Sampah',
          message:
              'Apakah Anda yakin ingin menghapus setoran ini? Data yang dihapus tidak dapat dikembalikan.',
          confirmText: 'Hapus',
          cancelText: 'Batal',
          isDestructive: true,
        );
        if (!confirmed || !context.mounted) return;
        Navigator.of(context).pop();
        context.read<BankSampahBloc>().add(
          DeleteBankSampahReportEvent(report.id),
        );
      },
    );
  }

  Widget _buildShimmerLoadingList() {
    final colors = context.appColors;
    return Shimmer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        child: Column(
          children: List.generate(
            4,
            (index) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const ShimmerLoading(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBox(width: 140, height: 16, borderRadius: 4),
                        ShimmerBox(width: 80, height: 22, borderRadius: 12),
                      ],
                    ),
                    SizedBox(height: 12),
                    ShimmerBox(width: 180, height: 13, borderRadius: 4),
                    SizedBox(height: 8),
                    ShimmerBox(width: 120, height: 13, borderRadius: 4),
                    SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBox(width: 90, height: 15, borderRadius: 4),
                        ShimmerBox(width: 110, height: 18, borderRadius: 4),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final outerColors = context.appColors;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: outerColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        final colors = bottomSheetContext.appColors;
        final bloc = context.watch<BankSampahBloc>();
        final hasActiveFilter = bloc.hasActiveFilter;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
            ),
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(bottomSheetContext).size.height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.borderStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter & Urutkan Bank Sampah',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (hasActiveFilter)
                          TextButton(
                            onPressed: () {
                              bloc.add(const ResetBankSampahFilterEvent());
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: colors.error,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Reset Filter',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Sesuaikan kriteria pengurutan dan filter data',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: colors.divider),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kriteria Pengurutan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: BankSampahSortBy.values.map((sortBy) {
                              final isSelected = bloc.sortBy == sortBy;
                              return _buildFilterChip(
                                label: sortBy.label,
                                icon: sortBy.icon,
                                isSelected: isSelected,
                                onTap: () {
                                  bloc.add(
                                    SetBankSampahFilterEvent.sort(
                                      sortBy: sortBy,
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Arah Pengurutan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: BankSampahSortDirection.values.map((dir) {
                              final isSelected = bloc.sortDirection == dir;
                              final contextLabel = _getDirectionContextLabel(
                                dir,
                                bloc.sortBy,
                              );
                              return _buildFilterChip(
                                label: contextLabel,
                                icon: dir.icon,
                                isSelected: isSelected,
                                onTap: () {
                                  bloc.add(
                                    SetBankSampahFilterEvent.sort(
                                      sortDirection: dir,
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Kategori Jenis Sampah',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildFilterChip(
                                label: 'Semua Jenis',
                                isSelected:
                                    bloc.selectedJenisSampahFilter == null,
                                onTap: () {
                                  bloc.add(
                                    const SetBankSampahFilterEvent.jenis(null),
                                  );
                                },
                              ),
                              ...BankSampahConstants.jenisSampahList.map((
                                jenis,
                              ) {
                                final isSelected =
                                    bloc.selectedJenisSampahFilter == jenis;
                                final icon = jenis.toLowerCase() == 'organik'
                                    ? AkarIconName.sprout
                                    : AkarIconName.delete;
                                return _buildFilterChip(
                                  label: jenis,
                                  icon: icon,
                                  color: colors.primary,
                                  isSelected: isSelected,
                                  onTap: () {
                                    bloc.add(
                                      SetBankSampahFilterEvent.jenis(
                                        isSelected ? null : jenis,
                                      ),
                                    );
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Lokasi Bank Sampah',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () async {
                              final currentSelectedLoc =
                                  bloc.selectedBankSampahFilter != null
                                  ? bloc.listLocations
                                        .cast<BankSampahLocationEntity?>()
                                        .firstWhere(
                                          (loc) =>
                                              loc?.nama ==
                                              bloc.selectedBankSampahFilter,
                                          orElse: () => null,
                                        )
                                  : null;

                              final selected = await BankSampahSearchSheet.show(
                                context,
                                initialSelected: currentSelectedLoc,
                                allowAll: true,
                              );

                              if (selected != null && context.mounted) {
                                if (selected.id == 'ALL' ||
                                    selected.nama == 'Semua Lokasi') {
                                  bloc.add(
                                    const SetBankSampahFilterEvent.bank(
                                      bankId: null,
                                      bankSampahNama: null,
                                    ),
                                  );
                                } else {
                                  bloc.add(
                                    SetBankSampahFilterEvent.bank(
                                      bankSampahNama: selected.nama,
                                      bankId: int.tryParse(selected.id),
                                    ),
                                  );
                                }
                              }
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: bloc.selectedBankSampahFilter != null
                                      ? colors.primary
                                      : colors.borderStrong,
                                  width: bloc.selectedBankSampahFilter != null
                                      ? 1.5
                                      : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color:
                                          bloc.selectedBankSampahFilter != null
                                          ? colors.primary.withValues(
                                              alpha: 0.12,
                                            )
                                          : colors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: AkarSvgIcon(
                                      AkarIconName.bank,
                                      color:
                                          bloc.selectedBankSampahFilter != null
                                          ? colors.primary
                                          : colors.textHint,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          bloc.selectedBankSampahFilter ??
                                              'Semua Lokasi Bank Sampah',
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color:
                                                bloc.selectedBankSampahFilter !=
                                                    null
                                                ? colors.textPrimary
                                                : colors.textSecondary,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          bloc.selectedBankSampahFilter != null
                                              ? 'Ketuk untuk mengubah lokasi bank sampah'
                                              : 'Cari atau pilih lokasi bank sampah',
                                          style: AppTextStyles.caption.copyWith(
                                            color: colors.textSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (bloc.selectedBankSampahFilter !=
                                      null) ...[
                                    GestureDetector(
                                      onTap: () {
                                        bloc.add(
                                          const SetBankSampahFilterEvent.bank(
                                            bankId: null,
                                            bankSampahNama: null,
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: colors.surfaceVariant,
                                          shape: BoxShape.circle,
                                        ),
                                        child: AkarSvgIcon(
                                          AkarIconName.close,
                                          color: colors.textSecondary,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  AkarSvgIcon(
                                    AkarIconName.search,
                                    color: colors.textHint,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(bottomSheetContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Terapkan Filter',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getDirectionContextLabel(
    BankSampahSortDirection dir,
    BankSampahSortBy sortBy,
  ) {
    if (dir == BankSampahSortDirection.desc) {
      switch (sortBy) {
        case BankSampahSortBy.date:
          return 'Terbaru';
        case BankSampahSortBy.weight:
          return 'Terbanyak';
        case BankSampahSortBy.price:
          return 'Tertinggi';
        case BankSampahSortBy.time:
          return 'Paling Akhir';
      }
    } else {
      switch (sortBy) {
        case BankSampahSortBy.date:
          return 'Terlama';
        case BankSampahSortBy.weight:
          return 'Tersedikit';
        case BankSampahSortBy.price:
          return 'Terendah';
        case BankSampahSortBy.time:
          return 'Paling Awal';
      }
    }
  }

  Widget _buildFilterChip({
    required String label,
    AkarIconName? icon,
    Color? color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;
    final activeColor = color ?? colors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : colors.borderStrong,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              AkarSvgIcon(
                icon,
                size: 16,
                color: isSelected ? activeColor : colors.textSecondary,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? activeColor : colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppliedTag({
    required String label,
    AkarIconName? icon,
    Color? color,
    VoidCallback? onRemove,
    VoidCallback? onTap,
  }) {
    final colors = context.appColors;
    final bgTint = color ?? colors.primary;
    final fgColor = color ?? colors.primaryDark;
    return GestureDetector(
      onTap: onTap ?? onRemove,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bgTint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: bgTint.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              AkarSvgIcon(icon, size: 14, color: fgColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: fgColor,
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 4),
              AkarSvgIcon(AkarIconName.close, size: 14, color: fgColor),
            ],
          ],
        ),
      ),
    );
  }
}
