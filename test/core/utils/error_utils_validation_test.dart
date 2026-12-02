import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ErrorUtils.toFailure preserves 422 field errors map', () {
    final dioError = DioException(
      requestOptions: RequestOptions(path: '/api/officer/data-update'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/api/officer/data-update'),
        statusCode: 422,
        data: {
          'success': false,
          'message': 'Data tidak valid',
          'errors': {
            'nik': ['NIK sudah digunakan'],
            'domicile_postal_code': ['Kode pos harus 5 digit'],
          },
        },
      ),
    );

    final failure = ErrorUtils.toFailure(dioError);
    expect(failure, isA<ValidationFailure>());
    final validation = failure as ValidationFailure;
    expect(validation.statusCode, 422);
    expect(validation.fieldErrors['nik'], ['NIK sudah digunakan']);
    expect(
      validation.fieldErrors['domicile_postal_code'],
      ['Kode pos harus 5 digit'],
    );
  });

  test('ErrorUtils.toFailure normalizes single string 422 field errors', () {
    final dioError = DioException(
      requestOptions: RequestOptions(path: '/api/officer/data-update'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/api/officer/data-update'),
        statusCode: 422,
        data: {
          'success': false,
          'message': 'Validation failed',
          'errors': {
            'email': 'Format email tidak valid',
            'empty_field': ['   ', null],
          },
        },
      ),
    );

    final failure = ErrorUtils.toFailure(dioError);
    expect(failure, isA<ValidationFailure>());
    final validation = failure as ValidationFailure;
    expect(validation.fieldErrors['email'], ['Format email tidak valid']);
    expect(validation.fieldErrors.containsKey('empty_field'), isFalse);
  });

  test('ErrorUtils.toFailure parses backend 422 array [{field, error}] format', () {
    final dioError = DioException(
      requestOptions: RequestOptions(path: '/api/officer/data-update'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/api/officer/data-update'),
        statusCode: 422,
        data: {
          'success': false,
          'message': 'Validasi gagal.',
          'errors': [
            {'field': 'nik', 'error': 'NIK sudah digunakan oleh petugas lain.'},
            {
              'field': 'email',
              'error': 'Email tidak boleh menggunakan domain @aslinmas.id.',
            },
            {'field': 'nik', 'error': 'Format NIK tidak valid.'},
          ],
        },
      ),
    );

    final failure = ErrorUtils.toFailure(dioError);
    expect(failure, isA<ValidationFailure>());
    final validation = failure as ValidationFailure;
    expect(validation.statusCode, 422);
    expect(validation.fieldErrors['nik'], [
      'NIK sudah digunakan oleh petugas lain.',
      'Format NIK tidak valid.',
    ]);
    expect(validation.fieldErrors['email'], [
      'Email tidak boleh menggunakan domain @aslinmas.id.',
    ]);
  });

  test('ApiConstants.officerDataUpdate decodes to /api/officer/data-update', () {
    expect(ApiConstants.officerDataUpdate, '/api/officer/data-update');
  });
}
