import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:akar/features/payment/presentation/state/payment_mock_store.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PaymentConfirmPage extends StatefulWidget {
  final PaymentCheckoutDraft? draft;

  const PaymentConfirmPage({super.key, required this.draft});

  @override
  State<PaymentConfirmPage> createState() => _PaymentConfirmPageState();
}

class _PaymentConfirmPageState extends State<PaymentConfirmPage> {
  PaymentMethodOption _selectedMethod = kPaymentMethods.first;
  bool _isSubmitting = false;

  Future<void> _submitPayment() async {
    final draft = widget.draft;
    if (draft == null || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;

    final transaction = PaymentMockStore.instance.recordCompletedCheckout(
      draft: draft,
      method: _selectedMethod,
    );
    context.pushReplacementNamed(
      AppRouter.paymentReceipt,
      extra: transaction,
      queryParameters: const {'source': 'checkout'},
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final draft = widget.draft;

    if (draft == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: const AppPageBar(title: 'Konfirmasi Pembayaran'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AkarSvgIcon(
                  AkarIconName.receipt,
                  style: AkarIconStyle.bulk,
                  size: 48,
                  color: colors.textHint,
                ),
                const SizedBox(height: 12),
                Text(
                  'Data pesanan tidak tersedia',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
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

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Konfirmasi Pembayaran'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _OrderSummaryCard(draft: draft),
                  const SizedBox(height: 16),
                  _CostBreakdownCard(draft: draft),
                  const SizedBox(height: 20),
                  Text(
                    'Metode Pembayaran',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (int i = 0; i < kPaymentMethods.length; i++) ...[
                    _PaymentMethodTile(
                      method: kPaymentMethods[i],
                      isSelected: _selectedMethod.type == kPaymentMethods[i].type,
                      onTap: () =>
                          setState(() => _selectedMethod = kPaymentMethods[i]),
                    ),
                    if (i < kPaymentMethods.length - 1)
                      const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Total Bayar',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatRupiah(draft.total),
                          style: AppTextStyles.titleLarge.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitPayment,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isSubmitting
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.onPrimary,
                                ),
                              )
                            : const Text('Bayar Sekarang'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final PaymentCheckoutDraft draft;

  const _OrderSummaryCard({required this.draft});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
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
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: draft.service.badgeBackground(colors),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AkarSvgIcon(
                  draft.service.icon,
                  style: AkarIconStyle.bold,
                  color: draft.service.iconColor(colors),
                  cutoutColor: draft.service.badgeBackground(colors),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      draft.productTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      draft.targetNumber,
                      maxLines: 1,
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
          if (draft.customerName != null ||
              draft.providerName != null ||
              draft.period != null) ...[
            Divider(height: 22, color: colors.divider),
            if (draft.customerName != null)
              _SummaryRow(label: 'Pelanggan', value: draft.customerName!),
            if (draft.providerName != null)
              _SummaryRow(label: 'Penyedia', value: draft.providerName!),
            if (draft.period != null)
              _SummaryRow(label: 'Periode', value: draft.period!),
          ],
        ],
      ),
    );
  }
}

class _CostBreakdownCard extends StatelessWidget {
  final PaymentCheckoutDraft draft;

  const _CostBreakdownCard({required this.draft});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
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
            'Rincian Pembayaran',
            style: AppTextStyles.titleMedium.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          _SummaryRow(label: 'Harga / Tagihan', value: formatRupiah(draft.amount)),
          _SummaryRow(
            label: 'Biaya Admin',
            value: draft.adminFee == 0 ? 'Gratis' : formatRupiah(draft.adminFee),
          ),
          Divider(height: 20, color: colors.divider),
          _SummaryRow(
            label: 'Total Pembayaran',
            value: formatRupiah(draft.total),
            isBold: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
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
                fontSize: isBold ? 13 : 12,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
                color: isBold ? colors.textPrimary : colors.textSecondary,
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
                fontSize: isBold ? 14 : 12,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                color: isBold ? colors.primaryDark : colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final PaymentMethodOption method;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? colors.primaryLight : colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? colors.primary : colors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.surface
                      : colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AkarSvgIcon(
                  method.icon,
                  color: isSelected ? colors.primary : colors.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: isSelected ? colors.primary : colors.textHint,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
