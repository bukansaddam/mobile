import 'package:akar/web_demo/bridge/web_demo_post_message_codec.dart';
import 'package:akar/web_demo/session/web_demo_session_controller.dart';

/// Non-web stub implementation of [WebDemoPostMessageBridge].
class WebDemoPostMessageBridge {
  WebDemoPostMessageBridge({required this.controller});

  final WebDemoSessionController controller;

  /// Validates and parses an incoming `postMessage` event.
  static WebDemoIncomingMessage? parseIncomingMessage({
    required String origin,
    required String expectedOrigin,
    required Object? data,
  }) {
    return parseIncomingWebDemoMessage(
      origin: origin,
      expectedOrigin: expectedOrigin,
      data: data,
    );
  }

  /// No-op on non-web platforms.
  void attach({bool emitReadyEvent = true}) {}

  /// No-op on non-web platforms.
  void emitReady() {}

  /// No-op on non-web platforms.
  void emitStateChanged() {}

  /// No-op on non-web platforms.
  void dispose() {}
}
