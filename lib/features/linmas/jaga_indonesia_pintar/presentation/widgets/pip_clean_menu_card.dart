import 'package:akar/core/widgets/akar_menu_card.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu menu Hub JIP yang memakai komponen standar lintas-fitur [AkarMenuCard]
/// bergaya `01C Clean White` (tanpa lingkaran dekoratif & tanpa dot subtitle).
class PipCleanMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final AkarIconName icon;
  final Color accentColor;
  final VoidCallback onTap;

  const PipCleanMenuCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final minHeight = textScale > 1.15 ? 152.0 : 136.0;

    return AkarMenuCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      accentColor: accentColor,
      minHeight: minHeight,
      onTap: onTap,
    );
  }
}
