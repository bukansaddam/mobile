import 'dart:js_interop';

import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/bridge/web_demo_post_message_codec.dart';
import 'package:akar/web_demo/session/web_demo_session_controller.dart';
import 'package:web/web.dart' as web;

/// Web implementation of [WebDemoPostMessageBridge] using same-origin
/// `window.postMessage` listeners and `window.parent.postMessage` emitters.
class WebDemoPostMessageBridge {
  WebDemoPostMessageBridge({required this.controller});

  final WebDemoSessionController controller;
  web.EventListener? _messageListener;
  bool _attached = false;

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

  /// Attaches the same-origin `message` event listener and state listener.
  void attach({bool emitReadyEvent = true}) {
    if (_attached) return;
    _attached = true;

    _messageListener = ((web.MessageEvent event) {
      final expectedOrigin = web.window.location.origin;
      final Object? data;
      try {
        data = event.data.dartify();
      } catch (e) {
        AppLogger.w('[WEB_DEMO_BRIDGE] Failed to decode postMessage data ($e)');
        return;
      }
      final parsed = parseIncomingMessage(
        origin: event.origin,
        expectedOrigin: expectedOrigin,
        data: data,
      );
      if (parsed == null) return;
      _dispatch(parsed);
    }).toJS;

    web.window.addEventListener('message', _messageListener);
    controller.addListener(_onControllerChanged);

    if (emitReadyEvent) {
      emitReady();
    }
  }

  /// Emits `akar-demo:ready` to `window.parent` when embedded.
  void emitReady() {
    _postToParent(<String, Object?>{
      'type': 'akar-demo:ready',
      'role': controller.role.name,
      'theme': controller.themeMode.name,
      'sessionGeneration': controller.sessionGeneration,
    });
  }

  /// Emits `akar-demo:state-changed` to `window.parent` when embedded.
  void emitStateChanged() {
    _postToParent(<String, Object?>{
      'type': 'akar-demo:state-changed',
      'role': controller.role.name,
      'theme': controller.themeMode.name,
      'sessionGeneration': controller.sessionGeneration,
    });
  }

  /// Detaches all window and controller listeners.
  void dispose() {
    if (!_attached) return;
    _attached = false;
    if (_messageListener != null) {
      web.window.removeEventListener('message', _messageListener);
      _messageListener = null;
    }
    controller.removeListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    emitStateChanged();
  }

  void _dispatch(WebDemoIncomingMessage message) {
    switch (message.type) {
      case WebDemoBridgeMessageType.setRole:
        final role = message.role;
        if (role != null) {
          controller.switchRole(role);
        }
      case WebDemoBridgeMessageType.setTheme:
        final themeMode = message.themeMode;
        if (themeMode != null) {
          controller.setThemeMode(themeMode);
        }
      case WebDemoBridgeMessageType.navigate:
        final slug = message.routeSlug;
        if (slug != null) {
          controller.navigateToSlug(slug);
        }
      case WebDemoBridgeMessageType.reset:
        controller.resetDemo();
    }
  }

  void _postToParent(Map<String, Object?> payload) {
    try {
      final parent = web.window.parent;
      if (parent == null || parent == web.window) return;
      final targetOrigin = web.window.location.origin;
      if (targetOrigin.isEmpty) return;
      parent.postMessage(payload.jsify(), targetOrigin.toJS);
    } catch (e) {
      AppLogger.w('[WEB_DEMO_BRIDGE] Failed to postMessage to parent ($e)');
    }
  }
}
