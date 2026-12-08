import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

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
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/core/constants/bank_sampah_constants.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_location_entity.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_report_entity.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/widgets/bank_sampah_search_sheet.dart';

class AddBankSampahReportScreen extends StatefulWidget {
  final BankSampahReportEntity? initialReport;

  const AddBankSampahReportScreen({super.key, this.initialReport});

  @override
  State<AddBankSampahReportScreen> createState() =>
      _AddBankSampahReportScreenState();
}

class _AddBankSampahReportScreenState extends State<AddBankSampahReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  BankSampahLocationEntity? _selectedLocation;
  String _selectedJenisSampah = BankSampahConstants.jenisSampahList.first;
  final TextEditingController _beratController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  double _calculatedNilai = 0.0;
  File? _selectedPhoto;
  DateTime _selectedDate = DateTime.now();

  bool get _isEditMode => widget.initialReport != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialReport;
    if (initial != null) {
      if (initial.bankSampahId.isNotEmpty) {
        _selectedLocation = BankSampahLocationEntity(
          id: initial.bankSampahId,
          nama: initial.bankSampahNama,
          alamat: initial.bankSampahRegion,
        );
      }
      final trimmedJenis = initial.jenisSampah.trim();
      if (trimmedJenis.isNotEmpty) {
        final matchedJenis = BankSampahConstants.jenisSampahList.firstWhere(
          (j) => j.toLowerCase() == trimmedJenis.toLowerCase(),
          orElse: () => trimmedJenis,
        );
        _selectedJenisSampah = matchedJenis;
      }
      if (initial.beratKg > 0) {
        _beratController.text = initial.beratKg.truncateToDouble() == initial.beratKg
            ? initial.beratKg.toStringAsFixed(0)
            : initial.beratKg.toString();
        _calculatedNilai = initial.beratKg * BankSampahConstants.hargaPerKg;
      }
      _catatanController.text = initial.catatan;
      _selectedDate = initial.createdAt;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final bloc = context.read<BankSampahBloc>();
      bloc.add(const UpdateBankSampahUserLocationEvent(silent: true));
      if (!mounted || bloc.listLocations.isEmpty) return;
      _syncSelectedLocationFromList(bloc);
    });
  }

  void _syncSelectedLocationFromList(BankSampahBloc bloc) {
    if (bloc.listLocations.isEmpty) return;
    if (_isEditMode) {
      final targetId = widget.initialReport!.bankSampahId;
      final matched = bloc.listLocations
          .cast<BankSampahLocationEntity?>()
          .firstWhere((l) => l?.id == targetId, orElse: () => null);
      if (matched != null && matched != _selectedLocation) {
        setState(() {
          _selectedLocation = matched;
        });
      }
      return;
    }
    if (_selectedLocation == null) {
      final validLocs = bloc.listLocations
          .where((l) => int.tryParse(l.id) != null)
          .toList();
      setState(() {
        _selectedLocation =
            bloc.nearestLocation != null &&
                int.tryParse(bloc.nearestLocation!.id) != null
            ? bloc.nearestLocation
            : (validLocs.isNotEmpty
                  ? validLocs.first
                  : bloc.listLocations.first);
      });
    }
  }

  @override
  void dispose() {
    _beratController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _onBeratChanged(String val) {
    final parsed = double.tryParse(val.replaceAll(',', '.')) ?? 0.0;
    setState(() {
      _calculatedNilai = parsed * BankSampahConstants.hargaPerKg;
    });
  }

  void _addBeratPreset(double add) {
    final current =
        double.tryParse(_beratController.text.replaceAll(',', '.')) ?? 0.0;
    final newTotal = (current + add).clamp(0.0, 9999.0);
    _beratController.text = newTotal.toStringAsFixed(
      newTotal.truncateToDouble() == newTotal ? 0 : 1,
    );
    _onBeratChanged(_beratController.text);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _selectedPhoto = File(picked.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, message: 'Gagal mengambil gambar: $e');
    }
  }

  Future<void> _showImageSourceDialog() async {
    if (WebDemoConfig.isEnabled) {
      final path = await DemoMediaPickerSheet.show(
        context,
        kind: WebDemoMediaKind.general,
      );
      if (!mounted || path == null || path.trim().isEmpty) return;
      setState(() {
        _selectedPhoto = File(path);
      });
      return;
    }
    final outerColors = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: outerColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final colors = ctx.appColors;
        return Material(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.borderStrong,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pilih Sumber Foto',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AkarSvgIcon(
                        AkarIconName.camera,
                        color: colors.primary,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'Kamera',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Ambil foto sampah langsung',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.info.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AkarSvgIcon(
                        AkarIconName.gallery,
                        color: colors.info,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'Galeri',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Pilih dari file foto tersimpan',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _submitReport() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedLocation == null) {
      AppToast.showError(
        context,
        message: 'Silakan pilih Bank Sampah terlebih dahulu.',
      );
      return;
    }

    final bankIdInt = int.tryParse(_selectedLocation!.id);
    if (bankIdInt == null || bankIdInt <= 0) {
      AppToast.showError(
        context,
        message: 'Lokasi Bank Sampah tidak valid. Silakan pilih unit Bank Sampah yang terdaftar.',
      );
      return;
    }

    final parsedBerat =
        double.tryParse(_beratController.text.replaceAll(',', '.')) ?? 0.0;
    if (parsedBerat <= 0) {
      AppToast.showError(
        context,
        message: 'Berat sampah harus lebih dari 0 kg.',
      );
      return;
    }

    final authState = context.read<AuthBloc>().state;
    final petugasNama = authState.user?.name ?? 'Petugas Aslinmas';
    final bloc = context.read<BankSampahBloc>();

    if (_isEditMode) {
      bloc.add(
        UpdateBankSampahReportEvent(
          widget.initialReport!.copyWith(
            bankSampahId: _selectedLocation!.id,
            bankSampahNama: _selectedLocation!.nama,
            bankSampahRegion: _selectedLocation!.kelurahan,
            jenisSampah: _selectedJenisSampah,
            beratKg: parsedBerat,
            nilaiRupiah: _calculatedNilai,
            fotoPath: _selectedPhoto?.path,
            catatan: _catatanController.text.trim(),
            petugasNama: petugasNama,
            createdAt: _selectedDate,
          ),
        ),
      );
      return;
    }

    bloc.add(
      CreateBankSampahReportEvent(
        BankSampahReportEntity(
          id: '',
          bankSampahId: _selectedLocation!.id,
          bankSampahNama: _selectedLocation!.nama,
          jenisSampah: _selectedJenisSampah,
          beratKg: parsedBerat,
          nilaiRupiah: _calculatedNilai,
          fotoPath: _selectedPhoto?.path,
          catatan: _catatanController.text.trim(),
          petugasNama: petugasNama,
          createdAt: _selectedDate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return BlocConsumer<BankSampahBloc, BankSampahState>(
      listener: (context, state) {
        final bloc = context.read<BankSampahBloc>();
        if (bloc.listLocations.isNotEmpty) {
          _syncSelectedLocationFromList(bloc);
        }

        if (state is BankSampahActionSuccess) {
          final parsedBerat =
              double.tryParse(_beratController.text.replaceAll(',', '.')) ??
              0.0;
          final actionVerb = _isEditMode ? 'diperbarui' : 'ditambahkan';
          AppToast.showSuccess(
            context,
            message:
                'Laporan Bank Sampah ($_selectedJenisSampah - ${parsedBerat}kg) berhasil $actionVerb!',
          );
          if (GoRouter.maybeOf(context)?.canPop() ?? false) {
            context.pop();
          }
        } else if (state is BankSampahActionFailure) {
          AppToast.showError(context, message: state.message);
        }
      },
      builder: (context, state) {
        final colors = context.appColors;
        final heroText = colors.isDark ? colors.textPrimary : colors.onPrimary;
        const photoActionBg = Color(0x8A000000); // media-overlay
        const photoActionFg = Color(0xFFFFFFFF); // media-overlay
        const photoDeleteFg = Color(0xFFEF4444); // media-overlay
        final isSubmitting = state is BankSampahActionLoading;
        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: _isEditMode
                ? 'Ubah Laporan Sampah'
                : 'Tambah Laporan Sampah',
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
                onPressed: isSubmitting ? null : _submitReport,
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
                        _isEditMode ? 'Simpan Perubahan' : 'Simpan Laporan',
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
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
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
                              'Catat hasil penimbangan sampah. Nilai konversi dihitung otomatis Rp 5.000 / kg.',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.primaryDark,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildSectionHeader('Pilih Bank Sampah', isRequired: true),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final selected = await BankSampahSearchSheet.show(
                          context,
                          initialSelected: _selectedLocation,
                        );
                        if (!mounted) return;
                        if (selected != null) {
                          setState(() {
                            _selectedLocation = selected;
                          });
                        }
                      },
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
                          border: Border.all(color: colors.borderStrong),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _selectedLocation != null
                                    ? colors.primaryLight
                                    : colors.surfaceVariant,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: AkarSvgIcon(
                                AkarIconName.delete,
                                color: _selectedLocation != null
                                    ? colors.primary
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
                                                _selectedLocation!.nama,
                                                style: AppTextStyles.bodyMedium
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: colors.textPrimary,
                                                    ),
                                              ),
                                            ),
                                            if (_selectedLocation!
                                                .formattedDistance
                                                .isNotEmpty) ...[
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
                                                    color: colors.info
                                                        .withValues(alpha: 0.3),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    AkarSvgIcon(
                                                      AkarIconName.navigation,
                                                      size: 11,
                                                      color: colors.info,
                                                    ),
                                                    const SizedBox(width: 3),
                                                    Text(
                                                      _selectedLocation!
                                                          .formattedDistance,
                                                      style: TextStyle(
                                                        color: colors.info,
                                                        fontSize: 10,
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
                                        const SizedBox(height: 2),
                                        Text(
                                          _selectedLocation!.alamat,
                                          style: AppTextStyles.caption.copyWith(
                                            color: colors.textSecondary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'Cari atau pilih Bank Sampah...',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: colors.textHint,
                                      ),
                                    ),
                            ),
                            AkarSvgIcon(
                              AkarIconName.search,
                              color: colors.textSecondary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildSectionHeader('Jenis Sampah', isRequired: true),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.borderStrong),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedJenisSampah,
                          isExpanded: true,
                          dropdownColor: colors.surface,
                          icon: AkarSvgIcon(
                            AkarIconName.chevronDown,
                            color: colors.textSecondary,
                            size: 24,
                          ),
                          items: <String>[
                            ...BankSampahConstants.jenisSampahList,
                            if (!BankSampahConstants.jenisSampahList.contains(
                              _selectedJenisSampah,
                            ))
                              _selectedJenisSampah,
                          ].map((jenis) {
                            return DropdownMenuItem<String>(
                              value: jenis,
                              child: Row(
                                children: [
                                  _getJenisIconWidget(jenis),
                                  const SizedBox(width: 10),
                                  Text(
                                    jenis,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedJenisSampah = val;
                              });
                            }
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildSectionHeader('Tanggal Penyetoran', isRequired: true),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(
                            const Duration(days: 30),
                          ),
                        );
                        if (!mounted) return;
                        if (picked != null) {
                          setState(() {
                            _selectedDate = picked;
                          });
                        }
                      },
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
                          border: Border.all(color: colors.borderStrong),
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

                    const SizedBox(height: 20),

                    _buildSectionHeader('Berat Sampah (kg)', isRequired: true),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _beratController,
                      onTapOutside: (event) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+[\.,]?\d{0,2}'),
                        ),
                      ],
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                      onChanged: _onBeratChanged,
                      decoration: InputDecoration(
                        hintText: '0.0',
                        hintStyle: AppTextStyles.headlineSmall.copyWith(
                          color: colors.textHint,
                        ),
                        filled: true,
                        fillColor: colors.surface,
                        suffixText: 'kg',
                        suffixStyle: AppTextStyles.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.primary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.borderStrong),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.borderStrong),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: colors.primary,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Berat sampah wajib diisi';
                        }
                        final d = double.tryParse(val.replaceAll(',', '.'));
                        if (d == null || d <= 0) {
                          return 'Masukkan angka berat yang valid (> 0)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildPresetChip('+1 kg', () => _addBeratPreset(1.0)),
                        _buildPresetChip('+5 kg', () => _addBeratPreset(5.0)),
                        _buildPresetChip('+10 kg', () => _addBeratPreset(10.0)),
                        _buildPresetChip('+25 kg', () => _addBeratPreset(25.0)),
                      ],
                    ),

                    const SizedBox(height: 20),

                    _buildSectionHeader('Nilai Sampah (Otomatis)'),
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
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: heroText.withValues(alpha: 0.85),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    currencyFormatter.format(_calculatedNilai),
                                    style: AppTextStyles.headlineMedium
                                        .copyWith(
                                          color: heroText,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: heroText.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Rp 5.000 / kg',
                              style: AppTextStyles.caption.copyWith(
                                color: heroText,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildSectionHeader('Foto Sampah (Opsional)'),
                    const SizedBox(height: 8),
                    ..._buildPhotoSection(
                      colors: colors,
                      photoActionBg: photoActionBg,
                      photoActionFg: photoActionFg,
                      photoDeleteFg: photoDeleteFg,
                    ),

                    const SizedBox(height: 20),

                    _buildSectionHeader('Catatan (Opsional)'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _catatanController,
                      onTapOutside: (event) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      maxLines: 3,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Sampah botol air mineral bersih hasil pilah warga RT 03...',
                        hintStyle: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textHint,
                        ),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.borderStrong),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.borderStrong),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: colors.primary,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildPhotoSection({
    required AppColorScheme colors,
    required Color photoActionBg,
    required Color photoActionFg,
    required Color photoDeleteFg,
  }) {
    final initial = widget.initialReport;
    final existingLocalPath = initial?.fotoPath;
    final hasExistingLocal =
        existingLocalPath != null &&
        existingLocalPath.isNotEmpty &&
        AppLocalImage.canDisplay(existingLocalPath);
    final existingUrl = initial?.displayPhotoUrl ?? initial?.fotoUrl;
    final hasExistingUrl = existingUrl != null && existingUrl.isNotEmpty;

    if (_selectedPhoto != null) {
      return [
        Stack(
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.borderStrong),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AppLocalImage(
                  path: _selectedPhoto!.path,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: photoActionBg,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: AkarSvgIcon(
                        AkarIconName.refresh,
                        color: photoActionFg,
                        size: 20,
                      ),
                      tooltip: 'Ganti Foto',
                      onPressed: _showImageSourceDialog,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: photoActionBg,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: AkarSvgIcon(
                        AkarIconName.delete,
                        color: photoDeleteFg,
                        size: 20,
                      ),
                      tooltip: 'Hapus Foto',
                      onPressed: () {
                        setState(() {
                          _selectedPhoto = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ];
    }

    if (hasExistingLocal || hasExistingUrl) {
      return [
        Stack(
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.borderStrong),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: hasExistingLocal
                    ? AppLocalImage(
                        path: existingLocalPath,
                        fit: BoxFit.cover,
                      )
                    : AppNetworkImage(
                        imageUrl: existingUrl!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorIcon: AkarIconName.brokenImage,
                      ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: photoActionBg,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: AkarSvgIcon(
                    AkarIconName.refresh,
                    color: photoActionFg,
                    size: 20,
                  ),
                  tooltip: 'Ganti Foto',
                  onPressed: _showImageSourceDialog,
                ),
              ),
            ),
          ],
        ),
      ];
    }

    return [
      InkWell(
        onTap: _showImageSourceDialog,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          height: 130,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.borderStrong,
              style: BorderStyle.solid,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: AkarSvgIcon(
                  AkarIconName.camera,
                  color: colors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ambil Foto / Pilih dari Galeri',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Kamera atau Galeri (Opsional)',
                style: AppTextStyles.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildPresetChip(String label, VoidCallback onTap) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: colors.primaryLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: colors.primaryDark,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title, {
    String? helperText,
    bool isRequired = false,
  }) {
    final colors = context.appColors;
    final hasAsterisk = isRequired || title.contains('*');
    final cleanTitle = title.replaceAll('*', '').trimRight();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: cleanTitle,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
            children: [
              if (hasAsterisk)
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: colors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        if (helperText != null && helperText.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            helperText,
            style: AppTextStyles.caption.copyWith(
              color: colors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }

  Widget _getJenisIconWidget(String jenis) {
    final colors = context.appColors;
    AkarIconName icon;
    Color color;
    switch (jenis.toLowerCase()) {
      case 'organik':
        icon = AkarIconName.sprout;
        color = colors.primary;
        break;
      case 'anorganik':
        icon = AkarIconName.delete;
        color = colors.info;
        break;
      case 'botol plastik':
        icon = AkarIconName.bottle;
        color = colors.info;
        break;
      case 'kardus':
        icon = AkarIconName.box;
        color = colors.warning;
        break;
      case 'kertas':
        icon = AkarIconName.newspaper;
        color = colors.indigo;
        break;
      case 'plastik kemasan':
        icon = AkarIconName.shoppingBag;
        color = colors.error;
        break;
      case 'campuran kering':
      default:
        icon = AkarIconName.delete;
        color = colors.success;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: AkarSvgIcon(icon, color: color, size: 16),
    );
  }
}
