class DataUpdateValidators {
  DataUpdateValidators._();

  static final RegExp _nikRegex = RegExp(r'^\d{16}$');
  static final RegExp _phoneRegex = RegExp(r'^\+?\d{10,15}$');
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _postalCodeRegex = RegExp(r'^\d{5}$');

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
    return null;
  }

  static String? postalCode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Kode pos wajib diisi';
    if (!_postalCodeRegex.hasMatch(text)) {
      return 'Kode pos harus 5 digit angka';
    }
    return null;
  }
}
