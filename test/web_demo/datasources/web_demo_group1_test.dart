import 'dart:io';

import 'package:akar/features/ai_chat/domain/entities/ai_chat_entities.dart';
import 'package:akar/features/auth/data/mappers/auth_mapper.dart';
import 'package:akar/features/profile/domain/entities/update_profile_params.dart';
import 'package:akar/web_demo/datasources/web_demo_ai_speech_datasources.dart';
import 'package:akar/web_demo/datasources/web_demo_auth_profile_datasources.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late WebDemoSessionStore store;
  late WebDemoAuthRemoteDatasource authDatasource;
  late WebDemoProfileRemoteDatasource profileDatasource;
  late WebDemoAiChatRemoteDatasource aiChatDatasource;
  late WebDemoGoogleSpeechService speechService;

  setUp(() {
    store = WebDemoSessionStore.instance;
    store.reset();
    authDatasource = WebDemoAuthRemoteDatasource(
      store: store,
      simulatedDelay: Duration.zero,
    );
    profileDatasource = WebDemoProfileRemoteDatasource(
      store: store,
      simulatedDelay: Duration.zero,
    );
    aiChatDatasource = WebDemoAiChatRemoteDatasource(
      store: store,
      simulatedDelay: Duration.zero,
    );
    speechService = WebDemoGoogleSpeechService(
      simulatedDelay: Duration.zero,
    );
  });

  group('WebDemoSessionStore', () {
    test(
      'userForRole returns masyarakat with isMember=true and linmas with isMember=false, both with requiresDataUpdate=false and hasCompletedInitialQuiz=true',
      () {
        final masyarakat = store.userForRole(WebDemoRole.masyarakat).toDomain();
        final linmas = store.userForRole(WebDemoRole.linmas).toDomain();

        expect(masyarakat.name, 'Rina Wulandari');
        expect(masyarakat.isMember, isTrue);
        expect(masyarakat.requiresDataUpdate, isFalse);
        expect(masyarakat.hasCompletedInitialQuiz, isTrue);

        expect(linmas.name, 'Budi Santoso');
        expect(linmas.isMember, isFalse);
        expect(linmas.requiresDataUpdate, isFalse);
        expect(linmas.hasCompletedInitialQuiz, isTrue);
      },
    );

    test('seed fixtures use demo_assets/photos and contain no AKAR branding', () {
      final masyarakat = store.userForRole(WebDemoRole.masyarakat);
      final linmas = store.userForRole(WebDemoRole.linmas);

      expect(masyarakat.profilePic, startsWith('demo_assets/photos/'));
      expect(linmas.profilePic, startsWith('demo_assets/photos/'));
      expect(store.announcements, isNotEmpty);
      expect(store.complaints, isNotEmpty);
      expect(store.notifications, isNotEmpty);
      expect(store.vouchers, isNotEmpty);
      expect(store.surveys, isNotEmpty);
      expect(store.aiChatSessions, isNotEmpty);

      for (final item in store.announcements) {
        final serialized = item.toString().toUpperCase();
        expect(serialized.contains('AKAR'), isFalse);
      }
    });
  });

  group('WebDemoAuthRemoteDatasource', () {
    test('login switches role and returns valid AuthModel', () async {
      final authLinmas = await authDatasource.login(
        username: 'budi.santoso',
        password: 'demo-password',
        isOfficer: true,
      );
      expect(authLinmas.accessToken, isNotEmpty);
      expect(authLinmas.user.toDomain().isMember, isFalse);
      expect(store.activeRole, WebDemoRole.linmas);

      final authMasyarakat = await authDatasource.login(
        username: 'rina.wulandari',
        password: 'demo-password',
        isOfficer: false,
      );
      expect(authMasyarakat.user.toDomain().isMember, isTrue);
      expect(store.activeRole, WebDemoRole.masyarakat);
    });

    test('scanKtp returns fictional Indonesian e-KTP OCR result', () async {
      final ocr = await authDatasource.scanKtp(File('demo_ektp.jpg'));

      expect(ocr.name, 'CONTOH DEMO');
      expect(ocr.nik, isNotEmpty);
      expect(ocr.address, isNotEmpty);
    });
  });

  group('WebDemoProfileRemoteDatasource', () {
    test('updateProfile mutates stored user and reset() restores defaults', () async {
      final initial = await profileDatasource.getProfile();
      expect(initial.name, 'Rina Wulandari');

      final updated = await profileDatasource.updateProfile(
        const UpdateProfileParams(
          name: 'Rina Wijaya',
          address: 'Jl. Kenanga No. 8, Kec. Cibinong',
        ),
      );

      expect(updated.name, 'Rina Wijaya');
      expect(updated.address, 'Jl. Kenanga No. 8, Kec. Cibinong');

      final fetchedAfterUpdate = await profileDatasource.getProfile();
      expect(fetchedAfterUpdate.name, 'Rina Wijaya');

      store.reset();

      final restored = await profileDatasource.getProfile();
      expect(restored.name, 'Rina Wulandari');
    });
  });

  group('WebDemoAiChatRemoteDatasource', () {
    test(
      'sendMessage creates or appends contextual replies in session history',
      () async {
        final status = await aiChatDatasource.getStatus();
        expect(status.enabled, isTrue);

        final result = await aiChatDatasource.sendMessage(
          message: 'Bagaimana cara melapor aduan warga?',
        );

        expect(result.session, isNotNull);
        expect(result.assistantMessage.role, AiChatMessageRole.assistant);
        expect(result.assistantMessage.content, isNotEmpty);
        expect(
          result.assistantMessage.content.toUpperCase().contains('AKAR'),
          isFalse,
        );

        final detail = await aiChatDatasource.getSessionDetail(
          sessionId: result.session!.id,
        );
        expect(detail.messages.length, greaterThanOrEqualTo(2));
        expect(detail.messages.last.content, result.assistantMessage.content);
      },
    );
  });

  group('WebDemoGoogleSpeechService', () {
    test('transcribeAudioBytes returns Indonesian demo transcript', () async {
      final transcript = await speechService.transcribeAudioBytes([1, 2, 3, 4]);
      expect(transcript, isNotEmpty);
      expect(transcript.toUpperCase().contains('AKAR'), isFalse);

      final emptyTranscript = await speechService.transcribeAudioBytes(const []);
      expect(emptyTranscript, isEmpty);
    });
  });
}
