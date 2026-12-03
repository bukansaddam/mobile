import 'dart:convert';
import 'dart:typed_data';

import 'package:akar/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Interceptor untuk logging ringkas network request dan response.
class LoggingInterceptor extends Interceptor {
  static const _stopwatchKey = '_loggingStopwatch';
  static const _maxBodyChars = 500;
  static const _maxBodyLines = 10;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (AppLogger.isProduction) {
      handler.next(options);
      return;
    }

    options.extra[_stopwatchKey] = Stopwatch()..start();

    AppLogger.d(
      '╔════ REQUEST ════════════════════════════\n'
      '║ ${options.method} ${options.uri}\n'
      '║ Data: ${_formatData(options.data)}\n'
      '╚═════════════════════════════════════════',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (AppLogger.isProduction) {
      handler.next(response);
      return;
    }

    AppLogger.i(
      '╔════ RESPONSE ═══════════════════════════\n'
      '║ Status: ${response.statusCode}${_takeDurationLine(response.requestOptions)}\n'
      '║ URL: ${response.requestOptions.uri}\n'
      '║ Data: ${_formatData(response.data)}\n'
      '╚═════════════════════════════════════════',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (AppLogger.isProduction) {
      handler.next(err);
      return;
    }

    final statusCode = err.response?.statusCode;
    final forbiddenHeadersBlock = statusCode == 403
        ? '\n║ Server Header   : ${err.response?.headers.value('server') ?? '(none)'}'
              '\n║ Response Headers: ${_formatHeaders(err.response?.headers.map)}'
              '\n║ Request Headers : ${_formatHeaders(err.requestOptions.headers)}'
        : '';

    AppLogger.e(
      '╔════ ERROR ══════════════════════════════\n'
      '║ Status: $statusCode${_takeDurationLine(err.requestOptions)}\n'
      '║ URL: ${err.requestOptions.uri}\n'
      '║ Message: ${err.message}'
      '$forbiddenHeadersBlock\n'
      '║ Data: ${_formatData(err.response?.data)}\n'
      '╚═════════════════════════════════════════',
      err,
      err.stackTrace,
    );
    handler.next(err);
  }

  static String _takeDurationLine(RequestOptions options) {
    final raw = options.extra.remove(_stopwatchKey);
    if (raw is! Stopwatch) return '';
    raw.stop();
    final ms = raw.elapsedMilliseconds;
    return '\n║ Duration: $ms ms (${(ms / 1000).toStringAsFixed(2)} s)';
  }

  static const Set<String> _sensitiveKeys = {
    'password',
    'password_confirmation',
    'current_password',
    'new_password',
    'pin',
    'otp',
    'otp_code',
    'token',
    'access_token',
    'refresh_token',
    'fcm_token',
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'secret',
    'nik',
    'no_kk',
    'kk',
    'api_key',
    'apikey',
  };

  static bool _isSensitiveKey(String key) {
    final normalized = key.toLowerCase().trim();
    if (_sensitiveKeys.contains(normalized)) return true;
    return normalized.contains('password') ||
        normalized.contains('token') ||
        normalized.contains('secret') ||
        normalized == 'otp' ||
        normalized == 'pin';
  }

  static dynamic _redactSensitiveData(dynamic value) {
    if (value is Map) {
      return value.map((key, entryValue) {
        final keyStr = key.toString();
        if (_isSensitiveKey(keyStr)) {
          return MapEntry(keyStr, '***REDACTED***');
        }
        return MapEntry(keyStr, _redactSensitiveData(entryValue));
      });
    }
    if (value is List) {
      return value.map(_redactSensitiveData).toList();
    }
    return value;
  }

  /// Memformat dan meredaksi field sensitif sebelum dicetak ke log debug.
  static String formatSanitizedData(dynamic data) => _formatData(data);

  static String _formatHeaders(Map<String, dynamic>? headers) {
    if (headers == null || headers.isEmpty) return '{}';
    try {
      final sanitized = _redactSensitiveData(headers);
      return jsonEncode(sanitized, toEncodable: _toStringFallback);
    } catch (_) {
      return headers.keys.join(', ');
    }
  }

  @visibleForTesting
  static String formatDataForTesting(dynamic data) => _formatData(data);

  static String _formatData(dynamic data) {
    if (data == null) return 'null';
    if (data is Uint8List || data is ResponseBody) {
      return '<binary ${data.runtimeType}>';
    }
    if (data is FormData) {
      return '<FormData fields:${data.fields.length} files:${data.files.length}>';
    }

    String raw;
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          raw = jsonEncode(
            _redactSensitiveData(decoded),
            toEncodable: _toStringFallback,
          );
        } catch (_) {
          raw = trimmed;
        }
      } else {
        raw = trimmed;
      }
    } else if (data is Map || data is Iterable) {
      try {
        final sanitized = _redactSensitiveData(data);
        raw = jsonEncode(sanitized, toEncodable: _toStringFallback);
      } catch (_) {
        raw = data.toString();
      }
    } else {
      raw = data.toString();
    }

    return _truncate(raw);
  }

  static Object? _toStringFallback(dynamic object) => object.toString();

  static String _truncate(String text) {
    final sample = text.length > _maxBodyChars
        ? text.substring(0, _maxBodyChars)
        : text;
    final lines = sample.split('\n');
    final overLines = lines.length > _maxBodyLines;
    final overChars = text.length > _maxBodyChars;

    if (!overLines && !overChars) return sample;

    final preview = overLines ? lines.take(_maxBodyLines).join('\n') : sample;
    return '$preview... (truncated, ${text.length} chars)';
  }
}
