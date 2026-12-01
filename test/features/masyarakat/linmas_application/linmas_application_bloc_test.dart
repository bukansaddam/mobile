import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/repositories/jaga_tanah_repository.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_regions_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_offer_local_datasource.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/repositories/linmas_application_repository.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/activate_linmas_role_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/get_my_linmas_application_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/submit_linmas_application_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/bloc/linmas_application_bloc/linmas_application_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLinmasApplicationRepository implements LinmasApplicationRepository {
  Either<Failure, LinmasApplicationEntity> getResult = const Right(
    LinmasApplicationEntity.empty(),
  );
  Either<Failure, LinmasApplicationEntity> submitResult = const Right(
    LinmasApplicationEntity(
      status: LinmasApplicationStatus.pending,
      canApply: false,
      offerEligible: false,
      provinceName: 'JAWA BARAT',
      regencyName: 'KABUPATEN BANDUNG',
      districtName: 'CICALENGKA',
      villageName: 'CICALENGKA KULON',
    ),
  );
  Either<Failure, AuthEntity> activateResult = const Right(
    AuthEntity(
      accessToken: 'officer-token',
      user: UserEntity(
        id: 10,
        name: 'Warga',
        role: 'officer',
        villageMembersId: 99,
      ),
    ),
  );

  @override
  Future<Either<Failure, LinmasApplicationEntity>> getMyApplication() async =>
      getResult;

  @override
  Future<Either<Failure, LinmasApplicationEntity>> submitApplication(
    SubmitLinmasApplicationParams params,
  ) async => submitResult;

  @override
  Future<Either<Failure, AuthEntity>> activateLinmasRole({
    String? deviceId,
  }) async => activateResult;
}

class _FakeRegionsRepository extends Fake implements JagaTanahRepository {
  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getProvinces({
    bool forceRefresh = false,
  }) async =>
      const Right([JagaTanahRegionEntity(id: '32', name: 'JAWA BARAT')]);

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getRegencies(
    String provinceId, {
    bool forceRefresh = false,
  }) async => const Right([
    JagaTanahRegionEntity(id: '3204', name: 'KABUPATEN BANDUNG'),
  ]);

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getDistricts(
    String regencyId, {
    bool forceRefresh = false,
  }) async =>
      const Right([JagaTanahRegionEntity(id: '320405', name: 'CICALENGKA')]);

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getVillages(
    String districtId, {
    bool forceRefresh = false,
  }) async => const Right([
    JagaTanahRegionEntity(id: '3204052001', name: 'CICALENGKA KULON'),
  ]);
}

void main() {
  late _FakeLinmasApplicationRepository repo;
  late _FakeRegionsRepository regionsRepo;
  late LinmasOfferLocalDatasourceImpl offerDs;
  late LinmasApplicationBloc bloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    offerDs = LinmasOfferLocalDatasourceImpl(prefs);
    repo = _FakeLinmasApplicationRepository();
    regionsRepo = _FakeRegionsRepository();
    bloc = LinmasApplicationBloc(
      getMyApplicationUsecase: GetMyLinmasApplicationUsecase(repo),
      submitApplicationUsecase: SubmitLinmasApplicationUsecase(repo),
      activateLinmasRoleUsecase: ActivateLinmasRoleUsecase(repo),
      regionsUsecase: GetJagaTanahRegionsUsecase(regionsRepo),
      offerLocalDatasource: offerDs,
    );
  });

  tearDown(() => bloc.close());

  test('fetch loads none status and keeps showBenefitIntro true', () async {
    repo.getResult = const Right(
      LinmasApplicationEntity(
        status: LinmasApplicationStatus.none,
        canApply: true,
        offerEligible: true,
        verifiedReportsCount: 1,
      ),
    );

    bloc.add(const FetchLinmasApplicationEvent(userId: 10));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.loadStatus, LinmasApplicationLoadStatus.loaded);
    expect(bloc.state.application.status, LinmasApplicationStatus.none);
    expect(bloc.state.application.offerEligible, isTrue);
    expect(bloc.state.showBenefitIntro, isTrue);
  });

  test('fetch failure sets failure status and errorMessage', () async {
    repo.getResult = const Left(NetworkFailure('Koneksi gagal'));

    bloc.add(const FetchLinmasApplicationEvent(userId: 10));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.loadStatus, LinmasApplicationLoadStatus.failure);
    expect(bloc.state.errorMessage, 'Koneksi gagal');
  });

  test('selecting parent region clears child selections and cascades loads', () async {
    bloc.add(const ProceedToLinmasFormEvent());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.showBenefitIntro, isFalse);
    expect(bloc.state.provinces.length, 1);

    bloc.add(SelectLinmasProvinceEvent(bloc.state.provinces.first));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.selectedProvince?.id, '32');
    expect(bloc.state.regencies.length, 1);

    bloc.add(SelectLinmasRegencyEvent(bloc.state.regencies.first));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(SelectLinmasDistrictEvent(bloc.state.districts.first));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(SelectLinmasVillageEvent(bloc.state.villages.first));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.canSubmitForm, isTrue);

    // Re-selecting province clears regency/district/village
    bloc.add(
      const SelectLinmasProvinceEvent(
        JagaTanahRegionEntity(id: '33', name: 'JAWA TENGAH'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.selectedRegency, isNull);
    expect(bloc.state.selectedDistrict, isNull);
    expect(bloc.state.selectedVillage, isNull);
    expect(bloc.state.canSubmitForm, isFalse);
  });

  test('submit transitions to pending status', () async {
    bloc.add(const ProceedToLinmasFormEvent());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(
      const SelectLinmasProvinceEvent(
        JagaTanahRegionEntity(id: '32', name: 'JAWA BARAT'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(
      const SelectLinmasRegencyEvent(
        JagaTanahRegionEntity(id: '3204', name: 'KABUPATEN BANDUNG'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(
      const SelectLinmasDistrictEvent(
        JagaTanahRegionEntity(id: '320405', name: 'CICALENGKA'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(
      const SelectLinmasVillageEvent(
        JagaTanahRegionEntity(id: '3204052001', name: 'CICALENGKA KULON'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    bloc.add(const SubmitLinmasApplicationEvent(notes: 'Siap bertugas'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.application.status, LinmasApplicationStatus.pending);
    expect(bloc.state.isSubmitting, isFalse);
  });

  test('activateLinmasRole emits activatedAuth with officer user', () async {
    bloc.add(const ActivateLinmasRoleEvent(deviceId: 'fcm-123'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.activatedAuth, isNotNull);
    expect(bloc.state.activatedAuth!.user.isOfficer, isTrue);
  });
}
