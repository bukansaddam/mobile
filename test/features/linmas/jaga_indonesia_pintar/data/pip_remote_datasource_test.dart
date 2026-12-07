import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  _StubAdapter(this.onFetch);

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('PIP DTO Models & PipRemoteDatasourceImpl', () {
    test('PipAssistanceModel parses full contract payload & null fallbacks', () {
      final full = PipAssistanceModel.fromJson({
        'eligibility_status': 'eligible',
        'stage': 'waiting_disbursement',
        'can_edit_student': false,
        'academic_year': '2025/2026',
        'semester_amount_rupiah': 450000,
        'decree_number': 'SK-PIP/2026/0142',
        'decree_date_label': '14 November 2026',
        'estimated_disbursement_label': 'Estimasi 14 hari kerja',
        'required_documents': [
          {'type': 'foto_anak'},
          {'type': 'kartu_keluarga'},
        ],
        'notice': {
          'title': 'Judul Custom',
          'summary': 'Ringkasan Custom',
          'child_summary': 'SD-SMK',
          'terms_and_conditions': ['Syarat 1'],
        },
        'student': {
          'student_name': 'Raka Pratama',
          'nisn': '0123456789',
          'nik': '3204051208140002',
          'school_name': 'SDN Cicalengka 01',
          'education_level': 'SD',
          'grade_class': '5',
          'parent_name': 'Agus Sunandar',
          'parent_phone': '081234567890',
          'submitted_at': '2026-11-02T09:30:00+07:00',
          'documents': {
            'foto_anak': {
              'file_url': 'http://192.168.110.23:5180/api/pip/files/108/foto_anak.webp',
              'file_name': 'foto_anak.webp',
            },
          },
        },
        'disbursements': [
          {
            'id': 'disb-1',
            'academic_year': '2025/2026',
            'semester_label': 'Semester 1',
            'amount_rupiah': 450000,
            'date_label': '18 Desember 2025',
            'status': 'berhasil',
            'note': 'Selesai',
          },
        ],
      }).toEntity();

      expect(full.eligibilityStatus, PipEligibilityStatus.eligible);
      expect(full.stage, PipStage.waitingDisbursement);
      expect(full.canEditStudent, isFalse);
      expect(full.requiredDocuments, [
        PipDocumentType.fotoAnak,
        PipDocumentType.kartuKeluarga,
      ]);
      expect(full.effectiveNotice.title, 'Judul Custom');
      expect(
        full.student?.documents[PipDocumentType.fotoAnak],
        'http://192.168.110.23:5180/api/pip/files/108/foto_anak.webp',
      );
      expect(full.student?.displayFileNameFor(PipDocumentType.fotoAnak), 'foto_anak.webp');
      expect(full.disbursements.single.status, PipDisbursementStatus.berhasil);

      final fallback = PipAssistanceModel.fromJson({
        'eligibility_status': 'not_started',
        'stage': 'pending_student_data',
        'academic_year': '2025/2026',
        'required_documents': null,
        'notice': null,
        'student': null,
        'disbursements': [],
      }).toEntity();

      expect(fallback.requiredDocuments.length, 5);
      expect(fallback.effectiveNotice, PipEligibilityNotice.standard);
      expect(fallback.semesterAmountRupiah, 450000);

      final started = PipAssistanceModel.fromJson({
        'eligibility_status': 'started',
        'stage': 'pending_student_data',
        'academic_year': '2025/2026',
        'disbursements': [],
      }).toEntity();
      expect(started.eligibilityStatus, PipEligibilityStatus.started);
      expect(started.canAccessProgramMenus, isTrue);
      expect(started.canEditStudent, isTrue);
    });

    test('submitStudentProfile skips unchanged remote URLs and uploads only local files', () async {
      final tempDir = await Directory.systemTemp.createTemp('pip_upload_test_');
      addTearDown(() => tempDir.delete(recursive: true));
      final localFile = File('${tempDir.path}/foto_baru.jpg');
      // Minimal JPEG SOI/EOI header so FileSecurityUtils validates cleanly.
      await localFile.writeAsBytes([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01, 0xFF, 0xD9]);

      FormData? capturedFormData;
      final dio = Dio(BaseOptions(baseUrl: 'http://192.168.110.23:5180'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        expect(options.path, '/api/pip/student');
        capturedFormData = options.data as FormData;
        return _jsonResponse({
          'success': true,
          'message': 'OK',
          'data': {
            'eligibility_status': 'eligible',
            'stage': 'waiting_decree',
            'can_edit_student': true,
            'academic_year': '2025/2026',
            'disbursements': [],
          },
        });
      });

      final ds = PipRemoteDatasourceImpl(
        dioClient: dio,
        skipImageCompression: true,
      );
      final profile = PipStudentProfile(
        studentName: 'Raka Pratama',
        nisn: '0123456789',
        nik: '3204051208140002',
        schoolName: 'SDN 01',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Agus',
        parentPhone: '081234567890',
        documents: {
          PipDocumentType.fotoAnak: localFile.path,
          PipDocumentType.kartuKeluarga: 'http://192.168.110.23:5180/api/pip/files/1/kk.webp',
          PipDocumentType.kartuPelajar: 'https://akaraslinmas.id/api/pip/files/1/kp.webp',
          PipDocumentType.sktm: 'https://akaraslinmas.id/api/pip/files/1/sktm.webp',
          PipDocumentType.suratPernyataanSekolah: 'https://akaraslinmas.id/api/pip/files/1/sps.webp',
        },
        submittedAt: DateTime(2026, 12, 7),
      );

      final result = await ds.submitStudentProfile(profile, isEdit: true);
      expect(result.stage, PipStage.waitingDecree);
      expect(capturedFormData, isNotNull);
      expect(
        capturedFormData!.files.map((e) => e.key).toList(),
        ['documents[foto_anak]'],
      );
      expect(
        Map.fromEntries(capturedFormData!.fields)['declaration_accepted'],
        '1',
      );
    });

    test('maps 422 field errors to ValidationException and 409 to ServerException(409)', () async {
      final dio422 = Dio(BaseOptions(baseUrl: 'http://192.168.110.23:5180'));
      dio422.httpClientAdapter = _StubAdapter((_) async {
        return _jsonResponse({
          'success': false,
          'message': 'Validasi data siswa gagal.',
          'errors': [
            {'field': 'nisn', 'error': 'NISN sudah terdaftar.'},
          ],
        }, statusCode: 422);
      });

      final ds422 = PipRemoteDatasourceImpl(
        dioClient: dio422,
        skipImageCompression: true,
      );
      final profile = PipStudentProfile(
        studentName: 'Raka Pratama',
        nisn: '0123456789',
        nik: '3204051208140002',
        schoolName: 'SDN 01',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Agus',
        parentPhone: '081234567890',
        documents: const {
          PipDocumentType.fotoAnak: 'https://example.com/1.webp',
        },
        submittedAt: DateTime(2026, 12, 7),
      );

      await expectLater(
        ds422.submitStudentProfile(profile, isEdit: true),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.errors?['nisn'],
            'nisn error',
            ['NISN sudah terdaftar.'],
          ),
        ),
      );

      final dio409 = Dio(BaseOptions(baseUrl: 'http://192.168.110.23:5180'));
      dio409.httpClientAdapter = _StubAdapter((_) async {
        return _jsonResponse({
          'success': false,
          'message': 'Data siswa sudah terkunci karena SK terbit.',
        }, statusCode: 409);
      });

      final ds409 = PipRemoteDatasourceImpl(
        dioClient: dio409,
        skipImageCompression: true,
      );
      await expectLater(
        ds409.submitStudentProfile(profile, isEdit: true),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 409),
        ),
      );
    });

    test('getComplaints sends pagination/status query params and parses summary & detail', () async {
      Map<String, dynamic>? capturedQuery;
      final dio = Dio(BaseOptions(baseUrl: 'http://192.168.110.23:5180'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        if (options.path == '/api/pip/complaints') {
          capturedQuery = options.queryParameters;
          return _jsonResponse({
            'success': true,
            'data': {
              'summary': {'total': 5, 'open_count': 3, 'completed_count': 2},
              'items': [
                {
                  'id': 24,
                  'ticket_code': '#PIP-2026-024',
                  'category': 'dana_belum_cair',
                  'title': 'Dana belum masuk',
                  'description': 'Cek pencairan',
                  'phone_number': '081234567890',
                  'status': 'selesai',
                  'created_at_label': '06 Des 2026',
                  'timeline': [],
                },
              ],
              'pagination': {
                'current_page': 2,
                'last_page': 3,
                'per_page': 20,
                'total': 2,
                'has_more': true,
              },
            },
          });
        }
        expect(options.path, '/api/pip/complaints/24');
        return _jsonResponse({
          'success': true,
          'data': {
            'id': 24,
            'ticket_code': '#PIP-2026-024',
            'category': 'dana_belum_cair',
            'title': 'Dana belum masuk',
            'description': 'Cek pencairan',
            'phone_number': '081234567890',
            'status': 'selesai',
            'created_at_label': '06 Des 2026',
            'admin_reply': 'Sudah ditransfer.',
            'timeline': [],
          },
        });
      });

      final ds = PipRemoteDatasourceImpl(dioClient: dio);
      final page = (await ds.getComplaints(
        status: PipComplaintStatus.selesai,
        category: PipComplaintCategory.danaBelumCair,
        search: '  rekening  ',
        page: 2,
        perPage: 20,
      )).toEntity();

      expect(capturedQuery, {
        'page': 2,
        'per_page': 20,
        'status': 'selesai',
        'category': 'dana_belum_cair',
        'search': 'rekening',
      });
      expect(page.summary.total, 5);
      expect(page.summary.openCount, 3);
      expect(page.summary.completedCount, 2);
      expect(page.hasMore, isTrue);

      final detail = (await ds.getComplaintDetail('24')).toEntity();
      expect(detail.id, '24');
      expect(detail.adminReply, 'Sudah ditransfer.');
    });
  });
}
