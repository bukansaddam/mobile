import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

/// Custom [MaterialScrollBehavior] for the Web Demo shell and inner app.
///
/// Hides desktop scrollbars across all scrollable views while enabling mouse,
/// touch, stylus, and trackpad drag-to-scroll so the phone mockup feels native.
class WebDemoScrollBehavior extends MaterialScrollBehavior {
  const WebDemoScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
