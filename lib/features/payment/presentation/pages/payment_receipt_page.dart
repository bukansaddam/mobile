import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:material_ui/material_ui.dart';

class PaymentReceiptPage extends StatelessWidget {
  final PaymentTransaction? transaction;
  final bool fromCheckout;

  const PaymentReceiptPage({
    super.key,
    required this.transaction,
    this.fromCheckout = false,
  });

  void _handleFinish(BuildContext context) {
    final navigator = Navigator.of(context);
    if (fromCheckout && navigator.canPop()) {
      navigator.pop();
      if (navigator.canPop()) {
        navigator.pop();
      }
      return;
    }
    navigator.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tx = transaction;

    if (tx == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: const AppPageBar(title: 'Detail Transaksi'),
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
                  'Detail transaksi tidak ditemukan',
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

    final service = paymentServiceByType(tx.serviceType);
    final statusPalette = _statusPalette(tx.status, colors);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Detail Transaksi'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: statusPalette.background,
                        shape: BoxShape.circle,
                      ),
                      child: AkarSvgIcon(
                        statusPalette.icon,
                        style: AkarIconStyle.bold,
                        color: statusPalette.foreground,
                        cutoutColor: statusPalette.background,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      statusPalette.headline,
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatPaymentTimestamp(tx.createdAt),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      formatRupiah(tx.total),
                      style: AppTextStyles.headlineMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusPalette.background,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        paymentStatusLabel(tx.status),
                        style: AppTextStyles.labelSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: statusPalette.foreground,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Divider(height: 28, color: colors.divider),
                    _ReceiptRow(label: 'ID Transaksi', value: tx.id),
                    _ReceiptRow(label: 'Nomor Referensi', value: tx.referenceNo),
                    _ReceiptRow(label: 'Kategori', value: service.label),
                    _ReceiptRow(label: 'Layanan', value: tx.title),
                    _ReceiptRow(label: 'Tujuan / ID', value: tx.targetNumber),
                    if (tx.customerName != null)
                      _ReceiptRow(label: 'Pelanggan', value: tx.customerName!),
                    if (tx.providerName != null)
                      _ReceiptRow(label: 'Penyedia', value: tx.providerName!),
                    if (tx.period != null)
                      _ReceiptRow(label: 'Periode', value: tx.period!),
                    _ReceiptRow(
                      label: 'Metode Bayar',
                      value: tx.paymentMethodLabel,
                    ),
                    Divider(height: 24, color: colors.divider),
                    _ReceiptRow(
                      label: 'Nominal',
                      value: formatRupiah(tx.amount),
                    ),
                    _ReceiptRow(
                      label: 'Biaya Admin',
                      value: tx.adminFee == 0
                          ? 'Gratis'
                          : formatRupiah(tx.adminFee),
                    ),
                    _ReceiptRow(
                      label: 'Total Pembayaran',
                      value: formatRupiah(tx.total),
                      isTotal: true,
                    ),
                  ],
                ),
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
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => AppRouter.toHome(context),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: colors.textPrimary,
                          side: BorderSide(color: colors.borderStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Ke Beranda'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _handleFinish(context),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Selesai'),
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

  ({Color background, Color foreground, AkarIconName icon, String headline})
  _statusPalette(PaymentTransactionStatus status, AppColorScheme colors) {
    switch (status) {
      case PaymentTransactionStatus.sukses:
        return (
          background: colors.successLight,
          foreground: colors.success,
          icon: AkarIconName.check,
          headline: 'Transaksi Berhasil',
        );
      case PaymentTransactionStatus.diproses:
        return (
          background: colors.warningLight,
          foreground: colors.warningDark,
          icon: AkarIconName.clock,
          headline: 'Transaksi Diproses',
        );
      case PaymentTransactionStatus.gagal:
        return (
          background: colors.errorLight,
          foreground: colors.error,
          icon: AkarIconName.close,
          headline: 'Transaksi Gagal',
        );
    }
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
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
