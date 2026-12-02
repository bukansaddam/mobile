import 'package:freezed_annotation/freezed_annotation.dart';

part 'ktp_ocr_model.freezed.dart';

@freezed
abstract class KtpOcrModel with _$KtpOcrModel {
  const factory KtpOcrModel({
    @Default('') String nik,
    @Default('') String name,
    @Default('') String birthPlace,
    @Default('') String birthDate,
    @Default('') String gender,
    @Default('') String religion,
    @Default('') String address,
  }) = _KtpOcrModel;

  /// Menerima respons bertingkat (`data.all_fields`) maupun flat.
  /// Juga mendukung struktur di mana field berada di `raw_texts` array.
  factory KtpOcrModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    // Cek apakah field tersedia di payload atau di raw_texts
    final fields = payload['all_fields'] is Map
        ? Map<String, dynamic>.from(payload['all_fields'] as Map)
        : payload;

    // Helper function to read field from fields map
    String readFromFields(String key) => (fields[key] ?? '').toString().trim();

    final rawTexts = payload['raw_texts'] is List
        ? payload['raw_texts'] as List
        : (fields['raw_texts'] is List ? fields['raw_texts'] as List : null);

    // Helper to extract value from raw_texts based on pattern matching
    String extractField(String pattern, String fallback) {
      if (rawTexts != null) {
        for (final text in rawTexts) {
          if (text is String && text.contains(pattern)) {
            final parts = text.split(':');
            if (parts.length > 1) {
              return parts[1].trim();
            }
          }
        }
      }
      return fallback;
    }

    String extractRawTextContaining(String keyword) {
      if (rawTexts == null) return '';
      final lowerKeyword = keyword.toLowerCase();
      for (final text in rawTexts) {
        if (text is String && text.toLowerCase().contains(lowerKeyword)) {
          return text;
        }
      }
      return '';
    }

    // Extract fields from fields map first, fallback to raw_texts
    final extractedNik = readFromFields('nik') != ''
        ? readFromFields('nik')
        : extractField('NIK', '');
    final extractedName = readFromFields('nama') != ''
        ? readFromFields('nama')
        : extractField('Nama', '');
    final extractedTempatLahir = readFromFields('tempat_lahir') != ''
        ? readFromFields('tempat_lahir')
        : extractField('Tempat/Tgl Lahir', '');
    final extractedTanggalLahir = readFromFields('tanggal_lahir') != ''
        ? readFromFields('tanggal_lahir')
        : extractField('Tgl Lahir', '');

    final rawGender = readFromFields('jenis_kelamin').isNotEmpty
        ? readFromFields('jenis_kelamin')
        : (readFromFields('gender').isNotEmpty
              ? readFromFields('gender')
              : extractRawTextContaining('kelam'));
    final rawReligion = readFromFields('agama').isNotEmpty
        ? readFromFields('agama')
        : (readFromFields('religion').isNotEmpty
              ? readFromFields('religion')
              : extractRawTextContaining('agama'));

    // Extract rt/rw
    final rt = readFromFields('rt') != ''
        ? readFromFields('rt')
        : extractField('RT/', '');
    final rw = readFromFields('rw') != ''
        ? readFromFields('rw')
        : extractField('RW/', '');
    final rtRw = rt.isNotEmpty || rw.isNotEmpty
        ? 'RT $rt/RW $rw'
        : readFromFields('rt_rw');

    // Parse ttl if needed
    String birthPlace = extractedTempatLahir;
    String birthDate = extractedTanggalLahir;
    if (birthPlace.isEmpty || birthDate.isEmpty) {
      final ttl = readFromFields('ttl').split(',');
      if (birthPlace.isEmpty && ttl.length > 1) birthPlace = ttl.first.trim();
      if (birthDate.isEmpty && ttl.length > 1) birthDate = ttl.last.trim();
    }

    return KtpOcrModel(
      nik: extractedNik.isNotEmpty
          ? extractedNik
          : (payload['nik'] ?? '').toString().trim(),
      name: extractedName,
      birthPlace: birthPlace,
      birthDate: birthDate,
      gender: _normalizeGender(rawGender),
      religion: _normalizeReligion(rawReligion),
      address: [
        readFromFields('alamat') != ''
            ? readFromFields('alamat')
            : extractField('Alamat', ''),
        rtRw,
        readFromFields('kel_desa') != ''
            ? readFromFields('kel_desa')
            : extractField('Kel/Desa', ''),
        readFromFields('kecamatan') != ''
            ? readFromFields('kecamatan')
            : extractField('Kecamatan', ''),
        readFromFields('kab_kota') != ''
            ? readFromFields('kab_kota')
            : extractField('Kota', ''),
        readFromFields('provinsi') != ''
            ? readFromFields('provinsi')
            : extractField('Provinsi', ''),
      ].where((part) => part.isNotEmpty).join(', '),
    );
  }

  static String _normalizeGender(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) return '';
    if (normalized == 'm' ||
        normalized == 'l' ||
        normalized.contains('laki') ||
        normalized == 'male' ||
        normalized == 'pria') {
      return 'm';
    }
    if (normalized == 'f' ||
        normalized == 'p' ||
        normalized.contains('perempuan') ||
        normalized.contains('wanita') ||
        normalized == 'female') {
      return 'f';
    }
    return '';
  }

  static String _normalizeReligion(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) return '';
    if (normalized.contains('islam')) return 'islam';
    if (normalized.contains('katolik') || normalized.contains('katholik')) {
      return 'katolik';
    }
    if (normalized.contains('kristen') || normalized.contains('protestan')) {
      return 'kristen';
    }
    if (normalized.contains('hindu')) return 'hindu';
    if (normalized.contains('buddha') || normalized.contains('budha')) {
      return 'buddha';
    }
    if (normalized.contains('konghucu') ||
        normalized.contains('khonghucu') ||
        normalized.contains('kong hu cu')) {
      return 'konghucu';
    }
    if (normalized.contains('lainnya') || normalized.contains('kepercayaan')) {
      return 'lainnya';
    }
    return '';
  }
}

extension KtpOcrModelValidation on KtpOcrModel {
  bool get hasReadableData =>
      nik.isNotEmpty ||
      name.isNotEmpty ||
      birthPlace.isNotEmpty ||
      birthDate.isNotEmpty ||
      address.isNotEmpty;
}
