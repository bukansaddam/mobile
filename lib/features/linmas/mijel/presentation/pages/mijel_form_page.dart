import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/validators/mijel_form_validators.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/utils/mijel_formatters.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_location_picker_sheet.dart';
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
    final current = MijelFormValidators.parseVolumeInput(_volumeController.text) ?? 0.0;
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
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isSubmitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: colors.onPrimary,
                          ),
                        )
                      : Text(
                          _isEdit ? 'Simpan Perubahan' : 'Simpan Laporan',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.infoLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.info.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AkarSvgIcon(
                        AkarIconName.info,
                        color: colors.info,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Catat hasil penyetoran minyak jelantah. Nilai konversi dihitung otomatis sesuai tarif per liter yang berlaku.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const _FieldLabel(label: 'Titik Kumpul Mijel', requiredField: true),
                const SizedBox(height: 8),
                Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => _pickLocation(state),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: locationError != null
                              ? colors.error
                              : colors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: colors.earth.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: AkarSvgIcon(
                              AkarIconName.jerrycan,
                              style: AkarIconStyle.bulk,
                              color: colors.earth,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _selectedLocation?.name ??
                                            'Pilih Titik Kumpul Mijel',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleMedium
                                            .copyWith(
                                              color: _selectedLocation != null
                                                  ? colors.textPrimary
                                                  : colors.textHint,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    if (_selectedLocation?.distanceMeters !=
                                        null) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        MijelFormatters.formatDistance(
                                          _selectedLocation!.distanceMeters,
                                        ),
                                        style: AppTextStyles.labelSmall
                                            .copyWith(
                                              color: colors.primaryDark,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (_selectedLocation != null &&
                                    _selectedLocation!.address.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    _selectedLocation!.address,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          AkarSvgIcon(
                            AkarIconName.chevronDown,
                            color: colors.textSecondary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (locationError != null)
                  _FieldErrorText(message: locationError),
                const SizedBox(height: 16),
                const _FieldLabel(label: 'Tanggal Penyetoran', requiredField: true),
                const SizedBox(height: 8),
                Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: dateError != null
                              ? colors.error
                              : colors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          AkarSvgIcon(
                            AkarIconName.calendar,
                            color: colors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              DateFormat(
                                'dd MMMM yyyy',
                                'id_ID',
                              ).format(_selectedDate),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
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
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() => _volumeError = null),
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.0',
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textHint,
                    ),
                    suffixText: 'L',
                    suffixStyle: AppTextStyles.titleMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                    filled: true,
                    fillColor: colors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: volumeError != null
                            ? colors.error
                            : colors.border,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: volumeError != null
                            ? colors.error
                            : colors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                if (volumeError != null) _FieldErrorText(message: volumeError),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickVolumes.map((val) {
                    return ActionChip(
                      label: Text('+${val.toInt()} L'),
                      onPressed: () => _addQuickVolume(val),
                      backgroundColor: colors.surface,
                      side: BorderSide(color: colors.border),
                      labelStyle: AppTextStyles.labelMedium.copyWith(
                        color: colors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const _FieldLabel(label: 'Nilai Setoran (Otomatis)'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.primaryBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estimasi Total Nilai:',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: colors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              MijelFormatters.formatRupiah(estimatedTotal),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.headlineSmall.copyWith(
                                color: colors.primaryDark,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: colors.primaryBorder),
                          ),
                          child: Text(
                            MijelFormatters.formatRate(activeRate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: colors.primaryDark,
                              fontWeight: FontWeight.w700,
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
                Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _showPhotoSourceSheet,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: photoError != null
                              ? colors.error
                              : colors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasLocalPhoto) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(_pickedPhotoPath!),
                                width: double.infinity,
                                height: 140,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ] else if (hasExistingPhoto) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child:
                                  existingPhotoUrl.startsWith('http://') ||
                                      existingPhotoUrl.startsWith('https://')
                                  ? AppNetworkImage(
                                      imageUrl: existingPhotoUrl,
                                      width: double.infinity,
                                      height: 140,
                                      fit: BoxFit.cover,
                                      errorIcon: AkarIconName.brokenImage,
                                    )
                                  : Image.file(
                                      File(existingPhotoUrl),
                                      width: double.infinity,
                                      height: 140,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: colors.primaryLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: AkarSvgIcon(
                                  AkarIconName.camera,
                                  color: colors.primaryDark,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hasLocalPhoto
                                          ? 'Foto Bukti Terlampir'
                                          : (hasExistingPhoto
                                                ? 'Foto Setoran Tersimpan'
                                                : 'Ambil Foto / Pilih dari Galeri'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      hasLocalPhoto
                                          ? 'Ketuk untuk ganti atau hapus lampiran foto'
                                          : (hasExistingPhoto
                                                ? 'Ketuk untuk mengganti foto bukti setoran'
                                                : 'Dokumentasi jerigen saat penyetoran (Opsional)'),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (hasLocalPhoto || hasExistingPhoto) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _removePhoto,
                                child: Text(
                                  'Hapus Foto',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: colors.error,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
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
                    hintStyle: AppTextStyles.bodySmall.copyWith(
                      color: colors.textHint,
                    ),
                    filled: true,
                    fillColor: colors.surface,
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: notesError != null
                            ? colors.error
                            : colors.border,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: notesError != null
                            ? colors.error
                            : colors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                if (notesError != null) _FieldErrorText(message: notesError),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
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
