import 'dart:convert';
import 'dart:io';

import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/linmas/activation/data/models/pending_activation_report_model.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Laporan gagal terkirim. Berkas disalin ke folder aplikasi agar tidak dihapus OS.
class ActivationPendingReportLocalDatasource {
  ActivationPendingReportLocalDatasource({
    Future<Directory> Function()? rootDirectory,
    bool? useInMemory,
  }) : _rootDirectory = rootDirectory ?? getApplicationSupportDirectory,
       _useInMemory = useInMemory ?? kIsWeb;

  static const String _folderName = 'pending_activation_reports';
  static const String _indexName = 'index.json';

  final Future<Directory> Function() _rootDirectory;
  final bool _useInMemory;
  final List<PendingActivationReportModel> _inMemoryReports = [];

  Future<List<PendingActivationReportModel>> getPending() async {
    if (_useInMemory) {
      return List<PendingActivationReportModel>.unmodifiable(_inMemoryReports);
    }
    final all = await _read();
    final valid = <PendingActivationReportModel>[];
    for (final report in all) {
      final intact =
          report.attachmentPaths.isNotEmpty &&
          report.attachmentPaths.every((path) => File(path).existsSync());
      if (intact) {
        valid.add(report);
      } else {
        await _deleteFolder(report.id);
      }
    }
    if (valid.length != all.length) {
      await _write(valid);
    }
    return valid;
  }

  Future<PendingActivationReportModel> enqueue({
    required String userId,
    required String participantId,
    required String activityTitle,
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
  }) async {
    if (_useInMemory) {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final report = PendingActivationReportModel(
        id: id,
        userId: userId,
        participantId: participantId,
        activityTitle: activityTitle,
        attachmentPaths: attachments.map((f) => f.path).toList(),
        createdAt: DateTime.now(),
        notes: notes,
        receiverNik: receiverNik,
        receiverName: receiverName,
      );
      _inMemoryReports.add(report);
      return report;
    }

    final dir = await _dir();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final reportDir = Directory('${dir.path}/$id');
    await reportDir.create(recursive: true);

    final attachmentPaths = <String>[];
    for (var i = 0; i < attachments.length; i++) {
      final source = attachments[i];
      final target = File(
        '${reportDir.path}/${i}_${source.path.split('/').last}',
      );
      await source.copy(target.path);
      attachmentPaths.add(target.path);
    }

    final report = PendingActivationReportModel(
      id: id,
      userId: userId,
      participantId: participantId,
      activityTitle: activityTitle,
      attachmentPaths: attachmentPaths,
      createdAt: DateTime.now(),
      notes: notes,
      receiverNik: receiverNik,
      receiverName: receiverName,
    );

    final reports = await _read();
    reports.add(report);
    await _write(reports);
    return report;
  }

  Future<void> remove(String id) async {
    if (_useInMemory) {
      _inMemoryReports.removeWhere((report) => report.id == id);
      return;
    }
    await _deleteFolder(id);
    final reports = await _read();
    reports.removeWhere((report) => report.id == id);
    await _write(reports);
  }

  Future<void> _deleteFolder(String id) async {
    final dir = Directory('${(await _dir()).path}/$id');
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }

  Future<void> markError(String id, String message) async {
    if (_useInMemory) {
      final index = _inMemoryReports.indexWhere((report) => report.id == id);
      if (index == -1) return;
      _inMemoryReports[index] = _inMemoryReports[index].copyWith(
        lastError: message,
      );
      return;
    }
    final reports = await _read();
    final index = reports.indexWhere((report) => report.id == id);
    if (index == -1) return;
    reports[index] = reports[index].copyWith(lastError: message);
    await _write(reports);
  }

  Future<List<PendingActivationReportModel>> _read() async {
    final indexFile = File('${(await _dir()).path}/$_indexName');
    if (!indexFile.existsSync()) return [];
    try {
      final decoded = jsonDecode(await indexFile.readAsString());
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map(
            (json) => PendingActivationReportModel.fromJson(
              Map<String, dynamic>.from(json),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _write(List<PendingActivationReportModel> reports) async {
    final indexFile = File('${(await _dir()).path}/$_indexName');
    await indexFile.writeAsString(
      jsonEncode(reports.map((report) => report.toJson()).toList()),
    );
  }

  Future<int> migrateToSharedQueue(
    OfflineQueueLocalDatasource sharedQueue,
  ) async {
    final legacyItems = await getPending();
    if (legacyItems.isEmpty) return 0;

    var migrated = 0;
    for (final report in legacyItems) {
      final userId = report.userId.isNotEmpty ? report.userId : 'anonymous';
      final files = report.attachmentPaths.map(File.new).toList();

      await sharedQueue.enqueue(
        userId: userId,
        featureType: OfflineFeatureType.activation,
        payload: <String, dynamic>{
          'participant_id': report.participantId,
          'activity_title': report.activityTitle,
          if (report.notes != null) 'notes': report.notes,
          if (report.receiverNik != null) 'receiver_nik': report.receiverNik,
          if (report.receiverName != null) 'receiver_name': report.receiverName,
          if (report.lastError != null) 'last_error': report.lastError,
        },
        attachments: files,
        attachmentFieldKey: 'files[]',
      );
      await remove(report.id);
      migrated++;
    }
    return migrated;
  }

  Future<Directory> _dir() async {
    final base = await _rootDirectory();
    final dir = Directory('${base.path}/$_folderName');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
