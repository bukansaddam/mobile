import 'dart:async';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_detail_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_form_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman Daftar Tiket Pengaduan & Bantuan PIP (Screens 16 Kosong & 17 Terisi).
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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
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

  Future<void> _refresh() async {
    final done = Completer<void>();
    context.read<PipComplaintBloc>().add(
      LoadPipComplaintsEvent(completer: done),
    );
    await done.future;
  }

  void _openCreateForm(BuildContext context) {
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

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Pengaduan & Bantuan PIP'),
      body: BlocBuilder<PipComplaintBloc, PipComplaintState>(
        builder: (context, state) {
          if (state is PipComplaintInitial || state is PipComplaintLoading) {
            return Center(
              child: CircularProgressIndicator(color: colors.primary),
            );
          }

          if (state is PipComplaintError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<PipComplaintBloc>().add(
                        const LoadPipComplaintsEvent(),
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final loaded = state as PipComplaintLoaded;
          if (loaded.totalCount == 0 && loaded.items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: _buildEmptyState(context, colors),
              ),
            );
          }

          final hasFooter =
              loaded.isLoadingMore || loaded.loadMoreError != null;
          final showFilterEmpty = loaded.items.isEmpty;
          final itemCount =
              1 +
              (showFilterEmpty ? 1 : loaded.items.length) +
              (hasFooter ? 1 : 0);

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                    itemCount: itemCount,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildFilterChips(context, colors, loaded);
                      }
                      if (showFilterEmpty && index == 1) {
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colors.border),
                          ),
                          child: Text(
                            'Tidak ada pengaduan pada kategori status ini.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        );
                      }
                      if (hasFooter && index == itemCount - 1) {
                        return _buildLoadMoreFooter(context, colors, loaded);
                      }
                      final ticket = loaded.items[index - 1];
                      return _ComplaintTicketCard(
                        ticket: ticket,
                        onTap: () => _openDetail(context, ticket),
                      );
                    },
                  ),
                ),
              ),
              _buildStickyCreateBar(context, colors),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.warningLight,
                  shape: BoxShape.circle,
                ),
                child: AkarSvgIcon(
                  AkarIconName.chat,
                  style: AkarIconStyle.bulk,
                  size: 28,
                  color: colors.warningDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Belum Ada Pengaduan PIP',
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Alami kendala data anak, kesalahan SK, dana belum cair, atau ingin mengajukan sanggah status? Kirim pengaduan agar segera ditindaklanjuti tim PIP.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _openCreateForm(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: AkarSvgIcon(
                    AkarIconName.add,
                    style: AkarIconStyle.outline,
                    size: 18,
                    color: colors.onPrimary,
                  ),
                  label: const Text(
                    'Buat Pengaduan Baru',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.infoLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.info.withValues(alpha: 0.25)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AkarSvgIcon(
                AkarIconName.info,
                style: AkarIconStyle.bulk,
                size: 18,
                color: colors.info,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Setiap pengaduan mendapat nomor tiket resmi dan ditanggapi tim layanan PIP maksimal 2×24 jam kerja.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(
    BuildContext context,
    AppColorScheme colors,
    PipComplaintLoaded loaded,
  ) {
    final bloc = context.read<PipComplaintBloc>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'Semua (${loaded.totalCount})',
            selected: loaded.activeFilter == null,
            onTap: () => bloc.add(const FilterPipComplaintsEvent(null)),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Diproses (${loaded.activeOpenCount})',
            selected: loaded.activeFilter == PipComplaintStatus.diproses,
            onTap: () => bloc.add(
              const FilterPipComplaintsEvent(PipComplaintStatus.diproses),
            ),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Selesai (${loaded.completedCount})',
            selected: loaded.activeFilter == PipComplaintStatus.selesai,
            onTap: () => bloc.add(
              const FilterPipComplaintsEvent(PipComplaintStatus.selesai),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreFooter(
    BuildContext context,
    AppColorScheme colors,
    PipComplaintLoaded loaded,
  ) {
    if (loaded.isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: colors.primary,
            ),
          ),
        ),
      );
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

  Widget _buildStickyCreateBar(BuildContext context, AppColorScheme colors) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => _openCreateForm(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: AppTextStyles.button,
            ),
            icon: AkarSvgIcon(
              AkarIconName.add,
              style: AkarIconStyle.outline,
              size: 18,
              color: colors.onPrimary,
            ),
            label: const Text('Buat Pengaduan Baru'),
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: selected ? colors.primary : colors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? colors.primary : colors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: selected ? colors.onPrimary : colors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ComplaintTicketCard extends StatelessWidget {
  final PipComplaintTicket ticket;
  final VoidCallback onTap;

  const _ComplaintTicketCard({required this.ticket, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (fg, bg) = switch (ticket.status) {
      PipComplaintStatus.terkirim => (colors.info, colors.infoLight),
      PipComplaintStatus.diproses => (colors.warningDark, colors.warningLight),
      PipComplaintStatus.selesai => (colors.success, colors.successLight),
    };

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${ticket.ticketCode} · ${ticket.createdAtLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  JagaStatusBadge(
                    label: ticket.status.label,
                    foregroundColor: fg,
                    backgroundColor: bg,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                ticket.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              JagaStatusBadge(
                label: ticket.category.label,
                foregroundColor: colors.textSecondary,
                backgroundColor: colors.surfaceVariant,
              ),
              if (ticket.adminReply != null &&
                  ticket.adminReply!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.primaryBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AkarSvgIcon(
                        AkarIconName.chat,
                        style: AkarIconStyle.bulk,
                        size: 16,
                        color: colors.primaryDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tim Layanan PIP: ${ticket.adminReply!}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.primaryDark,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
