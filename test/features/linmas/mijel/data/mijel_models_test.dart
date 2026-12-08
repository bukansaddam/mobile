import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_deposit_model.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_location_model.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MijelDepositModel & MijelMyDepositsResponseModel', () {
    test('parses full contract payload with summary, items, meta, and photo url normalization', () {
      ApiConstants.setBaseUrlOverrideForTest('https://api.example.go.id');
      addTearDown(() => ApiConstants.setBaseUrlOverrideForTest(null));

      final json = <String, dynamic>{
        'success': true,
        'message': 'Daftar setoran mijel berhasil diambil.',
        'data': {
          'summary': {
            'total_deposits': 4,
            'total_volume_liter': 48.5,
            'total_value': 291000,
            'verified_volume_liter': 32.5,
            'verified_value': 195000,
            'pending_volume_liter': 8,
            'pending_value': 48000,
            'price_per_liter': 6000,
          },
          'items': [
            {
              'id': 41,
              'code': 'MJL-2026-041',
              'location': {
                'id': 2,
                'name': 'Titik Kumpul RW 02 Cempaka',
                'address': 'Balai Warga RW 02',
                'village_name': 'Cempaka Putih',
              },
              'volume_liter': '8.0',
              'price_per_liter': 6000,
              'total_value': 48000,
              'report_date': '2026-12-07',
              'status': 'rejected',
              'status_label': 'Ditolak',
              'rejection_reason': 'Minyak tercampur air',
              'notes': 'Catatan uji',
              'photo_url': '/storage/mijel/2026/12/deposit-41.webp',
              'created_at': '2026-12-07T16:15:00+07:00',
              'updated_at': '2026-12-07T16:20:00+07:00',
            },
          ],
          'meta': {
            'total': 4,
            'current_page': 1,
            'per_page': 10,
            'last_page': 2,
          },
        },
      };

      final model = MijelMyDepositsResponseModel.fromJson(json);
      final entity = model.toEntity();

      expect(entity.summary.totalDeposits, 4);
      expect(entity.summary.totalVolumeLiter, 48.5);
      expect(entity.summary.totalValue, 291000.0);
      expect(entity.summary.pricePerLiter, 6000.0);
      expect(entity.hasNextPage, isTrue);
      expect(entity.items, hasLength(1));

      final item = entity.items.first;
      expect(item.id, 41);
      expect(item.code, 'MJL-2026-041');
      expect(item.locationId, 2);
      expect(item.locationName, 'Titik Kumpul RW 02 Cempaka');
      expect(item.volumeLiter, 8.0);
      expect(item.status, MijelDepositStatus.rejected);
      expect(item.statusLabel, 'Ditolak');
      expect(item.rejectionReason, 'Minyak tercampur air');
      expect(item.photoUrl, 'https://api.example.go.id/storage/mijel/2026/12/deposit-41.webp');
    });

    test('parses empty items and null price_per_liter safely without hardcoded fallback', () {
      final json = <String, dynamic>{
        'data': {
          'summary': {
            'total_deposits': 0,
            'total_volume_liter': 0,
            'total_value': 0,
          },
          'items': [],
          'meta': {'total': 0, 'current_page': 1, 'per_page': 10, 'last_page': 1},
        },
      };

      final entity = MijelMyDepositsResponseModel.fromJson(json).toEntity();
      expect(entity.items, isEmpty);
      expect(entity.summary.pricePerLiter, isNull);
      expect(entity.hasNextPage, isFalse);
    });
  });

  group('MijelLocationsResponseModel', () {
    test('parses default_price_per_liter and nullable per-location price_per_liter', () {
      final json = <String, dynamic>{
        'data': {
          'default_price_per_liter': 6000,
          'items': [
            {
              'id': 1,
              'name': 'Titik Kumpul RW 04 Sukamaju',
              'address': 'Jl. Melati Raya No. 14',
              'village_name': 'Sukamaju',
              'latitude': -6.891234,
              'longitude': 107.634567,
              'price_per_liter': null,
              'is_active': true,
            },
            {
              'id': 2,
              'name': 'Titik Kumpul RW 02 Cempaka',
              'address': 'Balai Warga RW 02',
              'price_per_liter': 6500,
              'is_active': true,
            },
          ],
        },
      };

      final entity = MijelLocationsResponseModel.fromJson(json).toEntity();
      expect(entity.defaultPricePerLiter, 6000.0);
      expect(entity.locations, hasLength(2));
      expect(entity.locations[0].pricePerLiter, isNull);
      expect(entity.locations[1].pricePerLiter, 6500.0);
    });
  });
}
