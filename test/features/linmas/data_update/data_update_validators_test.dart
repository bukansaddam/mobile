import 'package:akar/features/linmas/data_update/presentation/validators/data_update_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DataUpdateValidators.nik', () {
    test('returns null for valid 16-digit numeric NIK', () {
      expect(DataUpdateValidators.nik('3204051234560001'), isNull);
      expect(DataUpdateValidators.nik(' 3204051234560001 '), isNull);
    });

    test('returns error when null, empty, or whitespace-only', () {
      expect(DataUpdateValidators.nik(null), isNotNull);
      expect(DataUpdateValidators.nik(''), isNotNull);
      expect(DataUpdateValidators.nik('   '), isNotNull);
    });

    test('returns error when length is not 16 digits', () {
      expect(DataUpdateValidators.nik('320405123456000'), isNotNull);
      expect(DataUpdateValidators.nik('32040512345600012'), isNotNull);
    });

    test('returns error when containing non-numeric characters', () {
      expect(DataUpdateValidators.nik('320405123456000A'), isNotNull);
      expect(DataUpdateValidators.nik('3204-0512-3456-0001'), isNotNull);
    });
  });

  group('DataUpdateValidators.deriveGenderFromNik', () {
    test('returns m for male birth day 01..31', () {
      expect(DataUpdateValidators.deriveGenderFromNik('3204051708900001'), 'm');
      expect(DataUpdateValidators.deriveGenderFromNik('3174010101010001'), 'm');
      expect(DataUpdateValidators.deriveGenderFromNik('3174013112990001'), 'm');
    });

    test('returns f for female birth day 41..71', () {
      expect(DataUpdateValidators.deriveGenderFromNik('3204055708900001'), 'f');
      expect(DataUpdateValidators.deriveGenderFromNik('3174014101010001'), 'f');
      expect(DataUpdateValidators.deriveGenderFromNik('3174017112990001'), 'f');
    });

    test('returns null for invalid NIK length or out-of-range day digits', () {
      expect(DataUpdateValidators.deriveGenderFromNik(null), isNull);
      expect(DataUpdateValidators.deriveGenderFromNik('12345'), isNull);
      expect(DataUpdateValidators.deriveGenderFromNik('3204050008900001'), isNull);
      expect(DataUpdateValidators.deriveGenderFromNik('3204053508900001'), isNull);
      expect(DataUpdateValidators.deriveGenderFromNik('3204057508900001'), isNull);
    });
  });

  group('DataUpdateValidators.phone', () {
    test('returns null for valid 10 to 15 digit phone numbers', () {
      expect(DataUpdateValidators.phone('0812345678'), isNull);
      expect(DataUpdateValidators.phone('081234567890'), isNull);
      expect(DataUpdateValidators.phone('081234567890123'), isNull);
      expect(DataUpdateValidators.phone('+6281234567890'), isNull);
      expect(DataUpdateValidators.phone('0812-3456-7890'), isNull);
    });

    test('returns error when null or empty', () {
      expect(DataUpdateValidators.phone(null), isNotNull);
      expect(DataUpdateValidators.phone(''), isNotNull);
      expect(DataUpdateValidators.phone('   '), isNotNull);
    });

    test('returns error when fewer than 10 or more than 15 digits', () {
      expect(DataUpdateValidators.phone('081234567'), isNotNull);
      expect(DataUpdateValidators.phone('0812345678901234'), isNotNull);
    });

    test('returns error when containing letters or invalid symbols', () {
      expect(DataUpdateValidators.phone('08123abc456'), isNotNull);
      expect(DataUpdateValidators.phone('0812+345678'), isNotNull);
    });
  });

  group('DataUpdateValidators.email', () {
    test('returns null for valid non-placeholder email addresses', () {
      expect(DataUpdateValidators.email('agus@example.com'), isNull);
      expect(DataUpdateValidators.email(' agus.s+1@desa.go.id '), isNull);
    });

    test('returns error when null or empty', () {
      expect(DataUpdateValidators.email(null), isNotNull);
      expect(DataUpdateValidators.email(''), isNotNull);
      expect(DataUpdateValidators.email('   '), isNotNull);
    });

    test('returns error for malformed email addresses', () {
      expect(DataUpdateValidators.email('agus.example.com'), isNotNull);
      expect(DataUpdateValidators.email('agus@example'), isNotNull);
      expect(DataUpdateValidators.email('agus @example.com'), isNotNull);
      expect(DataUpdateValidators.email('@example.com'), isNotNull);
    });

    test('rejects @aslinmas.id placeholder domain case-insensitively', () {
      expect(
        DataUpdateValidators.email('officer123@aslinmas.id'),
        contains('@aslinmas.id'),
      );
      expect(
        DataUpdateValidators.email('OFFICER@ASLINMAS.ID'),
        contains('@aslinmas.id'),
      );
      expect(
        DataUpdateValidators.email(' officer@Aslinmas.Id '),
        contains('@aslinmas.id'),
      );
    });
  });

  group('DataUpdateValidators.requiredText', () {
    test('returns null for non-empty text', () {
      expect(
        DataUpdateValidators.requiredText('Agus Sunandar', label: 'Nama lengkap'),
        isNull,
      );
    });

    test('returns error mentioning label when null, empty, or whitespace', () {
      expect(
        DataUpdateValidators.requiredText(null, label: 'Alamat lengkap'),
        contains('Alamat lengkap'),
      );
      expect(
        DataUpdateValidators.requiredText('', label: 'Alamat'),
        contains('Alamat'),
      );
      expect(
        DataUpdateValidators.requiredText('   ', label: 'Nama'),
        contains('Nama'),
      );
    });
  });
}
