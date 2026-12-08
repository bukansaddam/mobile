import 'package:akar/core/config/app_feature_flags.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/models/budidaya_ikan_report_model.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/models/budidaya_ikan_site_model.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';

/// Sumber data demo in-memory untuk Modul Jaga Budidaya Ikan sebelum backend aktif.
class JagaBudidayaIkanDemoDataSourceImpl
    implements JagaBudidayaIkanRemoteDataSource {
  static bool get isEnabled => AppFeatureFlags.isJagaBudidayaIkanDemoEnabled;

  final Duration simulatedDelay;
  final List<BudidayaIkanSiteModel> _sites;
  final List<BudidayaIkanReportModel> _reports;
  final Map<String, BudidayaIkanReportModel> _idempotencyStore = {};
  int _nextId = 108;

  JagaBudidayaIkanDemoDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _sites = _seedSites(),
       _reports = _seedReports();

  void reset() {
    _nextId = 108;
    _idempotencyStore.clear();
    _reports
      ..clear()
      ..addAll(_seedReports());
  }

  static List<BudidayaIkanSiteModel> _seedSites() {
    return const [
      BudidayaIkanSiteModel(
        id: 1,
        code: 'BDI-BDG-001',
        name: 'Kolam Bioflok Pokdakan Karya',
        address: 'Jl. Melati Raya No. 14, Kel. Sukamaju, Kec. Cibeunying Kidul',
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327311',
        districtName: 'Cibeunying Kidul',
        villageId: '3273111001',
        villageName: 'Sukamaju',
        latitude: -6.891234,
        longitude: 107.634567,
        defaultFishType: 'lele',
        defaultStage: 'grow_out',
        lastConditionStatus: 'critical',
      ),
      BudidayaIkanSiteModel(
        id: 2,
        code: 'BDI-BDG-002',
        name: 'Kolam Terpal RW 07 Babakan',
        address: 'Area Kebun Warga RW 07, Kel. Babakan, Kec. Sumur Bandung',
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327305',
        districtName: 'Sumur Bandung',
        villageId: '3273051002',
        villageName: 'Babakan',
        latitude: -6.917500,
        longitude: 107.603200,
        defaultFishType: 'nila',
        defaultStage: 'harvest',
        lastConditionStatus: 'normal',
      ),
      BudidayaIkanSiteModel(
        id: 3,
        code: 'BDI-BDG-003',
        name: 'Kolam Tanah Kelompok Tani Mekar',
        address: 'Jl. Dago Pojok No. 18, Kel. Dago, Kec. Coblong',
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327308',
        districtName: 'Coblong',
        villageId: '3273081004',
        villageName: 'Dago',
        latitude: -6.876400,
        longitude: 107.615100,
        defaultFishType: 'gurame',
        defaultStage: 'seeding',
        lastConditionStatus: 'maintenance',
      ),
      BudidayaIkanSiteModel(
        id: 4,
        code: 'BDI-BDG-004',
        name: 'Kolam Beton RW 03 Kiaracondong',
        address: 'Jl. Ibrahim Adjie No. 92, Kel. Babakan Sari, Kec. Kiaracondong',
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327316',
        districtName: 'Kiaracondong',
        villageId: '3273161001',
        villageName: 'Babakan Sari',
        latitude: -6.925500,
        longitude: 107.645800,
        defaultFishType: 'patin',
        defaultStage: 'grow_out',
        lastConditionStatus: 'normal',
      ),
      BudidayaIkanSiteModel(
        id: 5,
        code: 'BDI-BDG-005',
        name: 'Tambak Mini Udang Cempaka',
        address: 'Balai Warga RW 02, Kel. Cempaka Putih, Kec. Cibeunying Kidul',
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327311',
        districtName: 'Cibeunying Kidul',
        villageId: '3273111003',
        villageName: 'Cempaka Putih',
        latitude: -6.894120,
        longitude: 107.638901,
        defaultFishType: 'udang',
        defaultStage: 'preparation',
        lastConditionStatus: 'inactive',
      ),
    ];
  }

  static List<BudidayaIkanReportModel> _seedReports() {
    final now = DateTime.now();
    return [
      BudidayaIkanReportModel(
        id: 104,
        ticketNumber: 'BDI-2026-104',
        siteId: 1,
        siteCode: 'BDI-BDG-001',
        siteName: 'Kolam Bioflok Pokdakan Karya',
        isUnregisteredSite: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327311',
        districtName: 'Cibeunying Kidul',
        villageId: '3273111001',
        villageName: 'Sukamaju',
        address: 'Jl. Melati Raya No. 14, Kel. Sukamaju, Kec. Cibeunying Kidul',
        latitude: -6.891234,
        longitude: 107.634567,
        fishType: 'lele',
        cultivationStage: 'grow_out',
        conditionStatus: 'critical',
        urgencyLevel: 'high',
        issueTags: const ['water_quality', 'aerator_power', 'fish_disease'],
        title: 'Aerator mati & air kolam keruh berbau',
        description:
            'Pompa aerator rusak sejak semalam sehingga sirkulasi oksigen terhenti, air kolam keruh berbau, dan sebagian ikan mulai naik ke permukaan.',
        statusCode: 'in_progress',
        statusLabel: 'Diproses',
        adminNotes:
            'Penyuluh perikanan dijadwalkan survei kualitas air dan pengecekan bantuan aerator besok pukul 08:00 WIB.',
        pointsAwarded: 1,
        statusHistory: [
          BudidayaIkanStatusHistoryModel(
            status: 'in_progress',
            statusLabel: 'Diproses',
            note: 'Penyuluh dijadwalkan cek kualitas air & aerator besok pagi.',
            actorName: 'Admin Dinas Perikanan',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
          BudidayaIkanStatusHistoryModel(
            status: 'verified',
            statusLabel: 'Diverifikasi',
            note: 'Bukti foto GPS valid dan diteruskan untuk tindak lanjut.',
            actorName: 'Verifikator Wilayah',
            createdAt: now.subtract(const Duration(hours: 4)),
          ),
          BudidayaIkanStatusHistoryModel(
            status: 'pending',
            statusLabel: 'Menunggu Verifikasi',
            note: 'Laporan masuk dari petugas lapangan.',
            createdAt: now.subtract(const Duration(hours: 6)),
          ),
        ],
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      BudidayaIkanReportModel(
        id: 103,
        ticketNumber: 'BDI-2026-103',
        siteId: 2,
        siteCode: 'BDI-BDG-002',
        siteName: 'Kolam Terpal RW 07 Babakan',
        isUnregisteredSite: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327305',
        districtName: 'Sumur Bandung',
        villageId: '3273051002',
        villageName: 'Babakan',
        address: 'Area Kebun Warga RW 07, Kel. Babakan, Kec. Sumur Bandung',
        latitude: -6.917500,
        longitude: 107.603200,
        fishType: 'nila',
        cultivationStage: 'harvest',
        conditionStatus: 'normal',
        title: 'Pengecekan rutin — Kolam Terpal RW 07 siap panen',
        description:
            'Air kolam jernih, ikan nila aktif makan, estimasi panen berjalan lancar akhir pekan ini.',
        statusCode: 'pending',
        statusLabel: 'Menunggu Verifikasi',
        pointsAwarded: 0,
        statusHistory: [
          BudidayaIkanStatusHistoryModel(
            status: 'pending',
            statusLabel: 'Menunggu Verifikasi',
            note: 'Laporan masuk dari petugas lapangan.',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      BudidayaIkanReportModel(
        id: 102,
        ticketNumber: 'BDI-2026-102',
        siteId: 3,
        siteCode: 'BDI-BDG-003',
        siteName: 'Kolam Tanah Kelompok Tani Mekar',
        isUnregisteredSite: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327308',
        districtName: 'Coblong',
        villageId: '3273081004',
        villageName: 'Dago',
        address: 'Jl. Dago Pojok No. 18, Kel. Dago, Kec. Coblong',
        latitude: -6.876400,
        longitude: 107.615100,
        fishType: 'gurame',
        cultivationStage: 'seeding',
        conditionStatus: 'maintenance',
        urgencyLevel: 'medium',
        issueTags: const ['pond_damage', 'feed_seed_shortage'],
        title: 'Tanggul kolam rembes ringan & stok pakan menipis',
        description:
            'Terlihat rembesan kecil di sisi timur kolam tanah dan stok pakan benih tersisa untuk 3 hari.',
        statusCode: 'completed',
        statusLabel: 'Selesai',
        adminNotes: 'Bantuan terpal pelapis dan tambahan pakan telah disalurkan.',
        pointsAwarded: 1,
        statusHistory: [
          BudidayaIkanStatusHistoryModel(
            status: 'completed',
            statusLabel: 'Selesai',
            note: 'Penanganan selesai dan kolam kembali normal.',
            actorName: 'Admin Operasional',
            createdAt: now.subtract(const Duration(days: 2)),
          ),
          BudidayaIkanStatusHistoryModel(
            status: 'verified',
            statusLabel: 'Diverifikasi',
            note: 'Laporan valid.',
            actorName: 'Verifikator Wilayah',
            createdAt: now.subtract(const Duration(days: 3)),
          ),
        ],
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      BudidayaIkanReportModel(
        id: 101,
        ticketNumber: 'BDI-2026-101',
        siteId: 4,
        siteCode: 'BDI-BDG-004',
        siteName: 'Kolam Beton RW 03 Kiaracondong',
        isUnregisteredSite: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327316',
        districtName: 'Kiaracondong',
        villageId: '3273161001',
        villageName: 'Babakan Sari',
        address: 'Jl. Ibrahim Adjie No. 92, Kel. Babakan Sari, Kec. Kiaracondong',
        latitude: -6.925500,
        longitude: 107.645800,
        fishType: 'patin',
        cultivationStage: 'grow_out',
        conditionStatus: 'normal',
        title: 'Monitoring rutin kolam beton patin berjalan baik',
        description:
            'Sirkulasi air lancar, pertumbuhan ikan patin sehat dan tidak ada kendala teknis.',
        statusCode: 'verified',
        statusLabel: 'Diverifikasi',
        pointsAwarded: 1,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
      BudidayaIkanReportModel(
        id: 100,
        ticketNumber: 'BDI-2026-100',
        siteId: 5,
        siteCode: 'BDI-BDG-005',
        siteName: 'Tambak Mini Udang Cempaka',
        isUnregisteredSite: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327311',
        districtName: 'Cibeunying Kidul',
        villageId: '3273111003',
        villageName: 'Cempaka Putih',
        address: 'Balai Warga RW 02, Kel. Cempaka Putih, Kec. Cibeunying Kidul',
        latitude: -6.894120,
        longitude: 107.638901,
        fishType: 'udang',
        cultivationStage: 'empty',
        conditionStatus: 'inactive',
        urgencyLevel: 'low',
        issueTags: const ['no_manager'],
        title: 'Kolam kosong belum ada pengelola aktif bulan ini',
        description:
            'Bak tambak mini dalam kondisi bersih namun kosong karena pengelola lama berpindah domisili.',
        statusCode: 'rejected',
        statusLabel: 'Ditolak',
        rejectionReason: 'Sudah tercatat dalam agenda pendataan ulang pokdakan.',
        pointsAwarded: 0,
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(days: 6)),
      ),
    ];
  }

  @override
  Future<List<BudidayaIkanSiteModel>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final q = (search ?? '').trim().toLowerCase();
    var filtered = _sites.where((site) {
      if (provinceId != null &&
          provinceId.isNotEmpty &&
          site.provinceId != provinceId) {
        return false;
      }
      if (regencyId != null &&
          regencyId.isNotEmpty &&
          site.regencyId != regencyId) {
        return false;
      }
      if (districtId != null &&
          districtId.isNotEmpty &&
          site.districtId != districtId) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${site.name} ${site.code} ${site.address} ${site.districtName} ${site.villageName} ${site.defaultFishType ?? ''}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    if (lat != null && lng != null) {
      filtered = filtered.map((site) {
        final d = (site.latitude != null && site.longitude != null)
            ? _approxMeters(lat, lng, site.latitude!, site.longitude!)
            : null;
        return BudidayaIkanSiteModel(
          id: site.id,
          code: site.code,
          name: site.name,
          address: site.address,
          provinceId: site.provinceId,
          provinceName: site.provinceName,
          regencyId: site.regencyId,
          regencyName: site.regencyName,
          districtId: site.districtId,
          districtName: site.districtName,
          villageId: site.villageId,
          villageName: site.villageName,
          latitude: site.latitude,
          longitude: site.longitude,
          distanceMeters: d,
          defaultFishType: site.defaultFishType,
          defaultStage: site.defaultStage,
          lastConditionStatus: site.lastConditionStatus,
        );
      }).toList()
        ..sort(
          (a, b) => (a.distanceMeters ?? double.infinity).compareTo(
            b.distanceMeters ?? double.infinity,
          ),
        );
    }
    return filtered;
  }

  @override
  Future<BudidayaIkanMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? fishType,
    String? districtId,
    String? search,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final summary = _computeSummary();
    final q = (search ?? '').trim().toLowerCase();

    final filtered = _reports.where((r) {
      if (status != null && status.isNotEmpty && r.statusCode != status) {
        return false;
      }
      if (condition != null &&
          condition.isNotEmpty &&
          r.conditionStatus != condition) {
        return false;
      }
      if (fishType != null && fishType.isNotEmpty && r.fishType != fishType) {
        return false;
      }
      if (districtId != null &&
          districtId.isNotEmpty &&
          r.districtId != districtId) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${r.title} ${r.siteName} ${r.ticketNumber} ${r.address} ${r.districtName} ${r.villageName} ${r.fishType}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    final total = filtered.length;
    final lastPage = total == 0 ? 1 : (total / perPage).ceil();
    final start = (page - 1) * perPage;
    final pageItems = start >= total
        ? const <BudidayaIkanReportModel>[]
        : filtered.sublist(start, (start + perPage).clamp(0, total));

    return BudidayaIkanMyReportsResponseModel(
      summary: summary,
      items: pageItems,
      currentPage: page,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
    );
  }

  @override
  Future<BudidayaIkanReportModel> getReportDetail(int id) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    final index = _reports.indexWhere((e) => e.id == id);
    if (index < 0) {
      throw const ServerException(
        'Laporan Jaga Budidaya Ikan tidak ditemukan.',
        statusCode: 404,
      );
    }
    return _reports[index];
  }

  @override
  Future<BudidayaIkanReportModel> createReport(
    BudidayaIkanReportSubmissionParams params, {
    bool skipMediaPreparation = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final key = params.idempotencyKey?.trim();
    if (key != null && key.isNotEmpty && _idempotencyStore.containsKey(key)) {
      return _idempotencyStore[key]!;
    }

    final now = DateTime.now();
    final newId = _nextId++;
    final site = params.siteId != null
        ? _sites.where((s) => s.id == params.siteId).firstOrNull
        : null;

    final created = BudidayaIkanReportModel(
      id: newId,
      ticketNumber: 'BDI-2026-$newId',
      siteId: params.siteId,
      siteCode: site?.code,
      siteName: params.isUnregisteredSite
          ? (params.customSiteName ?? params.siteName)
          : (site?.name ?? params.siteName),
      isUnregisteredSite: params.isUnregisteredSite,
      provinceId: params.provinceId ?? site?.provinceId,
      provinceName: params.provinceName ?? site?.provinceName ?? '',
      regencyId: params.regencyId ?? site?.regencyId,
      regencyName: params.regencyName ?? site?.regencyName ?? '',
      districtId: params.districtId ?? site?.districtId,
      districtName: params.districtName ?? site?.districtName ?? '',
      villageId: params.villageId ?? site?.villageId,
      villageName: params.villageName ?? site?.villageName ?? '',
      address: params.address,
      latitude: params.latitude,
      longitude: params.longitude,
      fishType: params.fishType.apiValue,
      cultivationStage: params.cultivationStage.apiValue,
      conditionStatus: params.conditionStatus.apiValue,
      urgencyLevel: params.conditionStatus == BudidayaIkanConditionStatus.normal
          ? null
          : params.urgencyLevel?.apiValue,
      issueTags: params.conditionStatus == BudidayaIkanConditionStatus.normal
          ? const []
          : params.issueTags.map((e) => e.apiValue).toList(),
      title: params.title.trim(),
      description: params.description.trim(),
      attachments: _buildAttachments(params.attachmentPaths),
      statusCode: 'pending',
      statusLabel: 'Menunggu Verifikasi',
      pointsAwarded: 0,
      statusHistory: [
        BudidayaIkanStatusHistoryModel(
          status: 'pending',
          statusLabel: 'Menunggu Verifikasi',
          note: 'Laporan masuk dari petugas lapangan.',
          createdAt: now,
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );

    _reports.insert(0, created);
    if (key != null && key.isNotEmpty) {
      _idempotencyStore[key] = created;
    }
    return created;
  }

  @override
  Future<BudidayaIkanReportModel> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
    bool skipMediaPreparation = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final index = _reports.indexWhere((e) => e.id == id);
    if (index < 0) {
      throw const ServerException(
        'Laporan Jaga Budidaya Ikan tidak ditemukan.',
        statusCode: 404,
      );
    }
    final existing = _reports[index];
    final status = BudidayaIkanReportStatus.fromApi(existing.statusCode);
    if (!status.isEditable) {
      throw const ServerException(
        'Laporan sudah diverifikasi atau diproses sehingga tidak dapat diubah lagi.',
        statusCode: 409,
      );
    }

    final kept = params.existingAttachmentUrls
        .map((url) => BudidayaIkanAttachmentModel.fromDynamic(url))
        .toList();
    final added = _buildAttachments(params.attachmentPaths);
    final site = params.siteId != null
        ? _sites.where((s) => s.id == params.siteId).firstOrNull
        : null;

    final updated = BudidayaIkanReportModel(
      id: existing.id,
      ticketNumber: existing.ticketNumber,
      siteId: params.siteId,
      siteCode: site?.code,
      siteName: params.isUnregisteredSite
          ? (params.customSiteName ?? params.siteName)
          : (site?.name ?? params.siteName),
      isUnregisteredSite: params.isUnregisteredSite,
      provinceId: params.provinceId ?? site?.provinceId,
      provinceName: params.provinceName ?? site?.provinceName ?? '',
      regencyId: params.regencyId ?? site?.regencyId,
      regencyName: params.regencyName ?? site?.regencyName ?? '',
      districtId: params.districtId ?? site?.districtId,
      districtName: params.districtName ?? site?.districtName ?? '',
      villageId: params.villageId ?? site?.villageId,
      villageName: params.villageName ?? site?.villageName ?? '',
      address: params.address,
      latitude: params.latitude,
      longitude: params.longitude,
      fishType: params.fishType.apiValue,
      cultivationStage: params.cultivationStage.apiValue,
      conditionStatus: params.conditionStatus.apiValue,
      urgencyLevel: params.conditionStatus == BudidayaIkanConditionStatus.normal
          ? null
          : params.urgencyLevel?.apiValue,
      issueTags: params.conditionStatus == BudidayaIkanConditionStatus.normal
          ? const []
          : params.issueTags.map((e) => e.apiValue).toList(),
      title: params.title.trim(),
      description: params.description.trim(),
      attachments: [...kept, ...added],
      statusCode: existing.statusCode,
      statusLabel: existing.statusLabel,
      adminNotes: existing.adminNotes,
      rejectionReason: existing.rejectionReason,
      pointsAwarded: existing.pointsAwarded,
      statusHistory: existing.statusHistory,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );

    _reports[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteReport(int id) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final index = _reports.indexWhere((e) => e.id == id);
    if (index < 0) {
      throw const ServerException(
        'Laporan Jaga Budidaya Ikan tidak ditemukan.',
        statusCode: 404,
      );
    }
    final status = BudidayaIkanReportStatus.fromApi(_reports[index].statusCode);
    if (!status.isEditable) {
      throw const ServerException(
        'Laporan dengan status saat ini tidak dapat dihapus.',
        statusCode: 409,
      );
    }
    _reports.removeAt(index);
  }

  @override
  void cancelPending() {}

  BudidayaIkanSummaryModel _computeSummary() {
    var normal = 0;
    var maintenance = 0;
    var critical = 0;
    var inactive = 0;
    var pending = 0;
    var verified = 0;

    for (final r in _reports) {
      switch (BudidayaIkanConditionStatus.fromApi(r.conditionStatus)) {
        case BudidayaIkanConditionStatus.normal:
          normal++;
        case BudidayaIkanConditionStatus.maintenance:
          maintenance++;
        case BudidayaIkanConditionStatus.critical:
          critical++;
        case BudidayaIkanConditionStatus.inactive:
          inactive++;
      }
      final st = BudidayaIkanReportStatus.fromApi(r.statusCode);
      if (st.isEditable) {
        pending++;
      } else if (st == BudidayaIkanReportStatus.verified ||
          st == BudidayaIkanReportStatus.inProgress ||
          st == BudidayaIkanReportStatus.completed) {
        verified++;
      }
    }

    return BudidayaIkanSummaryModel(
      totalReports: _reports.length,
      normalCount: normal,
      maintenanceCount: maintenance,
      criticalCount: critical,
      inactiveCount: inactive,
      pendingCount: pending,
      verifiedCount: verified,
    );
  }

  List<BudidayaIkanAttachmentModel> _buildAttachments(List<String> paths) {
    return paths.map((p) {
      final lower = p.toLowerCase();
      final isVid =
          lower.endsWith('.mp4') ||
          lower.endsWith('.mov') ||
          lower.endsWith('.webm');
      return BudidayaIkanAttachmentModel(
        url: p,
        isVideo: isVid,
        name: p.split('/').last,
      );
    }).toList();
  }

  static double _approxMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dLat = (lat2 - lat1) * 111000;
    final dLng = (lng2 - lng1) * 111000;
    return (dLat * dLat + dLng * dLng) > 0
        ? (dLat.abs() + dLng.abs()) * 0.8
        : 0.0;
  }
}
