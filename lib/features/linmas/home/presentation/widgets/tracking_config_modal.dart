import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/services/app_update_service.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/app_update_dialog.dart';
import 'package:akar/features/linmas/tracking/presentation/bloc/tracking_bloc/tracking_bloc.dart';
import 'package:akar/features/survey/presentation/bloc/survey_bloc/survey_bloc.dart';
import 'package:akar/features/survey/presentation/bloc/survey_bloc/survey_event.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class TrackingConfigModal {
  static void show(BuildContext context) {
    if (!kDebugMode) return;
    final hostContext = context;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        final colors = modalContext.appColors;
        return BlocBuilder<TrackingBloc, TrackingState>(
          builder: (context, trackingState) {
            final intervals = [
              {'value': 5, 'label': '5 Detik'},
              {'value': 10, 'label': '10 Detik'},
              {'value': 30, 'label': '30 Detik'},
              {'value': 60, 'label': '1 Menit'},
              {'value': 300, 'label': '5 Menit'},
              {'value': 900, 'label': '15 Menit (Default)'},
            ];

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(modalContext).height * 0.88,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AkarSvgIcon(
                              AkarIconName.radar,
                              color: colors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Konfigurasi Tracking API',
                              style: AppTextStyles.titleLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(modalContext),
                          icon: AkarSvgIcon(
                            AkarIconName.close,
                            color: colors.textSecondary,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: trackingState.isTrackingActive
                            ? colors.primaryLight
                            : colors.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Background Tracking',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                trackingState.isTrackingActive
                                    ? 'Aktif (Mengirim otomatis ke API 24/7)'
                                    : 'Dinonaktifkan',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: trackingState.isTrackingActive
                                      ? colors.success
                                      : colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: trackingState.isTrackingActive,
                            activeThumbColor: colors.primary,
                            onChanged: (val) {
                              if (val) {
                                context.read<TrackingBloc>().add(
                                  const StartTrackingEvent(manual: true),
                                );
                              } else {
                                context.read<TrackingBloc>().add(
                                  StopTrackingEvent(),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'Interval Pengiriman API',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.borderStrong),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: trackingState.intervalSeconds,
                          isExpanded: true,
                          items: intervals.map((item) {
                            return DropdownMenuItem<int>(
                              value: item['value'] as int,
                              child: Text(
                                item['label'] as String,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              context.read<TrackingBloc>().add(
                                ChangeTrackingIntervalEvent(val),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.borderStrong),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status Terakhir API:',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              AkarSvgIcon(
                                trackingState.lastSuccess
                                    ? AkarIconName.checkCircle
                                    : AkarIconName.error,
                                style: AkarIconStyle.bold,
                                size: 16,
                                color: trackingState.lastSuccess
                                    ? colors.success
                                    : colors.error,
                                cutoutColor: colors.surfaceElevated,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  trackingState.lastMessage ??
                                      'Belum ada pengiriman ke API',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: trackingState.lastSuccess
                                        ? colors.textPrimary
                                        : colors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (trackingState.lastSentTime != null) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                AkarSvgIcon(
                                  AkarIconName.clock,
                                  size: 14,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Waktu Terakhir: ${DateFormat('dd MMM yyyy, HH:mm:ss').format(trackingState.lastSentTime!)} WIB',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: colors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (trackingState.lastLatitude != null &&
                              trackingState.lastLongitude != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Koordinat Terakhir: ${trackingState.lastLatitude}, ${trackingState.lastLongitude}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: trackingState.isSending
                            ? null
                            : () {
                                context.read<TrackingBloc>().add(
                                  SendLocationNowEvent(),
                                );
                              },
                        icon: trackingState.isSending
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.onPrimary,
                                ),
                              )
                            : AkarSvgIcon(
                                AkarIconName.send,
                                size: 18,
                                color: colors.onPrimary,
                              ),
                        label: Text(
                          trackingState.isSending ? 'Mengirim...' : 'Kirim',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pengujian Status Survey (Mode Eksklusif)',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          context.read<SurveyBloc>().add(
                            const ResetSurveyStatusEvent(),
                          );
                          Navigator.pop(modalContext);
                          AppToast.showSuccess(
                            context,
                            message: 'Seluruh status survey (Baseline & Bulanan) berhasil di-reset untuk pengujian.',
                          );
                        },
                        icon: AkarSvgIcon(
                          AkarIconName.refresh,
                          size: 18,
                          color: colors.error,
                        ),
                        label: const Text(
                          'Reset Status Survey (Baseline & Bulanan)',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pengujian Popup Update (Mode Eksklusif)',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(modalContext);
                              if (!hostContext.mounted) return;
                              AppUpdateDialog.show(
                                hostContext,
                                info: AppUpdateInfo(
                                  platform: 'android',
                                  currentVersion: '1.0.0',
                                  latestVersion: '1.1.0',
                                  minVersion: '1.0.0',
                                  isMustUpdate: false,
                                  downloadUrl: WebDemoConfig.isEnabled
                                      ? ''
                                      : 'https://akaraslinmas.id',
                                ),
                                onDismissOptional: (_) async {},
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.primary,
                              side: BorderSide(color: colors.primary),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Tes Opsional'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(modalContext);
                              if (!hostContext.mounted) return;
                              AppUpdateDialog.show(
                                hostContext,
                                info: AppUpdateInfo(
                                  platform: 'android',
                                  currentVersion: '1.0.0',
                                  latestVersion: '1.2.0',
                                  minVersion: '1.1.0',
                                  isMustUpdate: true,
                                  downloadUrl: WebDemoConfig.isEnabled
                                      ? ''
                                      : 'https://akaraslinmas.id',
                                ),
                                onDismissOptional: (_) async {},
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.warningDark,
                              side: BorderSide(color: colors.warning),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Tes Wajib'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
