import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum PaymentServiceType {
  pulsa,
  paketData,
  tokenPln,
  bpjs,
  tagihanPln,
  pdam,
  eWallet,
  multifinance,
}

enum PaymentServiceFlow { prepaid, eWallet, postpaid }

enum PaymentTransactionStatus { sukses, diproses, gagal }

enum PaymentMethodType { qris, virtualAccount, eWallet }

@immutable
class PaymentProductOption {
  final String code;
  final String title;
  final String? subtitle;
  final int price;
  final int adminFee;

  const PaymentProductOption({
    required this.code,
    required this.title,
    this.subtitle,
    required this.price,
    this.adminFee = 1500,
  });

  int get total => price + adminFee;
}

@immutable
class PaymentBillInquiry {
  final String customerName;
  final String period;
  final int amount;
  final int adminFee;

  const PaymentBillInquiry({
    required this.customerName,
    required this.period,
    required this.amount,
    required this.adminFee,
  });

  int get total => amount + adminFee;
}

@immutable
class PaymentServiceConfig {
  final PaymentServiceType type;
  final String id;
  final String label;
  final PaymentServiceFlow flow;
  final IconData icon;
  final String targetLabel;
  final String targetHint;
  final int minDigits;
  final int maxDigits;
  final String? providerLabel;
  final List<String> providers;
  final List<PaymentProductOption> options;

  const PaymentServiceConfig({
    required this.type,
    required this.id,
    required this.label,
    required this.flow,
    required this.icon,
    required this.targetLabel,
    required this.targetHint,
    required this.minDigits,
    required this.maxDigits,
    this.providerLabel,
    this.providers = const [],
    this.options = const [],
  });

  Color iconColor(AppColorScheme colors) {
    switch (type) {
      case PaymentServiceType.pulsa:
        return colors.info;
      case PaymentServiceType.paketData:
        return colors.success;
      case PaymentServiceType.tokenPln:
        return colors.warning;
      case PaymentServiceType.bpjs:
        return colors.error;
      case PaymentServiceType.tagihanPln:
        return colors.orange;
      case PaymentServiceType.pdam:
        return colors.emerald;
      case PaymentServiceType.eWallet:
        return colors.indigo;
      case PaymentServiceType.multifinance:
        return colors.primary;
    }
  }

  Color badgeBackground(AppColorScheme colors) {
    switch (type) {
      case PaymentServiceType.pulsa:
        return colors.infoLight;
      case PaymentServiceType.paketData:
        return colors.successLight;
      case PaymentServiceType.tokenPln:
        return colors.warningLight;
      case PaymentServiceType.bpjs:
        return colors.errorLight;
      case PaymentServiceType.tagihanPln:
        return colors.orangeLight;
      case PaymentServiceType.pdam:
        return colors.primaryLight;
      case PaymentServiceType.eWallet:
        return colors.indigoLight;
      case PaymentServiceType.multifinance:
        return colors.primaryLight;
    }
  }
}

@immutable
class PaymentCheckoutDraft {
  final PaymentServiceConfig service;
  final String targetNumber;
  final String productTitle;
  final String? providerName;
  final String? customerName;
  final String? period;
  final int amount;
  final int adminFee;

  const PaymentCheckoutDraft({
    required this.service,
    required this.targetNumber,
    required this.productTitle,
    this.providerName,
    this.customerName,
    this.period,
    required this.amount,
    required this.adminFee,
  });

  int get total => amount + adminFee;
}

@immutable
class PaymentMethodOption {
  final PaymentMethodType type;
  final String title;
  final String subtitle;
  final IconData icon;

  const PaymentMethodOption({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

@immutable
class PaymentTransaction {
  final String id;
  final String referenceNo;
  final PaymentServiceType serviceType;
  final String title;
  final String targetNumber;
  final String? providerName;
  final String? customerName;
  final String? period;
  final String paymentMethodLabel;
  final int amount;
  final int adminFee;
  final PaymentTransactionStatus status;
  final DateTime createdAt;

  const PaymentTransaction({
    required this.id,
    required this.referenceNo,
    required this.serviceType,
    required this.title,
    required this.targetNumber,
    this.providerName,
    this.customerName,
    this.period,
    required this.paymentMethodLabel,
    required this.amount,
    required this.adminFee,
    required this.status,
    required this.createdAt,
  });

  int get total => amount + adminFee;
}

const List<PaymentServiceConfig> kPaymentServices = [
  PaymentServiceConfig(
    type: PaymentServiceType.pulsa,
    id: 'pulsa',
    label: 'Pulsa',
    flow: PaymentServiceFlow.prepaid,
    icon: Icons.smartphone_rounded,
    targetLabel: 'Nomor HP',
    targetHint: 'Contoh: 081234567890',
    minDigits: 10,
    maxDigits: 14,
    options: [
      PaymentProductOption(
        code: 'PULSA-5',
        title: 'Pulsa 5.000',
        subtitle: 'Masa aktif 7 hari',
        price: 6500,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'PULSA-10',
        title: 'Pulsa 10.000',
        subtitle: 'Masa aktif 15 hari',
        price: 11500,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'PULSA-15',
        title: 'Pulsa 15.000',
        subtitle: 'Masa aktif 20 hari',
        price: 15000,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'PULSA-25',
        title: 'Pulsa 25.000',
        subtitle: 'Masa aktif 30 hari',
        price: 26000,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'PULSA-50',
        title: 'Pulsa 50.000',
        subtitle: 'Masa aktif 45 hari',
        price: 51000,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'PULSA-100',
        title: 'Pulsa 100.000',
        subtitle: 'Masa aktif 60 hari',
        price: 100500,
        adminFee: 0,
      ),
    ],
  ),
  PaymentServiceConfig(
    type: PaymentServiceType.paketData,
    id: 'paket-data',
    label: 'Paket Data',
    flow: PaymentServiceFlow.prepaid,
    icon: Icons.wifi_rounded,
    targetLabel: 'Nomor HP',
    targetHint: 'Contoh: 081234567890',
    minDigits: 10,
    maxDigits: 14,
    options: [
      PaymentProductOption(
        code: 'DATA-3GB',
        title: 'Kuota 3 GB',
        subtitle: 'Masa aktif 7 hari',
        price: 15000,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'DATA-7GB',
        title: 'Kuota 7 GB',
        subtitle: 'Masa aktif 30 hari',
        price: 28000,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'DATA-15GB',
        title: 'Kuota 15 GB',
        subtitle: 'Masa aktif 30 hari',
        price: 50000,
        adminFee: 0,
      ),
      PaymentProductOption(
        code: 'DATA-30GB',
        title: 'Kuota 30 GB',
        subtitle: 'Masa aktif 30 hari',
        price: 85000,
        adminFee: 0,
      ),
    ],
  ),
  PaymentServiceConfig(
    type: PaymentServiceType.tokenPln,
    id: 'token-pln',
    label: 'Token PLN',
    flow: PaymentServiceFlow.prepaid,
    icon: Icons.bolt_rounded,
    targetLabel: 'Nomor Meter / ID Pelanggan',
    targetHint: 'Contoh: 14234567890',
    minDigits: 11,
    maxDigits: 13,
    options: [
      PaymentProductOption(
        code: 'PLN-20',
        title: 'Token 20.000',
        subtitle: 'Prabayar PLN',
        price: 20000,
        adminFee: 2500,
      ),
      PaymentProductOption(
        code: 'PLN-50',
        title: 'Token 50.000',
        subtitle: 'Prabayar PLN',
        price: 50000,
        adminFee: 2500,
      ),
      PaymentProductOption(
        code: 'PLN-100',
        title: 'Token 100.000',
        subtitle: 'Prabayar PLN',
        price: 100000,
        adminFee: 2500,
      ),
      PaymentProductOption(
        code: 'PLN-200',
        title: 'Token 200.000',
        subtitle: 'Prabayar PLN',
        price: 200000,
        adminFee: 2500,
      ),
    ],
  ),
  PaymentServiceConfig(
    type: PaymentServiceType.bpjs,
    id: 'bpjs',
    label: 'BPJS',
    flow: PaymentServiceFlow.postpaid,
    icon: Icons.favorite_border_rounded,
    targetLabel: 'Nomor Virtual Account BPJS',
    targetHint: 'Contoh: 8888801234567890',
    minDigits: 11,
    maxDigits: 16,
    providerLabel: 'Jumlah Bulan',
    providers: ['1 Bulan', '2 Bulan', '3 Bulan', '6 Bulan'],
  ),
  PaymentServiceConfig(
    type: PaymentServiceType.tagihanPln,
    id: 'tagihan-pln',
    label: 'Tagihan PLN',
    flow: PaymentServiceFlow.postpaid,
    icon: Icons.description_outlined,
    targetLabel: 'ID Pelanggan PLN',
    targetHint: 'Contoh: 538710293847',
    minDigits: 11,
    maxDigits: 13,
  ),
  PaymentServiceConfig(
    type: PaymentServiceType.pdam,
    id: 'pdam',
    label: 'PDAM',
    flow: PaymentServiceFlow.postpaid,
    icon: Icons.water_drop_outlined,
    targetLabel: 'Nomor Pelanggan PDAM',
    targetHint: 'Contoh: 0102394812',
    minDigits: 8,
    maxDigits: 14,
    providerLabel: 'Wilayah PDAM',
    providers: [
      'PDAM Jaya',
      'PDAM Tirta Pakuan',
      'PDAM Tirtawening',
      'PDAM Surya Sembada',
    ],
  ),
  PaymentServiceConfig(
    type: PaymentServiceType.eWallet,
    id: 'e-wallet',
    label: 'E-Wallet',
    flow: PaymentServiceFlow.eWallet,
    icon: Icons.account_balance_wallet_outlined,
    targetLabel: 'Nomor HP Terdaftar',
    targetHint: 'Contoh: 081234567890',
    minDigits: 10,
    maxDigits: 14,
    providerLabel: 'Dompet Digital',
    providers: ['GoPay', 'OVO', 'DANA', 'ShopeePay'],
    options: [
      PaymentProductOption(
        code: 'EW-20',
        title: 'Rp 20.000',
        price: 20000,
        adminFee: 1500,
      ),
      PaymentProductOption(
        code: 'EW-50',
        title: 'Rp 50.000',
        price: 50000,
        adminFee: 1500,
      ),
      PaymentProductOption(
        code: 'EW-100',
        title: 'Rp 100.000',
        price: 100000,
        adminFee: 1500,
      ),
      PaymentProductOption(
        code: 'EW-200',
        title: 'Rp 200.000',
        price: 200000,
        adminFee: 1500,
      ),
    ],
  ),
  PaymentServiceConfig(
    type: PaymentServiceType.multifinance,
    id: 'multifinance',
    label: 'Multifinance',
    flow: PaymentServiceFlow.postpaid,
    icon: Icons.trending_up_rounded,
    targetLabel: 'Nomor Kontrak',
    targetHint: 'Contoh: 901234567890',
    minDigits: 8,
    maxDigits: 16,
    providerLabel: 'Perusahaan Pembiayaan',
    providers: ['FIFGROUP', 'Adira Finance', 'WOM Finance', 'BAF'],
  ),
];

const List<PaymentMethodOption> kPaymentMethods = [
  PaymentMethodOption(
    type: PaymentMethodType.qris,
    title: 'QRIS',
    subtitle: 'Bayar instan melalui aplikasi bank atau dompet digital',
    icon: Icons.qr_code_2_rounded,
  ),
  PaymentMethodOption(
    type: PaymentMethodType.virtualAccount,
    title: 'Virtual Account Bank',
    subtitle: 'Transfer otomatis BCA, BRI, BNI, atau Mandiri',
    icon: Icons.account_balance_outlined,
  ),
  PaymentMethodOption(
    type: PaymentMethodType.eWallet,
    title: 'E-Wallet',
    subtitle: 'Bayar langsung via GoPay, OVO, DANA, atau ShopeePay',
    icon: Icons.account_balance_wallet_outlined,
  ),
];

PaymentServiceConfig? findPaymentServiceById(String? id) {
  if (id == null || id.isEmpty) return null;
  for (final service in kPaymentServices) {
    if (service.id == id) return service;
  }
  return null;
}

PaymentServiceConfig paymentServiceByType(PaymentServiceType type) {
  for (final service in kPaymentServices) {
    if (service.type == type) return service;
  }
  return kPaymentServices.first;
}

String detectIndonesianOperator(String phone) {
  if (phone.length < 4) return 'Prabayar';
  final prefix = phone.substring(0, 4);
  const telkomsel = {
    '0811',
    '0812',
    '0813',
    '0821',
    '0822',
    '0823',
    '0851',
    '0852',
    '0853',
  };
  const indosat = {'0814', '0815', '0816', '0855', '0856', '0857', '0858'};
  const xl = {'0817', '0818', '0819', '0859', '0877', '0878'};
  const axis = {'0831', '0832', '0833', '0838'};
  const tri = {'0895', '0896', '0897', '0898', '0899'};
  const smartfren = {'0881', '0882', '0883', '0884', '0885', '0886', '0887', '0888', '0889'};

  if (telkomsel.contains(prefix)) return 'Telkomsel';
  if (indosat.contains(prefix)) return 'Indosat';
  if (xl.contains(prefix)) return 'XL';
  if (axis.contains(prefix)) return 'Axis';
  if (tri.contains(prefix)) return 'Tri';
  if (smartfren.contains(prefix)) return 'Smartfren';
  return 'Prabayar';
}

// shortcut: deterministic local bill lookup for frontend-only phase, replace with inquiry API when backend is ready
PaymentBillInquiry buildLocalBillInquiry({
  required PaymentServiceType type,
  required String targetNumber,
  String? providerName,
}) {
  final suffix = targetNumber.length >= 3
      ? targetNumber.substring(targetNumber.length - 3)
      : targetNumber;
  switch (type) {
    case PaymentServiceType.bpjs:
      final months = int.tryParse((providerName ?? '1').split(' ').first) ?? 1;
      return PaymentBillInquiry(
        customerName: 'Peserta BPJS #$suffix',
        period: providerName ?? '1 Bulan',
        amount: 35000 * months,
        adminFee: 2500,
      );
    case PaymentServiceType.tagihanPln:
      return PaymentBillInquiry(
        customerName: 'Pelanggan PLN #$suffix',
        period: 'Desember 2026',
        amount: 185000,
        adminFee: 3000,
      );
    case PaymentServiceType.pdam:
      return PaymentBillInquiry(
        customerName: 'Pelanggan ${providerName ?? 'PDAM'} #$suffix',
        period: 'Desember 2026',
        amount: 92500,
        adminFee: 2500,
      );
    case PaymentServiceType.multifinance:
      return PaymentBillInquiry(
        customerName: 'Debitur ${providerName ?? 'Pembiayaan'} #$suffix',
        period: 'Angsuran ke-8',
        amount: 475000,
        adminFee: 5000,
      );
    case PaymentServiceType.pulsa:
    case PaymentServiceType.paketData:
    case PaymentServiceType.tokenPln:
    case PaymentServiceType.eWallet:
      return const PaymentBillInquiry(
        customerName: 'Pelanggan',
        period: '-',
        amount: 0,
        adminFee: 0,
      );
  }
}

final NumberFormat _rupiahFormatter = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

String formatRupiah(int amount) => _rupiahFormatter.format(amount);

const List<String> _indonesianMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatPaymentTimestamp(DateTime dateTime) {
  final day = dateTime.day.toString().padLeft(2, '0');
  final month = _indonesianMonths[dateTime.month - 1];
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '$day $month ${dateTime.year}, $hour:$minute WIB';
}

String paymentStatusLabel(PaymentTransactionStatus status) {
  switch (status) {
    case PaymentTransactionStatus.sukses:
      return 'SUKSES';
    case PaymentTransactionStatus.diproses:
      return 'DIPROSES';
    case PaymentTransactionStatus.gagal:
      return 'GAGAL';
  }
}
