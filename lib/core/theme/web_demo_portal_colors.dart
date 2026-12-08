import 'package:material_ui/material_ui.dart';

/// Palet warna editorial hangat untuk shell & kartu Portal Simulasi Web Demo
/// agar selaras dengan kartu landing page SISKAMLING (ivory, olive gelap, aksen emas).
abstract final class WebDemoPortalColors {
  /// Alas kanvas luar bernuansa gading hangat.
  static const Color canvas = Color(0xFFF7F5EE);

  /// Permukaan kartu utama Portal Simulasi.
  static const Color cardSurface = Color(0xFFFDFCF9);

  /// Permukaan tray segmen & chip bernuansa krem lembut.
  static const Color traySurface = Color(0xFFF6F3EA);

  /// Permukaan hover/tekan untuk chip krem.
  static const Color traySurfacePressed = Color(0xFFEDE8D8);

  /// Garis tepi kartu & pemisah bernuansa pasir hangat.
  static const Color cardBorder = Color(0xFFE4DDC9);

  /// Garis pemisah tipis di dalam kartu.
  static const Color divider = Color(0xFFEAE4D3);

  /// Hijau zaitun gelap untuk judul utama, tombol CTA, dan tab aktif.
  static const Color forestInk = Color(0xFF1C260C);

  /// Hijau zaitun gelap sekunder untuk teks chip.
  static const Color oliveText = Color(0xFF2E3B1B);

  /// Hijau zaitun lembut untuk deskripsi & teks opsi tidak aktif.
  static const Color oliveMuted = Color(0xFF4A5A34);

  /// Emas hangat untuk siku sudut kartu dan ikon aksen pada tombol gelap.
  static const Color goldAccent = Color(0xFFC9B06A);

  /// Emas cerah untuk ikon di atas permukaan gelap `#1C260C`.
  static const Color goldOnDark = Color(0xFFD9BE6C);

  /// Teks putih kontras tinggi di atas permukaan hijau zaitun gelap.
  static const Color onForest = Color(0xFFFFFFFF);

  /// Bayangan hangat lembut untuk kartu utama.
  static const Color cardShadow = Color(0x101C260C);

  /// Bayangan halus untuk tombol CTA gelap.
  static const Color ctaShadow = Color(0x281C260C);
}
