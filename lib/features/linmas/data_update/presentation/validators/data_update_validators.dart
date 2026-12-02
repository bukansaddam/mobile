class DataUpdateValidators {
  DataUpdateValidators._();

  static final RegExp _nikRegex = RegExp(r'^\d{16}$');
  static final RegExp _phoneRegex = RegExp(r'^\+?\d{10,15}$');
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? nik(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'NIK wajib diisi';
    if (!_nikRegex.hasMatch(text)) return 'NIK harus 16 digit angka';
    return null;
  }

  static String? requiredText(String? value, {required String label}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label wajib diisi';
    return null;
  }

  static String? phone(String? value) {
    final cleaned = (value ?? '').trim().replaceAll(RegExp(r'[\s-]'), '');
    if (cleaned.isEmpty) return 'Nomor HP/WhatsApp wajib diisi';
    if (!_phoneRegex.hasMatch(cleaned)) {
      return 'Nomor HP/WhatsApp harus 10-15 digit angka';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi';
    if (!_emailRegex.hasMatch(text)) return 'Format email tidak valid';
    if (text.toLowerCase().endsWith('@aslinmas.id')) {
      return 'Gunakan email aktif pribadi (bukan domain @aslinmas.id)';
    }
    return null;
  }

  static String? deriveGenderFromNik(String? nik) {
    final text = nik?.trim() ?? '';
    if (!_nikRegex.hasMatch(text)) return null;
    final day = int.tryParse(text.substring(6, 8));
    if (day == null) return null;
    if (day >= 41 && day <= 71) return 'f';
    if (day >= 1 && day <= 31) return 'm';
    return null;
  }
}
