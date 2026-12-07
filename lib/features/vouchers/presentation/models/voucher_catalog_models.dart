import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_entity.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_status.dart';
import 'package:material_ui/material_ui.dart';

class VoucherCatalogItem {
  final String id;
  final String title;
  final String partnerName;
  final String category;
  final int pointsCost;
  final int quotaRemaining;
  final String validUntilLabel;
  final String description;
  final AkarIconName icon;

  const VoucherCatalogItem({
    required this.id,
    required this.title,
    required this.partnerName,
    required this.category,
    required this.pointsCost,
    required this.quotaRemaining,
    required this.validUntilLabel,
    required this.description,
    required this.icon,
  });

  VoucherCatalogItem copyWith({int? quotaRemaining}) {
    return VoucherCatalogItem(
      id: id,
      title: title,
      partnerName: partnerName,
      category: category,
      pointsCost: pointsCost,
      quotaRemaining: quotaRemaining ?? this.quotaRemaining,
      validUntilLabel: validUntilLabel,
      description: description,
      icon: icon,
    );
  }
}

// shortcut: in-memory voucher catalog demo, replace with server catalog & redeem-by-id endpoint when backend contract is ready.
class VoucherCatalogDemoStore {
  VoucherCatalogDemoStore._();

  static final VoucherCatalogDemoStore instance = VoucherCatalogDemoStore._();

  final ValueNotifier<List<VoucherCatalogItem>> catalogNotifier =
      ValueNotifier<List<VoucherCatalogItem>>(_seedCatalog());

  final ValueNotifier<List<VoucherEntity>> localRedeemedNotifier =
      ValueNotifier<List<VoucherEntity>>([]);

  final ValueNotifier<int> spentPointsNotifier = ValueNotifier<int>(0);

  int _sequence = 1;

  static List<VoucherCatalogItem> _seedCatalog() => const [
    VoucherCatalogItem(
      id: 'cat-pulsa-50',
      title: 'Voucher Pulsa & Paket Data Rp10.000',
      partnerName: 'Gerai AKAR',
      category: 'Komunikasi',
      pointsCost: 50,
      quotaRemaining: 12,
      validUntilLabel: 'Berlaku 30 hari',
      description: 'Dapat ditukarkan untuk pulsa atau paket data tugas.',
      icon: AkarIconName.smartphone,
    ),
    VoucherCatalogItem(
      id: 'cat-sembako-120',
      title: 'Voucher Sembako Koperasi',
      partnerName: 'Koperasi Warga',
      category: 'Kebutuhan Pokok',
      pointsCost: 120,
      quotaRemaining: 8,
      validUntilLabel: 'Berlaku 30 hari',
      description: 'Potongan paket beras dan minyak goreng di koperasi mitra.',
      icon: AkarIconName.shoppingBag,
    ),
    VoucherCatalogItem(
      id: 'cat-tugas-200',
      title: 'Voucher Perlengkapan Tugas Lapangan',
      partnerName: 'Posko Logistik',
      category: 'Perlengkapan',
      pointsCost: 200,
      quotaRemaining: 5,
      validUntilLabel: 'Berlaku 45 hari',
      description: 'Tukar dengan senter, jas hujan, atau rompi cadangan.',
      icon: AkarIconName.bolt,
    ),
    VoucherCatalogItem(
      id: 'cat-keluarga-300',
      title: 'Voucher Belanja Keluarga Rp50.000',
      partnerName: 'Mitra Swalayan Daerah',
      category: 'Belanja',
      pointsCost: 300,
      quotaRemaining: 4,
      validUntilLabel: 'Berlaku 60 hari',
      description: 'Potongan belanja kebutuhan rumah tangga di mitra terdaftar.',
      icon: AkarIconName.building,
    ),
  ];

  VoucherEntity? redeemCatalogItem({
    required VoucherCatalogItem item,
    required int currentDisplayedPoints,
    String? notes,
  }) {
    if (currentDisplayedPoints < item.pointsCost || item.quotaRemaining <= 0) {
      return null;
    }

    final code = 'VCR-KAT-${_sequence.toString().padLeft(3, '0')}';
    _sequence++;

    final trimmedNotes = notes?.trim();
    final voucher = VoucherEntity(
      id: 9000 + _sequence,
      code: code,
      pointsSpent: item.pointsCost,
      status: VoucherStatus.active,
      notes: (trimmedNotes != null && trimmedNotes.isNotEmpty)
          ? trimmedNotes
          : item.title,
      redeemedAt: DateTime.now(),
    );

    catalogNotifier.value = catalogNotifier.value
        .map(
          (entry) => entry.id == item.id
              ? entry.copyWith(quotaRemaining: entry.quotaRemaining - 1)
              : entry,
        )
        .toList();
    spentPointsNotifier.value = spentPointsNotifier.value + item.pointsCost;
    localRedeemedNotifier.value = [voucher, ...localRedeemedNotifier.value];
    return voucher;
  }

  void resetForTest() {
    _sequence = 1;
    catalogNotifier.value = _seedCatalog();
    localRedeemedNotifier.value = [];
    spentPointsNotifier.value = 0;
  }
}
