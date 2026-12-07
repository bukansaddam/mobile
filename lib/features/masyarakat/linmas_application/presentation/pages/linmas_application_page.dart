import 'package:akar/core/services/firebase_notification_service.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/bloc/linmas_application_bloc/linmas_application_bloc.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/widgets/linmas_region_picker_sheet.dart';
import 'package:akar/features/notifications/presentation/widgets/notification_visual_config.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class LinmasApplicationPage extends StatefulWidget {
  final FirebaseNotificationService? notificationService;

  const LinmasApplicationPage({super.key, this.notificationService});

  @override
  State<LinmasApplicationPage> createState() => _LinmasApplicationPageState();
}

class _LinmasApplicationPageState extends State<LinmasApplicationPage> {
  final TextEditingController _notesController = TextEditingController();
  int _notesLength = 0;

  @override
  void initState() {
    super.initState();
    _notesController.addListener(() {
      if (mounted) {
        setState(() => _notesLength = _notesController.text.length);
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  UserEntity? _currentUser(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    return authState is AuthAuthenticated ? authState.user : null;
  }

  Future<void> _onRefresh(BuildContext context) async {
    final authState = context.read<AuthBloc>().state;
    final userId = authState is AuthAuthenticated ? authState.user.id : null;
    final bloc = context.read<LinmasApplicationBloc>();
    bloc.add(FetchLinmasApplicationEvent(userId: userId));
    await bloc.stream
        .firstWhere((s) => s.loadStatus != LinmasApplicationLoadStatus.loading)
        .timeout(const Duration(seconds: 5), onTimeout: () => bloc.state);
  }

  Future<void> _openRegionPicker(
    BuildContext context, {
    required String title,
    required List<JagaTanahRegionEntity> items,
    required JagaTanahRegionEntity? selected,
    required bool isLoading,
    required ValueChanged<JagaTanahRegionEntity> onSelected,
  }) async {
    final picked = await LinmasRegionPickerSheet.show(
      context,
      title: title,
      items: items,
      selected: selected,
      isLoading: isLoading,
    );
    if (picked != null && mounted) {
      onSelected(picked);
    }
  }

  Future<void> _onActivatePressed(BuildContext context) async {
    String? deviceId;
    try {
      deviceId = await widget.notificationService?.getDeviceId();
    } catch (_) {}
    if (!context.mounted) return;
    context.read<LinmasApplicationBloc>().add(
      ActivateLinmasRoleEvent(deviceId: deviceId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final user = _currentUser(context);

    return BlocConsumer<LinmasApplicationBloc, LinmasApplicationState>(
      listenWhen: (prev, curr) =>
          prev.activatedAuth != curr.activatedAuth ||
          prev.actionErrorMessage != curr.actionErrorMessage ||
          prev.actionSuccessMessage != curr.actionSuccessMessage,
      listener: (context, state) {
        if (state.activatedAuth != null) {
          context.read<AuthBloc>().add(
            UpgradeSessionRoleEvent(state.activatedAuth!),
          );
          return;
        }
        if (state.actionErrorMessage != null) {
          AppToast.showError(context, message: state.actionErrorMessage!);
          context.read<LinmasApplicationBloc>().add(
            const ClearLinmasApplicationFeedbackEvent(),
          );
        }
        if (state.actionSuccessMessage != null) {
          AppToast.showSuccess(context, message: state.actionSuccessMessage!);
          context.read<LinmasApplicationBloc>().add(
            const ClearLinmasApplicationFeedbackEvent(),
          );
        }
      },
      builder: (context, state) {
        final app = state.application;
        final isLoading =
            state.loadStatus == LinmasApplicationLoadStatus.initial ||
            state.loadStatus == LinmasApplicationLoadStatus.loading;
        final isFailure =
            state.loadStatus == LinmasApplicationLoadStatus.failure;

        final showBenefit = !isLoading && !isFailure && state.showBenefitIntro;
        final isForm =
            !isLoading &&
            !isFailure &&
            !showBenefit &&
            (app.status == LinmasApplicationStatus.none || state.isReapplying);
        final isStatusView =
            !isLoading && !isFailure && !showBenefit && !isForm;

        final title = showBenefit
            ? 'Menjadi Petugas Aslinmas'
            : isStatusView
            ? (app.status == LinmasApplicationStatus.approved
                  ? 'Pengajuan Disetujui'
                  : 'Status Pengajuan Aslinmas')
            : 'Pengajuan Menjadi Aslinmas';

        final showHelpButton = isForm || isStatusView;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: title,
            actions: showHelpButton
                ? [
                    AppBarCircleButton(
                      icon: AkarIconName.help,
                      iconColor: colors.primaryDark,
                      tooltip: 'Info dan Manfaat Aslinmas',
                      onPressed: () => context
                          .read<LinmasApplicationBloc>()
                          .add(const OpenLinmasBenefitInfoEvent()),
                    ),
                  ]
                : null,
          ),
          body: _buildBody(
            context,
            colors: colors,
            state: state,
            user: user,
            isLoading: isLoading,
            isFailure: isFailure,
            showBenefit: showBenefit,
            isForm: isForm,
          ),
          bottomNavigationBar: _buildBottomBar(
            context,
            colors: colors,
            state: state,
            showBenefit: showBenefit,
            isForm: isForm,
            isStatusView: isStatusView,
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AppColorScheme colors,
    required LinmasApplicationState state,
    required UserEntity? user,
    required bool isLoading,
    required bool isFailure,
    required bool showBenefit,
    required bool isForm,
  }) {
    if (isLoading) {
      return _buildLoadingView(colors);
    }
    if (isFailure) {
      return _buildErrorView(context, colors, state.errorMessage);
    }
    if (showBenefit) {
      return _buildBenefitView(colors);
    }
    if (isForm) {
      return _buildFormView(context, colors, state, user);
    }
    return _buildStatusView(context, colors, state.application);
  }

  Widget? _buildBottomBar(
    BuildContext context, {
    required AppColorScheme colors,
    required LinmasApplicationState state,
    required bool showBenefit,
    required bool isForm,
    required bool isStatusView,
  }) {
    if (showBenefit) {
      final isReadOnly =
          state.application.status != LinmasApplicationStatus.none &&
          !state.isReapplying;
      return _StickyCtaBar(
        label: isReadOnly ? 'KEMBALI' : 'LANJUT KE FORMULIR',
        isLoading: false,
        onPressed: () {
          if (isReadOnly) {
            context.read<LinmasApplicationBloc>().add(
              const CloseLinmasBenefitInfoEvent(),
            );
          } else {
            context.read<LinmasApplicationBloc>().add(
              const ProceedToLinmasFormEvent(),
            );
          }
        },
      );
    }

    if (isForm) {
      return _StickyCtaBar(
        label: 'AJUKAN MENJADI ASLINMAS',
        isLoading: state.isSubmitting,
        onPressed: state.canSubmitForm
            ? () => context.read<LinmasApplicationBloc>().add(
                SubmitLinmasApplicationEvent(notes: _notesController.text),
              )
            : null,
      );
    }

    if (isStatusView &&
        state.application.status == LinmasApplicationStatus.rejected) {
      return _StickyCtaBar(
        label: 'AJUKAN ULANG',
        isLoading: false,
        onPressed: () => context.read<LinmasApplicationBloc>().add(
          const StartReapplyLinmasEvent(),
        ),
      );
    }

    if (isStatusView &&
        state.application.status == LinmasApplicationStatus.approved) {
      return _StickyCtaBar(
        label: 'AKTIFKAN MODE ASLINMAS',
        isLoading: state.isActivating,
        onPressed: state.isActivating
            ? null
            : () => _onActivatePressed(context),
      );
    }

    return null;
  }

  Widget _buildLoadingView(AppColorScheme colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Memuat status pengajuan Aslinmas...',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            _SkeletonBox(height: 68, color: colors.surfaceElevated),
            const SizedBox(height: 12),
            _SkeletonBox(
              width: 220,
              height: 18,
              color: colors.surfaceElevated,
            ),
            const SizedBox(height: 10),
            _SkeletonBox(height: 40, color: colors.surfaceElevated),
            const SizedBox(height: 10),
            _SkeletonBox(height: 40, color: colors.surfaceElevated),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(
    BuildContext context,
    AppColorScheme colors,
    String? errorMessage,
  ) {
    final authState = context.read<AuthBloc>().state;
    final userId = authState is AuthAuthenticated ? authState.user.id : null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.errorLight,
                  shape: BoxShape.circle,
                ),
                child: AkarSvgIcon(
                  AkarIconName.error,
                  style: AkarIconStyle.bulk,
                  color: colors.error,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Gagal Memuat Status Pengajuan',
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage?.isNotEmpty == true
                    ? errorMessage!
                    : 'Koneksi ke server terputus. Periksa jaringan internet Anda lalu coba muat ulang.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => context.read<LinmasApplicationBloc>().add(
                    FetchLinmasApplicationEvent(userId: userId),
                  ),
                  icon: AkarSvgIcon(
                    AkarIconName.refresh,
                    color: colors.onPrimary,
                    size: 20,
                  ),
                  label: Text(
                    'COBA LAGI',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colors.onPrimary,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitView(AppColorScheme colors) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.primaryLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.primaryBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: AkarSvgIcon(
                    AkarIconName.shield,
                    style: AkarIconStyle.bold,
                    color: colors.primaryDark,
                    cutoutColor: colors.surface,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Peran Aktif di Lingkungan Desa',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bergabung sebagai Aslinmas resmi untuk membantu keamanan, pelaporan lapangan, dan koordinasi warga.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.primaryDark,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.warningBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.warningLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AkarSvgIcon(
                        AkarIconName.award,
                        style: AkarIconStyle.bold,
                        color: colors.warningDark,
                        cutoutColor: colors.warningLight,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Kumpulkan Poin dan Tukar Voucher',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.warningLight,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: colors.warningBorder),
                      ),
                      child: Text(
                        'Khusus Aslinmas',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: colors.warningDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Setiap laporan tugas yang diverifikasi menambah poin otomatis dan dapat ditukar voucher di aplikasi.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Fitur yang Terbuka untuk Aslinmas',
            style: AppTextStyles.labelLarge.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                _CapabilityRow(
                  icon: AkarIconName.clipboard,
                  iconColor: colors.primaryDark,
                  iconBg: colors.primaryLight,
                  title: 'Penugasan dan Program Desa',
                  subtitle:
                      'Ikut ronda malam, laporan insidentil, bank sampah, dan jaga tanah.',
                ),
                Divider(height: 1, color: colors.divider),
                _CapabilityRow(
                  icon: AkarIconName.campaign,
                  iconColor: colors.error,
                  iconBg: colors.errorLight,
                  title: 'Koordinasi Darurat (SOS)',
                  subtitle:
                      'Terhubung cepat dengan petugas Aslinmas terdekat saat kondisi darurat.',
                ),
                Divider(height: 1, color: colors.divider),
                _CapabilityRow(
                  icon: AkarIconName.checkCircle,
                  iconColor: colors.info,
                  iconBg: colors.infoLight,
                  title: 'Tanpa Daftar Ulang Akun',
                  subtitle:
                      'Data e-KTP dan kontak dari akun warga otomatis digunakan.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alur Pengajuan Singkat',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '1. Pilih wilayah desa tugas dan kirim catatan (opsional).\n2. Admin desa memverifikasi, lalu akun beralih otomatis ke mode Aslinmas tanpa login ulang.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView(
    BuildContext context,
    AppColorScheme colors,
    LinmasApplicationState state,
    UserEntity? user,
  ) {
    final bloc = context.read<LinmasApplicationBloc>();

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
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
                        'Data Diri dari Akun',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryLight,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        'Otomatis terisi',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: colors.primaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _KeyValueRow(
                  label: 'Nama Lengkap',
                  value: user?.name ?? '-',
                  colors: colors,
                ),
                _KeyValueRow(
                  label: 'NIK',
                  value: user?.nik ?? '-',
                  colors: colors,
                ),
                _KeyValueRow(
                  label: 'No. WhatsApp',
                  value: user?.phoneNumber ?? '-',
                  colors: colors,
                ),
                _KeyValueRow(
                  label: 'Alamat',
                  value: user?.address ?? '-',
                  colors: colors,
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Wilayah Tugas yang Diajukan',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          _RegionDropdownTile(
            label: 'Provinsi *',
            value: state.selectedProvince?.name,
            placeholder: 'Pilih Provinsi',
            isLoading:
                state.loadingRegionLevel == JagaTanahRegionLevel.province,
            onTap: () {
              if (state.provinces.isEmpty) {
                bloc.add(const LoadLinmasProvincesEvent());
              }
              _openRegionPicker(
                context,
                title: 'Pilih Provinsi',
                items: state.provinces,
                selected: state.selectedProvince,
                isLoading:
                    state.loadingRegionLevel == JagaTanahRegionLevel.province,
                onSelected: (r) => bloc.add(SelectLinmasProvinceEvent(r)),
              );
            },
          ),
          const SizedBox(height: 10),
          _RegionDropdownTile(
            label: 'Kabupaten / Kota *',
            value: state.selectedRegency?.name,
            placeholder: state.selectedProvince == null
                ? 'Pilih Provinsi dahulu'
                : 'Pilih Kabupaten / Kota',
            enabled: state.selectedProvince != null,
            isLoading: state.loadingRegionLevel == JagaTanahRegionLevel.regency,
            onTap: () => _openRegionPicker(
              context,
              title: 'Pilih Kabupaten / Kota',
              items: state.regencies,
              selected: state.selectedRegency,
              isLoading:
                  state.loadingRegionLevel == JagaTanahRegionLevel.regency,
              onSelected: (r) => bloc.add(SelectLinmasRegencyEvent(r)),
            ),
          ),
          const SizedBox(height: 10),
          _RegionDropdownTile(
            label: 'Kecamatan *',
            value: state.selectedDistrict?.name,
            placeholder: state.selectedRegency == null
                ? 'Pilih Kabupaten / Kota dahulu'
                : 'Pilih Kecamatan',
            enabled: state.selectedRegency != null,
            isLoading:
                state.loadingRegionLevel == JagaTanahRegionLevel.district,
            onTap: () => _openRegionPicker(
              context,
              title: 'Pilih Kecamatan',
              items: state.districts,
              selected: state.selectedDistrict,
              isLoading:
                  state.loadingRegionLevel == JagaTanahRegionLevel.district,
              onSelected: (r) => bloc.add(SelectLinmasDistrictEvent(r)),
            ),
          ),
          const SizedBox(height: 10),
          _RegionDropdownTile(
            label: 'Desa / Kelurahan *',
            value: state.selectedVillage?.name,
            placeholder: state.selectedDistrict == null
                ? 'Pilih Kecamatan dahulu'
                : 'Pilih Desa / Kelurahan',
            enabled: state.selectedDistrict != null,
            isFocused:
                state.selectedDistrict != null && state.selectedVillage == null,
            isLoading: state.loadingRegionLevel == JagaTanahRegionLevel.village,
            onTap: () => _openRegionPicker(
              context,
              title: 'Pilih Desa / Kelurahan',
              items: state.villages,
              selected: state.selectedVillage,
              isLoading:
                  state.loadingRegionLevel == JagaTanahRegionLevel.village,
              onSelected: (r) => bloc.add(SelectLinmasVillageEvent(r)),
            ),
          ),
          if (state.regionErrorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              state.regionErrorMessage!,
              style: AppTextStyles.bodySmall.copyWith(color: colors.error),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Catatan / Alasan (Opsional)',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Text(
                '$_notesLength/500',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            maxLines: 3,
            maxLength: 500,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: TextStyle(fontSize: 14, color: colors.textPrimary),
            decoration: InputDecoration(
              counterText: '',
              hintText:
                  'Contoh: Aktif membantu ronda dan kegiatan keamanan RT 03.',
              hintStyle: TextStyle(color: colors.textHint, fontSize: 13.5),
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.all(14),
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
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                AkarSvgIcon(
                  AkarIconName.info,
                  color: colors.textSecondary,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pengajuan akan diverifikasi admin desa sebelum mode Aslinmas aktif.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusView(
    BuildContext context,
    AppColorScheme colors,
    LinmasApplicationEntity app,
  ) {
    final status = app.status;
    final Color heroBg;
    final Color heroBorder;
    final Color heroFg;
    final AkarIconName heroIcon;
    final String heroTitle;
    final String heroDesc;

    if (status == LinmasApplicationStatus.approved) {
      heroBg = colors.successLight;
      heroBorder = colors.primaryBorder;
      heroFg = colors.primaryDark;
      heroIcon = AkarIconName.shield;
      heroTitle = 'Selamat, Pengajuan Disetujui!';
      heroDesc =
          'Akun Anda telah disetujui admin desa dan siap diaktifkan sebagai petugas Aslinmas.';
    } else if (status == LinmasApplicationStatus.rejected) {
      heroBg = colors.errorLight;
      heroBorder = colors.errorBorder;
      heroFg = colors.errorDark;
      heroIcon = AkarIconName.error;
      heroTitle = 'Pengajuan Belum Disetujui';
      heroDesc =
          'Periksa alasan dari admin di bawah ini. Anda dapat menyesuaikan data lalu mengajukan ulang.';
    } else {
      heroBg = colors.warningLight;
      heroBorder = colors.warningBorder;
      heroFg = colors.warningDark;
      heroIcon = AkarIconName.clock;
      heroTitle = 'Menunggu Verifikasi Admin';
      heroDesc =
          'Pengajuan Anda sedang ditinjau oleh admin desa. Anda akan menerima notifikasi saat keputusan keluar.';
    }

    return RefreshIndicator(
      color: colors.primary,
      onRefresh: () => _onRefresh(context),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: heroBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: heroBorder),
              ),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: AkarSvgIcon(
                      heroIcon,
                      style: AkarIconStyle.bulk,
                      color: heroFg,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    heroTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: heroFg,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    heroDesc,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: heroFg,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            if (status == LinmasApplicationStatus.rejected) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.errorBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alasan Penolakan dari Admin',
                      style: AppTextStyles.labelLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.errorDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      app.rejectionReason?.isNotEmpty == true
                          ? app.rejectionReason!
                          : 'Belum ada keterangan tambahan dari admin.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status == LinmasApplicationStatus.approved
                        ? 'Wilayah Tugas Ditetapkan'
                        : 'Rincian Pengajuan',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _KeyValueRow(
                    label: 'Tanggal Pengajuan',
                    value: NotificationVisualConfig.formatDateTime(
                      app.submittedAt,
                    ),
                    colors: colors,
                  ),
                  _KeyValueRow(
                    label: 'Provinsi',
                    value: app.provinceName ?? '-',
                    colors: colors,
                  ),
                  _KeyValueRow(
                    label: 'Kabupaten / Kota',
                    value: app.regencyName ?? '-',
                    colors: colors,
                  ),
                  _KeyValueRow(
                    label: 'Kecamatan',
                    value: app.districtName ?? '-',
                    colors: colors,
                  ),
                  _KeyValueRow(
                    label: 'Desa / Kelurahan',
                    value: app.villageName ?? '-',
                    colors: colors,
                    showDivider: app.notes != null,
                  ),
                  if (app.notes != null)
                    _KeyValueRow(
                      label: 'Catatan',
                      value: app.notes!,
                      colors: colors,
                      showDivider: false,
                    ),
                ],
              ),
            ),
            if (status == LinmasApplicationStatus.approved) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Yang terjadi setelah aktivasi:',
                      style: AppTextStyles.labelLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '1. Sesi akun berpindah otomatis ke mode Aslinmas tanpa login ulang.\n2. Aplikasi memeriksa izin perangkat dan survey awal Aslinmas.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (status == LinmasApplicationStatus.pending) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    AkarSvgIcon(
                      AkarIconName.refresh,
                      color: colors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tarik layar ke bawah untuk memperbarui status verifikasi secara berkala.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                          height: 1.4,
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
    );
  }
}

class _StickyCtaBar extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _StickyCtaBar({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.divider)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colors.onPrimary,
                      ),
                    ),
                  )
                : Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  final AkarIconName icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;

  const _CapabilityRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: AkarSvgIcon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionDropdownTile extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final bool enabled;
  final bool isFocused;
  final bool isLoading;
  final VoidCallback onTap;

  const _RegionDropdownTile({
    required this.label,
    required this.value,
    required this.placeholder,
    this.enabled = true,
    this.isFocused = false,
    this.isLoading = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasValue = value != null && value!.trim().isNotEmpty;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: enabled ? colors.surface : colors.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isFocused ? colors.primary : colors.border,
            width: isFocused ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isFocused ? colors.primary : colors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hasValue ? value! : placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: hasValue ? colors.textPrimary : colors.textHint,
                      fontWeight: hasValue
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                    ),
                  )
                : AkarSvgIcon(
                    AkarIconName.chevronDown,
                    color: isFocused ? colors.primary : colors.textMuted,
                    size: 22,
                  ),
          ],
        ),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final AppColorScheme colors;
  final bool showDivider;

  const _KeyValueRow({
    required this.label,
    required this.value,
    required this.colors,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 126,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: colors.divider),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final Color color;

  const _SkeletonBox({this.width, required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
