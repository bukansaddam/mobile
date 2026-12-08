import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/web_demo/media/demo_media_picker_sheet.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/validators/mijel_form_validators.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/utils/mijel_formatters.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_location_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class MijelFormPage extends StatefulWidget {
  final MijelDepositEntity? initialDeposit;
  final Future<String?> Function(ImageSource source)? pickPhotoOverride;

  const MijelFormPage({
    super.key,
    this.initialDeposit,
    this.pickPhotoOverride,
  });

  @override
  State<MijelFormPage> createState() => _MijelFormPageState();
}

class _MijelFormPageState extends State<MijelFormPage> {
  static const List<double> _quickVolumes = [1, 5, 10, 25];

  final TextEditingController _volumeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final FocusNode _volumeFocusNode = FocusNode();
  final FocusNode _notesFocusNode = FocusNode();

  MijelLocationEntity? _selectedLocation;
  DateTime _selectedDate = DateTime.now();
  String? _pickedPhotoPath;
  bool _removeExistingPhoto = false;

  String? _locationError;
  String? _dateError;
  String? _volumeError;
  String? _notesError;

  bool get _isEdit => widget.initialDeposit != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDeposit;
    if (initial != null) {
      _selectedLocation = MijelLocationEntity(
        id: initial.locationId,
        name: initial.locationName,
        address: initial.locationAddress,
        villageName: initial.locationVillage,
        pricePerLiter: initial.pricePerLiter > 0 ? initial.pricePerLiter : null,
      );
      _selectedDate =
          DateTime.tryParse(initial.reportDate) ?? initial.createdAt;
      _volumeController.text = _formatVolumeInput(initial.volumeLiter);
      _notesController.text = initial.notes ?? '';
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<MijelBloc>();
      if (bloc.state.locations.isEmpty) {
        bloc.add(const FetchMijelLocationsEvent());
      } else {
        _syncLocationFromState(bloc.state);
      }
    });
  }

  @override
  void dispose() {
    _volumeController.dispose();
    _notesController.dispose();
    _volumeFocusNode.dispose();
    _notesFocusNode.dispose();
    super.dispose();
  }

  String _formatVolumeInput(double volume) {
    if (volume % 1 == 0) return volume.toInt().toString();
    return volume
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
  }

  void _syncLocationFromState(MijelState state) {
    if (state.locations.isEmpty) return;
    if (_selectedLocation != null) {
      final matched = state.locations.where(
        (l) => l.id == _selectedLocation!.id,
      );
      if (matched.isNotEmpty) {
        setState(() => _selectedLocation = matched.first);
      }
      return;
    }
    if (!_isEdit) {
      setState(() => _selectedLocation = state.nearestLocation);
    }
  }

  void _addQuickVolume(double delta) {
    final current =
        MijelFormValidators.parseVolumeInput(_volumeController.text) ?? 0.0;
    final next = (current + delta).clamp(0.0, MijelFormValidators.maxVolumeLiter);
    setState(() {
      _volumeController.text = _formatVolumeInput(next);
      _volumeError = null;
    });
  }

  Future<void> _pickLocation(MijelState state) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final selection = await MijelLocationPickerSheet.show(
      context,
      locations: state.locations,
      selectedLocationId: _selectedLocation?.id,
      allowAllOption: false,
      isLoading: state.isLoadingLocations,
    );
    if (!mounted || selection == null || selection.selectedLocation == null) {
      return;
    }
    setState(() {
      _selectedLocation = selection.selectedLocation;
      _locationError = null;
    });
  }

  Future<void> _pickDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(now) ? now : _selectedDate,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedDate = picked;
      _dateError = null;
    });
  }

  Future<void> _showPhotoSourceSheet() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (WebDemoConfig.isEnabled && widget.pickPhotoOverride == null) {
      final path = await DemoMediaPickerSheet.show(
        context,
        kind: WebDemoMediaKind.general,
      );
      if (!mounted || path == null || path.trim().isEmpty) return;
      setState(() {
        _pickedPhotoPath = path;
        _removeExistingPhoto = false;
      });
      return;
    }
    final colors = context.appColors;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Sumber Foto',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: AkarSvgIcon(
                  AkarIconName.camera,
                  color: colors.primary,
                ),
                title: const Text('Ambil Foto dari Kamera'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              ListTile(
                leading: AkarSvgIcon(
                  AkarIconName.gallery,
                  color: colors.primary,
                ),
                title: const Text('Pilih dari Galeri'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || source == null) return;

    String? path;
    if (widget.pickPhotoOverride != null) {
      path = await widget.pickPhotoOverride!(source);
    } else {
      final picked = await ImagePicker().pickImage(source: source);
      path = picked?.path;
    }

    if (!mounted || path == null || path.trim().isEmpty) return;
    setState(() {
      _pickedPhotoPath = path;
      _removeExistingPhoto = false;
    });
  }

  void _removePhoto() {
    setState(() {
      _pickedPhotoPath = null;
      _removeExistingPhoto = true;
    });
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    final locErr = MijelFormValidators.validateLocation(_selectedLocation);
    final dateErr = MijelFormValidators.validateReportDate(_selectedDate);
    final volErr = MijelFormValidators.validateVolume(_volumeController.text);
    final notesErr = MijelFormValidators.validateNotes(_notesController.text);

    setState(() {
      _locationError = locErr;
      _dateError = dateErr;
      _volumeError = volErr;
      _notesError = notesErr;
    });

    if (locErr != null ||
        dateErr != null ||
        volErr != null ||
        notesErr != null) {
      return;
    }

    final volume = MijelFormValidators.parseVolumeInput(_volumeController.text)!;
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final notes = _notesController.text.trim();
    final bloc = context.read<MijelBloc>();

    if (_isEdit) {
      bloc.add(
        UpdateMijelDepositEvent(
          id: widget.initialDeposit!.id,
          locationId: _selectedLocation!.id,
          volumeLiter: volume,
          reportDate: dateStr,
          notes: notes,
          photoPath: _pickedPhotoPath,
          removePhoto: _removeExistingPhoto && _pickedPhotoPath == null,
        ),
      );
    } else {
      bloc.add(
        CreateMijelDepositEvent(
          locationId: _selectedLocation!.id,
          locationName: _selectedLocation!.name,
          volumeLiter: volume,
          reportDate: dateStr,
          notes: notes.isEmpty ? null : notes,
          photoPath: _pickedPhotoPath,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final heroText = colors.isDark ? colors.textPrimary : colors.onPrimary;

    return BlocConsumer<MijelBloc, MijelState>(
      listenWhen: (prev, curr) =>
          prev.locations != curr.locations ||
          prev.actionStatus != curr.actionStatus,
      listener: (context, state) {
        _syncLocationFromState(state);

        if (state.actionStatus == MijelActionStatus.success ||
            state.actionStatus == MijelActionStatus.queuedOffline) {
          final msg = state.actionMessage ?? 'Setoran mijel berhasil diproses.';
          if (state.actionStatus == MijelActionStatus.success) {
            AppToast.showSuccess(context, message: msg);
          } else {
            AppToast.showInfo(context, message: msg);
          }
          context.read<MijelBloc>().add(const ClearMijelActionFeedbackEvent());
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        } else if (state.actionStatus == MijelActionStatus.failure) {
          final msg = state.actionMessage;
          if (msg != null && msg.isNotEmpty) {
            AppToast.showError(context, message: msg);
          }
        }
      },
      builder: (context, state) {
        final isSubmitting = state.actionStatus == MijelActionStatus.submitting;
        final activeRate = state.resolvePricePerLiter(_selectedLocation);
        final parsedVol =
            MijelFormValidators.parseVolumeInput(_volumeController.text) ?? 0.0;
        final estimatedTotal = activeRate != null ? parsedVol * activeRate : 0.0;

        final locationError =
            _locationError ?? state.fieldErrors['location_id']?.firstOrNull;
        final dateError =
            _dateError ?? state.fieldErrors['report_date']?.firstOrNull;
        final volumeError =
            _volumeError ?? state.fieldErrors['volume_liter']?.firstOrNull;
        final photoError = state.fieldErrors['photo']?.firstOrNull;
        final notesError =
            _notesError ?? state.fieldErrors['notes']?.firstOrNull;

        final existingPhotoUrl = _removeExistingPhoto
            ? null
            : widget.initialDeposit?.photoUrl;
        final hasLocalPhoto =
            _pickedPhotoPath != null && _pickedPhotoPath!.isNotEmpty;
        final hasExistingPhoto =
            !hasLocalPhoto &&
            existingPhotoUrl != null &&
            existingPhotoUrl.isNotEmpty;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: _isEdit ? 'Ubah Setoran Mijel' : 'Catat Setoran Mijel',
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: ElevatedButton(
                onPressed: isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: isSubmitting
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : Text(
                        _isEdit ? 'Simpan Perubahan' : 'Simpan Laporan',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
          body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        AkarSvgIcon(
                          AkarIconName.info,
                          color: colors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Catat hasil penyetoran minyak jelantah. Nilai konversi dihitung otomatis sesuai tarif per liter yang berlaku.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.primaryDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel(
                    label: 'Titik Kumpul Mijel',
                    requiredField: true,
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _pickLocation(state),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: locationError != null
                              ? colors.error
                              : colors.borderStrong,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: _selectedLocation != null
                                  ? colors.warningLight
                                  : colors.surfaceVariant,
                              borderRadius: BorderRadius.circular(10),
                              border: _selectedLocation != null
                                  ? Border.all(color: colors.warningBorder)
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: AkarSvgIcon(
                              AkarIconName.jerrycan,
                              style: AkarIconStyle.bulk,
                              color: _selectedLocation != null
                                  ? colors.earth
                                  : colors.textHint,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _selectedLocation != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _selectedLocation!.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.bodyMedium
                                                  .copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: colors.textPrimary,
                                                  ),
                                            ),
                                          ),
                                          if (_selectedLocation!
                                                  .distanceMeters !=
                                              null) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: colors.info.withValues(
                                                  alpha: 0.1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: colors.info.withValues(
                                                    alpha: 0.3,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  AkarSvgIcon(
                                                    AkarIconName.navigation,
                                                    size: 11,
                                                    color: colors.info,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    MijelFormatters.formatDistance(
                                                      _selectedLocation!
                                                          .distanceMeters,
                                                    ),
                                                    style: AppTextStyles
                                                        .labelSmall
                                                        .copyWith(
                                                          color: colors.info,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      if (_selectedLocation!
                                          .address
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          _selectedLocation!.address,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption.copyWith(
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  )
                                : Text(
                                    'Cari atau pilih Titik Kumpul Mijel...',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: colors.textHint,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 8),
                          AkarSvgIcon(
                            AkarIconName.search,
                            color: colors.textSecondary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (locationError != null)
                    _FieldErrorText(message: locationError),
                  const SizedBox(height: 16),
                  const _FieldLabel(
                    label: 'Tanggal Penyetoran',
                    requiredField: true,
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: dateError != null
                              ? colors.error
                              : colors.borderStrong,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: colors.primaryLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: AkarSvgIcon(
                              AkarIconName.calendar,
                              color: colors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              DateFormat(
                                'd MMMM yyyy',
                                'id_ID',
                              ).format(_selectedDate),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          AkarSvgIcon(
                            AkarIconName.edit,
                            color: colors.textSecondary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (dateError != null) _FieldErrorText(message: dateError),
                  const SizedBox(height: 16),
                  const _FieldLabel(
                    label: 'Volume Minyak Jelantah (Liter)',
                    requiredField: true,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _volumeController,
                    focusNode: _volumeFocusNode,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+[\.,]?\d{0,2}'),
                      ),
                    ],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() => _volumeError = null),
                    style: AppTextStyles.headlineSmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.0',
                      hintStyle: AppTextStyles.headlineSmall.copyWith(
                        color: colors.textHint,
                      ),
                      filled: true,
                      fillColor: colors.surface,
                      suffixText: 'L',
                      suffixStyle: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: colors.borderStrong),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: volumeError != null
                              ? colors.error
                              : colors.borderStrong,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: volumeError != null
                              ? colors.error
                              : colors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  if (volumeError != null) _FieldErrorText(message: volumeError),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickVolumes.map((val) {
                      return InkWell(
                        onTap: () => _addQuickVolume(val),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: colors.primaryBorder),
                          ),
                          child: Text(
                            '+${val.toInt()} L',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: colors.primaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel(label: 'Nilai Setoran (Otomatis)'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: colors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Estimasi Total Nilai:',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: heroText.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  MijelFormatters.formatRupiah(estimatedTotal),
                                  style: AppTextStyles.headlineMedium.copyWith(
                                    color: heroText,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: heroText.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              MijelFormatters.formatRate(activeRate),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: heroText,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel(label: 'Foto Bukti Penyetoran (Opsional)'),
                  const SizedBox(height: 8),
                  _buildPhotoSection(
                    colors: colors,
                    hasLocalPhoto: hasLocalPhoto,
                    hasExistingPhoto: hasExistingPhoto,
                    existingPhotoUrl: existingPhotoUrl,
                    hasError: photoError != null,
                  ),
                  if (photoError != null) _FieldErrorText(message: photoError),
                  const SizedBox(height: 16),
                  const _FieldLabel(label: 'Catatan (Opsional)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    focusNode: _notesFocusNode,
                    maxLines: 3,
                    maxLength: MijelFormValidators.maxNotesLength,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() => _notesError = null),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'Contoh: Setoran minyak goreng bekas warga RT 03 dalam 2 jerigen bersih...',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textHint,
                      ),
                      filled: true,
                      fillColor: colors.surface,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: colors.borderStrong),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: notesError != null
                              ? colors.error
                              : colors.borderStrong,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: notesError != null
                              ? colors.error
                              : colors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  if (notesError != null) _FieldErrorText(message: notesError),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhotoSection({
    required AppColorScheme colors,
    required bool hasLocalPhoto,
    required bool hasExistingPhoto,
    required String? existingPhotoUrl,
    required bool hasError,
  }) {
    if (hasLocalPhoto || hasExistingPhoto) {
      final isRemote =
          !hasLocalPhoto &&
          (existingPhotoUrl!.startsWith('http://') ||
              existingPhotoUrl.startsWith('https://'));
      final overlayBg = colors.secondary.withValues(alpha: 0.7);
      final overlayFg = colors.onSecondary;

      return Stack(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasError ? colors.error : colors.borderStrong,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: hasLocalPhoto
                  ? AppLocalImage(path: _pickedPhotoPath!, fit: BoxFit.cover)
                  : (isRemote
                        ? AppNetworkImage(
                            imageUrl: existingPhotoUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorIcon: AkarIconName.brokenImage,
                          )
                        : AppLocalImage(
                            path: existingPhotoUrl!,
                            fit: BoxFit.cover,
                          )),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: overlayBg,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: AkarSvgIcon(
                      AkarIconName.refresh,
                      color: overlayFg,
                      size: 20,
                    ),
                    tooltip: 'Ganti Foto',
                    onPressed: _showPhotoSourceSheet,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  decoration: BoxDecoration(
                    color: overlayBg,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: AkarSvgIcon(
                      AkarIconName.delete,
                      color: colors.error,
                      size: 20,
                    ),
                    tooltip: 'Hapus Foto',
                    onPressed: _removePhoto,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: overlayBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                hasLocalPhoto
                    ? 'Foto Bukti Terlampir'
                    : 'Foto Setoran Tersimpan',
                style: AppTextStyles.labelSmall.copyWith(
                  color: overlayFg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return InkWell(
      onTap: _showPhotoSourceSheet,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 124),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasError ? colors.error : colors.borderStrong,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryLight,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: AkarSvgIcon(
                AkarIconName.camera,
                color: colors.primary,
                size: 22,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Ambil Foto / Pilih dari Galeri',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleMedium.copyWith(
                color: colors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Dokumentasi jerigen saat penyetoran (Opsional)',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool requiredField;

  const _FieldLabel({required this.label, this.requiredField = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (requiredField)
          Text(
            ' *',
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.error,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

class _FieldErrorText extends StatelessWidget {
  final String message;

  const _FieldErrorText({required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        message,
        style: AppTextStyles.bodySmall.copyWith(
          color: colors.error,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
