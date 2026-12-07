import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

class FeatureHighlightItem {
  final String title;
  final String description;
  final AkarIconName icon;
  final Color iconColor;
  final Color backgroundColor;

  const FeatureHighlightItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });
}
