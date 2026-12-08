import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/features/bansos/data/datasources/bansos_remote_datasource.dart';
import 'package:akar/features/bansos/data/models/bansos_models.dart';

class BansosMockDatasource implements BansosRemoteDatasource {
  int _nextReceiptId = 900;
  final Map<int, BansosProgramModel> _programs = _initialPrograms();

  void reset() {
    _nextReceiptId = 900;
    _programs
      ..clear()
      ..addAll(_initialPrograms());
  }

  static Map<int, BansosProgramModel> _initialPrograms() => {
    101: const BansosProgramModel(
      id: 101,
      title: 'Paket Sembako Tahap 1',
      category: 'Sembako',
      description:
          'Penyaluran paket kebutuhan pokok (beras 5 kg, minyak goreng, gula pasir) bagi warga penerima manfaat.',
      organizer: 'Kel. Sukajadi',
      region: 'Kel. Sukajadi, Kec. Sukajadi',
      startDate: '2026-12-01',
      endDate: '2026-12-15',
      status: 'active',
      myReceiptStatus: 'not_reported',
    ),
    102: const BansosProgramModel(
      id: 102,
      title: 'Bantuan Kesehatan Keluarga',
      category: 'Kesehatan',
      description: 'Paket vitamin, obat dasar, dan perlengkapan kebersihan.',
      organizer: 'DPC Kota Bandung',
      region: 'Kota Bandung',
      startDate: '2026-11-10',
      endDate: '2026-12-30',
      status: 'active',
      myReceiptStatus: 'pending',
      myReport: BansosReceiptModel(
        id: 501,
        programId: 102,
        status: 'pending',
        receivedDate: '2026-12-05',
        giverTier: 'dpc',
        giverId: 201,
        giverCode: 'DPC-BDG',
        giverName: 'DPC Kota Bandung',
        notes: 'Paket vitamin dan obat lengkap.',
        attachments: [
          BansosAttachmentModel(
            id: 1,
            fileName: 'bukti_1.webp',
            mimeType: 'image/webp',
            size: 120000,
            fileUrl: '',
          ),
        ],
      ),
    ),
    103: const BansosProgramModel(
      id: 103,
      title: 'Bantuan Pangan Beras 10 Kg',
      category: 'Pangan',
      description: 'Bantuan beras 10 kg untuk warga terdampak kenaikan harga.',
      organizer: 'Kel. Sukajadi',
      region: 'Kel. Sukajadi, Kec. Sukajadi',
      startDate: '2026-12-01',
      endDate: '2026-12-20',
      status: 'active',
      myReceiptStatus: 'rejected',
      myReport: BansosReceiptModel(
        id: 502,
        programId: 103,
        status: 'rejected',
        rejectionReason:
            'Foto bukti serah terima kurang jelas, mohon ambil ulang dengan pencahayaan cukup.',
        receivedDate: '2026-12-06',
        giverTier: 'linmas',
        giverId: 128,
        giverCode: 'AKAR-000128',
        giverName: 'Agus Setiawan',
        notes: 'Diterima lengkap di pos RW 04.',
      ),
    ),
    104: const BansosProgramModel(
      id: 104,
      title: 'Bantuan Tanggap Banjir',
      category: 'Darurat',
      description: 'Paket logistik darurat pasca banjir wilayah RW 02.',
      organizer: 'DPD Jawa Barat',
      region: 'Jawa Barat',
      startDate: '2026-11-01',
      endDate: '2026-11-15',
      status: 'closed',
      myReceiptStatus: 'verified',
      myReport: BansosReceiptModel(
        id: 503,
        programId: 104,
        status: 'verified',
        receivedDate: '2026-11-02',
        giverTier: 'dpd',
        giverId: 301,
        giverCode: 'DPD-JBR',
        giverName: 'DPD Jawa Barat',
        notes: 'Sudah diterima lengkap.',
      ),
    ),
  };

  static const List<BansosGiverOptionModel> _mockLinmas = [
    BansosGiverOptionModel(
      id: 128,
      code: 'AKAR-000128',
      name: 'Agus Setiawan',
      tier: 'linmas',
      region: 'Kel. Sukajadi',
    ),
    BansosGiverOptionModel(
      id: 129,
      code: 'AKAR-000129',
      name: 'Budi Santoso',
      tier: 'linmas',
      region: 'Kel. Pasteur',
    ),
  ];

  static const List<BansosGiverOptionModel> _mockOrgUnits = [
    BansosGiverOptionModel(
      id: 201,
      code: 'DPC-BDG',
      name: 'DPC Kota Bandung',
      tier: 'dpc',
      region: 'Kota Bandung',
    ),
    BansosGiverOptionModel(
      id: 202,
      code: 'DPC-CMH',
      name: 'DPC Kota Cimahi',
      tier: 'dpc',
      region: 'Kota Cimahi',
    ),
    BansosGiverOptionModel(
      id: 301,
      code: 'DPD-JBR',
      name: 'DPD Jawa Barat',
      tier: 'dpd',
      region: 'Jawa Barat',
    ),
    BansosGiverOptionModel(
      id: 401,
      code: 'DPW-JBR',
      name: 'DPW Jawa Barat',
      tier: 'dpw',
      region: 'Jawa Barat',
    ),
    BansosGiverOptionModel(
      id: 501,
      code: 'DPP-PST',
      name: 'DPP Pusat',
      tier: 'dpp',
      region: 'Nasional',
    ),
  ];

  @override
  void cancelPending() {}

  @override
  Future<BansosPaginatedProgramsModel> getPrograms({
    int page = 1,
    int perPage = 15,
    String? search,
    String? reportStatus,
    String? programStatus,
    String sortBy = 'latest',
  }) async {
    var list = _programs.values.toList();
    final q = (search ?? '').trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (p) =>
                p.title.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q) ||
                p.region.toLowerCase().contains(q),
          )
          .toList();
    }
    if (reportStatus != null && reportStatus.isNotEmpty) {
      list = list.where((p) => p.myReceiptStatus == reportStatus).toList();
    }
    if (programStatus != null && programStatus.isNotEmpty) {
      list = list.where((p) => p.status == programStatus).toList();
    }
    return BansosPaginatedProgramsModel(
      items: list,
      currentPage: 1,
      lastPage: 1,
      total: list.length,
    );
  }

  @override
  Future<BansosProgramModel> getProgramDetail(int programId) async {
    final program = _programs[programId];
    if (program == null) {
      throw const NotFoundException('Program bansos tidak ditemukan');
    }
    return program;
  }

  @override
  Future<List<BansosGiverOptionModel>> searchGivers({
    required bool isOfficer,
    int? programId,
    String? tier,
    String query = '',
  }) async {
    final q = query.trim().toLowerCase();
    final source = isOfficer
        ? _mockOrgUnits.where((e) => tier == null || e.tier == tier)
        : _mockLinmas;
    if (q.isEmpty) return source.take(10).toList();
    return source
        .where(
          (e) =>
              e.name.toLowerCase().contains(q) ||
              e.code.toLowerCase().contains(q),
        )
        .take(10)
        .toList();
  }

  @override
  Future<BansosReceiptModel> submitReceipt({
    required int programId,
    required List<String> attachmentPaths,
    required String receivedDate,
    required String capturedAt,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    final program = _programs[programId];
    if (program == null) {
      throw const NotFoundException('Program tidak ditemukan');
    }
    if (program.status == 'closed') {
      throw const ServerException('Program sudah ditutup', statusCode: 409);
    }
    final receipt = BansosReceiptModel(
      id: _nextReceiptId++,
      programId: programId,
      status: 'pending',
      receivedDate: receivedDate,
      giverTier: giverTier,
      giverId: giverId,
      giverCode: giverCode,
      giverName: giverName,
      notes: notes,
      latitude: latitude,
      longitude: longitude,
      createdAt: capturedAt,
      attachments: attachmentPaths
          .asMap()
          .entries
          .map(
            (e) => BansosAttachmentModel(
              id: e.key + 1,
              fileName: e.value.split('/').last,
              mimeType: e.value.endsWith('.mp4') ? 'video/mp4' : 'image/webp',
              size: 1024,
              fileUrl: e.value,
            ),
          )
          .toList(),
    );
    _programs[programId] = BansosProgramModel(
      id: program.id,
      title: program.title,
      category: program.category,
      description: program.description,
      organizer: program.organizer,
      region: program.region,
      startDate: program.startDate,
      endDate: program.endDate,
      status: program.status,
      myReceiptStatus: 'pending',
      myReport: receipt,
    );
    return receipt;
  }

  @override
  Future<BansosReceiptModel> updateReceipt({
    required int receiptId,
    List<String> newAttachmentPaths = const [],
    List<int> removedAttachmentIds = const [],
    required String receivedDate,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    bool skipMediaPreparation = false,
  }) async {
    for (final entry in _programs.entries) {
      final report = entry.value.myReport;
      if (report != null && report.id == receiptId) {
        final kept = report.attachments
            .where((a) => a.id == null || !removedAttachmentIds.contains(a.id))
            .toList();
        final added = newAttachmentPaths
            .asMap()
            .entries
            .map(
              (e) => BansosAttachmentModel(
                id: 500 + e.key,
                fileName: e.value.split('/').last,
                mimeType: e.value.endsWith('.mp4') ? 'video/mp4' : 'image/webp',
                size: 1024,
                fileUrl: e.value,
              ),
            )
            .toList();
        final updated = BansosReceiptModel(
          id: receiptId,
          programId: report.programId,
          status: 'pending',
          receivedDate: receivedDate,
          giverTier: giverTier,
          giverId: giverId,
          giverCode: giverCode,
          giverName: giverName,
          notes: notes,
          latitude: latitude ?? report.latitude,
          longitude: longitude ?? report.longitude,
          attachments: [...kept, ...added],
        );
        _programs[entry.key] = BansosProgramModel(
          id: entry.value.id,
          title: entry.value.title,
          category: entry.value.category,
          description: entry.value.description,
          organizer: entry.value.organizer,
          region: entry.value.region,
          startDate: entry.value.startDate,
          endDate: entry.value.endDate,
          status: entry.value.status,
          myReceiptStatus: 'pending',
          myReport: updated,
        );
        return updated;
      }
    }
    throw const NotFoundException('Laporan tidak ditemukan');
  }

  @override
  Future<void> deleteReceipt(int receiptId) async {
    for (final entry in _programs.entries) {
      final report = entry.value.myReport;
      if (report != null && report.id == receiptId) {
        _programs[entry.key] = BansosProgramModel(
          id: entry.value.id,
          title: entry.value.title,
          category: entry.value.category,
          description: entry.value.description,
          organizer: entry.value.organizer,
          region: entry.value.region,
          startDate: entry.value.startDate,
          endDate: entry.value.endDate,
          status: entry.value.status,
          myReceiptStatus: 'not_reported',
          myReport: null,
        );
        return;
      }
    }
    throw const NotFoundException('Laporan tidak ditemukan');
  }
}
