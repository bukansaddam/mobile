import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/fullscreen_video_viewer.dart';
import 'package:akar/features/linmas/activation/presentation/pages/camera_capture_screen.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/validators/jaga_incinerator_form_validators.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_form_bloc/jaga_incinerator_form_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_condition_chips.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_ui_helpers.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_unit_picker_sheet.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_regions_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/models/jaga_tanah_region_matcher.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_region_sheet.dart';
import 'package:akar/web_demo/media/demo_media_picker_sheet.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class JagaIncineratorFormPage extends StatefulWidget {
  final IncineratorReportEntity? initialReport;
  final Future<String?> Function(ImageSource source)? pickPhotoOverride;
  final Future<String?> Function()? pickVideoOverride;
  final GetJagaTanahRegionsUsecase? regionsUsecase;
  final bool autoFetchLocationOnInit;

  const JagaIncineratorFormPage({
    super.key,
    this.initialReport,
    this.pickPhotoOverride,
    this.pickVideoOverride,
    this.regionsUsecase,
    this.autoFetchLocationOnInit = true,
  });

  @override
  State<JagaIncineratorFormPage> createState() =>
      _JagaIncineratorFormPageState();
}

class _JagaIncineratorFormPageState extends State<JagaIncineratorFormPage> {
  final TextEditingController _customUnitController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  IncineratorUnitEntity? _selectedUnit;
  bool _isUnregisteredUnit = false;
  JagaTanahRegionEntity? _selectedProvince;
  JagaTanahRegionEntity? _selectedRegency;
  JagaTanahRegionEntity? _selectedDistrict;
  JagaTanahRegionEntity? _selectedVillage;

  String _address = '';
  double? _latitude;
  double? _longitude;

  IncineratorConditionStatus _conditionStatus =
      IncineratorConditionStatus.normal;
  final List<IncineratorIssueTag> _issueTags = [];
  IncineratorUrgencyLevel? _urgencyLevel;

  final List<String> _existingAttachmentUrls = [];
  final List<String> _newAttachmentPaths = [];

  String? _unitError;
  String? _regionError;
  String? _issueError;
  String? _urgencyError;
  String? _titleError;
  String? _descriptionError;
  String? _attachmentError;

  bool get _isEdit => widget.initialReport != null;

  GetJagaTanahRegionsUsecase? get _regionsUsecase =>
      widget.regionsUsecase ??
      (sl.isRegistered<GetJagaTanahRegionsUsecase>()
          ? sl<GetJagaTanahRegionsUsecase>()
          : null);

  @override
  void initState() {
    super.initState();
    final initial = widget.initialReport;
    if (initial != null) {
      _isUnregisteredUnit = initial.isUnregisteredUnit;
      if (!initial.isUnregisteredUnit && initial.unitId != null) {
        _selectedUnit = IncineratorUnitEntity(
          id: initial.unitId!,
          code: initial.unitCode ?? '',
          name: initial.unitName,
          address: initial.address,
          provinceId: initial.provinceId,
          provinceName: initial.provinceName,
          regencyId: initial.regencyId,
          regencyName: initial.regencyName,
          districtId: initial.districtId,
          districtName: initial.districtName,
          villageId: initial.villageId,
          villageName: initial.villageName,
          latitude: initial.latitude,
          longitude: initial.longitude,
        );
      } else {
        _customUnitController.text = initial.unitName;
      }
      if (initial.provinceId != null && initial.provinceName.isNotEmpty) {
        _selectedProvince = JagaTanahRegionEntity(
          id: initial.provinceId!,
          name: initial.provinceName,
        );
      }
      if (initial.regencyId != null && initial.regencyName.isNotEmpty) {
        _selectedRegency = JagaTanahRegionEntity(
          id: initial.regencyId!,
          name: initial.regencyName,
        );
      }
      if (initial.districtId != null && initial.districtName.isNotEmpty) {
        _selectedDistrict = JagaTanahRegionEntity(
          id: initial.districtId!,
          name: initial.districtName,
        );
      }
      if (initial.villageId != null && initial.villageName.isNotEmpty) {
        _selectedVillage = JagaTanahRegionEntity(
          id: initial.villageId!,
          name: initial.villageName,
        );
      }
      _address = initial.address;
      _latitude = initial.latitude;
      _longitude = initial.longitude;
      _conditionStatus = initial.conditionStatus;
      _issueTags.addAll(initial.issueTags);
      _urgencyLevel = initial.urgencyLevel;
      _titleController.text = initial.title;
      _descriptionController.text = initial.description;
      _existingAttachmentUrls.addAll(initial.attachments.map((e) => e.url));
    } else if (widget.autoFetchLocationOnInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resolveCurrentGps();
      });
    }
  }

  @override
  void dispose() {
    _customUnitController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _resolveCurrentGps() async {
    if (WebDemoConfig.isEnabled) {
      _latitude = DemoLocationProvider.defaultLatLng.latitude;
      _longitude = DemoLocationProvider.defaultLatLng.longitude;
      final addr = DemoLocationProvider.reverseGeocode(_latitude!, _longitude!);
      if (mounted && _address.trim().isEmpty) {
        setState(
          () => _address =
              '${addr.landmarkAddress}, ${addr.district}, ${addr.regency}',
        );
      }
      return;
    }
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      if (!mounted) return;
      _latitude = pos.latitude;
      _longitude = pos.longitude;
      await _reverseGeocode(pos.latitude, pos.longitude);
    } catch (_) {
      // Abaikan kegagalan GPS; fallback koordinat unit / default digunakan saat submit.
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (!mounted || placemarks.isEmpty) return;
      final place = placemarks.first;
      final parts = [
        place.street,
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
        place.administrativeArea,
      ]
          .where((e) => e != null && e.trim().isNotEmpty)
          .cast<String>()
          .toList();
      if (parts.isNotEmpty && _address.trim().isEmpty) {
        setState(() => _address = parts.join(', '));
      }
      await _autoMatchRegions(place);
    } catch (_) {}
  }

  Future<void> _autoMatchRegions(Placemark place) async {
    final usecase = _regionsUsecase;
    if (usecase == null || _selectedProvince != null) return;
    final provRes = await usecase.getProvinces();
    if (!mounted) return;
    provRes.fold((_) {}, (provinces) {
      final matched = JagaTanahRegionMatcher.findBestMatch(
        provinces,
        place.administrativeArea,
        level: JagaTanahRegionLevel.province,
      );
      if (matched != null && mounted) {
        setState(() => _selectedProvince = matched);
      }
    });
  }

  Future<void> _openUnitPicker(JagaIncineratorFormState state) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await IncineratorUnitPickerSheet.show(
      context,
      units: state.units,
      selectedUnitId: _selectedUnit?.id,
      isUnregisteredSelected: _isUnregisteredUnit,
      isLoading: state.isLoadingUnits,
    );
    if (!mounted || result == null) return;

    setState(() {
      _unitError = null;
      _regionError = null;
      if (result.isUnregistered) {
        _isUnregisteredUnit = true;
        _selectedUnit = null;
      } else if (result.selectedUnit != null) {
        final unit = result.selectedUnit!;
        _isUnregisteredUnit = false;
        _selectedUnit = unit;
        if (_address.trim().isEmpty && unit.address.isNotEmpty) {
          _address = unit.address;
        }
        if (_latitude == null && unit.latitude != null) {
          _latitude = unit.latitude;
        }
        if (_longitude == null && unit.longitude != null) {
          _longitude = unit.longitude;
        }
      }
    });
  }

  Future<void> _pickPhoto() async {
    final total = _existingAttachmentUrls.length + _newAttachmentPaths.length;
    if (total >= JagaIncineratorFormValidators.maxAttachments) {
      AppToast.showWarning(
        context,
        message:
            'Maksimal ${JagaIncineratorFormValidators.maxAttachments} lampiran per laporan.',
      );
      return;
    }

    if (widget.pickPhotoOverride != null) {
      final path = await widget.pickPhotoOverride!(ImageSource.camera);
      if (!mounted || path == null || path.isEmpty) return;
      setState(() {
        _newAttachmentPaths.add(path);
        _attachmentError = null;
      });
      return;
    }

    final colors = context.appColors;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: AkarSvgIcon(
                AkarIconName.camera,
                color: colors.primaryDark,
              ),
              title: const Text('Ambil Foto dengan Kamera'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: AkarSvgIcon(
                AkarIconName.gallery,
                color: colors.primaryDark,
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (!mounted || source == null) return;

    String? path;
    if (source == ImageSource.camera) {
      path = await CameraCaptureScreen.open(
        context,
        watermark: true,
        stampLatitude: _latitude,
        stampLongitude: _longitude,
        stampAddress: _address,
      );
    } else if (WebDemoConfig.isEnabled) {
      path = await DemoMediaPickerSheet.show(
        context,
        kind: WebDemoMediaKind.general,
      );
    } else {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      path = picked?.path;
    }
    if (!mounted || path == null || path.isEmpty) return;
    setState(() {
      _newAttachmentPaths.add(path!);
      _attachmentError = null;
    });
  }

  Future<void> _pickVideo() async {
    final allMedia = [..._existingAttachmentUrls, ..._newAttachmentPaths];
    final currentVideos = allMedia.where(FileSecurityUtils.isVideoPath).length;
    if (currentVideos >= JagaIncineratorFormValidators.maxVideos) {
      AppToast.showWarning(
        context,
        message: 'Maksimal 1 video per laporan.',
      );
      return;
    }
    if (allMedia.length >= JagaIncineratorFormValidators.maxAttachments) {
      AppToast.showWarning(
        context,
        message:
            'Maksimal ${JagaIncineratorFormValidators.maxAttachments} lampiran per laporan.',
      );
      return;
    }

    final path = widget.pickVideoOverride != null
        ? await widget.pickVideoOverride!()
        : await CameraCaptureScreen.openVideo(context);
    if (!mounted || path == null || path.isEmpty) return;
    setState(() {
      _newAttachmentPaths.add(path);
      _attachmentError = null;
    });
  }

  bool _validateForm() {
    final allMedia = [..._existingAttachmentUrls, ..._newAttachmentPaths];
    final videoCount = allMedia.where(FileSecurityUtils.isVideoPath).length;
    final photoCount = allMedia.length - videoCount;

    final unitErr = JagaIncineratorFormValidators.validateUnitSelection(
      isUnregistered: _isUnregisteredUnit,
      unitId: _selectedUnit?.id,
      customUnitName: _customUnitController.text,
    );
    final regionErr = JagaIncineratorFormValidators.validateUnregisteredRegions(
      isUnregistered: _isUnregisteredUnit,
      provinceId: _selectedProvince?.id,
      regencyId: _selectedRegency?.id,
      districtId: _selectedDistrict?.id,
      villageId: _selectedVillage?.id,
    );
    final issueErr = JagaIncineratorFormValidators.validateIssueTags(
      condition: _conditionStatus,
      issueTags: _issueTags,
    );
    final urgencyErr = JagaIncineratorFormValidators.validateUrgency(
      condition: _conditionStatus,
      urgency: _urgencyLevel,
    );
    final titleErr = JagaIncineratorFormValidators.validateTitle(
      _titleController.text,
    );
    final descErr = JagaIncineratorFormValidators.validateDescription(
      _descriptionController.text,
    );
    final attErr = JagaIncineratorFormValidators.validateAttachments(
      photoCount: photoCount,
      videoCount: videoCount,
    );

    setState(() {
      _unitError = unitErr;
      _regionError = regionErr;
      _issueError = issueErr;
      _urgencyError = urgencyErr;
      _titleError = titleErr;
      _descriptionError = descErr;
      _attachmentError = attErr;
    });

    return unitErr == null &&
        regionErr == null &&
        issueErr == null &&
        urgencyErr == null &&
        titleErr == null &&
        descErr == null &&
        attErr == null;
  }

  Future<void> _onSubmitPressed() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_validateForm()) {
      AppToast.showWarning(
        context,
        message: 'Periksa kembali isian yang masih belum lengkap.',
      );
      return;
    }

    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: _isEdit ? 'Simpan Perubahan?' : 'Kirim Laporan Kondisi?',
      message: _isEdit
          ? 'Perubahan laporan kondisi incinerator akan langsung diperbarui.'
          : 'Pastikan data unit, kondisi lapangan, dan foto bukti sudah sesuai sebelum dikirim.',
      confirmText: _isEdit ? 'Ya, Simpan' : 'Ya, Kirim',
      cancelText: 'Periksa Lagi',
    );
    if (!mounted || confirmed != true) return;

    if (_latitude == null || _longitude == null) {
      await _resolveCurrentGps();
      if (!mounted) return;
    }

    final unitName = _isUnregisteredUnit
        ? _customUnitController.text.trim()
        : _selectedUnit!.name;
    final regionFallbackAddress = [
      if (_selectedVillage != null) 'Kel. ${_selectedVillage!.name}',
      if (_selectedDistrict != null) 'Kec. ${_selectedDistrict!.name}',
      if (_selectedRegency != null) _selectedRegency!.name,
      if (_selectedProvince != null) _selectedProvince!.name,
    ].join(', ');
    final resolvedAddress = _address.trim().isNotEmpty
        ? _address.trim()
        : (_selectedUnit?.address.trim().isNotEmpty ?? false)
        ? _selectedUnit!.address.trim()
        : regionFallbackAddress.isNotEmpty
        ? regionFallbackAddress
        : unitName;
    final resolvedLat = _latitude ?? _selectedUnit?.latitude ?? 0.0;
    final resolvedLng = _longitude ?? _selectedUnit?.longitude ?? 0.0;

    final params = IncineratorReportSubmissionParams(
      unitId: _isUnregisteredUnit ? null : _selectedUnit?.id,
      unitName: unitName,
      customUnitName: _isUnregisteredUnit
          ? _customUnitController.text.trim()
          : null,
      provinceId: _isUnregisteredUnit
          ? _selectedProvince?.id
          : _selectedUnit?.provinceId,
      provinceName: _isUnregisteredUnit
          ? _selectedProvince?.name
          : _selectedUnit?.provinceName,
      regencyId: _isUnregisteredUnit
          ? _selectedRegency?.id
          : _selectedUnit?.regencyId,
      regencyName: _isUnregisteredUnit
          ? _selectedRegency?.name
          : _selectedUnit?.regencyName,
      districtId: _isUnregisteredUnit
          ? _selectedDistrict?.id
          : _selectedUnit?.districtId,
      districtName: _isUnregisteredUnit
          ? _selectedDistrict?.name
          : _selectedUnit?.districtName,
      villageId: _isUnregisteredUnit
          ? _selectedVillage?.id
          : _selectedUnit?.villageId,
      villageName: _isUnregisteredUnit
          ? _selectedVillage?.name
          : _selectedUnit?.villageName,
      address: resolvedAddress,
      latitude: resolvedLat,
      longitude: resolvedLng,
      conditionStatus: _conditionStatus,
      urgencyLevel: _conditionStatus == IncineratorConditionStatus.normal
          ? null
          : _urgencyLevel,
      issueTags: _conditionStatus == IncineratorConditionStatus.normal
          ? const []
          : List<IncineratorIssueTag>.from(_issueTags),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      attachmentPaths: List<String>.from(_newAttachmentPaths),
      existingAttachmentUrls: List<String>.from(_existingAttachmentUrls),
    );

    context.read<JagaIncineratorFormBloc>().add(
      SubmitIncineratorReportEvent(
        editReportId: widget.initialReport?.id,
        params: params,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocConsumer<JagaIncineratorFormBloc, JagaIncineratorFormState>(
      listenWhen: (prev, curr) => prev.submitStatus != curr.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == JagaIncineratorFormSubmitStatus.success) {
          AppToast.showSuccess(
            context,
            message: state.message ?? 'Laporan berhasil dikirim.',
          );
          context.read<JagaIncineratorFormBloc>().add(
            const ClearIncineratorFormFeedbackEvent(),
          );
          Navigator.of(context).pop(true);
        } else if (state.submitStatus ==
            JagaIncineratorFormSubmitStatus.queuedOffline) {
          AppToast.showInfo(
            context,
            message:
                state.message ??
                'Laporan disimpan ke antrean offline dan akan dikirim otomatis.',
          );
          context.read<JagaIncineratorFormBloc>().add(
            const ClearIncineratorFormFeedbackEvent(),
          );
          Navigator.of(context).pop(true);
        } else if (state.submitStatus ==
            JagaIncineratorFormSubmitStatus.failure) {
          AppToast.showError(
            context,
            message: state.message ?? 'Gagal mengirim laporan.',
          );
          context.read<JagaIncineratorFormBloc>().add(
            const ClearIncineratorFormFeedbackEvent(),
          );
        }
      },
      builder: (context, state) {
        final showConditional =
            _conditionStatus != IncineratorConditionStatus.normal;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: _isEdit ? 'Ubah Laporan Incinerator' : 'Lapor Kondisi Unit',
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: ElevatedButton(
                  onPressed: state.isSubmitting ? null : _onSubmitPressed,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: state.isSubmitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: colors.onPrimary,
                          ),
                        )
                      : Text(_isEdit ? 'Simpan Perubahan' : 'Kirim Laporan'),
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.primaryBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AkarSvgIcon(
                        AkarIconName.info,
                        color: colors.primaryDark,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Laporkan pengecekan rutin maupun kendala incinerator di wilayah Anda. Laporan terverifikasi memperoleh +1 Poin.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const _FieldLabel(text: 'Unit Incinerator *'),
                const SizedBox(height: 8),
                _UnitSelectorTile(
                  selectedUnit: _selectedUnit,
                  isUnregistered: _isUnregisteredUnit,
                  isLoading: state.isLoadingUnits,
                  hasError: _unitError != null,
                  onTap: () => _openUnitPicker(state),
                ),
                if (_isUnregisteredUnit) ...[
                  const SizedBox(height: 12),
                  const _FieldLabel(text: 'Nama Unit / Lokasi Incinerator *'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _customUnitController,
                    onChanged: (_) {
                      setState(() {
                        _unitError = null;
                      });
                    },
                    decoration: _inputDecoration(
                      colors,
                      hint: 'Contoh: Incinerator TPS RW 05 Mekarsari',
                      hasError: _unitError != null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _FieldLabel(text: 'Wilayah Administratif *'),
                  const SizedBox(height: 6),
                  _RegionCascadeGroup(
                    province: _selectedProvince,
                    regency: _selectedRegency,
                    district: _selectedDistrict,
                    village: _selectedVillage,
                    regionsUsecase: _regionsUsecase,
                    onProvinceChanged: (val) => setState(() {
                      _selectedProvince = val;
                      _selectedRegency = null;
                      _selectedDistrict = null;
                      _selectedVillage = null;
                      _regionError = null;
                    }),
                    onRegencyChanged: (val) => setState(() {
                      _selectedRegency = val;
                      _selectedDistrict = null;
                      _selectedVillage = null;
                      _regionError = null;
                    }),
                    onDistrictChanged: (val) => setState(() {
                      _selectedDistrict = val;
                      _selectedVillage = null;
                      _regionError = null;
                    }),
                    onVillageChanged: (val) => setState(() {
                      _selectedVillage = val;
                      _regionError = null;
                    }),
                  ),
                ],
                if (_unitError != null) _ErrorText(_unitError!),
                if (_regionError != null) _ErrorText(_regionError!),
                const SizedBox(height: 16),
                const _FieldLabel(text: 'Status Kondisi Unit *'),
                const SizedBox(height: 8),
                IncineratorConditionDropdown(
                  selected: _conditionStatus,
                  onSelected: (next) {
                    setState(() {
                      _conditionStatus = next;
                      if (next == IncineratorConditionStatus.normal) {
                        _issueTags.clear();
                        _urgencyLevel = null;
                        _issueError = null;
                        _urgencyError = null;
                      }
                    });
                  },
                ),
                if (showConditional) ...[
                  const SizedBox(height: 16),
                  const _FieldLabel(text: 'Komponen / Kendala Ditemukan *'),
                  const SizedBox(height: 8),
                  IncineratorIssueDropdown(
                    selectedTags: _issueTags,
                    hasError: _issueError != null,
                    onChanged: (nextTags) {
                      setState(() {
                        _issueTags
                          ..clear()
                          ..addAll(nextTags);
                        _issueError = null;
                      });
                    },
                  ),
                  if (_issueError != null) _ErrorText(_issueError!),
                  const SizedBox(height: 16),
                  const _FieldLabel(text: 'Tingkat Urgensi *'),
                  const SizedBox(height: 8),
                  IncineratorUrgencyDropdown(
                    selected: _urgencyLevel,
                    hasError: _urgencyError != null,
                    onSelected: (level) {
                      setState(() {
                        _urgencyLevel = level;
                        _urgencyError = null;
                      });
                    },
                  ),
                  if (_urgencyError != null) _ErrorText(_urgencyError!),
                ],
                const SizedBox(height: 16),
                const _FieldLabel(text: 'Judul / Ringkasan Laporan *'),
                const SizedBox(height: 6),
                TextField(
                  controller: _titleController,
                  maxLength: JagaIncineratorFormValidators.maxTitleLength,
                  onChanged: (_) {
                    if (_titleError != null) {
                      setState(() => _titleError = null);
                    }
                  },
                  decoration: _inputDecoration(
                    colors,
                    hint: 'Ringkasan kondisi unit incinerator',
                    hasError: _titleError != null,
                  ),
                ),
                if (_titleError != null) _ErrorText(_titleError!),
                const SizedBox(height: 14),
                const _FieldLabel(text: 'Catatan Lapangan *'),
                const SizedBox(height: 6),
                TextField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: JagaIncineratorFormValidators.maxDescriptionLength,
                  onChanged: (_) {
                    if (_descriptionError != null) {
                      setState(() => _descriptionError = null);
                    }
                  },
                  decoration: _inputDecoration(
                    colors,
                    hint:
                        'Jelaskan hasil pengecekan fisik, kendala teknis, atau kebutuhan tindak lanjut...',
                    hasError: _descriptionError != null,
                  ),
                ),
                if (_descriptionError != null) _ErrorText(_descriptionError!),
                const SizedBox(height: 14),
                const _FieldLabel(text: 'Bukti Foto / Video (Min. 1 Foto) *'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: AkarSvgIcon(
                          AkarIconName.camera,
                          color: colors.primaryDark,
                          size: 18,
                        ),
                        label: const Text('Ambil Foto'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: colors.primaryDark,
                          backgroundColor: colors.surface,
                          side: BorderSide(color: colors.borderStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickVideo,
                        icon: AkarSvgIcon(
                          AkarIconName.video,
                          color: colors.textPrimary,
                          size: 18,
                        ),
                        label: const Text('Rekam Video'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: colors.textPrimary,
                          backgroundColor: colors.surface,
                          side: BorderSide(color: colors.borderStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_existingAttachmentUrls.isNotEmpty ||
                    _newAttachmentPaths.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 84,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (
                          var i = 0;
                          i < _existingAttachmentUrls.length;
                          i++
                        )
                          _AttachmentThumb(
                            pathOrUrl: _existingAttachmentUrls[i],
                            onRemove: () => setState(
                              () => _existingAttachmentUrls.removeAt(i),
                            ),
                          ),
                        for (var i = 0; i < _newAttachmentPaths.length; i++)
                          _AttachmentThumb(
                            pathOrUrl: _newAttachmentPaths[i],
                            onRemove: () => setState(
                              () => _newAttachmentPaths.removeAt(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (_attachmentError != null) _ErrorText(_attachmentError!),
              ],
            ),
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration(
    AppColorScheme colors, {
    required String hint,
    required bool hasError,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: colors.textHint),
      filled: true,
      fillColor: colors.surface,
      counterText: '',
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? colors.error : colors.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? colors.error : colors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? colors.error : colors.primaryDark,
          width: 1.5,
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final baseStyle = AppTextStyles.labelLarge.copyWith(
      color: colors.textPrimary,
    );
    if (text.endsWith(' *')) {
      final label = text.substring(0, text.length - 2);
      return Text.rich(
        TextSpan(
          style: baseStyle,
          children: [
            TextSpan(text: label),
            TextSpan(
              text: ' *',
              style: baseStyle.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }
    return Text(text, style: baseStyle);
  }
}

class _ErrorText extends StatelessWidget {
  final String text;

  const _ErrorText(this.text);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: AppTextStyles.bodySmall.copyWith(color: colors.errorDark),
      ),
    );
  }
}

class _UnitSelectorTile extends StatelessWidget {
  final IncineratorUnitEntity? selectedUnit;
  final bool isUnregistered;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onTap;

  const _UnitSelectorTile({
    required this.selectedUnit,
    required this.isUnregistered,
    required this.isLoading,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final distLabel = IncineratorUiHelpers.formatDistance(
      selectedUnit?.distanceMeters,
    );

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasError ? colors.error : colors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.orangeLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: AkarSvgIcon(
                  AkarIconName.jagaIncinerator,
                  style: AkarIconStyle.bold,
                  color: colors.orange,
                  cutoutColor: colors.orangeLight,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: isUnregistered
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Unit Belum Terdaftar',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: colors.warningDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Isi nama unit & wilayah di bawah',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : selectedUnit != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedUnit!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selectedUnit!.fullRegionLabel.isNotEmpty
                                ? selectedUnit!.fullRegionLabel
                                : selectedUnit!.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        isLoading
                            ? 'Memuat daftar unit...'
                            : 'Pilih unit incinerator terdekat',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textHint,
                        ),
                      ),
              ),
              if (distLabel.isNotEmpty && !isUnregistered) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    distLabel,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: colors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              AkarSvgIcon(
                AkarIconName.chevronDown,
                color: colors.textSecondary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegionCascadeGroup extends StatelessWidget {
  final JagaTanahRegionEntity? province;
  final JagaTanahRegionEntity? regency;
  final JagaTanahRegionEntity? district;
  final JagaTanahRegionEntity? village;
  final GetJagaTanahRegionsUsecase? regionsUsecase;
  final ValueChanged<JagaTanahRegionEntity> onProvinceChanged;
  final ValueChanged<JagaTanahRegionEntity> onRegencyChanged;
  final ValueChanged<JagaTanahRegionEntity> onDistrictChanged;
  final ValueChanged<JagaTanahRegionEntity> onVillageChanged;

  const _RegionCascadeGroup({
    required this.province,
    required this.regency,
    required this.district,
    required this.village,
    required this.regionsUsecase,
    required this.onProvinceChanged,
    required this.onRegencyChanged,
    required this.onDistrictChanged,
    required this.onVillageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _RegionPickerTile(
          label: 'Provinsi',
          value: province?.name,
          enabled: regionsUsecase != null,
          onTap: () {
            if (regionsUsecase == null) return;
            JagaTanahRegionSheet.show(
              context,
              title: 'Pilih Provinsi',
              searchHint: 'Cari provinsi...',
              selectedId: province?.id,
              loader: ({bool forceRefresh = false}) =>
                  regionsUsecase!.getProvinces(forceRefresh: forceRefresh),
              onSelected: onProvinceChanged,
            );
          },
        ),
        const SizedBox(height: 8),
        _RegionPickerTile(
          label: 'Kabupaten / Kota',
          value: regency?.name,
          enabled: regionsUsecase != null && province != null,
          onTap: () {
            if (regionsUsecase == null || province == null) return;
            JagaTanahRegionSheet.show(
              context,
              title: 'Pilih Kabupaten / Kota',
              searchHint: 'Cari kabupaten/kota...',
              selectedId: regency?.id,
              loader: ({bool forceRefresh = false}) => regionsUsecase!
                  .getRegencies(province!.id, forceRefresh: forceRefresh),
              onSelected: onRegencyChanged,
            );
          },
        ),
        const SizedBox(height: 8),
        _RegionPickerTile(
          label: 'Kecamatan',
          value: district?.name,
          enabled: regionsUsecase != null && regency != null,
          onTap: () {
            if (regionsUsecase == null || regency == null) return;
            JagaTanahRegionSheet.show(
              context,
              title: 'Pilih Kecamatan',
              searchHint: 'Cari kecamatan...',
              selectedId: district?.id,
              loader: ({bool forceRefresh = false}) => regionsUsecase!
                  .getDistricts(regency!.id, forceRefresh: forceRefresh),
              onSelected: onDistrictChanged,
            );
          },
        ),
        const SizedBox(height: 8),
        _RegionPickerTile(
          label: 'Desa / Kelurahan',
          value: village?.name,
          enabled: regionsUsecase != null && district != null,
          onTap: () {
            if (regionsUsecase == null || district == null) return;
            JagaTanahRegionSheet.show(
              context,
              title: 'Pilih Desa / Kelurahan',
              searchHint: 'Cari desa/kelurahan...',
              selectedId: village?.id,
              loader: ({bool forceRefresh = false}) => regionsUsecase!
                  .getVillages(district!.id, forceRefresh: forceRefresh),
              onSelected: onVillageChanged,
            );
          },
        ),
      ],
    );
  }
}

class _RegionPickerTile extends StatelessWidget {
  final String label;
  final String? value;
  final bool enabled;
  final VoidCallback onTap;

  const _RegionPickerTile({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: enabled ? colors.surface : colors.surfaceVariant,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  (value != null && value!.isNotEmpty) ? value! : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: (value != null && value!.isNotEmpty)
                        ? colors.textPrimary
                        : colors.textHint,
                  ),
                ),
              ),
              AkarSvgIcon(
                AkarIconName.chevronDown,
                color: enabled ? colors.textSecondary : colors.textDisabled,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentThumb extends StatelessWidget {
  final String pathOrUrl;
  final VoidCallback onRemove;

  const _AttachmentThumb({required this.pathOrUrl, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isVideo = FileSecurityUtils.isVideoPath(pathOrUrl);
    final isRemote =
        pathOrUrl.startsWith('http://') ||
        pathOrUrl.startsWith('https://') ||
        pathOrUrl.startsWith('demo://');

    return Container(
      width: 80,
      height: 80,
      margin: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () {
                if (pathOrUrl.startsWith('demo://')) return;
                if (isVideo) {
                  FullscreenVideoViewer.show(context, pathOrUrl: pathOrUrl);
                } else {
                  FullscreenImageViewer.show(
                    context,
                    imagePathOrUrl: pathOrUrl,
                  );
                }
              },
              child: Container(
                width: 80,
                height: 80,
                color: colors.surfaceElevated,
                child: isVideo
                    ? Center(
                        child: AkarSvgIcon(
                          AkarIconName.play,
                          color: colors.primaryDark,
                          size: 26,
                        ),
                      )
                    : isRemote
                    ? AppNetworkImage(
                        imageUrl: pathOrUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      )
                    : AppLocalImage(
                        path: pathOrUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: colors.scrim,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AkarSvgIcon(
                  AkarIconName.close,
                  color: colors.onPrimary,
                  size: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
