import 'dart:async';

import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/validators/bansos_form_validators.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/pages/camera_capture_screen.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BansosReportFormArgs {
  final BansosProgramEntity program;
  final BansosReceiptEntity? existingReceipt;
  final bool isResubmit;

  const BansosReportFormArgs({
    required this.program,
    this.existingReceipt,
    this.isResubmit = false,
  });
}

class BansosReportFormPage extends StatefulWidget {
  final BansosProgramEntity program;
  final BansosReceiptEntity? existingReceipt;
  final bool isResubmit;

  const BansosReportFormPage({
    super.key,
    required this.program,
    this.existingReceipt,
    this.isResubmit = false,
  });

  @override
  State<BansosReportFormPage> createState() => _BansosReportFormPageState();
}

class _BansosReportFormPageState extends State<BansosReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _giverSearchController = TextEditingController();
  final TextEditingController _manualGiverNameController =
      TextEditingController();
  final TextEditingController _manualGiverCodeController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  Timer? _searchDebounce;
  late DateTime _receivedDate;
  late BansosGiverTier _selectedTier;
  BansosGiverOptionEntity? _selectedGiver;
  bool _manualMode = false;

  late List<BansosAttachmentEntity> _existingAttachments;
  final List<int> _removedAttachmentIds = [];
  final List<String> _newAttachmentPaths = [];

  String? _giverError;
  String? _dateError;
  String? _attachmentError;

  bool get _isEditMode =>
      widget.existingReceipt != null && !widget.isResubmit;

  UserEntity? get _currentUser {
    final authState = context.read<AuthBloc>().state;
    return authState is AuthAuthenticated ? authState.user : null;
  }

  bool get _isOfficer => _currentUser?.isOfficer ?? false;

  String get _userId => _currentUser?.id.toString() ?? '';

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReceipt;
    _receivedDate = existing?.receivedDate ?? DateTime.now();
    _existingAttachments =
        _isEditMode ? List.of(existing?.attachments ?? const []) : const [];

    if (existing != null) {
      _selectedTier = existing.giverTier;
      _notesController.text = existing.notes ?? '';
      if (existing.giverId != null) {
        _selectedGiver = BansosGiverOptionEntity(
          id: existing.giverId!,
          code: existing.giverCode ?? '',
          name: existing.giverName,
          tier: existing.giverTier,
          region: widget.program.region,
        );
      } else {
        _manualMode = true;
        _manualGiverNameController.text = existing.giverName;
        _manualGiverCodeController.text = existing.giverCode ?? '';
      }
    } else {
      _selectedTier =
          _isOfficer ? BansosGiverTier.dpc : BansosGiverTier.linmas;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_isOfficer && _selectedTier != BansosGiverTier.other) {
        context.read<BansosBloc>().add(
          SearchBansosGiversEvent(isOfficer: true, tier: _selectedTier),
        );
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _giverSearchController.dispose();
    _manualGiverNameController.dispose();
    _manualGiverCodeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _totalAttachmentCount =>
      _existingAttachments.length + _newAttachmentPaths.length;

  int get _existingVideoCount =>
      _existingAttachments.where((a) => a.isVideo).length;

  int get _newVideoCount =>
      _newAttachmentPaths.where(FileSecurityUtils.isVideoPath).length;

  void _onGiverQueryChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<BansosBloc>().add(
        SearchBansosGiversEvent(
          isOfficer: _isOfficer,
          programId: widget.program.id,
          tier: _isOfficer ? _selectedTier : null,
          query: value,
        ),
      );
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = widget.program.startDate ?? DateTime(now.year - 1);
    final initial = _receivedDate.isAfter(now) ? now : _receivedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _receivedDate = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _addPhoto() async {
    if (_totalAttachmentCount >= BansosFormValidators.maxAttachments) {
      AppToast.showWarning(
        context,
        message: 'Maksimal ${BansosFormValidators.maxAttachments} lampiran.',
      );
      return;
    }
    final path = await CameraCaptureScreen.open(context);
    if (path != null && mounted) {
      setState(() {
        _newAttachmentPaths.add(path);
        _attachmentError = null;
      });
    }
  }

  Future<void> _addVideo() async {
    if (_totalAttachmentCount >= BansosFormValidators.maxAttachments) {
      AppToast.showWarning(
        context,
        message: 'Maksimal ${BansosFormValidators.maxAttachments} lampiran.',
      );
      return;
    }
    if (_existingVideoCount + _newVideoCount >= BansosFormValidators.maxVideos) {
      AppToast.showWarning(
        context,
        message: 'Maksimal ${BansosFormValidators.maxVideos} video per laporan.',
      );
      return;
    }
    final path = await CameraCaptureScreen.openVideo(context);
    if (path != null && mounted) {
      setState(() {
        _newAttachmentPaths.add(path);
        _attachmentError = null;
      });
    }
  }

  Future<(double?, double?)> _resolveBestEffortGps() async {
    if (WebDemoConfig.isEnabled) {
      return (
        DemoLocationProvider.defaultLatLng.latitude,
        DemoLocationProvider.defaultLatLng.longitude,
      );
    }
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 4),
        ),
      );
      return (pos.latitude, pos.longitude);
    } catch (_) {
      return (null, null);
    }
  }

  Future<void> _submit() async {
    final giverName = _manualMode || _selectedTier == BansosGiverTier.other
        ? _manualGiverNameController.text.trim()
        : (_selectedGiver?.name ?? _giverSearchController.text.trim());

    final giverErr = BansosFormValidators.validateGiver(
      isOfficer: _isOfficer,
      tier: _selectedTier,
      giverName: giverName,
    );
    final dateErr = BansosFormValidators.validateReceivedDate(
      _receivedDate,
      programStartDate: widget.program.startDate,
    );
    final attErr = BansosFormValidators.validateAttachments(
      existingCount: _existingAttachments.length,
      newPhotoCount: _newAttachmentPaths.length - _newVideoCount,
      existingVideoCount: _existingVideoCount,
      newVideoCount: _newVideoCount,
    );
    final formValid = _formKey.currentState?.validate() ?? true;

    setState(() {
      _giverError = giverErr;
      _dateError = dateErr;
      _attachmentError = attErr;
    });

    if (!formValid || giverErr != null || dateErr != null || attErr != null) {
      return;
    }

    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: _isEditMode
          ? 'Simpan Perubahan Laporan?'
          : 'Kirim Laporan Penerimaan?',
      message: 'Pastikan identitas pemberi dan bukti penerimaan sudah sesuai.',
      confirmText: 'Ya, Kirim',
      cancelText: 'Periksa Lagi',
    );
    if (!confirmed || !mounted) return;

    final (lat, lng) = await _resolveBestEffortGps();
    if (!mounted) return;

    final dateStr = DateFormat('yyyy-MM-dd').format(_receivedDate);
    final giverCode = _manualMode
        ? _manualGiverCodeController.text.trim()
        : _selectedGiver?.code;
    final giverId = _manualMode ? null : _selectedGiver?.id;
    final notes = _notesController.text.trim();

    if (_isEditMode) {
      context.read<BansosBloc>().add(
        UpdateBansosReceiptEvent(
          userId: _userId,
          programId: widget.program.id,
          receiptId: widget.existingReceipt!.id,
          newAttachmentPaths: List.of(_newAttachmentPaths),
          removedAttachmentIds: List.of(_removedAttachmentIds),
          receivedDate: dateStr,
          giverTier: _selectedTier,
          giverId: giverId,
          giverCode: giverCode?.isNotEmpty == true ? giverCode : null,
          giverName: giverName,
          notes: notes.isNotEmpty ? notes : null,
          latitude: lat,
          longitude: lng,
        ),
      );
    } else {
      context.read<BansosBloc>().add(
        SubmitBansosReceiptEvent(
          userId: _userId,
          programId: widget.program.id,
          programTitle: widget.program.title,
          attachmentPaths: List.of(_newAttachmentPaths),
          receivedDate: dateStr,
          giverTier: _selectedTier,
          giverId: giverId,
          giverCode: giverCode?.isNotEmpty == true ? giverCode : null,
          giverName: giverName,
          notes: notes.isNotEmpty ? notes : null,
          latitude: lat,
          longitude: lng,
        ),
      );
    }
  }

  String _resolveUrl(String raw) {
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('/')) {
      final base = Uri.tryParse(ApiConstants.baseUrl);
      if (base != null) return base.resolve(raw).toString();
    }
    return raw;
  }

  Map<String, String>? _authHeaders(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri == null || base == null || uri.host != base.host) return null;
    final auth = DioClient.instance.options.headers['Authorization'];
    return auth is String && auth.isNotEmpty ? {'Authorization': auth} : null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return BlocConsumer<BansosBloc, BansosState>(
      listenWhen: (prev, curr) =>
          prev.submitStatus != curr.submitStatus ||
          prev.fieldErrors != curr.fieldErrors,
      listener: (context, state) {
        if (state.submitStatus == BansosSubmitStatus.success ||
            state.submitStatus == BansosSubmitStatus.queuedOffline) {
          if (state.actionMessage != null) {
            AppToast.showSuccess(context, message: state.actionMessage!);
          }
          context.read<BansosBloc>().add(const ResetBansosSubmitStateEvent());
          Navigator.of(context).pop(true);
        } else if (state.submitStatus == BansosSubmitStatus.failure) {
          if (state.errorMessage != null) {
            AppToast.showError(context, message: state.errorMessage!);
          }
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.submitStatus == BansosSubmitStatus.submitting;
        final serverGiverErr = state.fieldErrors['giver_name']?.firstOrNull;
        final serverDateErr = state.fieldErrors['received_date']?.firstOrNull;
        final serverFileErr = state.fieldErrors['files']?.firstOrNull;
        final serverNoteErr = state.fieldErrors['notes']?.firstOrNull;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: _isEditMode
                ? 'Ubah Laporan Bansos'
                : 'Lapor Terima Bansos',
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: SafeArea(
              top: false,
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
                            strokeWidth: 2,
                            color: colors.onPrimary,
                          ),
                        )
                      : Text(
                          _isEditMode
                              ? 'Simpan Perubahan'
                              : 'Kirim Laporan Terima',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.primaryBorder),
                      ),
                      child: Text(
                        'Program: ${widget.program.title} · ${widget.program.region}',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: colors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_isOfficer)
                      _buildOfficerGiverSection(context, state, serverGiverErr)
                    else
                      _buildMemberGiverSection(context, state, serverGiverErr),
                    const SizedBox(height: 16),
                    _fieldLabel(context, 'Tanggal Terima', required: true),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: (_dateError ?? serverDateErr) != null
                                ? colors.error
                                : colors.borderStrong,
                          ),
                        ),
                        child: Row(
                          children: [
                            AkarSvgIcon(
                              AkarIconName.calendar,
                              size: 18,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                DateFormat('dd MMMM yyyy').format(_receivedDate),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if ((_dateError ?? serverDateErr) != null)
                      _errorText(context, _dateError ?? serverDateErr!),
                    const SizedBox(height: 16),
                    _fieldLabel(
                      context,
                      'Bukti Penerimaan (Maks 5 file, maks 1 video)',
                      required: true,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _addPhoto,
                              icon: AkarSvgIcon(
                                AkarIconName.camera,
                                size: 18,
                                color: colors.primaryDark,
                              ),
                              label: const Text('Ambil Foto'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.primaryDark,
                                backgroundColor: colors.surface,
                                side: BorderSide(color: colors.primaryBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _addVideo,
                              icon: AkarSvgIcon(
                                AkarIconName.video,
                                size: 18,
                                color: colors.textPrimary,
                              ),
                              label: const Text('Rekam Video'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.textPrimary,
                                backgroundColor: colors.surface,
                                side: BorderSide(color: colors.borderStrong),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_totalAttachmentCount == 0)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: (_attachmentError ?? serverFileErr) != null
                                ? colors.error
                                : colors.border,
                          ),
                        ),
                        child: Text(
                          'Belum ada lampiran. Ambil minimal 1 foto atau video dari kamera langsung.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ..._existingAttachments.map((att) {
                            final url = _resolveUrl(att.fileUrl);
                            return _AttachmentPreviewTile(
                              label: att.isVideo ? 'Video' : 'Foto',
                              imageWidget: !att.isVideo && url.isNotEmpty
                                  ? AppNetworkImage(
                                      imageUrl: url,
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                      httpHeaders: _authHeaders(url),
                                    )
                                  : null,
                              onRemove: () {
                                setState(() {
                                  _existingAttachments.remove(att);
                                  if (att.id != null) {
                                    _removedAttachmentIds.add(att.id!);
                                  }
                                });
                              },
                            );
                          }),
                          ..._newAttachmentPaths.map((path) {
                            final isVid = FileSecurityUtils.isVideoPath(path);
                            return _AttachmentPreviewTile(
                              label: isVid ? 'Video' : 'Foto',
                              imageWidget: !isVid
                                  ? AppLocalImage(
                                      path: path,
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              onRemove: () {
                                setState(() {
                                  _newAttachmentPaths.remove(path);
                                });
                              },
                            );
                          }),
                        ],
                      ),
                    const SizedBox(height: 4),
                    Text(
                      'Koordinat GPS & waktu terekam otomatis saat laporan dikirim.',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    if ((_attachmentError ?? serverFileErr) != null)
                      _errorText(
                        context,
                        _attachmentError ?? serverFileErr!,
                      ),
                    const SizedBox(height: 16),
                    _fieldLabel(context, 'Catatan Tambahan (Opsional)'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      maxLength: BansosFormValidators.maxNotesLength,
                      validator: BansosFormValidators.validateNotes,
                      decoration: InputDecoration(
                        hintText: 'Tulis keterangan kondisi bantuan yang diterima...',
                        filled: true,
                        fillColor: colors.surface,
                        errorText: serverNoteErr,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.borderStrong),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.borderStrong),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMemberGiverSection(
    BuildContext context,
    BansosState state,
    String? serverGiverErr,
  ) {
    final colors = context.appColors;
    final err = _giverError ?? serverGiverErr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _fieldLabel(
                context,
                'Pemberi Bansos (Anggota Linmas)',
                required: true,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _manualMode = !_manualMode;
                  _giverError = null;
                });
              },
              child: Text(
                _manualMode ? 'Cari ID KTA' : 'Input Manual',
                style: AppTextStyles.labelMedium.copyWith(
                  color: colors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (_manualMode) ...[
          TextFormField(
            controller: _manualGiverNameController,
            decoration: InputDecoration(
              hintText: 'Nama Anggota Linmas pemberi',
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onChanged: (_) => setState(() => _giverError = null),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _manualGiverCodeController,
            decoration: InputDecoration(
              hintText: 'ID KTA pemberi (opsional, mis. 000128)',
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ] else if (_selectedGiver != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.primaryBorder, width: 1.5),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.primaryLight,
                  child: Text(
                    _selectedGiver!.initials,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: colors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedGiver!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${_selectedGiver!.code} · ${_selectedGiver!.region}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedGiver = null),
                  child: Text(
                    'Ganti',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          TextFormField(
            controller: _giverSearchController,
            onChanged: _onGiverQueryChanged,
            decoration: InputDecoration(
              hintText: 'Cari ID KTA atau nama Linmas (min 3 huruf)...',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(14),
                child: AkarSvgIcon(
                  AkarIconName.search,
                  size: 18,
                  color: colors.textSecondary,
                ),
              ),
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          if (state.giverOptions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: state.giverOptions
                    .map(
                      (opt) => ListTile(
                        title: Text(opt.name),
                        subtitle: Text('${opt.code} · ${opt.region}'),
                        onTap: () {
                          setState(() {
                            _selectedGiver = opt;
                            _giverError = null;
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ],
        if (err != null) _errorText(context, err),
      ],
    );
  }

  Widget _buildOfficerGiverSection(
    BuildContext context,
    BansosState state,
    String? serverGiverErr,
  ) {
    final colors = context.appColors;
    final err = _giverError ?? serverGiverErr;
    final isOther = _selectedTier == BansosGiverTier.other;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel(context, 'Tingkatan Pemberi', required: true),
        const SizedBox(height: 8),
        DropdownButtonFormField<BansosGiverTier>(
          initialValue: _selectedTier,
          decoration: InputDecoration(
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          items: BansosGiverTier.officerTiers
              .map(
                (t) => DropdownMenuItem(
                  value: t,
                  child: Text(
                    t.dropdownLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _selectedTier = value;
              _selectedGiver = null;
              _manualMode = value == BansosGiverTier.other;
              _giverError = null;
            });
            if (value != BansosGiverTier.other) {
              context.read<BansosBloc>().add(
                SearchBansosGiversEvent(isOfficer: true, tier: value),
              );
            }
          },
        ),
        const SizedBox(height: 16),
        _fieldLabel(
          context,
          isOther ? 'Nama Pemberi (Lainnya)' : 'Unit atau Pengurus Pemberi',
          required: true,
        ),
        const SizedBox(height: 8),
        if (isOther || _manualMode) ...[
          TextFormField(
            controller: _manualGiverNameController,
            onChanged: (_) => setState(() => _giverError = null),
            decoration: InputDecoration(
              hintText: isOther
                  ? 'Tulis nama instansi atau perorangan pemberi'
                  : 'Ketik nama unit / pengurus ${_selectedTier.shortLabel}',
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ] else ...[
          DropdownButtonFormField<BansosGiverOptionEntity>(
            initialValue: state.giverOptions.contains(_selectedGiver)
                ? _selectedGiver
                : null,
            hint: const Text('Pilih unit / pengurus pemberi'),
            decoration: InputDecoration(
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: state.giverOptions
                .map(
                  (opt) => DropdownMenuItem(
                    value: opt,
                    child: Text(
                      opt.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (opt) {
              setState(() {
                _selectedGiver = opt;
                _giverError = null;
              });
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _manualMode = true),
              child: Text(
                'Unit belum terdaftar? Ketik manual',
                style: AppTextStyles.labelSmall.copyWith(
                  color: colors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
        if (err != null) _errorText(context, err),
      ],
    );
  }

  Widget _fieldLabel(
    BuildContext context,
    String text, {
    bool required = false,
  }) {
    final colors = context.appColors;
    return Row(
      children: [
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelLarge.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (required)
          Text(
            ' *',
            style: AppTextStyles.labelLarge.copyWith(
              color: colors.error,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }

  Widget _errorText(BuildContext context, String message) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        message,
        style: AppTextStyles.bodySmall.copyWith(color: colors.error),
      ),
    );
  }
}

class _AttachmentPreviewTile extends StatelessWidget {
  final String label;
  final Widget? imageWidget;
  final VoidCallback onRemove;

  const _AttachmentPreviewTile({
    required this.label,
    required this.imageWidget,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Stack(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          child: imageWidget ??
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: colors.errorSolid,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: AkarSvgIcon(
                AkarIconName.close,
                size: 12,
                color: colors.onErrorSolid,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
