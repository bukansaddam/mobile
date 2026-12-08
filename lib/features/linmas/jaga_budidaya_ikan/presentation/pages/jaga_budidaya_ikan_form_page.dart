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
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/validators/jaga_budidaya_ikan_form_validators.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_form_bloc/jaga_budidaya_ikan_form_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_form_dropdowns.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_site_picker_sheet.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_ui_helpers.dart';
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

class JagaBudidayaIkanFormPage extends StatefulWidget {
  final BudidayaIkanReportEntity? initialReport;
  final Future<String?> Function(ImageSource source)? pickPhotoOverride;
  final Future<String?> Function()? pickVideoOverride;
  final GetJagaTanahRegionsUsecase? regionsUsecase;
  final bool autoFetchLocationOnInit;

  const JagaBudidayaIkanFormPage({
    super.key,
    this.initialReport,
    this.pickPhotoOverride,
    this.pickVideoOverride,
    this.regionsUsecase,
    this.autoFetchLocationOnInit = true,
  });

  @override
  State<JagaBudidayaIkanFormPage> createState() =>
      _JagaBudidayaIkanFormPageState();
}

class _JagaBudidayaIkanFormPageState extends State<JagaBudidayaIkanFormPage> {
  final TextEditingController _customSiteController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  BudidayaIkanSiteEntity? _selectedSite;
  bool _isUnregisteredSite = false;
  JagaTanahRegionEntity? _selectedProvince;
  JagaTanahRegionEntity? _selectedRegency;
  JagaTanahRegionEntity? _selectedDistrict;
  JagaTanahRegionEntity? _selectedVillage;

  String _address = '';
  double? _latitude;
  double? _longitude;

  BudidayaIkanFishType _fishType = BudidayaIkanFishType.lele;
  BudidayaIkanStage _cultivationStage = BudidayaIkanStage.growOut;
  BudidayaIkanConditionStatus _conditionStatus =
      BudidayaIkanConditionStatus.normal;
  final List<BudidayaIkanIssueTag> _issueTags = [];
  BudidayaIkanUrgencyLevel? _urgencyLevel;

  final List<String> _existingAttachmentUrls = [];
  final List<String> _newAttachmentPaths = [];

  String? _siteError;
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
      _isUnregisteredSite = initial.isUnregisteredSite;
      if (!initial.isUnregisteredSite && initial.siteId != null) {
        _selectedSite = BudidayaIkanSiteEntity(
          id: initial.siteId!,
          code: initial.siteCode ?? '',
          name: initial.siteName,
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
          defaultFishType: initial.fishType,
          defaultStage: initial.cultivationStage,
        );
      } else {
        _customSiteController.text = initial.siteName;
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
      _fishType = initial.fishType;
      _cultivationStage = initial.cultivationStage;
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
    _customSiteController.dispose();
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
      // Abaikan kegagalan GPS; fallback koordinat lokasi / default digunakan saat submit.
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

  Future<void> _openSitePicker(JagaBudidayaIkanFormState state) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await BudidayaIkanSitePickerSheet.show(
      context,
      sites: state.sites,
      selectedSiteId: _selectedSite?.id,
      isUnregisteredSelected: _isUnregisteredSite,
      isLoading: state.isLoadingSites,
    );
    if (!mounted || result == null) return;

    setState(() {
      _siteError = null;
      _regionError = null;
      if (result.isUnregistered) {
        _isUnregisteredSite = true;
        _selectedSite = null;
      } else if (result.selectedSite != null) {
        final site = result.selectedSite!;
        _isUnregisteredSite = false;
        _selectedSite = site;
        if (_address.trim().isEmpty && site.address.isNotEmpty) {
          _address = site.address;
        }
        if (_latitude == null && site.latitude != null) {
          _latitude = site.latitude;
        }
        if (_longitude == null && site.longitude != null) {
          _longitude = site.longitude;
        }
        if (site.defaultFishType != null) {
          _fishType = site.defaultFishType!;
        }
        if (site.defaultStage != null) {
          _cultivationStage = site.defaultStage!;
        }
      }
    });
  }

  Future<void> _pickPhoto() async {
    final total = _existingAttachmentUrls.length + _newAttachmentPaths.length;
    if (total >= JagaBudidayaIkanFormValidators.maxAttachments) {
      AppToast.showWarning(
        context,
        message:
            'Maksimal ${JagaBudidayaIkanFormValidators.maxAttachments} lampiran per laporan.',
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
    if (currentVideos >= JagaBudidayaIkanFormValidators.maxVideos) {
      AppToast.showWarning(
        context,
        message: 'Maksimal 1 video per laporan.',
      );
      return;
    }
    if (allMedia.length >= JagaBudidayaIkanFormValidators.maxAttachments) {
      AppToast.showWarning(
        context,
        message:
            'Maksimal ${JagaBudidayaIkanFormValidators.maxAttachments} lampiran per laporan.',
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

    final siteErr = JagaBudidayaIkanFormValidators.validateSiteSelection(
      isUnregistered: _isUnregisteredSite,
      siteId: _selectedSite?.id,
      customSiteName: _customSiteController.text,
    );
    final regionErr = JagaBudidayaIkanFormValidators.validateUnregisteredRegions(
      isUnregistered: _isUnregisteredSite,
      provinceId: _selectedProvince?.id,
      regencyId: _selectedRegency?.id,
      districtId: _selectedDistrict?.id,
      villageId: _selectedVillage?.id,
    );
    final issueErr = JagaBudidayaIkanFormValidators.validateIssueTags(
      condition: _conditionStatus,
      issueTags: _issueTags,
    );
    final urgencyErr = JagaBudidayaIkanFormValidators.validateUrgency(
      condition: _conditionStatus,
      urgency: _urgencyLevel,
    );
    final titleErr = JagaBudidayaIkanFormValidators.validateTitle(
      _titleController.text,
    );
    final descErr = JagaBudidayaIkanFormValidators.validateDescription(
      _descriptionController.text,
    );
    final attErr = JagaBudidayaIkanFormValidators.validateAttachments(
      photoCount: photoCount,
      videoCount: videoCount,
    );

    setState(() {
      _siteError = siteErr;
      _regionError = regionErr;
      _issueError = issueErr;
      _urgencyError = urgencyErr;
      _titleError = titleErr;
      _descriptionError = descErr;
      _attachmentError = attErr;
    });

    return siteErr == null &&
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
          ? 'Perubahan laporan budidaya ikan akan langsung diperbarui.'
          : 'Pastikan lokasi budidaya, jenis ikan, fase budidaya, status kondisi kolam, dan foto bukti sudah sesuai sebelum dikirim.',
      confirmText: _isEdit ? 'Ya, Simpan' : 'Ya, Kirim',
      cancelText: 'Periksa Lagi',
    );
    if (!mounted || confirmed != true) return;

    if (_latitude == null || _longitude == null) {
      await _resolveCurrentGps();
      if (!mounted) return;
    }

    final siteName = _isUnregisteredSite
        ? _customSiteController.text.trim()
        : _selectedSite!.name;
    final regionFallbackAddress = [
      if (_selectedVillage != null) 'Kel. ${_selectedVillage!.name}',
      if (_selectedDistrict != null) 'Kec. ${_selectedDistrict!.name}',
      if (_selectedRegency != null) _selectedRegency!.name,
      if (_selectedProvince != null) _selectedProvince!.name,
    ].join(', ');
    final resolvedAddress = _address.trim().isNotEmpty
        ? _address.trim()
        : (_selectedSite?.address.trim().isNotEmpty ?? false)
        ? _selectedSite!.address.trim()
        : regionFallbackAddress.isNotEmpty
        ? regionFallbackAddress
        : siteName;
    final resolvedLat = _latitude ?? _selectedSite?.latitude ?? 0.0;
    final resolvedLng = _longitude ?? _selectedSite?.longitude ?? 0.0;

    final params = BudidayaIkanReportSubmissionParams(
      siteId: _isUnregisteredSite ? null : _selectedSite?.id,
      siteName: siteName,
      customSiteName: _isUnregisteredSite
          ? _customSiteController.text.trim()
          : null,
      provinceId: _isUnregisteredSite
          ? _selectedProvince?.id
          : _selectedSite?.provinceId,
      provinceName: _isUnregisteredSite
          ? _selectedProvince?.name
          : _selectedSite?.provinceName,
      regencyId: _isUnregisteredSite
          ? _selectedRegency?.id
          : _selectedSite?.regencyId,
      regencyName: _isUnregisteredSite
          ? _selectedRegency?.name
          : _selectedSite?.regencyName,
      districtId: _isUnregisteredSite
          ? _selectedDistrict?.id
          : _selectedSite?.districtId,
      districtName: _isUnregisteredSite
          ? _selectedDistrict?.name
          : _selectedSite?.districtName,
      villageId: _isUnregisteredSite
          ? _selectedVillage?.id
          : _selectedSite?.villageId,
      villageName: _isUnregisteredSite
          ? _selectedVillage?.name
          : _selectedSite?.villageName,
      address: resolvedAddress,
      latitude: resolvedLat,
      longitude: resolvedLng,
      fishType: _fishType,
      cultivationStage: _cultivationStage,
      conditionStatus: _conditionStatus,
      urgencyLevel: _conditionStatus == BudidayaIkanConditionStatus.normal
          ? null
          : _urgencyLevel,
      issueTags: _conditionStatus == BudidayaIkanConditionStatus.normal
          ? const []
          : List<BudidayaIkanIssueTag>.from(_issueTags),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      attachmentPaths: List<String>.from(_newAttachmentPaths),
      existingAttachmentUrls: List<String>.from(_existingAttachmentUrls),
    );

    context.read<JagaBudidayaIkanFormBloc>().add(
      SubmitBudidayaIkanReportEvent(
        editReportId: widget.initialReport?.id,
        params: params,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocConsumer<JagaBudidayaIkanFormBloc, JagaBudidayaIkanFormState>(
      listenWhen: (prev, curr) => prev.submitStatus != curr.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == JagaBudidayaIkanFormSubmitStatus.success) {
          AppToast.showSuccess(
            context,
            message: state.message ?? 'Laporan berhasil dikirim.',
          );
          context.read<JagaBudidayaIkanFormBloc>().add(
            const ClearBudidayaIkanFormFeedbackEvent(),
          );
          Navigator.of(context).pop(true);
        } else if (state.submitStatus ==
            JagaBudidayaIkanFormSubmitStatus.queuedOffline) {
          AppToast.showInfo(
            context,
            message:
                state.message ??
                'Laporan disimpan ke antrean offline dan akan dikirim otomatis.',
          );
          context.read<JagaBudidayaIkanFormBloc>().add(
            const ClearBudidayaIkanFormFeedbackEvent(),
          );
          Navigator.of(context).pop(true);
        } else if (state.submitStatus ==
            JagaBudidayaIkanFormSubmitStatus.failure) {
          AppToast.showError(
            context,
            message: state.message ?? 'Gagal mengirim laporan.',
          );
          context.read<JagaBudidayaIkanFormBloc>().add(
            const ClearBudidayaIkanFormFeedbackEvent(),
          );
        }
      },
      builder: (context, state) {
        final showConditional =
            _conditionStatus != BudidayaIkanConditionStatus.normal;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: _isEdit ? 'Ubah Laporan Budidaya' : 'Buat Laporan Kondisi',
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
                          'Laporkan pengecekan rutin maupun kendala budidaya ikan di wilayah Anda. Laporan terverifikasi memperoleh +1 Poin.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const _FieldLabel(text: 'Lokasi / Kolam Budidaya *'),
                const SizedBox(height: 8),
                _SiteSelectorTile(
                  selectedSite: _selectedSite,
                  isUnregistered: _isUnregisteredSite,
                  isLoading: state.isLoadingSites,
                  hasError: _siteError != null,
                  onTap: () => _openSitePicker(state),
                ),
                if (_isUnregisteredSite) ...[
                  const SizedBox(height: 12),
                  const _FieldLabel(text: 'Nama Lokasi / Kolam / Pokdakan *'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _customSiteController,
                    onChanged: (_) {
                      setState(() {
                        _siteError = null;
                      });
                    },
                    decoration: _inputDecoration(
                      colors,
                      hint: 'Contoh: Kolam Bioflok Pokdakan Sinar Harapan',
                      hasError: _siteError != null,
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
                  if (_address.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Lokasi otomatis terdeteksi · $_address',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.primaryDark,
                      ),
                    ),
                  ],
                ],
                if (_siteError != null) _ErrorText(_siteError!),
                if (_regionError != null) _ErrorText(_regionError!),
                const SizedBox(height: 16),
                const _FieldLabel(text: 'Jenis Ikan / Komoditas *'),
                const SizedBox(height: 8),
                BudidayaIkanFishTypeDropdown(
                  selected: _fishType,
                  onSelected: (next) => setState(() => _fishType = next),
                ),
                const SizedBox(height: 16),
                const _FieldLabel(text: 'Fase Budidaya *'),
                const SizedBox(height: 8),
                BudidayaIkanStageDropdown(
                  selected: _cultivationStage,
                  onSelected: (next) =>
                      setState(() => _cultivationStage = next),
                ),
                const SizedBox(height: 16),
                const _FieldLabel(text: 'Status Kondisi Kolam *'),
                const SizedBox(height: 8),
                BudidayaIkanConditionDropdown(
                  selected: _conditionStatus,
                  onSelected: (next) {
                    setState(() {
                      _conditionStatus = next;
                      if (next == BudidayaIkanConditionStatus.normal) {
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
                  const _FieldLabel(text: 'Kendala Ditemukan *'),
                  const SizedBox(height: 8),
                  BudidayaIkanIssueDropdown(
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
                  BudidayaIkanUrgencyDropdown(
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
                  maxLength: JagaBudidayaIkanFormValidators.maxTitleLength,
                  onChanged: (_) {
                    if (_titleError != null) {
                      setState(() => _titleError = null);
                    }
                  },
                  decoration: _inputDecoration(
                    colors,
                    hint: 'Ringkasan kondisi kolam budidaya',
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
                  maxLength:
                      JagaBudidayaIkanFormValidators.maxDescriptionLength,
                  onChanged: (_) {
                    if (_descriptionError != null) {
                      setState(() => _descriptionError = null);
                    }
                  },
                  decoration: _inputDecoration(
                    colors,
                    hint:
                        'Jelaskan kondisi kolam, perkembangan ikan, atau kendala yang ditemukan...',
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
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Text(
      text,
      style: AppTextStyles.labelLarge.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  final String message;

  const _ErrorText(this.message);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        message,
        style: AppTextStyles.bodySmall.copyWith(
          color: colors.errorDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SiteSelectorTile extends StatelessWidget {
  final BudidayaIkanSiteEntity? selectedSite;
  final bool isUnregistered;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onTap;

  const _SiteSelectorTile({
    required this.selectedSite,
    required this.isUnregistered,
    required this.isLoading,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title = isUnregistered
        ? 'Lokasi belum terdaftar (isi manual)'
        : selectedSite != null
        ? selectedSite!.name
        : 'Pilih lokasi budidaya ikan';
    final subtitle = isUnregistered
        ? 'Ketuk untuk memilih dari daftar lokasi terdaftar'
        : selectedSite != null
        ? '${selectedSite!.code} · ${selectedSite!.fullRegionLabel}'
        : isLoading
        ? 'Memuat daftar lokasi terdekat...'
        : 'Diurutkan dari posisi terdekat atau isi manual';
    final dist = BudidayaIkanUiHelpers.formatDistance(
      selectedSite?.distanceMeters,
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
              color: hasError
                  ? colors.error
                  : (selectedSite != null || isUnregistered)
                  ? colors.primaryBorder
                  : colors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.infoLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: AkarSvgIcon(
                  AkarIconName.jagaBudidayaIkan,
                  style: AkarIconStyle.bold,
                  color: colors.info,
                  cutoutColor: colors.infoLight,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (dist.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.infoLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    dist,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: colors.info,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              AkarSvgIcon(
                AkarIconName.chevronRight,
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

  Future<void> _pick(
    BuildContext context, {
    required String title,
    required String? selectedId,
    required JagaTanahRegionLoader loader,
    required ValueChanged<JagaTanahRegionEntity> onPicked,
  }) async {
    await JagaTanahRegionSheet.show(
      context,
      title: title,
      searchHint: 'Cari wilayah...',
      selectedId: selectedId,
      loader: loader,
      onSelected: onPicked,
    );
  }

  @override
  Widget build(BuildContext context) {
    final usecase = regionsUsecase;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _RegionChipTile(
                label: province?.name ?? 'Provinsi',
                selected: province != null,
                onTap: usecase == null
                    ? null
                    : () => _pick(
                        context,
                        title: 'Pilih Provinsi',
                        selectedId: province?.id,
                        loader: ({bool forceRefresh = false}) =>
                            usecase.getProvinces(forceRefresh: forceRefresh),
                        onPicked: onProvinceChanged,
                      ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RegionChipTile(
                label: regency?.name ?? 'Kab / Kota',
                selected: regency != null,
                onTap: (usecase == null || province == null)
                    ? null
                    : () => _pick(
                        context,
                        title: 'Pilih Kab / Kota',
                        selectedId: regency?.id,
                        loader: ({bool forceRefresh = false}) =>
                            usecase.getRegencies(
                              province!.id,
                              forceRefresh: forceRefresh,
                            ),
                        onPicked: onRegencyChanged,
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _RegionChipTile(
                label: district?.name ?? 'Kecamatan',
                selected: district != null,
                onTap: (usecase == null || regency == null)
                    ? null
                    : () => _pick(
                        context,
                        title: 'Pilih Kecamatan',
                        selectedId: district?.id,
                        loader: ({bool forceRefresh = false}) =>
                            usecase.getDistricts(
                              regency!.id,
                              forceRefresh: forceRefresh,
                            ),
                        onPicked: onDistrictChanged,
                      ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RegionChipTile(
                label: village?.name ?? 'Desa / Kel.',
                selected: village != null,
                onTap: (usecase == null || district == null)
                    ? null
                    : () => _pick(
                        context,
                        title: 'Pilih Desa / Kelurahan',
                        selectedId: village?.id,
                        loader: ({bool forceRefresh = false}) =>
                            usecase.getVillages(
                              district!.id,
                              forceRefresh: forceRefresh,
                            ),
                        onPicked: onVillageChanged,
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RegionChipTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _RegionChipTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: onTap == null ? colors.surfaceVariant : colors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: selected ? colors.textPrimary : colors.textHint,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              AkarSvgIcon(
                AkarIconName.chevronDown,
                color: colors.textSecondary,
                size: 14,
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
    final isRemote =
        pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://');
    final isVideo = FileSecurityUtils.isVideoPath(pathOrUrl);

    return Container(
      width: 84,
      height: 84,
      margin: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          GestureDetector(
            onTap: () {
              if (isVideo) {
                FullscreenVideoViewer.show(context, pathOrUrl: pathOrUrl);
              } else {
                FullscreenImageViewer.show(context, imagePathOrUrl: pathOrUrl);
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 84,
                height: 84,
                child: isVideo
                    ? Container(
                        color: colors.warningLight,
                        alignment: Alignment.center,
                        child: AkarSvgIcon(
                          AkarIconName.video,
                          color: colors.warningDark,
                          size: 26,
                        ),
                      )
                    : isRemote
                    ? AppNetworkImage(imageUrl: pathOrUrl, fit: BoxFit.cover)
                    : AppLocalImage(path: pathOrUrl, fit: BoxFit.cover),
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
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: hasError ? colors.error : colors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: hasError ? colors.error : colors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: hasError ? colors.error : colors.primary,
        width: 1.5,
      ),
    ),
  );
}
