import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/demografi/institusi/data/models/institusi_model.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/models/organisasi_model.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/models/tokoh_model.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:akar/features/linmas/presensi/data/models/presensi_model.dart';
import 'package:akar/features/linmas/ronda_malam/data/models/ronda_laporan_model.dart';
import 'package:akar/web_demo/datasources/web_demo_demografi_datasources.dart';
import 'package:akar/web_demo/datasources/web_demo_linmas_ops_datasources.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late WebDemoSessionStore store;

  setUp(() {
    store = WebDemoSessionStore.instance;
    store.reset();
    store.switchRole(WebDemoRole.linmas);
    MemberChatMockStore.instance.reset();
  });

  group('WebDemoMemberDashboardRemoteDataSource', () {
    test('returns dashboard summary for active user', () async {
      final ds = WebDemoMemberDashboardRemoteDataSource(
        simulatedDelay: Duration.zero,
      );

      final result = await ds.getMemberDashboard();

      expect(result.user.name, store.activeUser.name);
      expect(result.user.status, 'online');
      expect(result.waste.totalDeposits, greaterThanOrEqualTo(1));
      expect(result.survey.isAvailable, isFalse);
      expect(result.survey.isFilled, isTrue);
    });
  });

  group('WebDemoPresensiRemoteDatasource', () {
    test('submits presensi and appends to presensiHistory', () async {
      final ds = WebDemoPresensiRemoteDatasource(
        simulatedDelay: Duration.zero,
      );
      final initialCount = store.presensiHistory.length;

      final result = await ds.submitPresensi(
        const PresensiDataModel(
          userName: 'Budi Santoso',
          address: 'Pos Ronda RW 04, Kel. Sukamaju',
          kecamatan: 'Cibinong',
          kelurahan: 'Sukamaju',
          rt: '02',
          rw: '04',
          latitude: -6.4824,
          longitude: 106.8458,
        ),
      );

      expect(result.isSuccess, isTrue);
      expect(result.id, isNotNull);
      expect(result.id, isNotEmpty);
      expect(result.timestamp, isNotNull);
      expect(store.presensiHistory.length, initialCount + 1);
    });
  });

  group('WebDemoRondaRemoteDatasource', () {
    test('submits ronda report and appends to rondaReports', () async {
      final ds = WebDemoRondaRemoteDatasource(
        simulatedDelay: Duration.zero,
      );
      final initialCount = store.rondaReports.length;

      final result = await ds.submitLaporan(
        const RondaLaporanModel(
          patrolTime: '22:00',
          keterangan: 'Patroli rutin blok A hingga C berjalan aman.',
        ),
      );

      expect(result.id, isNotNull);
      expect(result.id, isNotEmpty);
      expect(result.timestamp, isNotNull);
      expect(store.rondaReports.length, initialCount + 1);
    });
  });

  group('WebDemoTrackingRemoteDatasource', () {
    test('sends location and updates trackingLocations', () async {
      final ds = WebDemoTrackingRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final result = await ds.sendLocation(
        latitude: -6.9175,
        longitude: 107.6191,
      );

      expect(result.success, isTrue);
      expect(store.trackingLocations, isNotEmpty);
      expect(store.trackingLocations.first['latitude'], -6.9175);
      expect(store.trackingLocations.first['longitude'], 107.6191);
    });
  });

  group('WebDemoPanicRemoteDatasource', () {
    test('returns nearby members and records panic alert', () async {
      final ds = WebDemoPanicRemoteDatasource(
        simulatedDelay: Duration.zero,
      );
      final initialAlerts = store.panicAlerts.length;

      final members = await ds.getNearbyMembers(
        latitude: -6.4824,
        longitude: 106.8458,
      );
      expect(members, isNotEmpty);
      expect(members.first.name, isNotEmpty);

      final alert = await ds.sendPanicAlert(
        latitude: -6.4824,
        longitude: 106.8458,
        note: 'Butuh bantuan pengamanan di gerbang timur.',
      );

      expect(alert.isSuccess, isTrue);
      expect(alert.alertId, isNotEmpty);
      expect(store.panicAlerts.length, initialAlerts + 1);
    });
  });

  group('WebDemoActivationRemoteDatasource', () {
    test('supports run list, submit, list submissions, update, and delete', () async {
      final ds = WebDemoActivationRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final runs = await ds.getActivationRuns();
      expect(runs.success, isTrue);
      expect(runs.data, isNotEmpty);

      final participantId = runs.data.first.id.toString();

      final created = await ds.submitActivationReport(
        participantId: participantId,
        attachments: const [],
        notes: 'Laporan awal distribusi logistik posko.',
        receiverNik: '3201000000000099',
        receiverName: 'Hendra Wijaya',
      );
      expect(created.success, isTrue);
      expect(created.data, isNotNull);
      final submissionId = created.data!.id;

      final listAfterCreate = await ds.getActivationSubmissions(
        participantId: participantId,
      );
      expect(listAfterCreate.any((e) => e.id == 1), isTrue);
      expect(listAfterCreate.any((e) => e.id == submissionId), isTrue);

      final updatedSeeded = await ds.updateActivationReport(
        participantId: int.parse(participantId),
        submissionId: 1,
        notes: 'Catatan seeded diperbarui.',
      );
      expect(updatedSeeded.data?.receiverNik, '3201000000000010');
      expect(updatedSeeded.data?.receiverName, 'Agus Santoso');
      expect(updatedSeeded.data?.notes, 'Catatan seeded diperbarui.');
      expect(updatedSeeded.data?.attachments, isNotEmpty);

      final updated = await ds.updateActivationReport(
        participantId: int.parse(participantId),
        submissionId: submissionId,
        notes: 'Laporan diperbarui setelah verifikasi lapangan.',
        receiverName: 'Hendra Wijaya S.',
      );
      expect(updated.success, isTrue);
      expect(
        updated.data?.notes,
        'Laporan diperbarui setelah verifikasi lapangan.',
      );
      expect(updated.data?.receiverName, 'Hendra Wijaya S.');

      await ds.deleteActivationReport(
        participantId: int.parse(participantId),
        submissionId: submissionId,
      );

      final listAfterDelete = await ds.getActivationSubmissions(
        participantId: participantId,
      );
      expect(listAfterDelete.any((e) => e.id == submissionId), isFalse);

      store.reset();
      final listAfterReset = await ds.getActivationSubmissions(
        participantId: participantId,
      );
      expect(listAfterReset.length, 1);
      expect(listAfterReset.first.id, 1);
      expect(
        listAfterReset.first.notes,
        'Penyerahan perlengkapan senter dan rompi piket.',
      );
    });
  });

  group('WebDemoDataUpdateRemoteDatasource', () {
    test('loads profile and submits data update to active user', () async {
      final ds = WebDemoDataUpdateRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final profile = await ds.getDataUpdateProfile();
      expect(profile.name, store.activeUser.name);
      expect(profile.genderOptions, isNotEmpty);
      expect(profile.religionOptions, isNotEmpty);

      final updatedUser = await ds.submitDataUpdate(
        const SubmitDataUpdateParams(
          nik: '3201000000000002',
          name: 'Budi Santoso Updated',
          birthDate: '1988-08-17',
          gender: 'laki_laki',
          religion: 'Islam',
          address: 'Pos Ronda RW 04 Blok B, Kel. Sukamaju',
          phoneNumber: '080000000088',
          email: 'budi.updated@contoh.id',
          provinceId: '32',
          regencyId: '3201',
          districtId: '320101',
          villageId: '32010101',
          latitude: -6.9175,
          longitude: 107.6191,
          position: 'Komandan Regu',
          declarationAccepted: true,
        ),
      );

      expect(updatedUser.name, 'Budi Santoso Updated');
      expect(updatedUser.isDataUpdated, isTrue);
      expect(updatedUser.needsDataUpdate, isFalse);
      expect(store.activeUser.name, 'Budi Santoso Updated');

      ds.cancelPending();
    });
  });

  group('Demografi CRUD datasources', () {
    test('Tokoh full GET / POST / PUT / DELETE lifecycle and reset', () async {
      final ds = WebDemoTokohRemoteDatasource(simulatedDelay: Duration.zero);

      final initial = await ds.getTokohList();
      expect(initial.success, isTrue);
      expect(initial.data, isNotEmpty);
      final initialCount = initial.data.length;

      final added = await ds.addTokoh(
        const TokohModel(
          nama: 'Hj. Siti Aminah',
          noTelp: '080000000077',
          jenisKelamin: 'Perempuan',
          profesi: 'Tokoh Pendidikan',
          afiliasi: 'Sosial',
          suku: 'Sunda',
        ),
      );
      expect(added.id, isNotNull);
      expect(added.nama, 'Hj. Siti Aminah');

      final filtered = await ds.getTokohList(name: 'Aminah');
      expect(filtered.data.length, 1);

      final updated = await ds.updateTokoh(
        added.id!,
        added.copyWith(profesi: 'Ketua PKK RW 04'),
      );
      expect(updated.profesi, 'Ketua PKK RW 04');

      await ds.deleteTokoh(added.id!);
      final afterDelete = await ds.getTokohList();
      expect(afterDelete.data.length, initialCount);

      await ds.addTokoh(
        const TokohModel(
          nama: 'Sementara',
          profesi: 'Warga',
          afiliasi: 'Netral',
          suku: 'Jawa',
        ),
      );
      store.reset();
      final afterReset = await ds.getTokohList();
      expect(afterReset.data.length, initialCount);
    });

    test('Organisasi full GET / POST / PUT / DELETE lifecycle and reset', () async {
      final ds = WebDemoOrganisasiRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final initial = await ds.getOrganisasiList();
      expect(initial.success, isTrue);
      expect(initial.data, isNotEmpty);
      final initialCount = initial.data.length;

      final added = await ds.addOrganisasi(
        const OrganisasiModel(
          nama: 'Paguyuban Warga Sejahtera',
          jumlahAnggota: 65,
          bidang: 'Sosial',
          alamatSekretariat: 'Jl. Kenanga No. 8, Kel. Sukamaju',
          province: OrganisasiRegionModel(id: 32, name: 'Jawa Barat'),
          regency: OrganisasiRegionModel(id: 3273, name: 'Kota Bandung'),
          district: OrganisasiRegionModel(id: 327301, name: 'Coblong'),
          village: OrganisasiRegionModel(id: 3273011, name: 'Dago'),
        ),
      );
      expect(added.id, isNotNull);
      expect(added.nama, 'Paguyuban Warga Sejahtera');
      expect(added.province?.name, 'Jawa Barat');
      expect(added.regency?.name, 'Kota Bandung');
      expect(added.district?.name, 'Coblong');
      expect(added.village?.name, 'Dago');

      final filtered = await ds.getOrganisasiList(name: 'Paguyuban');
      expect(filtered.data.length, 1);
      expect(filtered.data.first.province?.name, 'Jawa Barat');
      expect(filtered.data.first.village?.name, 'Dago');

      final updated = await ds.updateOrganisasi(
        added.id!,
        added.copyWith(jumlahAnggota: 80),
      );
      expect(updated.jumlahAnggota, 80);

      await ds.deleteOrganisasi(added.id!);
      final afterDelete = await ds.getOrganisasiList();
      expect(afterDelete.data.length, initialCount);

      await ds.addOrganisasi(
        const OrganisasiModel(
          nama: 'Sementara',
          jumlahAnggota: 10,
          bidang: 'Usaha',
        ),
      );
      store.reset();
      final afterReset = await ds.getOrganisasiList();
      expect(afterReset.data.length, initialCount);
    });

    test('Institusi full GET / POST / PUT / DELETE lifecycle and categories', () async {
      final ds = WebDemoInstitusiRemoteDatasource(
        simulatedDelay: Duration.zero,
      );

      final categories = await ds.getCategories();
      expect(categories, isNotEmpty);

      final initial = await ds.getInstitusiList();
      expect(initial.success, isTrue);
      expect(initial.data, isNotEmpty);
      final initialCount = initial.data.length;

      final added = await ds.addInstitusi(
        const InstitusiModel(
          nama: 'SDN Sukamaju 02',
          scope: 'Kelurahan',
          categoryId: 2,
          alamat: 'Jl. Pendidikan No. 5, Kel. Sukamaju',
          province: InstitusiRegionModel(id: 32, name: 'Jawa Barat'),
          regency: InstitusiRegionModel(id: 3273, name: 'Kota Bandung'),
          district: InstitusiRegionModel(id: 327301, name: 'Coblong'),
          village: InstitusiRegionModel(id: 3273011, name: 'Dago'),
        ),
      );
      expect(added.id, isNotNull);
      expect(added.nama, 'SDN Sukamaju 02');
      expect(added.kategori, 'Kesehatan Masyarakat');
      expect(added.province?.name, 'Jawa Barat');
      expect(added.regency?.name, 'Kota Bandung');
      expect(added.district?.name, 'Coblong');
      expect(added.village?.name, 'Dago');

      final filtered = await ds.getInstitusiList(name: 'SDN');
      expect(filtered.data.length, 1);
      expect(filtered.data.first.kategori, 'Kesehatan Masyarakat');
      expect(filtered.data.first.province?.name, 'Jawa Barat');
      expect(filtered.data.first.village?.name, 'Dago');

      final updated = await ds.updateInstitusi(
        added.id!,
        added.copyWith(alamat: 'Jl. Pendidikan No. 15, Kel. Sukamaju'),
      );
      expect(updated.alamat, 'Jl. Pendidikan No. 15, Kel. Sukamaju');

      await ds.deleteInstitusi(added.id!);
      final afterDelete = await ds.getInstitusiList();
      expect(afterDelete.data.length, initialCount);

      await ds.addInstitusi(
        const InstitusiModel(
          nama: 'Sementara',
          scope: 'Kelurahan',
          kategori: 'Kesehatan Masyarakat',
        ),
      );
      store.reset();
      final afterReset = await ds.getInstitusiList();
      expect(afterReset.data.length, initialCount);
    });
  });

  group('MemberChatMockStore.reset()', () {
    test('restores initial rooms after mutations', () {
      final chatStore = MemberChatMockStore.instance;
      final initialCount = chatStore.value.length;
      final firstRoomId = chatStore.value.first.id;
      final initialMsgCount = chatStore.value.first.messages.length;

      chatStore.sendMessage(
        roomId: firstRoomId,
        text: 'Pesan uji coba sementara',
      );
      expect(
        chatStore.findRoomById(firstRoomId)!.messages.length,
        initialMsgCount + 1,
      );

      chatStore.reset();
      expect(chatStore.value.length, initialCount);
      expect(
        chatStore.findRoomById(firstRoomId)!.messages.length,
        initialMsgCount,
      );
    });
  });
}
