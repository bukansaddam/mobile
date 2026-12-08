import 'dart:async';
import 'dart:io';

import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/di/injection_container.dart';
import 'package:akar/web_demo/media/demo_media_picker_sheet.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/step_wizard_scaffold.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/domain/entities/ktp_ocr_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/auth/presentation/pages/ktp_camera_page.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_option_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/data_update/presentation/bloc/data_update_bloc/data_update_bloc.dart';
import 'package:akar/features/linmas/data_update/presentation/validators/data_update_validators.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_contact_step.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_documents_step.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_domicile_step.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_identity_step.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_membership_step.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_review_step.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_regions_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/models/jaga_tanah_region_matcher.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/models/jaga_tanah_reverse_geocoder.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_region_sheet.dart';
import 'package:akar/features/linmas/tracking/presentation/bloc/tracking_bloc/tracking_bloc.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Layar hard-gate Pengkinian Data Aslinmas dalam 6 langkah wizard.
class DataUpdateScreen extends StatefulWidget {
  @visibleForTesting
  final Future<File?> Function(ImageSource source)? ktpPhotoPickerOverride;

  @visibleForTesting
  final Future<File?> Function(ImageSource source)? profilePhotoPickerOverride;

  @visibleForTesting
  final Future<File?> Function(File sourceFile)? profilePhotoCropperOverride;

  @visibleForTesting
  final Future<LatLng?> Function()? gpsPositionOverride;

  @visibleForTesting
  final Future<JagaTanahAdminAddress> Function(LatLng position)?
  reverseGeocoderOverride;

  @visibleForTesting
  final GetJagaTanahRegionsUsecase? regionsUsecaseOverride;

  const DataUpdateScreen({
    super.key,
    this.ktpPhotoPickerOverride,
    this.profilePhotoPickerOverride,
    this.profilePhotoCropperOverride,
    this.gpsPositionOverride,
    this.reverseGeocoderOverride,
    this.regionsUsecaseOverride,
  });

  @override
  State<DataUpdateScreen> createState() => _DataUpdateScreenState();
}

class _DataUpdateScreenState extends State<DataUpdateScreen> {
  static const int _totalSteps = 6;
  static const List<String> _stepTitles = [
    'Dokumen & Foto',
    'Identitas Pribadi',
    'Informasi Kontak',
    'Wilayah & Lokasi GPS',
    'Informasi Keanggotaan',
    'Review & Konfirmasi',
  ];
  static const List<String> _stepSubtitles = [
    'Unggah foto e-KTP dan foto profil terbaru Anda.',
    'Lengkapi data diri sesuai e-KTP Anda.',
    'Pastikan nomor WA dan email aktif.',
    'Verifikasi wilayah dan koordinat GPS.',
    'Pilih kategori keanggotaan Anda.',
    'Periksa data sebelum mengirim.',
  ];

  final _identityFormKey = GlobalKey<FormState>();
  final _contactFormKey = GlobalKey<FormState>();
  final _domicileFormKey = GlobalKey<FormState>();
  final _membershipFormKey = GlobalKey<FormState>();

  final _nikController = TextEditingController();
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  int _step = 0;
  bool _hasPrefilledProfile = false;
  bool _didAutoUnlock = false;
  bool _didShowSuccessDialog = false;

  File? _ktpPhoto;
  File? _profilePic;
  File? _rawProfilePic;
  DateTime? _birthDate;
  String? _selectedGender;
  String? _selectedReligion;
  String? _localKtpError;
  String? _localProfilePicError;
  bool _isPickingPhoto = false;

  String? _pendingOcrPhotoPath;
  String? _ocrPromptedKey;
  bool _ocrApplied = false;

  JagaTanahRegionEntity? _selectedProvince;
  JagaTanahRegionEntity? _selectedRegency;
  JagaTanahRegionEntity? _selectedDistrict;
  JagaTanahRegionEntity? _selectedVillage;
  double? _latitude;
  double? _longitude;
  bool _hasCapturedFreshGps = false;
  String? _localCoordinatesError;
  Map<JagaTanahRegionLevel, String> _localRegionErrors = const {};
  bool _isDetectingGps = false;
  bool _isSyncingRegions = false;
  bool _hasAutoDetectedDomicileGps = false;
  String? _regionSyncNote;
  int _gpsRequestSeq = 0;

  String? _selectedPosition;
  bool _declarationAccepted = false;

  GetJagaTanahRegionsUsecase? get _effectiveRegionsUsecase {
    if (widget.regionsUsecaseOverride != null) {
      return widget.regionsUsecaseOverride;
    }
    return sl.isRegistered<GetJagaTanahRegionsUsecase>()
        ? sl<GetJagaTanahRegionsUsecase>()
        : null;
  }

  @override
  void initState() {
    super.initState();
    final initialState = context.read<DataUpdateBloc>().state;
    if (initialState.profile != null) {
      _applyProfilePrefill(initialState.profile!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated && authState.user.requiresDataUpdate) {
        context.read<TrackingBloc>().add(StopTrackingEvent());
      }
      final blocState = context.read<DataUpdateBloc>().state;
      if (blocState.status == DataUpdateStatus.alreadyCompleted) {
        _handleAlreadyCompleted(blocState);
      } else if (blocState.status == DataUpdateStatus.submitted) {
        _showSuccessDialog(blocState);
      }
    });
  }

  @override
  void dispose() {
    _gpsRequestSeq++;
    _nikController.dispose();
    _nameController.dispose();
    _birthDateController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _applyProfilePrefill(DataUpdateProfileEntity profile) {
    _hasPrefilledProfile = true;
    final authState = context.read<AuthBloc>().state;
    final fallbackUser = authState is AuthAuthenticated ? authState.user : null;

    String pick(String? primary, String? fallback) {
      final p = primary?.trim();
      if (p != null && p.isNotEmpty) return p;
      return fallback?.trim() ?? '';
    }

    _nikController.text = pick(profile.nik, fallbackUser?.nik);
    _nameController.text = pick(profile.name, fallbackUser?.name);
    _addressController.text = pick(profile.address, fallbackUser?.address);
    _phoneController.text = pick(
      profile.phoneNumber,
      fallbackUser?.phoneNumber,
    );
    _emailController.text = pick(profile.email, fallbackUser?.email);
    _selectedGender = profile.gender?.trim().toLowerCase();
    if (_selectedGender != null && _selectedGender!.isEmpty) {
      _selectedGender = null;
    }
    _selectedReligion = profile.religion?.trim().toLowerCase();
    if (_selectedReligion != null && _selectedReligion!.isEmpty) {
      _selectedReligion = null;
    }
    _latitude = profile.latitude;
    _longitude = profile.longitude;
    _hasCapturedFreshGps =
        !profile.needsFreshCoordinates &&
        profile.latitude != null &&
        profile.longitude != null;

    final rawBirthDate = pick(profile.birthDate, fallbackUser?.birthDate);
    if (rawBirthDate.isNotEmpty) {
      final parsed =
          DateTime.tryParse(rawBirthDate) ??
          _tryParseDisplayDate(rawBirthDate);
      if (parsed != null) {
        _birthDate = parsed;
        _birthDateController.text = DateFormat('dd/MM/yyyy').format(parsed);
      } else {
        _birthDateController.text = rawBirthDate;
      }
    }

    if (profile.provinceId != null && profile.provinceName != null) {
      _selectedProvince = JagaTanahRegionEntity(
        id: profile.provinceId!,
        name: profile.provinceName!,
      );
    }
    if (profile.regencyId != null && profile.regencyName != null) {
      _selectedRegency = JagaTanahRegionEntity(
        id: profile.regencyId!,
        name: profile.regencyName!,
      );
    }
    if (profile.districtId != null && profile.districtName != null) {
      _selectedDistrict = JagaTanahRegionEntity(
        id: profile.districtId!,
        name: profile.districtName!,
      );
    }
    if (profile.villageId != null && profile.villageName != null) {
      _selectedVillage = JagaTanahRegionEntity(
        id: profile.villageId!,
        name: profile.villageName!,
      );
    }

    final rawPosition = profile.position?.trim();
    if (rawPosition != null && rawPosition.isNotEmpty) {
      _selectedPosition = profile.canUpdatePosition
          ? _normalizeEditablePosition(rawPosition)
          : rawPosition;
    }
  }

  String _normalizeEditablePosition(String raw) {
    final upper = raw.trim().toUpperCase();
    for (final option in DataUpdateOptionEntity.defaultPositionOptions) {
      if (option == upper) return option;
    }
    return raw.trim();
  }

  DateTime? _tryParseDisplayDate(String value) {
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(value);
    } catch (_) {
      return null;
    }
  }

  String _resolveOptionLabel(
    String? value,
    List<DataUpdateOptionEntity> options, {
    String? fallbackLabel,
  }) {
    final trimmed = value?.trim().toLowerCase();
    if (trimmed != null && trimmed.isNotEmpty) {
      for (final option in options) {
        if (option.value.toLowerCase() == trimmed) {
          return option.label;
        }
      }
    }
    return fallbackLabel?.trim() ?? '';
  }

  void _onBlocStateChanged(BuildContext context, DataUpdateState state) {
    if (state.profile != null && !_hasPrefilledProfile) {
      setState(() => _applyProfilePrefill(state.profile!));
    }

    if (state.status == DataUpdateStatus.alreadyCompleted) {
      _handleAlreadyCompleted(state);
      return;
    }

    if (state.status == DataUpdateStatus.submitted) {
      _showSuccessDialog(state);
      return;
    }

    if (state.status == DataUpdateStatus.ready &&
        state.ocrResult != null &&
        _pendingOcrPhotoPath != null &&
        state.ocrPhotoPath == _pendingOcrPhotoPath) {
      _pendingOcrPhotoPath = null;
      if (_step == 1) {
        final key = state.ocrPhotoPath ?? '${state.ocrResult.hashCode}';
        unawaited(_promptApplyOcrAfterFrame(state.ocrResult!, key));
      } else {
        AppToast.showSuccess(
          context,
          message: 'Pemindaian e-KTP selesai. Lanjutkan setelah foto profil siap.',
        );
      }
      return;
    }

    if (state.status == DataUpdateStatus.failure) {
      _handleBlocFailure(context, state);
    }
  }

  void _handleBlocFailure(BuildContext context, DataUpdateState state) {
    if (state.isInvalidKtpPhoto) {
      setState(() {
        _ktpPhoto = null;
        _pendingOcrPhotoPath = null;
        _ocrApplied = false;
        _ocrPromptedKey = null;
      });
      unawaited(
        AppDialogs.showFailed(
          context,
          title: 'Foto Bukan e-KTP',
          message:
              state.errorMessage ?? 'Foto yang diunggah bukan e-KTP yang valid.',
          primaryButtonText: 'Ambil Foto Ulang',
          primaryButtonColor: context.appColors.primary,
          onPrimaryPressed: () => unawaited(_showPhotoSourceSheet(isKtp: true)),
          secondaryButtonText: 'Tutup',
        ),
      );
      return;
    }

    if (_pendingOcrPhotoPath != null) {
      final retryFile = _ktpPhoto;
      _pendingOcrPhotoPath = null;
      unawaited(
        AppDialogs.showFailed(
          context,
          title: 'Gagal Memindai e-KTP',
          message:
              '${state.errorMessage ?? 'Pemindaian e-KTP gagal.'} '
              'Anda dapat memindai ulang atau mengisi data secara manual.',
          primaryButtonText: 'Coba Scan Ulang',
          primaryButtonColor: context.appColors.primary,
          onPrimaryPressed: () {
            if (retryFile != null) _dispatchOcrScan(retryFile);
          },
          secondaryButtonText: 'Tutup',
        ),
      );
      return;
    }

    if (state.fieldErrors.isNotEmpty) {
      final targetStep = state.firstErrorStep;
      if (targetStep != null && targetStep != _step) {
        setState(() => _step = targetStep);
      }
      AppToast.showError(
        context,
        message:
            state.errorMessage ?? 'Mohon periksa kembali isian yang ditandai.',
      );
      return;
    }

    AppToast.showError(
      context,
      message: state.errorMessage ?? 'Gagal menyimpan data. Silakan coba lagi.',
    );
  }

  UserEntity _buildUnlockedUser(DataUpdateState state) {
    if (state.updatedUser != null) return state.updatedUser!;
    final authState = context.read<AuthBloc>().state;
    final profile = state.profile;
    if (authState is AuthAuthenticated) {
      return authState.user.copyWith(
        needsDataUpdate: false,
        isDataUpdated: true,
        dataUpdatedAt: profile?.dataUpdatedAt ?? authState.user.dataUpdatedAt,
        completionPercentage:
            profile?.completionPercentage ??
            authState.user.completionPercentage ??
            100,
      );
    }
    return UserEntity(
      id: 0,
      name: profile?.name,
      role: 'officer',
      needsDataUpdate: false,
      isDataUpdated: true,
      dataUpdatedAt: profile?.dataUpdatedAt,
      completionPercentage: profile?.completionPercentage ?? 100,
    );
  }

  void _handleAlreadyCompleted(DataUpdateState state) {
    if (_didAutoUnlock) return;
    _didAutoUnlock = true;
    final unlockedUser = _buildUnlockedUser(state);
    context.read<TrackingBloc>().add(const StartTrackingEvent());
    context.read<AuthBloc>().add(UpdateAuthUserEvent(unlockedUser));
  }

  void _showSuccessDialog(DataUpdateState state) {
    if (_didShowSuccessDialog) return;
    _didShowSuccessDialog = true;
    final unlockedUser = _buildUnlockedUser(state);
    unawaited(
      AppDialogs.showSuccess(
        context,
        title: 'Pengkinian Data Berhasil',
        message:
            'Data keanggotaan Aslinmas Anda telah diperbarui. '
            'Silakan lanjutkan ke tugas operasional.',
        buttonText: 'Lanjutkan',
        canPop: false,
        onPressed: () {
          if (!mounted) return;
          context.read<TrackingBloc>().add(const StartTrackingEvent());
          context.read<AuthBloc>().add(UpdateAuthUserEvent(unlockedUser));
        },
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Keluar dari Akun?',
      message:
          'Anda perlu masuk kembali untuk menyelesaikan pengkinian data '
          'sebelum bertugas.',
      confirmText: 'Keluar',
      cancelText: 'Batal',
      isDestructive: true,
    );
    if (!mounted || !confirmed) return;
    context.read<TrackingBloc>().add(StopTrackingEvent());
    context.read<AuthBloc>().add(const LogoutEvent(clearOfflineQueue: true));
  }

  void _goToStep(int targetStep) {
    FocusScope.of(context).unfocus();
    setState(() => _step = targetStep);

    final state = context.read<DataUpdateBloc>().state;
    if (targetStep == 1 && state.ocrResult != null && !_ocrApplied) {
      final ocrKey = state.ocrPhotoPath ?? '${state.ocrResult.hashCode}';
      if (_ocrPromptedKey != ocrKey) {
        unawaited(_promptApplyOcrAfterFrame(state.ocrResult!, ocrKey));
      }
    } else if (targetStep == 3) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _step == 3) {
          unawaited(_maybeAutoDetectDomicileFromGps());
        }
      });
    }
  }

  Future<void> _promptApplyOcrAfterFrame(
    KtpOcrEntity ocr,
    String ocrKey,
  ) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _step != 1 || _ocrPromptedKey == ocrKey) return;
    _ocrPromptedKey = ocrKey;

    final apply = await AppDialogs.showConfirmation(
      context,
      title: 'Scan KTP Berhasil',
      message:
          'Apakah Anda ingin mengisi kolom identitas secara otomatis dari '
          'hasil pemindaian e-KTP?',
      confirmText: 'Isi Otomatis',
      cancelText: 'Isi Manual',
      icon: AkarIconName.scan,
    );
    if (!mounted || !apply) return;
    _applyOcrValues(ocr);
  }

  void _applyOcrValues(KtpOcrEntity ocr) {
    final derivedGender = ocr.gender.isNotEmpty
        ? ocr.gender
        : DataUpdateValidators.deriveGenderFromNik(
            ocr.nik.isNotEmpty ? ocr.nik : _nikController.text,
          );
    setState(() {
      if (ocr.nik.isNotEmpty) _nikController.text = ocr.nik;
      if (ocr.name.isNotEmpty) _nameController.text = ocr.name.toUpperCase();
      if (ocr.birthDate != null) {
        _birthDate = ocr.birthDate;
        _birthDateController.text = DateFormat(
          'dd/MM/yyyy',
        ).format(ocr.birthDate!);
      }
      if (derivedGender != null && derivedGender.isNotEmpty) {
        _selectedGender = derivedGender;
      }
      if (ocr.religion.isNotEmpty) {
        _selectedReligion = ocr.religion;
      }
      if (ocr.address.isNotEmpty) {
        _addressController.text = ocr.address.toUpperCase();
      }
      _ocrApplied = true;
    });
    final bloc = context.read<DataUpdateBloc>();
    for (final key in const [
      'nik',
      'name',
      'birth_date',
      'gender',
      'religion',
      'address',
      'domicile_address',
    ]) {
      bloc.add(ClearFieldErrorEvent(key));
    }
    AppToast.showSuccess(
      context,
      message: 'Data e-KTP berhasil diisi. Periksa kembali.',
    );
  }

  Future<void> _showPhotoSourceSheet({required bool isKtp}) async {
    if (_isPickingPhoto) return;
    final blocState = context.read<DataUpdateBloc>().state;
    if (isKtp && blocState.status == DataUpdateStatus.scanningKtp) return;

    final colors = context.appColors;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _PhotoSourceBottomSheet(
        title: isKtp ? 'Pilih Sumber Foto e-KTP' : 'Pilih Sumber Foto Profil',
      ),
    );
    if (!mounted || source == null) return;

    final override = isKtp
        ? widget.ktpPhotoPickerOverride
        : widget.profilePhotoPickerOverride;
    if (override != null) {
      setState(() => _isPickingPhoto = true);
      try {
        final file = await override(source);
        if (!mounted || file == null) return;
        _onPhotoSelected(file, isKtp: isKtp);
      } finally {
        if (mounted) setState(() => _isPickingPhoto = false);
      }
      return;
    }

    if (isKtp) {
      await _pickKtpPhoto(source);
    } else {
      await _pickProfilePhoto(source);
    }
  }

  Future<void> _pickKtpPhoto(ImageSource source) async {
    setState(() => _isPickingPhoto = true);
    try {
      if (WebDemoConfig.isEnabled) {
        final path = await DemoMediaPickerSheet.show(
          context,
          kind: WebDemoMediaKind.ektp,
        );
        if (!mounted || path == null) return;
        _onPhotoSelected(File(path), isKtp: true);
        return;
      }

      File? selectedFile;
      if (source == ImageSource.camera) {
        selectedFile = await KtpCameraPage.open(context);
      } else {
        final picked = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 90,
          maxWidth: 2400,
        );
        if (!mounted || picked == null) return;

        final colors = context.appColors;
        final cropped = await ImageCropper().cropImage(
          sourcePath: picked.path,
          aspectRatio: const CropAspectRatio(ratioX: 85.6, ratioY: 53.98),
          maxWidth: 1280,
          compressFormat: ImageCompressFormat.jpg,
          compressQuality: 85,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Sesuaikan e-KTP',
              toolbarColor: colors.primary,
              toolbarWidgetColor: colors.onPrimary,
              lockAspectRatio: true,
              freeStyleCropEnabled: true,
            ),
            IOSUiSettings(
              title: 'Sesuaikan e-KTP',
              aspectRatioLockEnabled: true,
              resetAspectRatioEnabled: false,
            ),
          ],
        );
        if (!mounted || cropped == null) return;
        selectedFile = File(cropped.path);
      }

      if (!mounted || selectedFile == null) return;
      _onPhotoSelected(selectedFile, isKtp: true);
    } catch (_) {
      if (mounted) {
        AppToast.showError(context, message: 'Gagal mengambil foto e-KTP.');
      }
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  Future<File?> _cropProfilePhoto(File sourceFile) async {
    if (widget.profilePhotoCropperOverride != null) {
      return widget.profilePhotoCropperOverride!(sourceFile);
    }
    if (WebDemoConfig.isEnabled) {
      return sourceFile;
    }

    final colors = context.appColors;
    final cropped = await ImageCropper().cropImage(
      sourcePath: sourceFile.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      maxWidth: 1200,
      maxHeight: 1200,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Edit Foto Profil',
          toolbarColor: colors.primary,
          toolbarWidgetColor: colors.onPrimary,
          activeControlsWidgetColor: colors.primary,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          freeStyleCropEnabled: false,
          aspectRatioPresets: const [CropAspectRatioPreset.square],
        ),
        IOSUiSettings(
          title: 'Edit Foto Profil',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPresets: const [CropAspectRatioPreset.square],
        ),
      ],
    );
    if (cropped == null) return null;
    return File(cropped.path);
  }

  Future<void> _pickProfilePhoto(ImageSource source) async {
    setState(() => _isPickingPhoto = true);
    try {
      if (WebDemoConfig.isEnabled) {
        final path = await DemoMediaPickerSheet.show(
          context,
          kind: WebDemoMediaKind.general,
        );
        if (!mounted || path == null) return;
        final virtualFile = File(path);
        _onPhotoSelected(
          virtualFile,
          isKtp: false,
          rawProfileSource: virtualFile,
        );
        return;
      }

      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2400,
        maxHeight: 2400,
        imageQuality: 90,
      );
      if (!mounted || picked == null) return;
      final rawFile = File(picked.path);
      final editedFile = await _cropProfilePhoto(rawFile);
      if (!mounted || editedFile == null) return;
      _onPhotoSelected(editedFile, isKtp: false, rawProfileSource: rawFile);
    } catch (_) {
      if (mounted) {
        AppToast.showError(
          context,
          message: 'Gagal memilih foto profil. Pastikan izin akses diberikan.',
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  Future<void> _editProfilePhoto() async {
    final source = _rawProfilePic ?? _profilePic;
    if (_isPickingPhoto || source == null) return;

    setState(() => _isPickingPhoto = true);
    try {
      final editedFile = await _cropProfilePhoto(source);
      if (!mounted || editedFile == null) return;
      _onPhotoSelected(editedFile, isKtp: false, rawProfileSource: source);
    } catch (_) {
      if (mounted) {
        AppToast.showError(
          context,
          message: 'Gagal mengedit foto profil. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  void _onPhotoSelected(
    File file, {
    required bool isKtp,
    File? rawProfileSource,
  }) {
    if (isKtp) {
      setState(() {
        _ktpPhoto = file;
        _localKtpError = null;
        _ocrApplied = false;
        _ocrPromptedKey = null;
      });
      context.read<DataUpdateBloc>().add(const ClearFieldErrorEvent('ktp_photo'));
      _dispatchOcrScan(file);
    } else {
      setState(() {
        _profilePic = file;
        _rawProfilePic = rawProfileSource ?? file;
        _localProfilePicError = null;
      });
      final bloc = context.read<DataUpdateBloc>();
      bloc.add(const ClearFieldErrorEvent('profile_pic'));
      bloc.add(const ClearFieldErrorEvent('photo'));
    }
  }

  void _dispatchOcrScan(File photo) {
    _pendingOcrPhotoPath = photo.path;
    context.read<DataUpdateBloc>().add(ScanKtpForDataUpdateEvent(photo));
  }

  void _clearKtpPhoto() {
    if (context.read<DataUpdateBloc>().state.status ==
        DataUpdateStatus.scanningKtp) {
      return;
    }
    setState(() {
      _ktpPhoto = null;
      _pendingOcrPhotoPath = null;
      _ocrApplied = false;
      _ocrPromptedKey = null;
    });
    context.read<DataUpdateBloc>().add(const ClearScannedKtpEvent());
  }

  void _clearProfilePic() {
    setState(() {
      _profilePic = null;
      _rawProfilePic = null;
    });
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      helpText: 'Tanggal Lahir',
    );
    if (!mounted || picked == null) return;
    setState(() {
      _birthDate = picked;
      _birthDateController.text = DateFormat('dd/MM/yyyy').format(picked);
    });
    context.read<DataUpdateBloc>().add(const ClearFieldErrorEvent('birth_date'));
  }

  Future<void> _maybeAutoDetectDomicileFromGps() async {
    if (_hasAutoDetectedDomicileGps) return;
    _hasAutoDetectedDomicileGps = true;

    final profile = context.read<DataUpdateBloc>().state.profile;
    final needsAutoDetect =
        _selectedProvince == null ||
        ((profile?.needsFreshCoordinates ?? false) && !_hasCapturedFreshGps);
    if (!needsAutoDetect) return;

    await _detectDomicileFromGps(
      overwriteExisting: false,
      showErrorToast: false,
    );
  }

  Future<void> _detectDomicileFromGps({
    required bool overwriteExisting,
    required bool showErrorToast,
  }) async {
    if (_isDetectingGps) return;
    final seq = ++_gpsRequestSeq;

    setState(() {
      _isDetectingGps = true;
      _regionSyncNote = null;
    });

    try {
      final position = await _resolveGpsPosition(showErrorToast: showErrorToast);
      if (!mounted || seq != _gpsRequestSeq || position == null) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _hasCapturedFreshGps = true;
        _localCoordinatesError = null;
      });
      _clearRegionServerErrors(const [
        'latitude',
        'longitude',
        'domicile_latitude',
        'domicile_longitude',
      ]);

      final resolved = widget.reverseGeocoderOverride != null
          ? await widget.reverseGeocoderOverride!(position)
          : await JagaTanahReverseGeocoder.resolve(position);
      if (!mounted || seq != _gpsRequestSeq) return;

      final regionsUsecase = _effectiveRegionsUsecase;
      if (regionsUsecase != null &&
          (overwriteExisting || _selectedProvince == null)) {
        await _syncMatchedRegions(
          seq: seq,
          regionsUsecase: regionsUsecase,
          resolved: resolved,
          overwriteExisting: overwriteExisting,
        );
      }
    } catch (_) {
      AppLogger.w('[DATA_UPDATE] GPS domicile detection failed');
      if (showErrorToast && mounted && seq == _gpsRequestSeq) {
        AppToast.showError(
          context,
          message: 'Gagal mendeteksi koordinat GPS. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted && seq == _gpsRequestSeq) {
        setState(() {
          _isDetectingGps = false;
          _isSyncingRegions = false;
        });
      }
    }
  }

  Future<LatLng?> _resolveGpsPosition({required bool showErrorToast}) async {
    if (widget.gpsPositionOverride != null) {
      return widget.gpsPositionOverride!();
    }
    if (WebDemoConfig.isEnabled) {
      return DemoLocationProvider.defaultLatLng;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled().timeout(
      const Duration(seconds: 3),
    );
    if (!serviceEnabled) {
      if (showErrorToast && mounted) {
        AppToast.showWarning(
          context,
          message: 'Aktifkan layanan GPS pada perangkat Anda.',
        );
      }
      return null;
    }

    var permission = await Geolocator.checkPermission().timeout(
      const Duration(seconds: 3),
    );
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission().timeout(
        const Duration(seconds: 10),
      );
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (showErrorToast && mounted) {
        AppToast.showWarning(
          context,
          message: 'Izin lokasi ditolak. Aktifkan izin lokasi di pengaturan.',
        );
      }
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 8),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  }

  Future<({JagaTanahRegionEntity? match, bool apiFailed, bool mismatch})>
  _matchRegionLevel(
    int seq,
    Future<Either<Failure, List<JagaTanahRegionEntity>>> Function() loader,
    String? rawName,
    JagaTanahRegionLevel level,
  ) async {
    final result = await loader();
    if (!mounted || seq != _gpsRequestSeq) {
      return (match: null, apiFailed: false, mismatch: false);
    }
    List<JagaTanahRegionEntity>? items;
    result.fold((_) => items = null, (list) => items = list);
    if (items == null) {
      return (match: null, apiFailed: true, mismatch: false);
    }
    final match = JagaTanahRegionMatcher.findBestMatch(
      items!,
      rawName,
      level: level,
    );
    final mismatch = match == null && (rawName?.trim().isNotEmpty ?? false);
    return (match: match, apiFailed: false, mismatch: mismatch);
  }

  Future<void> _syncMatchedRegions({
    required int seq,
    required GetJagaTanahRegionsUsecase regionsUsecase,
    required JagaTanahAdminAddress resolved,
    required bool overwriteExisting,
  }) async {
    final hasAnyRegion =
        resolved.province != null ||
        resolved.regency != null ||
        resolved.district != null ||
        resolved.village != null;
    if (!hasAnyRegion) return;

    setState(() => _isSyncingRegions = true);

    var apiFailed = false;
    var partialMismatch = false;

    final provStep = await _matchRegionLevel(
      seq,
      () => regionsUsecase.getProvinces(),
      resolved.province,
      JagaTanahRegionLevel.province,
    );
    if (!mounted || seq != _gpsRequestSeq) return;
    apiFailed = apiFailed || provStep.apiFailed;
    partialMismatch = partialMismatch || provStep.mismatch;
    final matchedProvince = provStep.match;

    JagaTanahRegionEntity? matchedRegency;
    if (matchedProvince != null) {
      final regStep = await _matchRegionLevel(
        seq,
        () => regionsUsecase.getRegencies(matchedProvince.id),
        resolved.regency,
        JagaTanahRegionLevel.regency,
      );
      if (!mounted || seq != _gpsRequestSeq) return;
      apiFailed = apiFailed || regStep.apiFailed;
      partialMismatch = partialMismatch || regStep.mismatch;
      matchedRegency = regStep.match;
    }

    JagaTanahRegionEntity? matchedDistrict;
    if (matchedRegency != null) {
      final distStep = await _matchRegionLevel(
        seq,
        () => regionsUsecase.getDistricts(matchedRegency!.id),
        resolved.district,
        JagaTanahRegionLevel.district,
      );
      if (!mounted || seq != _gpsRequestSeq) return;
      apiFailed = apiFailed || distStep.apiFailed;
      partialMismatch = partialMismatch || distStep.mismatch;
      matchedDistrict = distStep.match;
    }

    JagaTanahRegionEntity? matchedVillage;
    if (matchedDistrict != null) {
      final vilStep = await _matchRegionLevel(
        seq,
        () => regionsUsecase.getVillages(matchedDistrict!.id),
        resolved.village,
        JagaTanahRegionLevel.village,
      );
      if (!mounted || seq != _gpsRequestSeq) return;
      apiFailed = apiFailed || vilStep.apiFailed;
      partialMismatch = partialMismatch || vilStep.mismatch;
      matchedVillage = vilStep.match;
    }

    if (!mounted || seq != _gpsRequestSeq) return;

    setState(() {
      final canApplyRegions =
          (!apiFailed || _selectedProvince == null) &&
          (overwriteExisting || _selectedProvince == null);
      if (canApplyRegions) {
        _selectedProvince = matchedProvince;
        _selectedRegency = matchedRegency;
        _selectedDistrict = matchedDistrict;
        _selectedVillage = matchedVillage;

        final nextLocalErrors = Map<JagaTanahRegionLevel, String>.of(
          _localRegionErrors,
        );
        if (matchedProvince != null) {
          nextLocalErrors.remove(JagaTanahRegionLevel.province);
        }
        if (matchedRegency != null) {
          nextLocalErrors.remove(JagaTanahRegionLevel.regency);
        }
        if (matchedDistrict != null) {
          nextLocalErrors.remove(JagaTanahRegionLevel.district);
        }
        if (matchedVillage != null) {
          nextLocalErrors.remove(JagaTanahRegionLevel.village);
        }
        _localRegionErrors = nextLocalErrors;
      }

      if (apiFailed) {
        _regionSyncNote =
            'Daftar wilayah tidak dapat dimuat. Silakan pilih secara manual.';
      } else if (partialMismatch) {
        _regionSyncNote =
            'Sebagian wilayah otomatis belum cocok. Silakan pilih sisanya secara manual.';
      } else {
        _regionSyncNote = null;
      }
    });
  }

  void _openRegionPicker({
    required String title,
    required String searchHint,
    required String? selectedId,
    required JagaTanahRegionLoader Function(GetJagaTanahRegionsUsecase usecase)
    loaderBuilder,
    required void Function(JagaTanahRegionEntity picked) onPicked,
  }) {
    final usecase = _effectiveRegionsUsecase;
    if (usecase == null) {
      AppToast.showWarning(
        context,
        message: 'Layanan data wilayah belum tersedia.',
      );
      return;
    }
    JagaTanahRegionSheet.show(
      context,
      title: title,
      searchHint: searchHint,
      selectedId: selectedId,
      loader: loaderBuilder(usecase),
      onSelected: (picked) {
        _gpsRequestSeq++;
        onPicked(picked);
      },
    );
  }

  void _pickProvince() {
    _openRegionPicker(
      title: 'Pilih Provinsi',
      searchHint: 'Cari provinsi...',
      selectedId: _selectedProvince?.id,
      loaderBuilder: (usecase) =>
          ({bool forceRefresh = false}) =>
              usecase.getProvinces(forceRefresh: forceRefresh),
      onPicked: (picked) {
        final changed = picked.id != _selectedProvince?.id;
        setState(() {
          _isDetectingGps = false;
          _isSyncingRegions = false;
          _regionSyncNote = null;
          _selectedProvince = picked;
          if (changed) {
            _selectedRegency = null;
            _selectedDistrict = null;
            _selectedVillage = null;
            _localRegionErrors = const {};
          } else {
            _localRegionErrors = Map<JagaTanahRegionLevel, String>.of(
              _localRegionErrors,
            )..remove(JagaTanahRegionLevel.province);
          }
        });
        _clearRegionServerErrors(const [
          'domicile_province_id',
          'province_id',
          'domicile_regency_id',
          'regency_id',
          'domicile_district_id',
          'district_id',
          'domicile_village_id',
          'village_id',
        ]);
      },
    );
  }

  void _pickRegency() {
    final province = _selectedProvince;
    if (province == null) {
      AppToast.showWarning(context, message: 'Pilih Provinsi terlebih dahulu.');
      return;
    }
    _openRegionPicker(
      title: 'Pilih Kabupaten/Kota',
      searchHint: 'Cari kabupaten/kota...',
      selectedId: _selectedRegency?.id,
      loaderBuilder: (usecase) =>
          ({bool forceRefresh = false}) =>
              usecase.getRegencies(province.id, forceRefresh: forceRefresh),
      onPicked: (picked) {
        final changed = picked.id != _selectedRegency?.id;
        setState(() {
          _isDetectingGps = false;
          _isSyncingRegions = false;
          _regionSyncNote = null;
          _selectedRegency = picked;
          if (changed) {
            _selectedDistrict = null;
            _selectedVillage = null;
          }
          _localRegionErrors = Map<JagaTanahRegionLevel, String>.of(
            _localRegionErrors,
          )
            ..remove(JagaTanahRegionLevel.regency)
            ..remove(JagaTanahRegionLevel.district)
            ..remove(JagaTanahRegionLevel.village);
        });
        _clearRegionServerErrors(const [
          'domicile_regency_id',
          'regency_id',
          'domicile_district_id',
          'district_id',
          'domicile_village_id',
          'village_id',
        ]);
      },
    );
  }

  void _pickDistrict() {
    final regency = _selectedRegency;
    if (regency == null) {
      AppToast.showWarning(
        context,
        message: 'Pilih Kabupaten/Kota terlebih dahulu.',
      );
      return;
    }
    _openRegionPicker(
      title: 'Pilih Kecamatan',
      searchHint: 'Cari kecamatan...',
      selectedId: _selectedDistrict?.id,
      loaderBuilder: (usecase) =>
          ({bool forceRefresh = false}) =>
              usecase.getDistricts(regency.id, forceRefresh: forceRefresh),
      onPicked: (picked) {
        final changed = picked.id != _selectedDistrict?.id;
        setState(() {
          _isDetectingGps = false;
          _isSyncingRegions = false;
          _regionSyncNote = null;
          _selectedDistrict = picked;
          if (changed) {
            _selectedVillage = null;
          }
          _localRegionErrors = Map<JagaTanahRegionLevel, String>.of(
            _localRegionErrors,
          )
            ..remove(JagaTanahRegionLevel.district)
            ..remove(JagaTanahRegionLevel.village);
        });
        _clearRegionServerErrors(const [
          'domicile_district_id',
          'district_id',
          'domicile_village_id',
          'village_id',
        ]);
      },
    );
  }

  void _pickVillage() {
    final district = _selectedDistrict;
    if (district == null) {
      AppToast.showWarning(
        context,
        message: 'Pilih Kecamatan terlebih dahulu.',
      );
      return;
    }
    _openRegionPicker(
      title: 'Pilih Desa/Kelurahan',
      searchHint: 'Cari desa/kelurahan...',
      selectedId: _selectedVillage?.id,
      loaderBuilder: (usecase) =>
          ({bool forceRefresh = false}) =>
              usecase.getVillages(district.id, forceRefresh: forceRefresh),
      onPicked: (picked) {
        setState(() {
          _isDetectingGps = false;
          _isSyncingRegions = false;
          _regionSyncNote = null;
          _selectedVillage = picked;
          _localRegionErrors = Map<JagaTanahRegionLevel, String>.of(
            _localRegionErrors,
          )..remove(JagaTanahRegionLevel.village);
        });
        _clearRegionServerErrors(const ['domicile_village_id', 'village_id']);
      },
    );
  }

  void _clearRegionServerErrors(List<String> keys) {
    final bloc = context.read<DataUpdateBloc>();
    for (final key in keys) {
      bloc.add(ClearFieldErrorEvent(key));
    }
  }

  void _handleNext(DataUpdateState state) {
    switch (_step) {
      case 0:
        _validateDocumentsAndProceed(state);
      case 1:
        if (_identityFormKey.currentState?.validate() == true) {
          _goToStep(2);
        }
      case 2:
        if (_contactFormKey.currentState?.validate() == true) {
          _goToStep(3);
        }
      case 3:
        _validateDomicileAndProceed(state);
      case 4:
        _validateMembershipAndProceed(state);
      case 5:
        _handleSubmit(state);
    }
  }

  String? _resolvedExistingKtpUrl(DataUpdateProfileEntity? profile) {
    final fromProfile = profile?.existingKtpPhotoUrl?.trim();
    if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      return authState.user.displayKtpPhoto;
    }
    return null;
  }

  String? _resolvedExistingProfilePicUrl(DataUpdateProfileEntity? profile) {
    final fromProfile = profile?.existingProfilePicUrl?.trim();
    if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      return authState.user.displayProfilePic;
    }
    return null;
  }

  void _validateDocumentsAndProceed(DataUpdateState state) {
    if (state.status == DataUpdateStatus.scanningKtp) return;
    final profile = state.profile;
    final ktpRequired = profile?.ktpPhotoRequired ?? true;
    final profileRequired = profile?.profilePicRequired ?? true;
    final hasKtp =
        _ktpPhoto != null ||
        (_resolvedExistingKtpUrl(profile)?.trim().isNotEmpty ?? false);
    final hasProfile =
        _profilePic != null ||
        (_resolvedExistingProfilePicUrl(profile)?.trim().isNotEmpty ?? false);

    final ktpErr = (ktpRequired && !hasKtp)
        ? 'Foto e-KTP wajib diunggah.'
        : null;
    final picErr = (profileRequired && !hasProfile)
        ? 'Foto profil wajib diunggah.'
        : null;

    setState(() {
      _localKtpError = ktpErr;
      _localProfilePicError = picErr;
    });
    if (ktpErr != null || picErr != null) {
      AppToast.showWarning(
        context,
        message: ktpErr ?? picErr!,
      );
      return;
    }
    _goToStep(1);
  }

  bool _hasValidCoordinates(DataUpdateProfileEntity? profile) {
    final needsFresh = profile?.needsFreshCoordinates ?? false;
    if (needsFresh) {
      return _hasCapturedFreshGps && _latitude != null && _longitude != null;
    }
    final coordsRequired = profile?.coordinatesRequired ?? false;
    if (coordsRequired) {
      return _latitude != null && _longitude != null;
    }
    return true;
  }

  void _validateDomicileAndProceed(DataUpdateState state) {
    final formValid = _domicileFormKey.currentState?.validate() ?? true;
    final nextErrors = <JagaTanahRegionLevel, String>{};
    if (_selectedProvince == null) {
      nextErrors[JagaTanahRegionLevel.province] = 'Provinsi wajib dipilih';
    }
    if (_selectedRegency == null) {
      nextErrors[JagaTanahRegionLevel.regency] =
          'Kabupaten/Kota wajib dipilih';
    }
    if (_selectedDistrict == null) {
      nextErrors[JagaTanahRegionLevel.district] = 'Kecamatan wajib dipilih';
    }
    if (_selectedVillage == null) {
      nextErrors[JagaTanahRegionLevel.village] =
          'Desa/Kelurahan wajib dipilih';
    }

    final coordsErr = _hasValidCoordinates(state.profile)
        ? null
        : 'Koordinat lokasi wajib diperbarui dari GPS terlebih dahulu.';

    setState(() {
      _localRegionErrors = nextErrors;
      _localCoordinatesError = coordsErr;
    });
    if (!formValid || nextErrors.isNotEmpty || coordsErr != null) {
      if (nextErrors.isEmpty && coordsErr != null) {
        AppToast.showWarning(context, message: coordsErr);
      }
      return;
    }
    _goToStep(4);
  }

  void _validateMembershipAndProceed(DataUpdateState state) {
    if (_membershipFormKey.currentState?.validate() != true) {
      return;
    }
    _goToStep(5);
  }

  void _handleSubmit(DataUpdateState state) {
    if (!_declarationAccepted || state.status == DataUpdateStatus.submitting) {
      return;
    }
    final profile = state.profile;
    final canUpdatePosition = profile?.canUpdatePosition ?? true;
    final trimmedPosition = _selectedPosition?.trim();
    if (canUpdatePosition &&
        (trimmedPosition == null || trimmedPosition.isEmpty)) {
      _goToStep(4);
      return;
    }
    if (_selectedProvince == null ||
        _selectedRegency == null ||
        _selectedDistrict == null ||
        _selectedVillage == null ||
        !_hasValidCoordinates(profile)) {
      if (!_hasValidCoordinates(profile)) {
        setState(() {
          _localCoordinatesError =
              'Koordinat lokasi wajib diperbarui dari GPS terlebih dahulu.';
        });
      }
      _goToStep(3);
      return;
    }

    FocusScope.of(context).unfocus();
    final formattedBirthDate = _birthDate != null
        ? DateFormat('yyyy-MM-dd').format(_birthDate!)
        : _birthDateController.text.trim();
    final cleanedPhone = _phoneController.text.trim().replaceAll(
      RegExp(r'[\s-]'),
      '',
    );

    context.read<DataUpdateBloc>().add(
      SubmitDataUpdateEvent(
        SubmitDataUpdateParams(
          ktpPhoto: _ktpPhoto,
          profilePic: _profilePic,
          nik: _nikController.text.trim(),
          name: _nameController.text.trim(),
          birthDate: formattedBirthDate,
          gender: _selectedGender,
          religion: _selectedReligion ?? '',
          address: _addressController.text.trim(),
          phoneNumber: cleanedPhone,
          email: _emailController.text.trim(),
          provinceId: _selectedProvince!.id,
          regencyId: _selectedRegency!.id,
          districtId: _selectedDistrict!.id,
          villageId: _selectedVillage!.id,
          latitude: _latitude,
          longitude: _longitude,
          position: trimmedPosition != null && trimmedPosition.isNotEmpty
              ? trimmedPosition
              : null,
          declarationAccepted: _declarationAccepted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DataUpdateBloc, DataUpdateState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.profile != current.profile ||
          previous.ocrResult != current.ocrResult ||
          previous.submissionSeq != current.submissionSeq,
      listener: _onBlocStateChanged,
      builder: (context, state) {
        if ((state.status == DataUpdateStatus.initial ||
                state.status == DataUpdateStatus.loadingProfile) &&
            state.profile == null) {
          return _DataUpdateLoadingView(onLogout: _handleLogout);
        }

        if (state.status == DataUpdateStatus.loadError &&
            state.profile == null) {
          return _DataUpdateErrorView(
            message:
                state.errorMessage ??
                'Gagal memuat data pengkinian. Silakan coba lagi.',
            onRetry: () => context.read<DataUpdateBloc>().add(
              const LoadDataUpdateProfileEvent(),
            ),
            onLogout: _handleLogout,
          );
        }

        final isScanningKtp = state.status == DataUpdateStatus.scanningKtp;
        final isSubmitting = state.status == DataUpdateStatus.submitting;
        final canAutoFill = _step == 1 && state.ocrResult != null;
        final primaryEnabled = switch (_step) {
          0 => !isScanningKtp && !isSubmitting,
          5 => _declarationAccepted && !isSubmitting,
          _ => !isSubmitting,
        };

        return StepWizardScaffold(
          currentStep: _step + 1,
          totalSteps: _totalSteps,
          title: _stepTitles[_step],
          subtitle: _stepSubtitles[_step],
          leading: AppBarCircleButton(
            icon: AkarIconName.logout,
            tooltip: 'Keluar dari akun',
            onPressed: isSubmitting ? null : _handleLogout,
          ),
          trailing: canAutoFill
              ? TextButton(
                  onPressed: () => _applyOcrValues(state.ocrResult!),
                  style: TextButton.styleFrom(
                    foregroundColor: context.appColors.primaryDark,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('Isi Otomatis'),
                )
              : null,
          secondaryLabel: _step > 0 ? 'Kembali' : null,
          onSecondaryPressed: _step > 0 && !isSubmitting
              ? () => _goToStep(_step - 1)
              : null,
          primaryLabel: _step == _totalSteps - 1
              ? 'Simpan & Konfirmasi'
              : 'Lanjut',
          onPrimaryPressed: primaryEnabled ? () => _handleNext(state) : null,
          isLoading: isSubmitting,
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || isSubmitting) return;
            if (_step > 0) {
              _goToStep(_step - 1);
            } else {
              unawaited(_handleLogout());
            }
          },
          body: _activeStepBody(state),
        );
      },
    );
  }

  Widget _activeStepBody(DataUpdateState state) {
    return switch (_step) {
      1 => _identityStep(state),
      2 => _contactStep(state),
      3 => _domicileStep(state),
      4 => _membershipStep(state),
      5 => _reviewStep(state),
      _ => _documentsStep(state),
    };
  }

  Widget _documentsStep(DataUpdateState state) {
    final profile = state.profile;
    return DataUpdateDocumentsStep(
      ktpPhoto: _ktpPhoto,
      existingKtpPhotoUrl: _resolvedExistingKtpUrl(profile),
      ktpPhotoRequired: profile?.ktpPhotoRequired ?? true,
      isScanningKtp: state.status == DataUpdateStatus.scanningKtp,
      hasOcrResult: state.ocrResult != null,
      ktpErrorText: state.fieldErrors['ktp_photo']?.firstOrNull ?? _localKtpError,
      onPickKtpPhoto: () => unawaited(_showPhotoSourceSheet(isKtp: true)),
      onClearKtpPhoto: _clearKtpPhoto,
      profilePic: _profilePic,
      existingProfilePicUrl: _resolvedExistingProfilePicUrl(profile),
      profilePicRequired: profile?.profilePicRequired ?? true,
      profilePicErrorText:
          state.fieldErrors['profile_pic']?.firstOrNull ??
          state.fieldErrors['photo']?.firstOrNull ??
          _localProfilePicError,
      onPickProfilePic: () => unawaited(_showPhotoSourceSheet(isKtp: false)),
      onEditProfilePic: _profilePic != null
          ? () => unawaited(_editProfilePhoto())
          : null,
      onClearProfilePic: _clearProfilePic,
    );
  }

  List<DataUpdateOptionEntity> _genderOptions(DataUpdateProfileEntity? profile) {
    final opts = profile?.genderOptions;
    if (opts != null && opts.isNotEmpty) return opts;
    return DataUpdateOptionEntity.defaultGenderOptions;
  }

  List<DataUpdateOptionEntity> _religionOptions(
    DataUpdateProfileEntity? profile,
  ) {
    final opts = profile?.religionOptions;
    if (opts != null && opts.isNotEmpty) return opts;
    return DataUpdateOptionEntity.defaultReligionOptions;
  }

  Widget _identityStep(DataUpdateState state) {
    final bloc = context.read<DataUpdateBloc>();
    return DataUpdateIdentityStep(
      formKey: _identityFormKey,
      nikController: _nikController,
      nameController: _nameController,
      birthDateController: _birthDateController,
      addressController: _addressController,
      birthDate: _birthDate,
      genderOptions: _genderOptions(state.profile),
      selectedGender: _selectedGender,
      religionOptions: _religionOptions(state.profile),
      selectedReligion: _selectedReligion,
      fieldErrors: state.fieldErrors,
      onPickBirthDate: _pickBirthDate,
      onGenderChanged: (value) {
        setState(() => _selectedGender = value);
        bloc.add(const ClearFieldErrorEvent('gender'));
      },
      onReligionChanged: (value) {
        setState(() => _selectedReligion = value);
        bloc.add(const ClearFieldErrorEvent('religion'));
      },
      onFieldChanged: (key) => bloc.add(ClearFieldErrorEvent(key)),
    );
  }

  Widget _contactStep(DataUpdateState state) {
    final bloc = context.read<DataUpdateBloc>();
    return DataUpdateContactStep(
      formKey: _contactFormKey,
      phoneController: _phoneController,
      emailController: _emailController,
      fieldErrors: state.fieldErrors,
      onFieldChanged: (key) => bloc.add(ClearFieldErrorEvent(key)),
    );
  }

  Widget _domicileStep(DataUpdateState state) {
    final profile = state.profile;
    return DataUpdateDomicileStep(
      formKey: _domicileFormKey,
      selectedProvince: _selectedProvince,
      selectedRegency: _selectedRegency,
      selectedDistrict: _selectedDistrict,
      selectedVillage: _selectedVillage,
      latitude: _latitude,
      longitude: _longitude,
      needsFreshCoordinates: profile?.needsFreshCoordinates ?? false,
      hasFreshCoordinates: _hasCapturedFreshGps,
      coordinatesErrorText: _localCoordinatesError,
      isDetectingGps: _isDetectingGps,
      isSyncingRegions: _isSyncingRegions,
      regionSyncNote: _regionSyncNote,
      localRegionErrors: _localRegionErrors,
      fieldErrors: state.fieldErrors,
      onRefreshFromGps: () => unawaited(
        _detectDomicileFromGps(overwriteExisting: true, showErrorToast: true),
      ),
      onPickProvince: _pickProvince,
      onPickRegency: _pickRegency,
      onPickDistrict: _pickDistrict,
      onPickVillage: _pickVillage,
    );
  }

  Widget _membershipStep(DataUpdateState state) {
    final bloc = context.read<DataUpdateBloc>();
    final canUpdatePosition = state.profile?.canUpdatePosition ?? true;
    final positionError =
        state.fieldErrors['position']?.firstOrNull ??
        state.fieldErrors['member_category_id']?.firstOrNull ??
        state.fieldErrors['member_category']?.firstOrNull;
    return DataUpdateMembershipStep(
      formKey: _membershipFormKey,
      selectedPosition: _selectedPosition,
      canUpdatePosition: canUpdatePosition,
      errorText: positionError,
      onPositionChanged: (value) {
        setState(() => _selectedPosition = value);
        bloc.add(const ClearFieldErrorEvent('position'));
        bloc.add(const ClearFieldErrorEvent('member_category_id'));
        bloc.add(const ClearFieldErrorEvent('member_category'));
      },
    );
  }

  Widget _reviewStep(DataUpdateState state) {
    final profile = state.profile;
    final bloc = context.read<DataUpdateBloc>();
    final coordinatesDisplay = (_latitude != null && _longitude != null)
        ? '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}'
        : '';
    return DataUpdateReviewStep(
      ktpPhoto: _ktpPhoto,
      existingKtpPhotoUrl: _resolvedExistingKtpUrl(profile),
      profilePic: _profilePic,
      existingProfilePicUrl: _resolvedExistingProfilePicUrl(profile),
      nik: _nikController.text,
      name: _nameController.text,
      birthDateDisplay: _birthDateController.text,
      genderLabel: _resolveOptionLabel(
        _selectedGender,
        _genderOptions(profile),
        fallbackLabel: profile?.genderLabel,
      ),
      religionLabel: _resolveOptionLabel(
        _selectedReligion,
        _religionOptions(profile),
        fallbackLabel: profile?.religionLabel,
      ),
      address: _addressController.text,
      phoneNumber: _phoneController.text,
      email: _emailController.text,
      provinceName: _selectedProvince?.name ?? '',
      regencyName: _selectedRegency?.name ?? '',
      districtName: _selectedDistrict?.name ?? '',
      villageName: _selectedVillage?.name ?? '',
      coordinatesDisplay: coordinatesDisplay,
      positionLabel: _selectedPosition ?? '',
      declarationText: profile?.declarationText,
      declarationAccepted: _declarationAccepted,
      declarationErrorText:
          state.fieldErrors['declaration_accepted']?.firstOrNull,
      onDeclarationChanged: (accepted) {
        setState(() => _declarationAccepted = accepted);
        bloc.add(const ClearFieldErrorEvent('declaration_accepted'));
      },
      onEditStep: _goToStep,
    );
  }
}

class _DataUpdateLoadingView extends StatelessWidget {
  final VoidCallback onLogout;

  const _DataUpdateLoadingView({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: AppBarCircleButton(
                    icon: AkarIconName.logout,
                    tooltip: 'Keluar dari akun',
                    onPressed: onLogout,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: colors.primary),
                        const SizedBox(height: 16),
                        Text(
                          'Memuat data pengkinian Aslinmas...',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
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
}

class _DataUpdateErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onLogout;

  const _DataUpdateErrorView({
    required this.message,
    required this.onRetry,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.errorLight,
                      shape: BoxShape.circle,
                    ),
                    child: AkarSvgIcon(
                      AkarIconName.error,
                      style: AkarIconStyle.bulk,
                      size: 34,
                      color: colors.error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Gagal Memuat Data',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Coba Lagi'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: onLogout,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.errorBorder),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Keluar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoSourceBottomSheet extends StatelessWidget {
  final String title;

  const _PhotoSourceBottomSheet({required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.borderStrong,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: AppTextStyles.titleLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            minVerticalPadding: 14,
            leading: AkarSvgIcon(
              AkarIconName.camera,
              color: colors.primary,
              size: 22,
            ),
            title: const Text('Ambil dari Kamera'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            minVerticalPadding: 14,
            leading: AkarSvgIcon(
              AkarIconName.gallery,
              color: colors.primary,
              size: 22,
            ),
            title: const Text('Pilih dari Galeri'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
