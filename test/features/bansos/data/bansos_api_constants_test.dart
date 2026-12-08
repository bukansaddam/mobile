import 'package:akar/core/constants/api_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decodes all encrypted bansos endpoints accurately', () {
    expect(ApiConstants.bansosPrograms, '/api/bansos/programs');
    expect(ApiConstants.bansosProgramDetail(12), '/api/bansos/programs/12');
    expect(ApiConstants.bansosGivers, '/api/bansos/givers');
    expect(
      ApiConstants.bansosProgramReceipts(12),
      '/api/bansos/programs/12/receipts',
    );
    expect(ApiConstants.bansosReceiptDetail(99), '/api/bansos/receipts/99');
  });
}
