import 'package:akar/core/config/app_feature_flags.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_remote_datasource.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_deposit_model.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_location_model.dart';
import 'package:intl/intl.dart';

/// Sumber data demo in-memory sementara untuk Modul Mijel sebelum backend aktif.
///
/// Aktif otomatis saat `--dart-define=DEMO_MODE=true` (atau override `MIJEL_DEMO_MODE`).
class MijelDemoDataSourceImpl implements MijelRemoteDataSource {
  static bool get isEnabled => AppFeatureFlags.isMijelDemoEnabled;

  static const double _defaultPricePerLiter = 6000.0;

  final Duration simulatedDelay;
  final List<MijelLocationModel> _locations;
  final List<MijelDepositModel> _deposits;
  final Map<String, MijelDepositModel> _idempotencyStore = {};
  int _nextId = 46;

  MijelDemoDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _locations = _seedLocations(),
       _deposits = _seedDeposits();

  /// Restores deposits, idempotency cache, and ID counter to initial demo
  /// fixtures.
  void reset() {
    _deposits
      ..clear()
      ..addAll(_seedDeposits());
    _idempotencyStore.clear();
    _nextId = 46;
  }

  static List<MijelLocationModel> _seedLocations() {
    return const [
      MijelLocationModel(
        id: 1,
        name: 'Titik Kumpul RW 04 Sukamaju',
        address: 'Jl. Melati Raya No. 14, Kel. Sukamaju, Kec. Cibeunying',
        villageName: 'Sukamaju',
        districtName: 'Cibeunying',
        regencyName: 'Kota Bandung',
        managerName: 'Ibu Siti Aminah',
        phone: '081234567890',
        latitude: -6.891234,
        longitude: 107.634567,
      ),
      MijelLocationModel(
        id: 2,
        name: 'Titik Kumpul RW 02 Cempaka',
        address: 'Balai Warga RW 02, Kel. Cempaka Putih, Kec. Cibeunying',
        villageName: 'Cempaka Putih',
        districtName: 'Cibeunying',
        regencyName: 'Kota Bandung',
        managerName: 'Bpk. Hendra',
        phone: '081298765432',
        latitude: -6.894120,
        longitude: 107.638901,
      ),
      MijelLocationModel(
        id: 3,
        name: 'Titik Kumpul Pasar Baru',
        address: 'Area Pos Pengelola Pasar Baru Blok B, Kel. Babakan',
        villageName: 'Babakan',
        districtName: 'Sumur Bandung',
        regencyName: 'Kota Bandung',
        managerName: 'Ibu Rina',
        phone: '081355667788',
        latitude: -6.917500,
        longitude: 107.603200,
      ),
      MijelLocationModel(
        id: 4,
        name: 'Titik Kumpul RW 07 Melati',
        address: 'Pos Kamling RW 07, Kel. Melati Indah, Kec. Coblong',
        villageName: 'Melati Indah',
        districtName: 'Coblong',
        regencyName: 'Kota Bandung',
        managerName: 'Bpk. Agus',
        phone: '081277889900',
        latitude: -6.885400,
        longitude: 107.615100,
      ),
    ];
  }

  static List<MijelDepositModel> _seedDeposits() {
    final now = DateTime.now();
    final fmt = DateFormat('yyyy-MM-dd');
    final d0 = DateTime(now.year, now.month, now.day, 9, 30);
    final d1 = d0.subtract(const Duration(days: 1)).copyWith(hour: 16, minute: 15);
    final d3 = d0.subtract(const Duration(days: 3)).copyWith(hour: 10, minute: 40);
    final d5 = d0.subtract(const Duration(days: 5)).copyWith(hour: 14, minute: 20);

    return [
      MijelDepositModel(
        id: 42,
        code: 'MJL-${now.year}-042',
        locationId: 1,
        locationName: 'Titik Kumpul RW 04 Sukamaju',
        locationAddress: 'Jl. Melati Raya No. 14, Kel. Sukamaju, Kec. Cibeunying',
        locationVillage: 'Sukamaju',
        volumeLiter: 12.5,
        pricePerLiter: _defaultPricePerLiter,
        totalValue: 75000,
        reportDate: fmt.format(d0),
        status: 'verified',
        statusLabel: 'Terverifikasi',
        notes: 'Setoran minyak goreng bekas warga RT 03 dalam 2 jerigen bersih.',
        createdAt: d0,
        updatedAt: d0,
      ),
      MijelDepositModel(
        id: 41,
        code: 'MJL-${now.year}-041',
        locationId: 2,
        locationName: 'Titik Kumpul RW 02 Cempaka',
        locationAddress: 'Balai Warga RW 02, Kel. Cempaka Putih, Kec. Cibeunying',
        locationVillage: 'Cempaka Putih',
        volumeLiter: 8.0,
        pricePerLiter: _defaultPricePerLiter,
        totalValue: 48000,
        reportDate: fmt.format(d1),
        status: 'pending',
        statusLabel: 'Menunggu',
        notes: 'Menunggu pengecekan ulang petugas titik kumpul RW 02.',
        createdAt: d1,
        updatedAt: d1,
      ),
      MijelDepositModel(
        id: 39,
        code: 'MJL-${now.year}-039',
        locationId: 3,
        locationName: 'Titik Kumpul Pasar Baru',
        locationAddress: 'Area Pos Pengelola Pasar Baru Blok B, Kel. Babakan',
        locationVillage: 'Babakan',
        volumeLiter: 20.0,
        pricePerLiter: _defaultPricePerLiter,
        totalValue: 120000,
        reportDate: fmt.format(d3),
        status: 'verified',
        statusLabel: 'Terverifikasi',
        createdAt: d3,
        updatedAt: d3,
      ),
      MijelDepositModel(
        id: 37,
        code: 'MJL-${now.year}-037',
        locationId: 4,
        locationName: 'Titik Kumpul RW 07 Melati',
        locationAddress: 'Pos Kamling RW 07, Kel. Melati Indah, Kec. Coblong',
        locationVillage: 'Melati Indah',
        volumeLiter: 8.0,
        pricePerLiter: _defaultPricePerLiter,
        totalValue: 48000,
        reportDate: fmt.format(d5),
        status: 'rejected',
        statusLabel: 'Ditolak',
        rejectionReason:
            'Minyak tercampur sisa air dan endapan berlebih saat pengecekan fisik.',
        createdAt: d5,
        updatedAt: d5,
      ),
    ];
  }

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<MijelMyDepositsResponseModel> getMyDeposits({
    int page = 1,
    int perPage = 10,
    String sortBy = 'date',
    String sortDirection = 'desc',
    int? locationId,
    String? dateFrom,
    String? dateTo,
  }) async {
    await _delay();

    var filtered = List<MijelDepositModel>.from(_deposits);
    if (locationId != null) {
      filtered = filtered.where((d) => d.locationId == locationId).toList();
    }
    if (dateFrom != null && dateFrom.trim().isNotEmpty) {
      final from = dateFrom.trim();
      filtered = filtered
          .where((d) => d.reportDate.compareTo(from) >= 0)
          .toList();
    }
    if (dateTo != null && dateTo.trim().isNotEmpty) {
      final to = dateTo.trim();
      filtered = filtered.where((d) => d.reportDate.compareTo(to) <= 0).toList();
    }

    final isAsc = sortDirection.toLowerCase() == 'asc';
    filtered.sort((a, b) {
      final cmp = switch (sortBy) {
        'volume' => a.volumeLiter.compareTo(b.volumeLiter),
        'value' => a.totalValue.compareTo(b.totalValue),
        _ => a.createdAt.compareTo(b.createdAt),
      };
      return isAsc ? cmp : -cmp;
    });

    final totalVolume = filtered.fold<double>(
      0.0,
      (sum, item) => sum + item.volumeLiter,
    );
    final totalValue = filtered.fold<double>(
      0.0,
      (sum, item) => sum + item.totalValue,
    );
    final verifiedItems = filtered.where((e) => e.status == 'verified');
    final pendingItems = filtered.where((e) => e.status == 'pending');

    final summary = MijelSummaryModel(
      totalDeposits: filtered.length,
      totalVolumeLiter: totalVolume,
      totalValue: totalValue,
      verifiedVolumeLiter: verifiedItems.fold(
        0.0,
        (s, e) => s + e.volumeLiter,
      ),
      verifiedValue: verifiedItems.fold(0.0, (s, e) => s + e.totalValue),
      pendingVolumeLiter: pendingItems.fold(0.0, (s, e) => s + e.volumeLiter),
      pendingValue: pendingItems.fold(0.0, (s, e) => s + e.totalValue),
      pricePerLiter: _defaultPricePerLiter,
    );

    final safePerPage = perPage < 1 ? 10 : perPage;
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final safePage = page.clamp(1, lastPage);
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? const <MijelDepositModel>[]
        : filtered.sublist(start, (start + safePerPage).clamp(0, total));

    return MijelMyDepositsResponseModel(
      summary: summary,
      items: paged,
      meta: MijelMetaModel(
        total: total,
        currentPage: safePage,
        perPage: safePerPage,
        lastPage: lastPage,
      ),
    );
  }

  @override
  Future<MijelLocationsResponseModel> getLocations({
    String? search,
    double? lat,
    double? lng,
  }) async {
    await _delay();
    var items = List<MijelLocationModel>.from(_locations);
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      items = items
          .where(
            (loc) =>
                loc.name.toLowerCase().contains(q) ||
                loc.address.toLowerCase().contains(q) ||
                loc.villageName.toLowerCase().contains(q),
          )
          .toList();
    }
    return MijelLocationsResponseModel(
      defaultPricePerLiter: _defaultPricePerLiter,
      items: items,
    );
  }

  @override
  Future<MijelDepositModel> createDeposit({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();

    final trimmedKey = idempotencyKey?.trim();
    if (trimmedKey != null &&
        trimmedKey.isNotEmpty &&
        _idempotencyStore.containsKey(trimmedKey)) {
      return _idempotencyStore[trimmedKey]!;
    }

    final location = _locations.where((l) => l.id == locationId).firstOrNull;
    if (location == null) {
      throw const ValidationException(
        'Titik kumpul mijel tidak ditemukan.',
        errors: {
          'location_id': ['Titik kumpul mijel yang dipilih tidak aktif.'],
        },
      );
    }
    if (volumeLiter < 0.1) {
      throw const ValidationException(
        'Volume tidak valid.',
        errors: {
          'volume_liter': ['Volume minyak jelantah minimal 0,1 liter.'],
        },
      );
    }

    final rate = location.pricePerLiter ?? _defaultPricePerLiter;
    final totalValue = (volumeLiter * rate).roundToDouble();
    final id = _nextId++;
    final now = DateTime.now();
    final trimmedPhoto = photoPath?.trim();

    final created = MijelDepositModel(
      id: id,
      code: 'MJL-${now.year}-${id.toString().padLeft(3, '0')}',
      locationId: location.id,
      locationName: location.name,
      locationAddress: location.address,
      locationVillage: location.villageName,
      volumeLiter: volumeLiter,
      pricePerLiter: rate,
      totalValue: totalValue,
      reportDate: reportDate,
      status: 'pending',
      statusLabel: 'Menunggu',
      notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
      photoUrl: (trimmedPhoto != null && trimmedPhoto.isNotEmpty)
          ? trimmedPhoto
          : null,
      createdAt: now,
      updatedAt: now,
    );

    _deposits.insert(0, created);
    if (trimmedKey != null && trimmedKey.isNotEmpty) {
      _idempotencyStore[trimmedKey] = created;
    }
    return created;
  }

  @override
  Future<MijelDepositModel> updateDeposit({
    required int id,
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    bool removePhoto = false,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();

    final index = _deposits.indexWhere((d) => d.id == id);
    if (index == -1) {
      throw const NotFoundException('Setoran mijel tidak ditemukan.');
    }

    final existing = _deposits[index];
    if (existing.status != 'pending') {
      throw const ServerException(
        'Setoran ini sudah diverifikasi atau ditolak sehingga tidak dapat diubah lagi.',
        statusCode: 409,
      );
    }

    final location = _locations.where((l) => l.id == locationId).firstOrNull;
    if (location == null) {
      throw const ValidationException(
        'Titik kumpul mijel tidak ditemukan.',
        errors: {
          'location_id': ['Titik kumpul mijel yang dipilih tidak aktif.'],
        },
      );
    }

    final rate = location.pricePerLiter ?? _defaultPricePerLiter;
    final totalValue = (volumeLiter * rate).roundToDouble();
    final trimmedPhoto = photoPath?.trim();
    final nextPhoto = (trimmedPhoto != null && trimmedPhoto.isNotEmpty)
        ? trimmedPhoto
        : (removePhoto ? null : existing.photoUrl);

    final updated = MijelDepositModel(
      id: existing.id,
      code: existing.code,
      locationId: location.id,
      locationName: location.name,
      locationAddress: location.address,
      locationVillage: location.villageName,
      volumeLiter: volumeLiter,
      pricePerLiter: rate,
      totalValue: totalValue,
      reportDate: reportDate,
      status: existing.status,
      statusLabel: existing.statusLabel,
      rejectionReason: existing.rejectionReason,
      notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
      photoUrl: nextPhoto,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );

    _deposits[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteDeposit(int id) async {
    await _delay();

    final index = _deposits.indexWhere((d) => d.id == id);
    if (index == -1) {
      throw const NotFoundException('Setoran mijel tidak ditemukan.');
    }
    if (_deposits[index].status != 'pending') {
      throw const ServerException(
        'Setoran dengan status saat ini tidak dapat dihapus.',
        statusCode: 409,
      );
    }
    _deposits.removeAt(index);
  }

  @override
  void cancelPending() {}
}
