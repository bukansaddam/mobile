import 'package:akar/core/config/app_feature_flags.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_report_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_unit_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';

/// Sumber data demo in-memory untuk Modul Jaga Incinerator sebelum backend aktif.
class JagaIncineratorDemoDataSourceImpl
    implements JagaIncineratorRemoteDataSource {
  static bool get isEnabled => AppFeatureFlags.isJagaIncineratorDemoEnabled;

  final Duration simulatedDelay;
  final List<IncineratorUnitModel> _units;
  final List<IncineratorReportModel> _reports;
  final Map<String, IncineratorReportModel> _idempotencyStore = {};
  int _nextId = 108;

  JagaIncineratorDemoDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _units = _seedUnits(),
       _reports = _seedReports();

  void reset() {
    _nextId = 108;
    _idempotencyStore.clear();
    _reports
      ..clear()
      ..addAll(_seedReports());
  }

  static List<IncineratorUnitModel> _seedUnits() {
    return const [
      IncineratorUnitModel(
        id: 1,
        code: 'INC-BDG-001',
        name: 'Incinerator TPS RW 04 Sukamaju',
        address: 'Jl. Melati Raya No. 14, Kel. Sukamaju, Kec. Cibeunying',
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
        lastConditionStatus: 'normal',
      ),
      IncineratorUnitModel(
        id: 2,
        code: 'INC-BDG-002',
        name: 'Incinerator Pasar Baru Blok B',
        address: 'Area Belakang Pasar Baru, Kel. Babakan, Kec. Sumur Bandung',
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
        lastConditionStatus: 'broken',
      ),
      IncineratorUnitModel(
        id: 3,
        code: 'INC-BDG-003',
        name: 'Incinerator RW 02 Cempaka',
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
        lastConditionStatus: 'maintenance',
      ),
      IncineratorUnitModel(
        id: 4,
        code: 'INC-BDG-004',
        name: 'Incinerator TPS Coblong Utara',
        address: 'Jl. Dago Pojok No. 8, Kel. Dago, Kec. Coblong',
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
        lastConditionStatus: 'normal',
      ),
      IncineratorUnitModel(
        id: 5,
        code: 'INC-BDG-005',
        name: 'Incinerator Kiaracondong Timur',
        address: 'Jl. Ibrahim Adjie No. 92, Kel. Babakan Sari, Kec. Kiaracondong',
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327312',
        districtName: 'Kiaracondong',
        villageId: '3273121001',
        villageName: 'Babakan Sari',
        latitude: -6.923800,
        longitude: 107.646200,
        lastConditionStatus: 'inactive',
      ),
    ];
  }

  static List<IncineratorReportModel> _seedReports() {
    final now = DateTime.now();
    final t0 = now.subtract(const Duration(hours: 2));
    final t1 = now.subtract(const Duration(days: 1, hours: 3));
    final t2 = now.subtract(const Duration(days: 2, hours: 5));
    final t4 = now.subtract(const Duration(days: 4));
    final t6 = now.subtract(const Duration(days: 6));

    return [
      IncineratorReportModel(
        id: 105,
        ticketNumber: 'INC-${now.year}-105',
        unitId: 3,
        unitCode: 'INC-BDG-003',
        unitName: 'Incinerator RW 02 Cempaka',
        isUnregisteredUnit: false,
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
        conditionStatus: 'maintenance',
        urgencyLevel: 'medium',
        issueTags: const ['chimney_smoke', 'fuel_power'],
        title: 'Cerobong berasap pekat & suplai solar menipis',
        description:
            'Saat pengoperasian pagi hari, asap keluar lebih pekat dari biasanya dan stok bahan bakar tersisa sedikit.',
        attachments: const [
          IncineratorAttachmentModel(
            url: 'demo://incinerator_maintenance.webp',
            isVideo: false,
            name: 'foto_cerobong.webp',
          ),
        ],
        statusCode: 'pending',
        statusLabel: 'Menunggu Verifikasi',
        statusHistory: [
          IncineratorStatusHistoryModel(
            status: 'pending',
            statusLabel: 'Menunggu Verifikasi',
            note: 'Laporan dikirim oleh petugas lapangan.',
            createdAt: t0,
          ),
        ],
        createdAt: t0,
        updatedAt: t0,
      ),
      IncineratorReportModel(
        id: 104,
        ticketNumber: 'INC-${now.year}-104',
        unitId: 2,
        unitCode: 'INC-BDG-002',
        unitName: 'Incinerator Pasar Baru Blok B',
        isUnregisteredUnit: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327305',
        districtName: 'Sumur Bandung',
        villageId: '3273051002',
        villageName: 'Babakan',
        address: 'Area Belakang Pasar Baru, Kel. Babakan, Kec. Sumur Bandung',
        latitude: -6.917500,
        longitude: 107.603200,
        conditionStatus: 'broken',
        urgencyLevel: 'high',
        issueTags: const ['burn_chamber', 'waste_pileup'],
        title: 'Pintu ruang bakar patah & sampah menumpuk',
        description:
            'Engsel pintu ruang bakar patah sehingga unit tidak bisa dinyalakan dan sampah pasar mulai menumpuk di sekitar TPS.',
        attachments: const [
          IncineratorAttachmentModel(
            url: 'demo://incinerator_broken_1.webp',
            isVideo: false,
            name: 'ruang_bakar.webp',
          ),
        ],
        statusCode: 'in_progress',
        statusLabel: 'Diproses',
        adminNotes:
            'Tim teknisi dinas dijadwalkan melakukan pengelasan engsel ruang bakar besok pukul 09.00 WIB.',
        pointsAwarded: 1,
        statusHistory: [
          IncineratorStatusHistoryModel(
            status: 'in_progress',
            statusLabel: 'Diproses',
            note: 'Teknisi wilayah ditugaskan ke lokasi Pasar Baru.',
            actorName: 'Admin Operasional',
            createdAt: t1.add(const Duration(hours: 4)),
          ),
          IncineratorStatusHistoryModel(
            status: 'verified',
            statusLabel: 'Diverifikasi',
            note: 'Laporan terverifikasi valid.',
            actorName: 'Verifikator Wilayah',
            createdAt: t1.add(const Duration(hours: 2)),
          ),
          IncineratorStatusHistoryModel(
            status: 'pending',
            statusLabel: 'Menunggu Verifikasi',
            note: 'Laporan masuk dari petugas lapangan.',
            createdAt: t1,
          ),
        ],
        createdAt: t1,
        updatedAt: t1.add(const Duration(hours: 4)),
      ),
      IncineratorReportModel(
        id: 103,
        ticketNumber: 'INC-${now.year}-103',
        unitId: 1,
        unitCode: 'INC-BDG-001',
        unitName: 'Incinerator TPS RW 04 Sukamaju',
        isUnregisteredUnit: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327311',
        districtName: 'Cibeunying Kidul',
        villageId: '3273111001',
        villageName: 'Sukamaju',
        address: 'Jl. Melati Raya No. 14, Kel. Sukamaju, Kec. Cibeunying',
        latitude: -6.891234,
        longitude: 107.634567,
        conditionStatus: 'normal',
        title: 'Kondisi Beroperasi Normal — Incinerator TPS RW 04 Sukamaju',
        description:
            'Pengecekan rutin pagi hari: pembakaran berjalan lancar, suhu stabil, dan area sekitar bersih.',
        attachments: const [
          IncineratorAttachmentModel(
            url: 'demo://incinerator_normal.webp',
            isVideo: false,
            name: 'cek_rutin.webp',
          ),
        ],
        statusCode: 'verified',
        statusLabel: 'Diverifikasi',
        adminNotes: 'Terima kasih atas laporan pengecekan rutin wilayah RW 04.',
        pointsAwarded: 1,
        statusHistory: [
          IncineratorStatusHistoryModel(
            status: 'verified',
            statusLabel: 'Diverifikasi',
            note: 'Laporan pengecekan rutin terverifikasi.',
            actorName: 'Verifikator Wilayah',
            createdAt: t2.add(const Duration(hours: 1)),
          ),
          IncineratorStatusHistoryModel(
            status: 'pending',
            statusLabel: 'Menunggu Verifikasi',
            note: 'Laporan dikirim oleh petugas lapangan.',
            createdAt: t2,
          ),
        ],
        createdAt: t2,
        updatedAt: t2.add(const Duration(hours: 1)),
      ),
      IncineratorReportModel(
        id: 102,
        ticketNumber: 'INC-${now.year}-102',
        unitId: 4,
        unitCode: 'INC-BDG-004',
        unitName: 'Incinerator TPS Coblong Utara',
        isUnregisteredUnit: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327308',
        districtName: 'Coblong',
        villageId: '3273081004',
        villageName: 'Dago',
        address: 'Jl. Dago Pojok No. 8, Kel. Dago, Kec. Coblong',
        latitude: -6.876400,
        longitude: 107.615100,
        conditionStatus: 'normal',
        title: 'Kondisi Beroperasi Normal — Incinerator TPS Coblong Utara',
        description:
            'Unit beroperasi normal, operator hadir sesuai jadwal shift pagi.',
        attachments: const [
          IncineratorAttachmentModel(
            url: 'demo://incinerator_coblong.webp',
            isVideo: false,
            name: 'coblong.webp',
          ),
        ],
        statusCode: 'completed',
        statusLabel: 'Selesai',
        pointsAwarded: 1,
        statusHistory: [
          IncineratorStatusHistoryModel(
            status: 'completed',
            statusLabel: 'Selesai',
            note: 'Arsip pengecekan selesai.',
            actorName: 'Admin Operasional',
            createdAt: t4.add(const Duration(hours: 3)),
          ),
          IncineratorStatusHistoryModel(
            status: 'pending',
            statusLabel: 'Menunggu Verifikasi',
            note: 'Laporan masuk.',
            createdAt: t4,
          ),
        ],
        createdAt: t4,
        updatedAt: t4.add(const Duration(hours: 3)),
      ),
      IncineratorReportModel(
        id: 101,
        ticketNumber: 'INC-${now.year}-101',
        unitId: 5,
        unitCode: 'INC-BDG-005',
        unitName: 'Incinerator Kiaracondong Timur',
        isUnregisteredUnit: false,
        provinceId: '32',
        provinceName: 'Jawa Barat',
        regencyId: '3273',
        regencyName: 'Kota Bandung',
        districtId: '327312',
        districtName: 'Kiaracondong',
        villageId: '3273121001',
        villageName: 'Babakan Sari',
        address: 'Jl. Ibrahim Adjie No. 92, Kel. Babakan Sari, Kec. Kiaracondong',
        latitude: -6.923800,
        longitude: 107.646200,
        conditionStatus: 'inactive',
        urgencyLevel: 'low',
        issueTags: const ['no_operator'],
        title: 'Unit tidak aktif sementara karena operator libur',
        description: 'Unit belum dinyalakan sejak pagi karena tidak ada operator.',
        attachments: const [
          IncineratorAttachmentModel(
            url: 'demo://incinerator_inactive.webp',
            isVideo: false,
            name: 'kiaracondong.webp',
          ),
        ],
        statusCode: 'rejected',
        statusLabel: 'Ditolak',
        rejectionReason:
            'Foto unit kurang jelas dan tidak memperlihatkan papan kode unit di lokasi.',
        statusHistory: [
          IncineratorStatusHistoryModel(
            status: 'rejected',
            statusLabel: 'Ditolak',
            note: 'Foto tidak memenuhi syarat verifikasi.',
            actorName: 'Verifikator Wilayah',
            createdAt: t6.add(const Duration(hours: 2)),
          ),
          IncineratorStatusHistoryModel(
            status: 'pending',
            statusLabel: 'Menunggu Verifikasi',
            note: 'Laporan dikirim.',
            createdAt: t6,
          ),
        ],
        createdAt: t6,
        updatedAt: t6.add(const Duration(hours: 2)),
      ),
    ];
  }

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<List<IncineratorUnitModel>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) async {
    await _delay();
    var items = List<IncineratorUnitModel>.from(_units);
    if (provinceId != null && provinceId.trim().isNotEmpty) {
      items = items.where((u) => u.provinceId == provinceId.trim()).toList();
    }
    if (regencyId != null && regencyId.trim().isNotEmpty) {
      items = items.where((u) => u.regencyId == regencyId.trim()).toList();
    }
    if (districtId != null && districtId.trim().isNotEmpty) {
      items = items.where((u) => u.districtId == districtId.trim()).toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      items = items
          .where(
            (u) =>
                u.name.toLowerCase().contains(q) ||
                u.code.toLowerCase().contains(q) ||
                u.address.toLowerCase().contains(q) ||
                u.villageName.toLowerCase().contains(q) ||
                u.districtName.toLowerCase().contains(q),
          )
          .toList();
    }
    return items;
  }

  @override
  Future<IncineratorMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? districtId,
    String? search,
  }) async {
    await _delay();

    final summary = IncineratorSummaryModel(
      totalReports: _reports.length,
      normalCount: _reports
          .where((r) => r.conditionStatus == 'normal')
          .length,
      maintenanceCount: _reports
          .where((r) => r.conditionStatus == 'maintenance')
          .length,
      brokenCount: _reports
          .where((r) => r.conditionStatus == 'broken')
          .length,
      inactiveCount: _reports
          .where((r) => r.conditionStatus == 'inactive')
          .length,
      pendingCount: _reports
          .where((r) => r.statusCode == 'pending' || r.statusCode == 'new')
          .length,
      verifiedCount: _reports
          .where(
            (r) =>
                r.statusCode == 'verified' ||
                r.statusCode == 'in_progress' ||
                r.statusCode == 'completed',
          )
          .length,
    );

    var filtered = List<IncineratorReportModel>.from(_reports);
    if (status != null && status.trim().isNotEmpty) {
      final s = status.trim().toLowerCase();
      filtered = filtered
          .where((r) => r.statusCode.toLowerCase() == s)
          .toList();
    }
    if (condition != null && condition.trim().isNotEmpty) {
      final c = condition.trim().toLowerCase();
      filtered = filtered
          .where((r) => r.conditionStatus.toLowerCase() == c)
          .toList();
    }
    if (districtId != null && districtId.trim().isNotEmpty) {
      final d = districtId.trim();
      filtered = filtered
          .where((r) => r.districtId == d || r.districtName == d)
          .toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      filtered = filtered
          .where(
            (r) =>
                r.unitName.toLowerCase().contains(q) ||
                r.title.toLowerCase().contains(q) ||
                r.address.toLowerCase().contains(q) ||
                r.villageName.toLowerCase().contains(q) ||
                r.districtName.toLowerCase().contains(q) ||
                r.ticketNumber.toLowerCase().contains(q),
          )
          .toList();
    }

    final safePerPage = perPage < 1 ? 10 : perPage;
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final safePage = page.clamp(1, lastPage);
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? const <IncineratorReportModel>[]
        : filtered.sublist(start, (start + safePerPage).clamp(0, total));

    return IncineratorMyReportsResponseModel(
      summary: summary,
      items: paged,
      currentPage: safePage,
      lastPage: lastPage,
      perPage: safePerPage,
      total: total,
    );
  }

  @override
  Future<IncineratorReportModel> getReportDetail(int id) async {
    await _delay();
    final found = _reports.where((r) => r.id == id).firstOrNull;
    if (found == null) {
      throw const NotFoundException('Laporan Jaga Incinerator tidak ditemukan.');
    }
    return found;
  }

  @override
  Future<IncineratorReportModel> createReport(
    IncineratorReportSubmissionParams params, {
    bool skipMediaPreparation = false,
  }) async {
    await _delay();

    final trimmedKey = params.idempotencyKey?.trim();
    if (trimmedKey != null &&
        trimmedKey.isNotEmpty &&
        _idempotencyStore.containsKey(trimmedKey)) {
      return _idempotencyStore[trimmedKey]!;
    }

    final matchedUnit = params.unitId != null
        ? _units.where((u) => u.id == params.unitId).firstOrNull
        : null;
    if (params.unitId != null && matchedUnit == null) {
      throw const ValidationException(
        'Unit incinerator tidak ditemukan.',
        errors: {
          'unit_id': ['Unit incinerator yang dipilih tidak aktif.'],
        },
      );
    }

    final id = _nextId++;
    final now = DateTime.now();
    final attachments = [
      ...params.existingAttachmentUrls.map(IncineratorAttachmentModel.fromDynamic),
      ...params.attachmentPaths.map(
        (p) => IncineratorAttachmentModel(
          url: p,
          isVideo: FileSecurityUtils.isVideoPath(p),
          name: p.split('/').last,
        ),
      ),
    ];

    final created = IncineratorReportModel(
      id: id,
      ticketNumber: 'INC-${now.year}-${id.toString().padLeft(3, '0')}',
      unitId: matchedUnit?.id,
      unitCode: matchedUnit?.code,
      unitName: matchedUnit?.name ?? (params.customUnitName ?? params.unitName),
      isUnregisteredUnit: matchedUnit == null,
      provinceId: matchedUnit?.provinceId ?? params.provinceId,
      provinceName: matchedUnit?.provinceName ?? (params.provinceName ?? ''),
      regencyId: matchedUnit?.regencyId ?? params.regencyId,
      regencyName: matchedUnit?.regencyName ?? (params.regencyName ?? ''),
      districtId: matchedUnit?.districtId ?? params.districtId,
      districtName: matchedUnit?.districtName ?? (params.districtName ?? ''),
      villageId: matchedUnit?.villageId ?? params.villageId,
      villageName: matchedUnit?.villageName ?? (params.villageName ?? ''),
      address: params.address,
      latitude: params.latitude,
      longitude: params.longitude,
      conditionStatus: params.conditionStatus.apiValue,
      urgencyLevel: params.urgencyLevel?.apiValue,
      issueTags: params.issueTags.map((e) => e.apiValue).toList(),
      title: params.title.trim(),
      description: params.description.trim(),
      attachments: attachments,
      statusCode: 'pending',
      statusLabel: 'Menunggu Verifikasi',
      statusHistory: [
        IncineratorStatusHistoryModel(
          status: 'pending',
          statusLabel: 'Menunggu Verifikasi',
          note: 'Laporan dikirim oleh petugas lapangan.',
          createdAt: now,
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );

    _reports.insert(0, created);
    if (trimmedKey != null && trimmedKey.isNotEmpty) {
      _idempotencyStore[trimmedKey] = created;
    }
    return created;
  }

  @override
  Future<IncineratorReportModel> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();

    final index = _reports.indexWhere((r) => r.id == id);
    if (index == -1) {
      throw const NotFoundException('Laporan Jaga Incinerator tidak ditemukan.');
    }

    final existing = _reports[index];
    if (!IncineratorReportStatus.fromApi(existing.statusCode).isEditable) {
      throw const ServerException(
        'Laporan sudah diverifikasi atau diproses sehingga tidak dapat diubah lagi.',
        statusCode: 409,
      );
    }

    final matchedUnit = params.unitId != null
        ? _units.where((u) => u.id == params.unitId).firstOrNull
        : null;
    final attachments = [
      ...params.existingAttachmentUrls.map(IncineratorAttachmentModel.fromDynamic),
      ...params.attachmentPaths.map(
        (p) => IncineratorAttachmentModel(
          url: p,
          isVideo: FileSecurityUtils.isVideoPath(p),
          name: p.split('/').last,
        ),
      ),
    ];

    final updated = IncineratorReportModel(
      id: existing.id,
      ticketNumber: existing.ticketNumber,
      unitId: matchedUnit?.id,
      unitCode: matchedUnit?.code,
      unitName: matchedUnit?.name ?? (params.customUnitName ?? params.unitName),
      isUnregisteredUnit: matchedUnit == null,
      provinceId: matchedUnit?.provinceId ?? params.provinceId,
      provinceName: matchedUnit?.provinceName ?? (params.provinceName ?? ''),
      regencyId: matchedUnit?.regencyId ?? params.regencyId,
      regencyName: matchedUnit?.regencyName ?? (params.regencyName ?? ''),
      districtId: matchedUnit?.districtId ?? params.districtId,
      districtName: matchedUnit?.districtName ?? (params.districtName ?? ''),
      villageId: matchedUnit?.villageId ?? params.villageId,
      villageName: matchedUnit?.villageName ?? (params.villageName ?? ''),
      address: params.address,
      latitude: params.latitude,
      longitude: params.longitude,
      conditionStatus: params.conditionStatus.apiValue,
      urgencyLevel: params.urgencyLevel?.apiValue,
      issueTags: params.issueTags.map((e) => e.apiValue).toList(),
      title: params.title.trim(),
      description: params.description.trim(),
      attachments: attachments.isNotEmpty ? attachments : existing.attachments,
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
    await _delay();
    final index = _reports.indexWhere((r) => r.id == id);
    if (index == -1) {
      throw const NotFoundException('Laporan Jaga Incinerator tidak ditemukan.');
    }
    if (!IncineratorReportStatus.fromApi(_reports[index].statusCode).isEditable) {
      throw const ServerException(
        'Laporan dengan status saat ini tidak dapat dihapus.',
        statusCode: 409,
      );
    }
    _reports.removeAt(index);
  }

  @override
  void cancelPending() {}
}
