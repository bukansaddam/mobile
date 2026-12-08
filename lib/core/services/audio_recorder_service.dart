import 'dart:io';

import 'package:akar/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

class AudioRecorderService {
  AudioRecorder? _audioRecorder;
  String? _currentPath;
  bool _isWebRecording = false;

  AudioRecorder get _recorder => _audioRecorder ??= AudioRecorder();

  Future<PermissionStatus> getPermissionStatus() async {
    if (kIsWeb) return PermissionStatus.granted;
    return await Permission.microphone.status;
  }

  Future<PermissionStatus> requestPermissionStatus() async {
    if (kIsWeb) return PermissionStatus.granted;
    final hasRecorderPerm = await _recorder.hasPermission();
    if (hasRecorderPerm) {
      return PermissionStatus.granted;
    }

    final status = await Permission.microphone.request();
    if (status.isGranted) {
      return status;
    }

    final recheck = await _recorder.hasPermission();
    return recheck ? PermissionStatus.granted : status;
  }

  Future<bool> openSettings() async {
    if (kIsWeb) return false;
    return await openAppSettings();
  }

  Future<bool> checkPermission() async {
    if (kIsWeb) return true;
    final status = await requestPermissionStatus();
    return status.isGranted;
  }

  Future<bool> isRecording() async {
    if (kIsWeb) return _isWebRecording;
    return await _recorder.isRecording();
  }

  Future<void> startRecording() async {
    if (kIsWeb) {
      _isWebRecording = true;
      AppLogger.i('[WEB_DEMO] Simulated audio recording started');
      return;
    }
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) {
        throw Exception('Microphone permission not granted.');
      }

      final tempDir = await getTemporaryDirectory();
      _currentPath =
          '${tempDir.path}/speech_record_${DateTime.now().millisecondsSinceEpoch}.wav';

      const config = RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      );

      await _recorder.start(config, path: _currentPath!);
      AppLogger.i('Recording started at $_currentPath');
    } catch (e, stack) {
      AppLogger.e('Error starting audio recording', e, stack);
      rethrow;
    }
  }

  Future<Stream<List<int>>> startAudioStream() async {
    if (kIsWeb) {
      _isWebRecording = true;
      return Stream<List<int>>.value(_sampleWavBytes());
    }
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) {
        throw Exception('Microphone permission not granted.');
      }

      const config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      );

      AppLogger.i('Starting audio stream...');
      return await _recorder.startStream(config);
    } catch (e, stack) {
      AppLogger.e('Error starting audio stream', e, stack);
      rethrow;
    }
  }

  Future<List<int>?> stopRecording() async {
    if (kIsWeb) {
      _isWebRecording = false;
      AppLogger.i('[WEB_DEMO] Simulated audio recording stopped');
      return _sampleWavBytes();
    }
    try {
      final path = await _recorder.stop();
      AppLogger.i('Recording stopped at $path');
      final filePath = path ?? _currentPath;
      if (filePath == null) return null;

      final file = File(filePath);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();

        try {
          await file.delete();
        } catch (_) {}
        return bytes;
      }
      return null;
    } catch (e, stack) {
      AppLogger.e('Error stopping audio recording', e, stack);
      rethrow;
    }
  }

  Future<void> cancelRecording() async {
    if (kIsWeb) {
      _isWebRecording = false;
      return;
    }
    try {
      final path = await _recorder.stop();
      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (_) {}
  }

  void dispose() {
    if (!kIsWeb) {
      _audioRecorder?.dispose();
    }
  }

  /// Minimal valid 16kHz mono 16-bit PCM WAV sample for Web Demo mode.
  List<int> _sampleWavBytes() {
    const dataSize = 3200; // 0.1s @ 16kHz mono 16-bit
    const fileSize = 36 + dataSize;
    final bytes = Uint8List(44 + dataSize);
    final header = ByteData.sublistView(bytes);
    // RIFF header
    bytes.setRange(0, 4, 'RIFF'.codeUnits);
    header.setUint32(4, fileSize, Endian.little);
    bytes.setRange(8, 12, 'WAVE'.codeUnits);
    // fmt chunk
    bytes.setRange(12, 16, 'fmt '.codeUnits);
    header.setUint32(16, 16, Endian.little); // PCM chunk size
    header.setUint16(20, 1, Endian.little); // PCM format
    header.setUint16(22, 1, Endian.little); // Mono
    header.setUint32(24, 16000, Endian.little); // Sample rate
    header.setUint32(28, 32000, Endian.little); // Byte rate
    header.setUint16(32, 2, Endian.little); // Block align
    header.setUint16(34, 16, Endian.little); // Bits per sample
    // data chunk
    bytes.setRange(36, 40, 'data'.codeUnits);
    header.setUint32(40, dataSize, Endian.little);
    return bytes;
  }
}
