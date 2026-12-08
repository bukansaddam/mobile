import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

enum AkarIconStyle {
  outline('outline'),
  bold('bold'),
  bulk('bulk');

  final String folder;

  const AkarIconStyle(this.folder);
}

enum AkarIconName {
  add('add'),
  analytics('analytics'),
  arrowBack('arrow_back'),
  award('award'),
  bank('bank'),
  bolt('bolt'),
  bottle('bottle'),
  box('box'),
  brokenImage('broken_image'),
  building('building'),
  calendar('calendar'),
  camera('camera'),
  campaign('campaign'),
  cancel('cancel'),
  chat('chat'),
  check('check'),
  checkCircle('check_circle'),
  chevronDown('chevron_down'),
  chevronRight('chevron_right'),
  chevronUp('chevron_up'),
  clipboard('clipboard'),
  clock('clock'),
  close('close'),
  cloudOff('cloud_off'),
  cloudUpload('cloud_upload'),
  copy('copy'),
  darkMode('dark_mode'),
  delete('delete'),
  document('document'),
  download('download'),
  edit('edit'),
  email('email'),
  emergency('emergency'),
  error('error'),
  eye('eye'),
  eyeOff('eye_off'),
  filter('filter'),
  fish('fish'),
  flame('flame'),
  fullscreen('fullscreen'),
  gallery('gallery'),
  gavel('gavel'),
  gps('gps'),
  gpsOff('gps_off'),
  graduationCap('graduation_cap'),
  grid('grid'),
  groups('groups'),
  help('help'),
  home('home'),
  hourglass('hourglass'),
  idCard('id_card'),
  inbox('inbox'),
  info('info'),
  jerrycan('jerrycan'),
  landPin('land_pin'),
  lightMode('light_mode'),
  lock('lock'),
  login('login'),
  logout('logout'),
  map('map'),
  mapPin('map_pin'),
  medicalBag('medical_bag'),
  mic('mic'),
  navigation('navigation'),
  newspaper('newspaper'),
  notification('notification'),
  person('person'),
  phone('phone'),
  play('play'),
  plug('plug'),
  polygon('polygon'),
  qrCode('qr_code'),
  radar('radar'),
  receipt('receipt'),
  recycle('recycle'),
  refresh('refresh'),
  scale('scale'),
  scan('scan'),
  search('search'),
  searchOff('search_off'),
  send('send'),
  settings('settings'),
  shield('shield'),
  shoppingBag('shopping_bag'),
  smartphone('smartphone'),
  sort('sort'),
  sprout('sprout'),
  star('star'),
  sync('sync'),
  themeAuto('theme_auto'),
  video('video'),
  volume('volume'),
  volumeOff('volume_off'),
  voucher('voucher'),
  wallet('wallet'),
  warning('warning'),
  waterDrop('water_drop'),
  wifi('wifi'),
  wifiOff('wifi_off');

  // shortcut: alias nama fitur lama dipertahankan agar branch belum merge (feat/jaga-indonesia-pintar-api)
  // tetap compile tanpa conflict; hapus setelah seluruh branch fitur selesai merge ke dev.
  static const bankSampah = delete;
  static const bpjs = medicalBag;
  static const cekStatus = checkCircle;
  static const dataSiswa = person;
  static const demografi = idCard;
  static const dokumen = document;
  static const jagaBudidayaIkan = fish;
  static const jagaIncinerator = flame;
  static const jagaIndonesiaPintar = graduationCap;
  static const jagaTanah = landPin;
  static const jagaTani = sprout;
  static const keamanan = lock;
  static const lainnya = grid;
  static const laporanHarian = clipboard;
  static const laporanInsidentil = warning;
  static const multifinance = bank;
  static const paketData = wifi;
  static const pdam = waterDrop;
  static const pembayaran = wallet;
  static const perbaruiPosisi = mapPin;
  static const pulsa = smartphone;
  static const riwayat = clock;
  static const tagihanPln = plug;
  static const tokenPln = bolt;

  final String fileName;

  const AkarIconName(this.fileName);
}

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
