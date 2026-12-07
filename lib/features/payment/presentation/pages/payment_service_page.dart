import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class PaymentServicePage extends StatefulWidget {
  final String serviceId;

  const PaymentServicePage({super.key, required this.serviceId});

  @override
  State<PaymentServicePage> createState() => _PaymentServicePageState();
}

class _PaymentServicePageState extends State<PaymentServicePage> {
  final TextEditingController _targetController = TextEditingController();
  final FocusNode _targetFocusNode = FocusNode();

  PaymentServiceConfig? _service;
  String? _selectedProvider;
  PaymentProductOption? _selectedOption;
  PaymentBillInquiry? _billInquiry;
  bool _isCheckingBill = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final config = findPaymentServiceById(widget.serviceId);
    _service = config;
    if (config != null && config.providers.isNotEmpty) {
      _selectedProvider = config.providers.first;
    }
  }

  @override
  void dispose() {
    _targetController.dispose();
    _targetFocusNode.dispose();
    super.dispose();
  }

  String get _cleanTarget => _targetController.text.trim();

  bool get _isTargetValid {
    final service = _service;
    if (service == null) return false;
    final len = _cleanTarget.length;
    return len >= service.minDigits && len <= service.maxDigits;
  }

  bool get _canProceed {
    final service = _service;
    if (service == null || !_isTargetValid) return false;
    if (service.flow == PaymentServiceFlow.postpaid) {
      return _billInquiry != null;
    }
    return _selectedOption != null;
  }

  int get _currentTotal {
    final service = _service;
    if (service == null) return 0;
    if (service.flow == PaymentServiceFlow.postpaid) {
      return _billInquiry?.total ?? 0;
    }
    return _selectedOption?.total ?? 0;
  }

  Future<void> _checkBill() async {
    final service = _service;
    if (service == null || _isCheckingBill) return;
    if (!_isTargetValid) {
      setState(() {
        _validationError =
            'Masukkan ${service.targetLabel.toLowerCase()} minimal ${service.minDigits} digit.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _validationError = null;
      _isCheckingBill = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;

    final inquiry = buildLocalBillInquiry(
      type: service.type,
      targetNumber: _cleanTarget,
      providerName: _selectedProvider,
    );
    setState(() {
      _billInquiry = inquiry;
      _isCheckingBill = false;
    });
  }

  void _proceedToConfirm() {
    final service = _service;
    if (service == null || !_canProceed) return;

    final PaymentCheckoutDraft draft;
    if (service.flow == PaymentServiceFlow.postpaid) {
      final bill = _billInquiry!;
      final providerTitle = _selectedProvider != null &&
              service.type != PaymentServiceType.bpjs
          ? '${service.label} $_selectedProvider'
          : service.label;
      draft = PaymentCheckoutDraft(
        service: service,
        targetNumber: _cleanTarget,
        productTitle: providerTitle,
        providerName: _selectedProvider,
        customerName: bill.customerName,
        period: bill.period,
        amount: bill.amount,
        adminFee: bill.adminFee,
      );
    } else {
      final option = _selectedOption!;
      String productTitle;
      String? providerName = _selectedProvider;
      if (service.type == PaymentServiceType.pulsa) {
        final op = detectIndonesianOperator(_cleanTarget);
        providerName = op;
        productTitle = 'Pulsa $op';
      } else if (service.type == PaymentServiceType.paketData) {
        final op = detectIndonesianOperator(_cleanTarget);
        providerName = op;
        productTitle = 'Paket Data $op (${option.title})';
      } else if (service.type == PaymentServiceType.eWallet) {
        productTitle = 'Top Up ${_selectedProvider ?? 'E-Wallet'}';
      } else {
        productTitle = '${service.label} ${option.title}';
      }

      draft = PaymentCheckoutDraft(
        service: service,
        targetNumber: _cleanTarget,
        productTitle: productTitle,
        providerName: providerName,
        amount: option.price,
        adminFee: option.adminFee,
      );
    }

    AppRouter.toPaymentConfirm(context, draft);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final service = _service;

    if (service == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: const AppPageBar(title: 'Layanan Pembayaran'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AkarSvgIcon(
                  AkarIconName.error,
                  style: AkarIconStyle.bulk,
                  size: 48,
                  color: colors.textHint,
                ),
                const SizedBox(height: 12),
                Text(
                  'Layanan tidak ditemukan',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Silakan pilih layanan yang tersedia pada halaman utama.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(160, 48),
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                  ),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final detectedOperator =
        (service.type == PaymentServiceType.pulsa ||
            service.type == PaymentServiceType.paketData) &&
        _cleanTarget.length >= 4
        ? detectIndonesianOperator(_cleanTarget)
        : null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppPageBar(title: service.label),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ServiceHeaderBanner(service: service),
                  const SizedBox(height: 16),
                  if (service.providers.isNotEmpty) ...[
                    _ProviderSelectorSection(
                      label: service.providerLabel ?? 'Pilih Penyedia',
                      providers: service.providers,
                      selectedProvider: _selectedProvider,
                      onSelect: (provider) {
                        setState(() {
                          _selectedProvider = provider;
                          _billInquiry = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  _TargetInputCard(
                    service: service,
                    controller: _targetController,
                    focusNode: _targetFocusNode,
                    errorText: _validationError,
                    detectedOperator: detectedOperator,
                    onChanged: (_) {
                      setState(() {
                        _validationError = null;
                        if (service.flow == PaymentServiceFlow.postpaid) {
                          _billInquiry = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  if (service.flow == PaymentServiceFlow.postpaid) ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isCheckingBill ? null : _checkBill,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: colors.primaryDark,
                          side: BorderSide(color: colors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: _isCheckingBill
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.primary,
                                ),
                              )
                            : AkarSvgIcon(
                                AkarIconName.search,
                                color: colors.primaryDark,
                                size: 20,
                              ),
                        label: Text(
                          _isCheckingBill ? 'Memeriksa...' : 'Cek Tagihan',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: colors.primaryDark,
                          ),
                        ),
                      ),
                    ),
                    if (_billInquiry != null) ...[
                      const SizedBox(height: 16),
                      _PostpaidBillDetailCard(
                        service: service,
                        targetNumber: _cleanTarget,
                        providerName: _selectedProvider,
                        inquiry: _billInquiry!,
                      ),
                    ],
                  ] else ...[
                    Text(
                      service.type == PaymentServiceType.paketData
                          ? 'Pilih Paket'
                          : 'Pilih Nominal',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _NominalOptionGrid(
                      options: service.options,
                      selectedCode: _selectedOption?.code,
                      onSelect: (option) {
                        FocusScope.of(context).unfocus();
                        setState(() => _selectedOption = option);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          _ServiceBottomActionBar(
            total: _currentTotal,
            enabled: _canProceed,
            onPressed: _proceedToConfirm,
          ),
        ],
      ),
    );
  }
}

class _ServiceHeaderBanner extends StatelessWidget {
  final PaymentServiceConfig service;

  const _ServiceHeaderBanner({required this.service});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final subtitle = service.flow == PaymentServiceFlow.postpaid
        ? 'Masukkan data pelanggan lalu cek rincian tagihan Anda.'
        : 'Masukkan tujuan dan pilih nominal yang diinginkan.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: service.badgeBackground(colors),
              borderRadius: BorderRadius.circular(12),
            ),
            child: AkarSvgIcon(
              service.icon,
              style: AkarIconStyle.bold,
              color: service.iconColor(colors),
              cutoutColor: service.badgeBackground(colors),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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
    );
  }
}

class _ProviderSelectorSection extends StatelessWidget {
  final String label;
  final List<String> providers;
  final String? selectedProvider;
  final ValueChanged<String> onSelect;

  const _ProviderSelectorSection({
    required this.label,
    required this.providers,
    required this.selectedProvider,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.titleMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: providers.map((provider) {
            final isSelected = provider == selectedProvider;
            return ChoiceChip(
              label: Text(
                provider,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isSelected ? colors.primaryDark : colors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => onSelect(provider),
              backgroundColor: colors.surface,
              selectedColor: colors.primaryLight,
              side: BorderSide(
                color: isSelected ? colors.primary : colors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _TargetInputCard extends StatelessWidget {
  final PaymentServiceConfig service;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? errorText;
  final String? detectedOperator;
  final ValueChanged<String> onChanged;

  const _TargetInputCard({
    required this.service,
    required this.controller,
    required this.focusNode,
    required this.errorText,
    required this.detectedOperator,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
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
                  service.targetLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (detectedOperator != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    detectedOperator!,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: colors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(service.maxDigits),
            ],
            onChanged: onChanged,
            style: AppTextStyles.bodyLarge.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: service.targetHint,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: colors.textHint,
              ),
              errorText: errorText,
              filled: true,
              fillColor: colors.surfaceVariant,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NominalOptionGrid extends StatelessWidget {
  final List<PaymentProductOption> options;
  final String? selectedCode;
  final ValueChanged<PaymentProductOption> onSelect;

  const _NominalOptionGrid({
    required this.options,
    required this.selectedCode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 86,
      ),
      itemBuilder: (context, index) {
        final option = options[index];
        final isSelected = option.code == selectedCode;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onSelect(option),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? colors.primaryLight : colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? colors.primary : colors.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    option.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? colors.primaryDark
                          : colors.textPrimary,
                    ),
                  ),
                  if (option.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      option.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(option.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PostpaidBillDetailCard extends StatelessWidget {
  final PaymentServiceConfig service;
  final String targetNumber;
  final String? providerName;
  final PaymentBillInquiry inquiry;

  const _PostpaidBillDetailCard({
    required this.service,
    required this.targetNumber,
    required this.providerName,
    required this.inquiry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AkarSvgIcon(
                AkarIconName.checkCircle,
                size: 18,
                color: colors.success,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tagihan Ditemukan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _BillRow(label: 'Nama Pelanggan', value: inquiry.customerName),
          _BillRow(label: 'Nomor Tujuan', value: targetNumber),
          if (providerName != null && service.type != PaymentServiceType.bpjs)
            _BillRow(label: 'Penyedia', value: providerName!),
          _BillRow(label: 'Periode', value: inquiry.period),
          _BillRow(label: 'Tagihan', value: formatRupiah(inquiry.amount)),
          _BillRow(label: 'Biaya Admin', value: formatRupiah(inquiry.adminFee)),
          Divider(height: 20, color: colors.divider),
          _BillRow(
            label: 'Total Tagihan',
            value: formatRupiah(inquiry.total),
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _BillRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: isTotal ? 13 : 12,
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
                color: isTotal ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: isTotal ? 14 : 12,
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
                color: isTotal ? colors.primaryDark : colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceBottomActionBar extends StatelessWidget {
  final int total;
  final bool enabled;
  final VoidCallback onPressed;

  const _ServiceBottomActionBar({
    required this.total,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Pembayaran',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      total > 0 ? formatRupiah(total) : 'Rp 0',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: enabled ? onPressed : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(140, 48),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor: colors.surfaceElevated,
                  disabledForegroundColor: colors.textDisabled,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Lanjutkan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
