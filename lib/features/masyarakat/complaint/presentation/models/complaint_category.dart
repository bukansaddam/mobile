import 'package:akar/core/widgets/akar_svg_icon.dart';

enum ComplaintCategory {
  lingkungan('Lingkungan', AkarIconName.sprout),
  sosial('Sosial', AkarIconName.groups),
  bencanaAlam('Bencana Alam', AkarIconName.warning);

  final String label;
  final AkarIconName icon;

  const ComplaintCategory(this.label, this.icon);

  static List<String> get names => values.map((e) => e.label).toList();

  static AkarIconName getIconFor(String? categoryName) {
    if (categoryName == null) return AkarIconName.campaign;
    for (final cat in values) {
      if (cat.label.toLowerCase() == categoryName.toLowerCase()) {
        return cat.icon;
      }
    }
    return AkarIconName.campaign;
  }
}
