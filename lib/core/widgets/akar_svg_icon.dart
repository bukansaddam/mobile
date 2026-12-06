import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Gaya visual ikon yang diekspor dari perpustakaan 3-style FigCraft (`02 · Components`).
enum AkarIconStyle {
  outline('outline'),
  bold('bold'),
  bulk('bulk');

  final String folder;

  const AkarIconStyle(this.folder);
}

/// Katalog ikon SVG terstandar dari FigCraft (`Icon/*`).
enum AkarIconName {
  add('add'),
  arrowBack('arrow_back'),
  bankSampah('bank_sampah'),
  calendar('calendar'),
  camera('camera'),
  cekStatus('cek_status'),
  chat('chat'),
  chevronDown('chevron_down'),
  chevronRight('chevron_right'),
  dataSiswa('data_siswa'),
  delete('delete'),
  demografi('demografi'),
  dokumen('dokumen'),
  edit('edit'),
  gallery('gallery'),
  groups('groups'),
  hourglass('hourglass'),
  info('info'),
  jagaBudidayaIkan('jaga_budidaya_ikan'),
  jagaIncinerator('jaga_incinerator'),
  jagaIndonesiaPintar('jaga_indonesia_pintar'),
  jagaTanah('jaga_tanah'),
  jagaTani('jaga_tani'),
  lainnya('lainnya'),
  laporanHarian('laporan_harian'),
  laporanInsidentil('laporan_insidentil'),
  notification('notification'),
  pembayaran('pembayaran'),
  perbaruiPosisi('perbarui_posisi'),
  phone('phone'),
  refresh('refresh'),
  riwayat('riwayat'),
  send('send'),
  shield('shield');

  final String fileName;

  const AkarIconName(this.fileName);
}

/// Widget ikon SVG reusable yang mendukung Outline, Bold (dengan cutout), dan Bulk (duotone).
class AkarSvgIcon extends StatelessWidget {
  final AkarIconName name;
  final AkarIconStyle style;
  final double size;
  final Color? color;
  final Color? cutoutColor;
  final String? semanticLabel;

  const AkarSvgIcon(
    this.name, {
    super.key,
    this.style = AkarIconStyle.outline,
    this.size = 20,
    this.color,
    this.cutoutColor,
    this.semanticLabel,
  });

  static String assetPathFor(AkarIconName name, AkarIconStyle style) =>
      'assets/icons/${style.folder}/${name.fileName}.svg';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedPrimary = color ?? colors.textPrimary;
    final resolvedCutout = cutoutColor ?? colors.surface;
    final path = assetPathFor(name, style);

    if (style == AkarIconStyle.bold) {
      return SvgPicture.asset(
        path,
        width: size,
        height: size,
        semanticsLabel: semanticLabel,
        colorMapper: _AkarBoldColorMapper(
          primaryColor: resolvedPrimary,
          cutoutColor: resolvedCutout,
        ),
      );
    }

    return SvgPicture.asset(
      path,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      colorFilter: ColorFilter.mode(resolvedPrimary, BlendMode.srcIn),
    );
  }
}

class _AkarBoldColorMapper extends ColorMapper {
  final Color primaryColor;
  final Color cutoutColor;

  const _AkarBoldColorMapper({
    required this.primaryColor,
    required this.cutoutColor,
  });

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    if (color.a == 0) return color;
    if (color.toARGB32() == AppColors.white.toARGB32()) {
      return cutoutColor;
    }
    return primaryColor.withValues(alpha: color.a * primaryColor.a);
  }

  @override
  bool operator ==(Object other) =>
      other is _AkarBoldColorMapper &&
      other.primaryColor == primaryColor &&
      other.cutoutColor == cutoutColor;

  @override
  int get hashCode => Object.hash(primaryColor, cutoutColor);
}
