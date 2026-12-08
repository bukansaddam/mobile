import 'package:intl/intl.dart';

/// Utilitas pemformatan tampilan modul Mijel (bahasa Indonesia, nol angka hardcode).
class MijelFormatters {
  MijelFormatters._();

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String formatRupiah(double value) {
    return _rupiahFormatter.format(value.round());
  }

  static String formatVolume(double liter, {bool fullUnit = false}) {
    final unit = fullUnit ? 'Liter' : 'L';
    if (liter % 1 == 0) {
      return '${liter.toInt()} $unit';
    }
    final formatted = liter
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
    return '$formatted $unit';
  }

  static String formatRate(double? pricePerLiter) {
    if (pricePerLiter == null || pricePerLiter <= 0) {
      return 'Tarif mengikuti server';
    }
    return '${formatRupiah(pricePerLiter)} / L';
  }

  static String formatDistance(double? meters) {
    if (meters == null) return '';
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = (meters / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return '$km km';
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(dateTime);
  }

  static String formatDateTimeWib(DateTime dateTime) {
    return '${formatDateTime(dateTime)} WIB';
  }

  static String formatReportDateLong(String reportDate) {
    final parsed = DateTime.tryParse(reportDate);
    if (parsed == null) return reportDate;
    return DateFormat('dd MMMM yyyy', 'id_ID').format(parsed);
  }

  static String formatReportDateShort(String reportDate) {
    final parsed = DateTime.tryParse(reportDate);
    if (parsed == null) return reportDate;
    return DateFormat('dd MMM yyyy', 'id_ID').format(parsed);
  }
}
