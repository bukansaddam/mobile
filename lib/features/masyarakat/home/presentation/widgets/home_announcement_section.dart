import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_bloc.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_event.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_state.dart';
import 'package:akar/features/linmas/announcement/presentation/pages/announcement_list_page.dart';
import 'package:akar/features/linmas/announcement/presentation/widgets/announcement_detail_modal.dart';
import 'package:akar/features/linmas/announcement/presentation/widgets/pengumuman_banner_slider.dart';
import 'package:akar/features/masyarakat/home/presentation/widgets/home_announcement_tile.dart';

class HomeAnnouncementSection extends StatelessWidget {
  const HomeAnnouncementSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Informasi Terbaru',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
                letterSpacing: 0.2,
              ),
            ),
            GestureDetector(
              onTap: () => AnnouncementListPage.show(context),
              child: Text(
                'Lihat Semua',
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        BlocBuilder<AnnouncementBloc, AnnouncementState>(
          builder: (context, state) {
            final hasBanner =
                state.bannerStatus == AnnouncementStatus.loading ||
                state.bannerAnnouncements.isNotEmpty ||
                state.announcements.any((item) => item.isPinned);

            return Column(
              children: [
                const PengumumanBannerSlider(height: 165.0),
                if (hasBanner) const SizedBox(height: 16),
              ],
            );
          },
        ),

        BlocBuilder<AnnouncementBloc, AnnouncementState>(
          builder: (context, state) {
            if (state.status == AnnouncementStatus.loading &&
                state.announcements.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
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

            if (state.status == AnnouncementStatus.error &&
                state.announcements.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      state.errorMessage ?? 'Gagal memuat informasi terbaru',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.read<AnnouncementBloc>().add(
                          const FetchAnnouncements(),
                        );
                        context.read<AnnouncementBloc>().add(
                          const FetchBannerAnnouncements(),
                        );
                      },
                      icon: AkarSvgIcon(
                        AkarIconName.refresh,
                        color: colors.primary,
                        size: 16,
                      ),
                      label: const Text(
                        'Coba Lagi',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.primary,
                        side: BorderSide(color: colors.primary),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
              );
            }

            final announcements = state.announcements.take(3).toList();

            if (announcements.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Center(
                  child: Text(
                    'Belum ada informasi terbaru',
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: announcements.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = announcements[index];
                return HomeAnnouncementTile(
                  item: item,
                  onTap: () => AnnouncementDetailModal.show(context, item),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
