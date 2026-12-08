import 'dart:io';

import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/bank_sampah/data/datasources/bank_sampah_remote_datasource.dart';
import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_location_model.dart';
import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_report_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/data/datasources/jaga_tanah_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_tanah/data/models/jaga_tanah_detail_model.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_category_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_detail_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/masyarakat/complaint/data/models/complaint_report_model.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_report_entity.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// In-memory demo implementation of [BankSampahRemoteDataSource].
class WebDemoBankSampahRemoteDataSource implements BankSampahRemoteDataSource {
  WebDemoBankSampahRemoteDataSource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  static const double _pricePerKg = 5000.0;

  static const List<BankSampahLocationModel> _demoLocations =
      <BankSampahLocationModel>[
        BankSampahLocationModel(
          id: '1',
          nama: 'Bank Sampah Melati RW 04',
          alamat: 'Jl. Melati No. 12, Kel. Sukamaju, Kec. Cibinong',
          kelurahan: 'Sukamaju',
          pengelola: 'Ibu Siti Aminah',
          kontak: '080000000101',
          latitude: -6.4818,
          longitude: 106.8445,
          distanceMeters: 240,
        ),
        BankSampahLocationModel(
          id: '2',
          nama: 'Bank Sampah Kenanga RW 02',
          alamat: 'Balai Warga RW 02, Kel. Sukamaju, Kec. Cibinong',
          kelurahan: 'Sukamaju',
          pengelola: 'Bpk. Hendra Wijaya',
          kontak: '080000000102',
          latitude: -6.4835,
          longitude: 106.8462,
          distanceMeters: 480,
        ),
        BankSampahLocationModel(
          id: '3',
          nama: 'Bank Sampah Mandiri Pakansari',
          alamat: 'Jl. Tegar Beriman No. 8, Kel. Pakansari, Kec. Cibinong',
          kelurahan: 'Pakansari',
          pengelola: 'Ibu Dewi Lestari',
          kontak: '080000000103',
          latitude: -6.4910,
          longitude: 106.8350,
          distanceMeters: 1250,
        ),
      ];

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  BankSampahLocationModel _findLocation(int bankId) {
    final target = bankId.toString();
    return _demoLocations.firstWhere(
      (loc) => loc.id == target,
      orElse: () => _demoLocations.first,
    );
  }

  BankSampahReportModel _mapToReportModel(Map<String, dynamic> raw) {
    final id = (raw['id'] ?? '').toString();
    final bankId = (raw['bank_id'] ?? '1').toString();
    final location = _findLocation(int.tryParse(bankId) ?? 1);
    final weightKg = (raw['weight_kg'] as num?)?.toDouble() ?? 0.0;
    final value =
        (raw['value'] as num?)?.toDouble() ?? (weightKg * _pricePerKg);
    final status = (raw['status'] ?? 'verified').toString();
    final statusLabel = (raw['status_label'] ?? _statusLabelFor(status))
        .toString();
    final createdAtRaw = raw['created_at']?.toString();
    final createdAt =
        DateTime.tryParse(createdAtRaw ?? '') ?? DateTime(2026, 12, 8, 9, 0);

    return BankSampahReportModel(
      id: id,
      bankSampahId: bankId,
      bankSampahNama:
          (raw['bank_name'] as String?) ?? location.nama,
      bankSampahRegion:
          (raw['bank_region'] as String?) ?? location.kelurahan,
      jenisSampah: (raw['waste_type'] ?? 'Organik').toString(),
      beratKg: weightKg,
      nilaiRupiah: value,
      status: status,
      statusLabel: statusLabel,
      fotoPath: raw['photo_path'] as String?,
      fotoUrl: raw['photo_url'] as String?,
      catatan: (raw['notes'] ?? '').toString(),
      petugasNama: (raw['officer_name'] ?? 'Budi Santoso').toString(),
      createdAt: createdAt,
    );
  }

  String _statusLabelFor(String status) {
    return switch (status) {
      'pending' => 'Menunggu',
      'rejected' => 'Ditolak',
      _ => 'Terverifikasi',
    };
  }

  void _syncSummary() {
    double totalKg = 0;
    double totalEarnings = 0;
    double verifiedKg = 0;
    double verifiedEarnings = 0;
    double pendingKg = 0;
    double pendingEarnings = 0;

    for (final item in _store.bankSampahSubmissions) {
      final kg = (item['weight_kg'] as num?)?.toDouble() ?? 0.0;
      final value = (item['value'] as num?)?.toDouble() ?? (kg * _pricePerKg);
      final status = (item['status'] ?? 'verified').toString();
      totalKg += kg;
      totalEarnings += value;
      if (status == 'pending') {
        pendingKg += kg;
        pendingEarnings += value;
      } else if (status == 'verified') {
        verifiedKg += kg;
        verifiedEarnings += value;
      }
    }

    _store.bankSampahSummary = <String, dynamic>{
      'total_weight_kg': totalKg,
      'total_points': (totalEarnings / 100).round(),
      'total_transactions': _store.bankSampahSubmissions.length,
      'total_pendapatan': totalEarnings,
      'verified_kg': verifiedKg,
      'verified_pendapatan': verifiedEarnings,
      'pending_kg': pendingKg,
      'pending_pendapatan': pendingEarnings,
    };
  }

  int _nextDepositId() {
    var maxId = 0;
    for (final item in _store.bankSampahSubmissions) {
      final parsed = int.tryParse((item['id'] ?? '').toString()) ?? 0;
      if (parsed > maxId) maxId = parsed;
    }
    return maxId + 1;
  }

  @override
  Future<BankSampahMyDepositsResponseModel> getMyDeposits({
    int? page,
    int? perPage,
    String? sortBy,
    String? sortDirection,
    int? bankId,
    String? wasteType,
  }) async {
    await _delay();

    var items = _store.bankSampahSubmissions.map(_mapToReportModel).toList();
    if (bankId != null) {
      final targetBank = bankId.toString();
      items = items.where((e) => e.bankSampahId == targetBank).toList();
    }
    if (wasteType != null && wasteType.trim().isNotEmpty) {
      final q = wasteType.trim().toLowerCase();
      items = items
          .where((e) => e.jenisSampah.toLowerCase().contains(q))
          .toList();
    }

    final isAsc = (sortDirection ?? 'desc').toLowerCase() == 'asc';
    items.sort((a, b) {
      final cmp = switch (sortBy) {
        'weight' => a.beratKg.compareTo(b.beratKg),
        'value' => a.nilaiRupiah.compareTo(b.nilaiRupiah),
        _ => a.createdAt.compareTo(b.createdAt),
      };
      return isAsc ? cmp : -cmp;
    });

    final safePerPage = (perPage ?? 20).clamp(1, 100);
    final total = items.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final safePage = (page ?? 1).clamp(1, lastPage);
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? const <BankSampahReportModel>[]
        : items.sublist(start, (start + safePerPage).clamp(0, total));

    final totalKg = items.fold<double>(0, (s, e) => s + e.beratKg);
    final totalPendapatan = items.fold<double>(0, (s, e) => s + e.nilaiRupiah);
    final verified = items.where((e) => e.status == 'verified');
    final pending = items.where((e) => e.status == 'pending');

    return BankSampahMyDepositsResponseModel(
      success: true,
      data: paged,
      summary: BankSampahSummaryModel(
        totalKg: totalKg,
        totalPendapatan: totalPendapatan,
        totalSetoran: total,
        verifiedKg: verified.fold(0, (s, e) => s + e.beratKg),
        verifiedPendapatan: verified.fold(0, (s, e) => s + e.nilaiRupiah),
        pendingKg: pending.fold(0, (s, e) => s + e.beratKg),
        pendingPendapatan: pending.fold(0, (s, e) => s + e.nilaiRupiah),
        conversionPricePerKg: _pricePerKg,
      ),
      meta: BankSampahMetaModel(
        total: total,
        currentPage: safePage,
        perPage: safePerPage,
        lastPage: lastPage,
      ),
    );
  }

  @override
  Future<List<BankSampahLocationModel>> getBankSampahMap() async {
    await _delay();
    return List<BankSampahLocationModel>.unmodifiable(_demoLocations);
  }

  @override
  Future<BankSampahReportModel> addDeposit({
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();

    final trimmedKey = idempotencyKey?.trim();
    if (trimmedKey != null && trimmedKey.isNotEmpty) {
      for (final item in _store.bankSampahSubmissions) {
        if (item['idempotency_key'] == trimmedKey) {
          return _mapToReportModel(item);
        }
      }
    }

    final location = _findLocation(bankId);
    final id = _nextDepositId();
    final value = (weightKg * _pricePerKg).roundToDouble();
    final photoUrl = photo != null
        ? photo.path
        : WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.general);
    final createdAt =
        DateTime.tryParse('${reportDate.trim()}T09:00:00Z') ?? DateTime.now();

    final entry = <String, dynamic>{
      'id': id,
      'bank_id': int.tryParse(location.id) ?? bankId,
      'bank_name': location.nama,
      'bank_region': location.kelurahan,
      'waste_type': wasteType.trim(),
      'weight_kg': weightKg,
      'value': value,
      'points_earned': (value / 100).round(),
      'status': 'pending',
      'status_label': 'Menunggu',
      'notes': notes?.trim() ?? '',
      'photo_url': photoUrl,
      'officer_name': _store.activeUser.name ?? 'Budi Santoso',
      'created_at': createdAt.toIso8601String(),
      if (trimmedKey != null && trimmedKey.isNotEmpty)
        'idempotency_key': trimmedKey,
    };

    _store.bankSampahSubmissions.insert(0, entry);
    _syncSummary();
    AppLogger.d('[WEB_DEMO_BANK_SAMPAH] Added deposit #$id');
    return _mapToReportModel(entry);
  }

  @override
  Future<BankSampahReportModel> updateDeposit({
    required int id,
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();
    final targetId = id.toString();
    final index = _store.bankSampahSubmissions.indexWhere(
      (item) => (item['id'] ?? '').toString() == targetId,
    );
    if (index == -1) {
      throw const NotFoundException('Data setoran bank sampah tidak ditemukan.');
    }

    final existing = Map<String, dynamic>.from(
      _store.bankSampahSubmissions[index],
    );
    final location = _findLocation(bankId);
    final value = (weightKg * _pricePerKg).roundToDouble();
    final createdAt =
        DateTime.tryParse('${reportDate.trim()}T09:00:00Z') ?? DateTime.now();

    existing['bank_id'] = int.tryParse(location.id) ?? bankId;
    existing['bank_name'] = location.nama;
    existing['bank_region'] = location.kelurahan;
    existing['waste_type'] = wasteType.trim();
    existing['weight_kg'] = weightKg;
    existing['value'] = value;
    existing['points_earned'] = (value / 100).round();
    existing['created_at'] = createdAt.toIso8601String();
    if (notes != null) {
      existing['notes'] = notes.trim();
    }
    if (photo != null) {
      existing['photo_url'] = photo.path;
    }

    _store.bankSampahSubmissions[index] = existing;
    _syncSummary();
    return _mapToReportModel(existing);
  }

  @override
  Future<void> deleteDeposit(int id) async {
    await _delay();
    final targetId = id.toString();
    final index = _store.bankSampahSubmissions.indexWhere(
      (item) => (item['id'] ?? '').toString() == targetId,
    );
    if (index == -1) {
      throw const NotFoundException('Data setoran bank sampah tidak ditemukan.');
    }
    _store.bankSampahSubmissions.removeAt(index);
    _syncSummary();
  }
}

/// In-memory demo implementation of [JagaTanahRemoteDatasource].
class WebDemoJagaTanahRemoteDatasource implements JagaTanahRemoteDatasource {
  WebDemoJagaTanahRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  static const List<JagaTanahCategoryEntity> _demoCategories =
      <JagaTanahCategoryEntity>[
        JagaTanahCategoryEntity(
          id: 1,
          code: 'VERIFIKASI_BATAS',
          label: 'Verifikasi Batas',
          colorHex: '#0D8E34',
          sortOrder: 1,
          children: <JagaTanahCategoryEntity>[
            JagaTanahCategoryEntity(
              id: 101,
              code: 'PATOK_HILANG',
              label: 'Patok Hilang / Bergeser',
              parentId: 1,
              colorHex: '#0D8E34',
              sortOrder: 1,
            ),
            JagaTanahCategoryEntity(
              id: 102,
              code: 'PENGUKURAN_ULANG',
              label: 'Pengukuran Ulang Batas',
              parentId: 1,
              colorHex: '#0D8E34',
              sortOrder: 2,
            ),
          ],
        ),
        JagaTanahCategoryEntity(
          id: 2,
          code: 'LAHAN_TERLANTAR',
          label: 'Lahan Terlantar',
          colorHex: '#D97706',
          sortOrder: 2,
          children: <JagaTanahCategoryEntity>[
            JagaTanahCategoryEntity(
              id: 201,
              code: 'LAHAN_KOSONG',
              label: 'Lahan Kosong Tidak Terawat',
              parentId: 2,
              colorHex: '#D97706',
              sortOrder: 1,
            ),
            JagaTanahCategoryEntity(
              id: 202,
              code: 'BANGUNAN_TERBENGKALAI',
              label: 'Bangunan Terbengkalai',
              parentId: 2,
              colorHex: '#D97706',
              sortOrder: 2,
            ),
          ],
        ),
        JagaTanahCategoryEntity(
          id: 3,
          code: 'SENGKETA_LAHAN',
          label: 'Sengketa & Penguasaan',
          colorHex: '#DC2626',
          sortOrder: 3,
          children: <JagaTanahCategoryEntity>[
            JagaTanahCategoryEntity(
              id: 301,
              code: 'KLAIM_GANDA',
              label: 'Klaim Ganda',
              parentId: 3,
              colorHex: '#DC2626',
              sortOrder: 1,
            ),
          ],
        ),
      ];

  static const List<JagaTanahRegionEntity> _provinces =
      <JagaTanahRegionEntity>[
        JagaTanahRegionEntity(id: '32', name: 'Jawa Barat', code: '32'),
        JagaTanahRegionEntity(id: '31', name: 'DKI Jakarta', code: '31'),
      ];

  static const Map<String, List<JagaTanahRegionEntity>> _regenciesByProvince =
      <String, List<JagaTanahRegionEntity>>{
        '32': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(
            id: '3201',
            name: 'Kabupaten Bogor',
            code: '3201',
          ),
          JagaTanahRegionEntity(
            id: '3276',
            name: 'Kota Depok',
            code: '3276',
          ),
        ],
        '31': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(
            id: '3174',
            name: 'Kota Jakarta Selatan',
            code: '3174',
          ),
        ],
      };

  static const Map<String, List<JagaTanahRegionEntity>> _districtsByRegency =
      <String, List<JagaTanahRegionEntity>>{
        '3201': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(id: '320101', name: 'Cibinong', code: '320101'),
          JagaTanahRegionEntity(
            id: '320102',
            name: 'Bojonggede',
            code: '320102',
          ),
        ],
        '3276': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(id: '327601', name: 'Pancoran Mas', code: '327601'),
        ],
        '3174': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(id: '317401', name: 'Jagakarsa', code: '317401'),
        ],
      };

  static const Map<String, List<JagaTanahRegionEntity>> _villagesByDistrict =
      <String, List<JagaTanahRegionEntity>>{
        '320101': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(
            id: '3201011001',
            name: 'Sukamaju',
            code: '3201011001',
          ),
          JagaTanahRegionEntity(
            id: '3201011002',
            name: 'Pakansari',
            code: '3201011002',
          ),
          JagaTanahRegionEntity(
            id: '3201011003',
            name: 'Cibinong',
            code: '3201011003',
          ),
        ],
        '320102': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(
            id: '3201022001',
            name: 'Bojong Baru',
            code: '3201022001',
          ),
        ],
        '327601': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(
            id: '3276011001',
            name: 'Depok Jaya',
            code: '3276011001',
          ),
        ],
        '317401': <JagaTanahRegionEntity>[
          JagaTanahRegionEntity(
            id: '3174011001',
            name: 'Srengseng Sawah',
            code: '3174011001',
          ),
        ],
      };

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  String _categoryLabelFor(int categoryId) {
    for (final cat in _demoCategories) {
      if (cat.id == categoryId) return cat.label;
    }
    return 'Verifikasi Batas';
  }

  String? _subCategoryLabelFor(int categoryId, int? subCategoryId) {
    if (subCategoryId == null) return null;
    for (final cat in _demoCategories) {
      if (cat.id == categoryId) {
        for (final sub in cat.children) {
          if (sub.id == subCategoryId) return sub.label;
        }
      }
    }
    return null;
  }

  List<LatLng> _extractPolygonPoints(
    Map<String, dynamic> raw,
    double lat,
    double lng,
  ) {
    final geo = raw['boundary_geojson'];
    if (geo is Map) {
      final coords = geo['coordinates'];
      if (coords is List && coords.isNotEmpty && coords.first is List) {
        final ring = coords.first as List;
        final pts = <LatLng>[];
        for (final item in ring) {
          if (item is List && item.length >= 2) {
            final pLng = (item[0] as num?)?.toDouble();
            final pLat = (item[1] as num?)?.toDouble();
            if (pLat != null && pLng != null) {
              pts.add(LatLng(pLat, pLng));
            }
          }
        }
        if (pts.length >= 4 && pts.first == pts.last) {
          pts.removeLast();
        }
        if (pts.length >= 3) return pts;
      }
    }
    const delta = 0.00045;
    return <LatLng>[
      LatLng(lat + delta, lng - delta),
      LatLng(lat + delta, lng + delta),
      LatLng(lat - delta, lng + delta),
      LatLng(lat - delta, lng - delta),
    ];
  }

  ComplaintReportModel _mapToReportModel(Map<String, dynamic> raw) {
    final id = (raw['id'] as num?)?.toInt() ??
        int.tryParse((raw['id'] ?? '').toString()) ??
        1;
    final status = (raw['status'] ?? 'submitted').toString();
    final statusLabel = switch (status) {
      'verified' => 'Terverifikasi',
      'in_progress' => 'Diproses',
      'rejected' => 'Ditolak',
      _ => 'Terkirim',
    };
    final photoUrl = (raw['photo_url'] as String?) ??
        WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.land);
    final createdAt =
        DateTime.tryParse((raw['created_at'] ?? '').toString()) ??
        DateTime(2026, 12, 4, 10, 15);

    return ComplaintReportModel(
      id: id,
      ticketNumber:
          (raw['ticket_number'] as String?) ??
          'JTN-2026-${id.toString().padLeft(4, '0')}',
      title: (raw['title'] ?? 'Laporan Lahan').toString(),
      description:
          (raw['description'] ??
                  'Verifikasi kondisi fisik serta batas bidang tanah warga.')
              .toString(),
      status: status,
      statusLabel: statusLabel,
      category: (raw['category'] ?? 'Verifikasi Batas').toString(),
      address:
          (raw['address'] ?? 'Blok C-04, Kel. Sukamaju, Kec. Cibinong')
              .toString(),
      latitude: (raw['latitude'] as num?)?.toDouble() ?? -6.4841,
      longitude: (raw['longitude'] as num?)?.toDouble() ?? 106.8472,
      reportedAt: createdAt,
      updatedAt: createdAt,
      pointsAwarded: status == 'verified' ? 50 : null,
      attachments: <ComplaintAttachmentModel>[
        ComplaintAttachmentModel(mimeType: 'image/webp', url: photoUrl),
      ],
    );
  }

  int _nextReportId() {
    var maxId = 0;
    for (final item in _store.jagaTanahReports) {
      final parsed = (item['id'] as num?)?.toInt() ??
          int.tryParse((item['id'] ?? '').toString()) ??
          0;
      if (parsed > maxId) maxId = parsed;
    }
    return maxId + 1;
  }

  @override
  Future<ComplaintPaginatedModel> getMyReports({
    int page = 1,
    int perPage = 20,
    String? status,
    String? category,
  }) async {
    await _delay();
    var items = _store.jagaTanahReports.map(_mapToReportModel).toList();

    if (status != null && status.trim().isNotEmpty) {
      final s = status.trim().toLowerCase();
      items = items.where((e) => e.status.toLowerCase() == s).toList();
    }
    if (category != null && category.trim().isNotEmpty) {
      final c = category.trim().toLowerCase();
      items = items
          .where((e) => e.category.toLowerCase().contains(c))
          .toList();
    }

    final safePerPage = perPage < 1 ? 20 : perPage;
    final total = items.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final safePage = page.clamp(1, lastPage);
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? const <ComplaintReportModel>[]
        : items.sublist(start, (start + safePerPage).clamp(0, total));

    return ComplaintPaginatedModel(
      data: paged,
      meta: ComplaintMetaModel(
        currentPage: safePage,
        lastPage: lastPage,
        perPage: safePerPage,
        total: total,
      ),
    );
  }

  @override
  Future<JagaTanahDetailModel> getReportDetail(String id) async {
    await _delay();
    final targetId = id.trim();
    final raw = _store.jagaTanahReports.firstWhere(
      (item) => (item['id'] ?? '').toString() == targetId,
      orElse: () => throw const NotFoundException(
        'Detail laporan Jaga Tanah tidak ditemukan.',
      ),
    );

    final lat = (raw['latitude'] as num?)?.toDouble() ?? -6.4841;
    final lng = (raw['longitude'] as num?)?.toDouble() ?? 106.8472;
    final polygonPoints = _extractPolygonPoints(raw, lat, lng);
    final summary = _mapToReportModel(raw);
    final photoUrl = (raw['photo_url'] as String?) ??
        WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.land);

    return JagaTanahDetailModel(
      JagaTanahDetailEntity(
        id: '${summary.id ?? targetId}',
        ticketNumber: summary.ticketNumber,
        title: summary.title,
        description: summary.description,
        status: summary.status,
        statusLabel: summary.statusLabel,
        category: summary.category,
        subCategory: raw['sub_category'] as String? ?? 'Patok Hilang / Bergeser',
        reportedAt: summary.reportedAt,
        updatedAt: summary.updatedAt,
        pointsAwarded: summary.pointsAwarded,
        address: summary.address,
        province: 'Jawa Barat',
        regency: 'Kabupaten Bogor',
        district: 'Cibinong',
        village: 'Sukamaju',
        latitude: lat,
        longitude: lng,
        polygonPoints: polygonPoints,
        geometryType: (raw['type'] as String?) ?? 'Polygon',
        estimatedArea: (raw['estimated_area'] as String?) ?? '625 m²',
        locationAccess:
            (raw['location_access'] as String?) ?? 'Akses jalan lingkungan beraspal',
        fieldCondition:
            (raw['field_condition'] as String?) ?? 'Terawat dengan patok sudut jelas',
        dominantLandCover:
            (raw['dominant_land_cover'] as String?) ?? 'Pekarangan / Semak ringan',
        visibleUsage:
            (raw['visible_usage'] as String?) ?? 'Lahan cadangan fasilitas warga',
        usageLevel: (raw['usage_level'] as String?) ?? 'Rendah',
        maintenanceStatus:
            (raw['maintenance_status'] as String?) ?? 'Terpantau berkala',
        conditionInfoSource: raw['condition_info_source'] as String?,
        tenureInfoSource:
            (raw['tenure_info_source'] as String?) ?? 'Arsip RT/RW setempat',
        possessionMarkers:
            (raw['possession_markers'] as String?) ?? 'Patok beton 4 sudut',
        conflictInfo:
            (raw['conflict_info'] as String?) ?? 'Tidak ada sengketa aktif',
        verifierUnit: 'Tim Verifikasi Wilayah Cibinong',
        verifierName: 'Budi Santoso',
        attachments: <ComplaintAttachmentEntity>[
          ComplaintAttachmentEntity(mimeType: 'image/webp', url: photoUrl),
        ],
        timeline: <ComplaintTimelineEntity>[
          ComplaintTimelineEntity(
            type: summary.status,
            description: 'Laporan dicatat pada sistem pemantauan wilayah.',
            actorName: _store.activeUser.name ?? 'Petugas Wilayah',
            createdAt: summary.reportedAt,
          ),
        ],
      ),
    );
  }

  @override
  Future<List<JagaTanahCategoryEntity>> getCategories() async {
    await _delay();
    return _demoCategories;
  }

  @override
  Future<List<JagaTanahRegionEntity>> getProvinces({
    bool forceRefresh = false,
  }) async {
    await _delay();
    return _provinces;
  }

  @override
  Future<List<JagaTanahRegionEntity>> getRegencies(
    String provinceId, {
    bool forceRefresh = false,
  }) async {
    await _delay();
    return _regenciesByProvince[provinceId.trim()] ?? const [];
  }

  @override
  Future<List<JagaTanahRegionEntity>> getDistricts(
    String regencyId, {
    bool forceRefresh = false,
  }) async {
    await _delay();
    return _districtsByRegency[regencyId.trim()] ?? const [];
  }

  @override
  Future<List<JagaTanahRegionEntity>> getVillages(
    String districtId, {
    bool forceRefresh = false,
  }) async {
    await _delay();
    return _villagesByDistrict[districtId.trim()] ?? const [];
  }

  @override
  Future<ComplaintReportModel> createReport({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    required int categoryId,
    int? subCategoryId,
    String type = 'point',
    String? locationAccess,
    String? fieldCondition,
    String? dominantLandCover,
    String? visibleUsage,
    String? usageLevel,
    String? maintenanceStatus,
    String? conditionInfoSource,
    String? tenureInfoSource,
    String? possessionMarkers,
    String? conflictInfo,
    Map<String, dynamic>? boundaryGeojson,
    String? estimatedArea,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();
    final id = _nextReportId();
    final now = DateTime.now().toIso8601String();
    final photoUrl = attachments.isNotEmpty
        ? attachments.first.path
        : WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.land);

    final entry = <String, dynamic>{
      'id': id,
      'ticket_number': 'JTN-2026-${id.toString().padLeft(4, '0')}',
      'title': title.trim(),
      'description': description.trim(),
      'address': address.trim(),
      'category': _categoryLabelFor(categoryId),
      if (_subCategoryLabelFor(categoryId, subCategoryId) != null)
        'sub_category': _subCategoryLabelFor(categoryId, subCategoryId),
      'status': 'submitted',
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
      'boundary_geojson': ?boundaryGeojson,
      'estimated_area': ?estimatedArea,
      'location_access': ?locationAccess,
      'field_condition': ?fieldCondition,
      'dominant_land_cover': ?dominantLandCover,
      'visible_usage': ?visibleUsage,
      'usage_level': ?usageLevel,
      'maintenance_status': ?maintenanceStatus,
      'condition_info_source': ?conditionInfoSource,
      'tenure_info_source': ?tenureInfoSource,
      'possession_markers': ?possessionMarkers,
      'conflict_info': ?conflictInfo,
      'photo_url': photoUrl,
      'created_at': now,
    };

    _store.jagaTanahReports.insert(0, entry);
    AppLogger.d('[WEB_DEMO_JAGA_TANAH] Created report #$id');
    return _mapToReportModel(entry);
  }

  @override
  Future<ComplaintReportModel> updateReport({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    required int categoryId,
    int? subCategoryId,
    String type = 'point',
    String? locationAccess,
    String? fieldCondition,
    String? dominantLandCover,
    String? visibleUsage,
    String? usageLevel,
    String? maintenanceStatus,
    String? conditionInfoSource,
    String? tenureInfoSource,
    String? possessionMarkers,
    String? conflictInfo,
    Map<String, dynamic>? boundaryGeojson,
    String? estimatedArea,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();
    final targetId = id.trim();
    final index = _store.jagaTanahReports.indexWhere(
      (item) => (item['id'] ?? '').toString() == targetId,
    );
    if (index == -1) {
      throw const NotFoundException('Laporan Jaga Tanah tidak ditemukan.');
    }

    final existing = Map<String, dynamic>.from(_store.jagaTanahReports[index]);
    existing['title'] = title.trim();
    existing['description'] = description.trim();
    existing['address'] = address.trim();
    existing['latitude'] = latitude;
    existing['longitude'] = longitude;
    existing['category'] = _categoryLabelFor(categoryId);
    final subLabel = _subCategoryLabelFor(categoryId, subCategoryId);
    if (subLabel != null) existing['sub_category'] = subLabel;
    existing['type'] = type;
    if (locationAccess != null) existing['location_access'] = locationAccess;
    if (fieldCondition != null) existing['field_condition'] = fieldCondition;
    if (dominantLandCover != null) {
      existing['dominant_land_cover'] = dominantLandCover;
    }
    if (visibleUsage != null) existing['visible_usage'] = visibleUsage;
    if (usageLevel != null) existing['usage_level'] = usageLevel;
    if (maintenanceStatus != null) {
      existing['maintenance_status'] = maintenanceStatus;
    }
    if (conditionInfoSource != null) {
      existing['condition_info_source'] = conditionInfoSource;
    }
    if (tenureInfoSource != null) {
      existing['tenure_info_source'] = tenureInfoSource;
    }
    if (possessionMarkers != null) {
      existing['possession_markers'] = possessionMarkers;
    }
    if (conflictInfo != null) existing['conflict_info'] = conflictInfo;
    if (boundaryGeojson != null) existing['boundary_geojson'] = boundaryGeojson;
    if (estimatedArea != null) existing['estimated_area'] = estimatedArea;
    if (attachments.isNotEmpty) existing['photo_url'] = attachments.first.path;

    _store.jagaTanahReports[index] = existing;
    return _mapToReportModel(existing);
  }

  @override
  Future<void> deleteReport(String id) async {
    await _delay();
    final targetId = id.trim();
    final index = _store.jagaTanahReports.indexWhere(
      (item) => (item['id'] ?? '').toString() == targetId,
    );
    if (index == -1) {
      throw const NotFoundException('Laporan Jaga Tanah tidak ditemukan.');
    }
    _store.jagaTanahReports.removeAt(index);
  }
}

/// In-memory demo implementation of [PipRemoteDatasource].
class WebDemoPipRemoteDatasource implements PipRemoteDatasource {
  WebDemoPipRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  static const String _recordTypeKey = 'record_type';
  static const String _typeProfile = 'student_profile';
  static const String _typeComplaint = 'complaint';

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  void _ensureComplaintsSeeded() {
    final hasComplaints = _store.pipApplications.any(
      (item) => item[_recordTypeKey] == _typeComplaint,
    );
    if (hasComplaints) return;

    _store.pipApplications.addAll(<Map<String, dynamic>>[
      <String, dynamic>{
        _recordTypeKey: _typeComplaint,
        'id': '101',
        'ticket_code': 'PIP-2026-0101',
        'category': PipComplaintCategory.kendalaDokumen.apiKey,
        'title': 'Klarifikasi Status SKTM Kelurahan',
        'description':
            'Berkas SKTM sudah diunggah ulang sesuai format terbaru kelurahan.',
        'phone_number': '080000000002',
        'status': PipComplaintStatus.diproses.apiKey,
        'created_at_label': '06 Des 2026, 10:30 WIB',
        'student_summary': 'Bagas Pratama • SDN Sukamaju 01',
        'admin_reply':
            'Berkas sedang dalam antrean verifikasi petugas kabupaten.',
        'admin_reply_at_label': '07 Des 2026, 09:15 WIB',
        'timeline': <Map<String, dynamic>>[
          <String, dynamic>{
            'title': 'Pengaduan Diterima',
            'subtitle': 'Tiket pengaduan berhasil tercatat di sistem.',
            'time_label': '06 Des 2026, 10:30 WIB',
            'is_completed': true,
            'is_active': false,
          },
          <String, dynamic>{
            'title': 'Sedang Diverifikasi',
            'subtitle': 'Petugas memeriksa kesesuaian dokumen SKTM.',
            'time_label': '07 Des 2026, 09:15 WIB',
            'is_completed': false,
            'is_active': true,
          },
        ],
      },
    ]);
  }

  Map<String, dynamic>? _findProfileEntry() {
    for (final item in _store.pipApplications) {
      if (item[_recordTypeKey] == _typeProfile) {
        return item;
      }
    }
    return null;
  }

  PipStudentProfileModel? _buildStudentProfile() {
    final profileEntry = _findProfileEntry();
    if (profileEntry != null) {
      return PipStudentProfileModel.fromJson(profileEntry);
    }
    if (_store.pipApplications.isEmpty) return null;
    final seed = _store.pipApplications.firstWhere(
      (item) => item[_recordTypeKey] != _typeComplaint,
      orElse: () => const <String, dynamic>{},
    );
    if (seed.isEmpty) return null;
    return PipStudentProfileModel(
      studentName: (seed['student_name'] ?? 'Bagas Pratama').toString(),
      nisn: (seed['nisn'] ?? '0123456789').toString(),
      nik: (seed['nik'] ?? '3201000000000099').toString(),
      schoolName: (seed['school_name'] ?? 'SDN Sukamaju 01').toString(),
      educationLevel: (seed['education_level'] ?? 'SD').toString(),
      gradeClass: (seed['grade_class'] ?? '5').toString(),
      parentName: _store.activeUser.name ?? 'Budi Santoso',
      parentPhone: _store.activeUser.phoneNumber ?? '080000000002',
      documents: <PipDocumentType, String>{
        PipDocumentType.fotoAnak: WebDemoMediaRegistry.instance.samplePathFor(
          WebDemoMediaKind.general,
        ),
      },
      documentFileNames: const <PipDocumentType, String>{
        PipDocumentType.fotoAnak: 'demo_kegiatan.webp',
      },
      submittedAt:
          DateTime.tryParse((seed['created_at'] ?? '').toString()) ??
          DateTime(2026, 12, 3, 9, 0),
    );
  }

  @override
  Future<PipAssistanceModel> getAssistanceRecord() async {
    await _delay();
    final student = _buildStudentProfile();
    final hasSubmittedProfile = _findProfileEntry() != null;

    return PipAssistanceModel(
      eligibilityStatus: PipEligibilityStatus.eligible,
      stage: hasSubmittedProfile
          ? PipStage.waitingDecree
          : PipStage.pendingStudentData,
      canEditStudent: true,
      academicYear: '2026/2027',
      semesterAmountRupiah: PipAssistanceRecord.defaultSemesterAmountRupiah,
      requiredDocuments: PipDocumentType.values,
      notice: PipEligibilityNoticeModel(
        title: PipEligibilityNotice.standard.title,
        summary: PipEligibilityNotice.standard.summary,
        childSummary: PipEligibilityNotice.standard.childSummary,
        termsAndConditions: PipEligibilityNotice.standard.termsAndConditions,
      ),
      decreeNumber: hasSubmittedProfile ? 'SK-PIP/2026/0412' : null,
      decreeDateLabel: hasSubmittedProfile ? '08 Desember 2026' : null,
      estimatedDisbursementLabel: hasSubmittedProfile
          ? 'Estimasi penyaluran Desember 2026'
          : 'Menunggu penerbitan Surat Keputusan',
      student: student,
      disbursements: const <PipDisbursementItemModel>[
        PipDisbursementItemModel(
          id: 'disb-1',
          academicYear: '2025/2026',
          semesterLabel: 'Semester Genap',
          amountRupiah: 450000,
          dateLabel: '18 Mei 2026',
          status: PipDisbursementStatus.berhasil,
          note: 'Tersalurkan ke rekening siswa penerima.',
        ),
      ],
    );
  }

  @override
  Future<PipAssistanceModel> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) async {
    await _delay();
    final docsJson = <String, dynamic>{};
    for (final entry in profile.documents.entries) {
      docsJson[entry.key.apiKey] = <String, dynamic>{
        'file_url': entry.value,
        'file_name': profile.displayFileNameFor(entry.key),
      };
    }

    final payload = <String, dynamic>{
      _recordTypeKey: _typeProfile,
      'student_name': profile.studentName.trim(),
      'nisn': profile.nisn.trim(),
      'nik': profile.nik.trim(),
      'school_name': profile.schoolName.trim(),
      'education_level': profile.educationLevel.trim(),
      'grade_class': profile.gradeClass.trim(),
      'parent_name': profile.parentName.trim(),
      'parent_phone': profile.parentPhone.trim(),
      'documents': docsJson,
      'submitted_at': DateTime.now().toIso8601String(),
    };

    final existingIdx = _store.pipApplications.indexWhere(
      (item) => item[_recordTypeKey] == _typeProfile,
    );
    if (existingIdx == -1) {
      _store.pipApplications.insert(0, payload);
    } else {
      _store.pipApplications[existingIdx] = payload;
    }

    AppLogger.d('[WEB_DEMO_PIP] Saved student profile');
    return getAssistanceRecord();
  }

  @override
  Future<PipComplaintPageModel> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    await _delay();
    _ensureComplaintsSeeded();

    final all = _store.pipApplications
        .where((item) => item[_recordTypeKey] == _typeComplaint)
        .map(PipComplaintTicketModel.fromJson)
        .toList();

    var filtered = List<PipComplaintTicketModel>.from(all);
    if (status != null) {
      filtered = filtered.where((e) => e.status == status).toList();
    }
    if (category != null) {
      filtered = filtered.where((e) => e.category == category).toList();
    }
    final q = search?.trim().toLowerCase() ?? '';
    if (q.isNotEmpty) {
      filtered = filtered
          .where(
            (e) =>
                e.title.toLowerCase().contains(q) ||
                e.ticketCode.toLowerCase().contains(q) ||
                e.description.toLowerCase().contains(q),
          )
          .toList();
    }

    final safePerPage = perPage < 1 ? 20 : perPage;
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final safePage = page.clamp(1, lastPage);
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? const <PipComplaintTicketModel>[]
        : filtered.sublist(start, (start + safePerPage).clamp(0, total));

    return PipComplaintPageModel(
      summary: PipComplaintSummaryModel(
        total: all.length,
        openCount: all.where((e) => e.status.isOpen).length,
        completedCount:
            all.where((e) => e.status == PipComplaintStatus.selesai).length,
      ),
      items: paged,
      currentPage: safePage,
      lastPage: lastPage,
      perPage: safePerPage,
      total: total,
      hasMore: safePage < lastPage,
    );
  }

  @override
  Future<PipComplaintTicketModel> getComplaintDetail(String id) async {
    await _delay();
    _ensureComplaintsSeeded();
    final target = id.trim();
    for (final item in _store.pipApplications) {
      if (item[_recordTypeKey] == _typeComplaint &&
          (item['id'] ?? '').toString() == target) {
        return PipComplaintTicketModel.fromJson(item);
      }
    }
    throw const NotFoundException('Tiket pengaduan PIP tidak ditemukan.');
  }

  @override
  Future<PipComplaintTicketModel> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    await _delay();
    _ensureComplaintsSeeded();

    var maxId = 100;
    for (final item in _store.pipApplications) {
      if (item[_recordTypeKey] == _typeComplaint) {
        final parsed = int.tryParse((item['id'] ?? '').toString()) ?? 0;
        if (parsed > maxId) maxId = parsed;
      }
    }
    final nextId = maxId + 1;
    final entry = <String, dynamic>{
      _recordTypeKey: _typeComplaint,
      'id': '$nextId',
      'ticket_code': 'PIP-2026-${nextId.toString().padLeft(4, '0')}',
      'category': category.apiKey,
      'title': title.trim(),
      'description': description.trim(),
      'phone_number': phoneNumber.trim(),
      'status': PipComplaintStatus.terkirim.apiKey,
      'created_at_label': 'Baru saja',
      if (attachmentPath != null && attachmentPath.trim().isNotEmpty)
        'attachment_url': attachmentPath.trim(),
      if (studentSummary != null && studentSummary.trim().isNotEmpty)
        'student_summary': studentSummary.trim(),
      'timeline': <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'Pengaduan Terkirim',
          'subtitle': 'Laporan pengaduan PIP diterima oleh sistem.',
          'time_label': 'Baru saja',
          'is_completed': true,
          'is_active': true,
        },
      ],
    };

    _store.pipApplications.insert(0, entry);
    AppLogger.d('[WEB_DEMO_PIP] Created complaint #$nextId');
    return PipComplaintTicketModel.fromJson(entry);
  }

  @override
  void cancelPending() {}
}
