import 'package:akar/core/services/google_speech_service.dart';
import 'package:akar/features/ai_chat/data/datasources/ai_chat_remote_datasource.dart';
import 'package:akar/features/ai_chat/data/models/ai_chat_models.dart';
import 'package:akar/features/ai_chat/domain/entities/ai_chat_entities.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:dio/dio.dart';

/// In-memory demo implementation of [AiChatRemoteDatasource] backed by
/// [WebDemoSessionStore].
class WebDemoAiChatRemoteDatasource implements AiChatRemoteDatasource {
  WebDemoAiChatRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<AiChatStatusModel> getStatus() async {
    await _delay();
    return AiChatStatusModel(enabled: _store.aiChatEnabled);
  }

  @override
  Future<List<AiChatSessionModel>> getSessions({String? search}) async {
    await _delay();
    final query = search?.trim().toLowerCase() ?? '';
    final list = _store.aiChatSessions.where((session) {
      if (query.isEmpty) return true;
      return session.title.toLowerCase().contains(query);
    }).toList();
    list.sort((a, b) {
      final aTime = a.updatedAt ?? a.createdAt ?? DateTime(1970);
      final bTime = b.updatedAt ?? b.createdAt ?? DateTime(1970);
      return bTime.compareTo(aTime);
    });
    return list;
  }

  @override
  Future<AiChatSessionModel> createSession({String? title}) async {
    await _delay();
    final now = DateTime.now();
    final id = _store.nextAiSessionId++;
    final resolvedTitle = (title != null && title.trim().isNotEmpty)
        ? title.trim()
        : 'Percakapan Baru';
    final session = AiChatSessionModel(
      id: id,
      title: resolvedTitle,
      createdAt: now,
      updatedAt: now,
    );
    _store.aiChatSessions.insert(0, session);
    _store.aiChatMessagesBySession[id] = <AiChatMessageModel>[];
    AppLogger.d('[WEB_DEMO_AI] Created AI chat session $id');
    return session;
  }

  @override
  Future<AiChatSessionDetailModel> getSessionDetail({
    required int sessionId,
    int limit = 20,
    int? beforeId,
  }) async {
    await _delay();
    final sessionIndex = _store.aiChatSessions.indexWhere(
      (s) => s.id == sessionId,
    );
    final session = sessionIndex >= 0
        ? _store.aiChatSessions[sessionIndex]
        : AiChatSessionModel(id: sessionId, title: 'Percakapan');

    final allMessages =
        _store.aiChatMessagesBySession[sessionId] ?? <AiChatMessageModel>[];

    final filtered = beforeId != null
        ? allMessages.where((m) => (m.id ?? 0) < beforeId).toList()
        : List<AiChatMessageModel>.from(allMessages);

    final start = filtered.length > limit ? filtered.length - limit : 0;
    final page = filtered.sublist(start);
    final nextBeforeId = start > 0 ? page.first.id : null;

    return AiChatSessionDetailModel(
      session: session,
      messages: page,
      nextBeforeId: nextBeforeId,
    );
  }

  @override
  Future<AiChatSessionModel> renameSession({
    required int sessionId,
    required String title,
  }) async {
    await _delay();
    final index = _store.aiChatSessions.indexWhere((s) => s.id == sessionId);
    final now = DateTime.now();
    if (index < 0) {
      final created = AiChatSessionModel(
        id: sessionId,
        title: title.trim(),
        createdAt: now,
        updatedAt: now,
      );
      _store.aiChatSessions.insert(0, created);
      return created;
    }
    final current = _store.aiChatSessions[index];
    final updated = AiChatSessionModel(
      id: current.id,
      title: title.trim().isNotEmpty ? title.trim() : current.title,
      createdAt: current.createdAt,
      updatedAt: now,
    );
    _store.aiChatSessions[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteSession(int sessionId) async {
    await _delay();
    _store.aiChatSessions.removeWhere((s) => s.id == sessionId);
    _store.aiChatMessagesBySession.remove(sessionId);
    AppLogger.d('[WEB_DEMO_AI] Deleted AI chat session $sessionId');
  }

  @override
  Future<AiChatSendResultModel> sendMessage({
    int? sessionId,
    required String message,
    CancelToken? cancelToken,
  }) async {
    await _delay();
    final now = DateTime.now();

    AiChatSessionModel session;
    if (sessionId != null) {
      final idx = _store.aiChatSessions.indexWhere((s) => s.id == sessionId);
      if (idx >= 0) {
        final existing = _store.aiChatSessions[idx];
        session = AiChatSessionModel(
          id: existing.id,
          title: existing.title,
          createdAt: existing.createdAt,
          updatedAt: now,
        );
        _store.aiChatSessions[idx] = session;
      } else {
        session = AiChatSessionModel(
          id: sessionId,
          title: _titleFromMessage(message),
          createdAt: now,
          updatedAt: now,
        );
        _store.aiChatSessions.insert(0, session);
      }
    } else {
      final newId = _store.nextAiSessionId++;
      session = AiChatSessionModel(
        id: newId,
        title: _titleFromMessage(message),
        createdAt: now,
        updatedAt: now,
      );
      _store.aiChatSessions.insert(0, session);
    }

    final messages = _store.aiChatMessagesBySession.putIfAbsent(
      session.id,
      () => <AiChatMessageModel>[],
    );

    final userMsg = AiChatMessageModel(
      id: _store.nextAiMessageId++,
      role: AiChatMessageRole.user,
      content: message.trim(),
      createdAt: now,
    );

    final replyText = _buildContextualReply(message);
    final assistantMsg = AiChatMessageModel(
      id: _store.nextAiMessageId++,
      role: AiChatMessageRole.assistant,
      content: replyText,
      createdAt: now.add(const Duration(milliseconds: 400)),
      references: const <AiChatReferenceModel>[
        AiChatReferenceModel(
          title: 'Panduan Layanan Terpadu Wilayah',
          source: 'Dokumentasi Operasional Warga',
        ),
      ],
    );

    messages
      ..add(userMsg)
      ..add(assistantMsg);

    AppLogger.d('[WEB_DEMO_AI] Added reply to session ${session.id}');
    return AiChatSendResultModel(
      session: session,
      userMessage: userMsg,
      assistantMessage: assistantMsg,
    );
  }

  String _titleFromMessage(String message) {
    final cleaned = message.trim();
    if (cleaned.isEmpty) return 'Percakapan Baru';
    if (cleaned.length <= 36) return cleaned;
    return '${cleaned.substring(0, 36)}...';
  }

  String _buildContextualReply(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('aduan') || lower.contains('lapor')) {
      return 'Untuk menyampaikan aduan warga, buka menu Aduan, pilih kategori yang sesuai, tambahkan titik lokasi pada peta serta foto pendukung, lalu tekan Kirim Laporan. Status penanganan dapat dipantau langsung di riwayat aduan.';
    }
    if (lower.contains('ronda') || lower.contains('jaga') || lower.contains('keamanan')) {
      return 'Jadwal ronda malam tersusun per regu di masing-masing pos keamanan lingkungan mulai pukul 22.00 hingga 04.00 WIB. Petugas dapat melakukan presensi kehadiran dan mencatat laporan situasi melalui menu Ronda Malam.';
    }
    if (lower.contains('bansos') || lower.contains('bantuan') || lower.contains('pip')) {
      return 'Informasi penyaluran bantuan sosial dan pengajuan dukungan pendidikan dapat diakses pada menu layanan terkait dengan melampirkan data identitas serta berkas pendukung yang berlaku.';
    }
    if (lower.contains('sampah') || lower.contains('mijel') || lower.contains('poin')) {
      return 'Setoran bank sampah dan minyak jelantah yang telah diverifikasi petugas akan otomatis menambah saldo poin partisipasi Anda dan dapat ditukarkan pada katalog voucher warga.';
    }
    return 'Terima kasih atas pertanyaan Anda mengenai "${message.trim()}". Anda dapat menggunakan menu layanan warga dan petugas yang tersedia di beranda untuk melihat informasi terbaru, mengirim laporan, maupun memantau status pengajuan secara langsung.';
  }
}

/// Demo speech-to-text service returning a fictional Indonesian transcript
/// without calling external network endpoints.
class WebDemoGoogleSpeechService extends GoogleSpeechService {
  WebDemoGoogleSpeechService({
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : super(dio: Dio());

  final Duration simulatedDelay;

  @override
  Future<String> transcribeAudioBytes(
    List<int> audioBytes, {
    int sampleRateHertz = 16000,
  }) async {
    if (audioBytes.isEmpty) {
      return '';
    }
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    AppLogger.d('[WEB_DEMO_SPEECH] Returning demo Indonesian transcript');
    return 'Laporan kondisi lingkungan RW 04 terpantau aman dan kondusif.';
  }
}
