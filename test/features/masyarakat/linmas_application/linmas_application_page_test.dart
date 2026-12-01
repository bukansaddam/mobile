import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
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
import 'package:akar/features/masyarakat/linmas_application/presentation/pages/linmas_application_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc()
    : super(
        const AuthAuthenticated(
          token: 'member-token',
          user: UserEntity(
            id: 1,
            name: 'Budi Santoso',
            nik: '3204051234560001',
            phoneNumber: '081234567890',
            address: 'Jl. Merdeka No. 10',
            role: 'member',
          ),
        ),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubLinmasRepo implements LinmasApplicationRepository {
  Either<Failure, LinmasApplicationEntity> getResult;

  _StubLinmasRepo(this.getResult);

  @override
  Future<Either<Failure, LinmasApplicationEntity>> getMyApplication() async =>
      getResult;

  @override
  Future<Either<Failure, LinmasApplicationEntity>> submitApplication(
    SubmitLinmasApplicationParams params,
  ) async => getResult;

  @override
  Future<Either<Failure, AuthEntity>> activateLinmasRole({
    String? deviceId,
  }) async => const Right(
    AuthEntity(
      accessToken: 'officer-token',
      user: UserEntity(id: 1, role: 'officer', villageMembersId: 10),
    ),
  );
}

class _StubRegionsRepo extends Fake implements JagaTanahRepository {
  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getProvinces({
    bool forceRefresh = false,
  }) async =>
      const Right([JagaTanahRegionEntity(id: '32', name: 'JAWA BARAT')]);
}

Future<void> _pumpPage(
  WidgetTester tester,
  Either<Failure, LinmasApplicationEntity> result,
) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final bloc = LinmasApplicationBloc(
    getMyApplicationUsecase: GetMyLinmasApplicationUsecase(
      _StubLinmasRepo(result),
    ),
    submitApplicationUsecase: SubmitLinmasApplicationUsecase(
      _StubLinmasRepo(result),
    ),
    activateLinmasRoleUsecase: ActivateLinmasRoleUsecase(
      _StubLinmasRepo(result),
    ),
    regionsUsecase: GetJagaTanahRegionsUsecase(_StubRegionsRepo()),
    offerLocalDatasource: LinmasOfferLocalDatasourceImpl(prefs),
  )..add(const FetchLinmasApplicationEvent(userId: 1));

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: _FakeAuthBloc()),
          BlocProvider<LinmasApplicationBloc>.value(value: bloc),
        ],
        child: const LinmasApplicationPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows Benefit intro first for none status and advances to Form with (?) button', (tester) async {
    await _pumpPage(tester, const Right(LinmasApplicationEntity.empty()));

    expect(find.text('Peran Aktif di Lingkungan Desa'), findsOneWidget);
    expect(find.text('Kumpulkan Poin dan Tukar Voucher'), findsOneWidget);
    expect(find.text('LANJUT KE FORMULIR'), findsOneWidget);

    await tester.tap(find.text('LANJUT KE FORMULIR'));
    await tester.pumpAndSettle();

    expect(find.text('Data Diri dari Akun'), findsOneWidget);
    expect(find.text('AJUKAN MENJADI ASLINMAS'), findsOneWidget);
    expect(find.byTooltip('Info dan Manfaat Aslinmas'), findsOneWidget);
  });

  testWidgets('shows Error state with COBA LAGI button on failure', (tester) async {
    await _pumpPage(tester, const Left(NetworkFailure('Server tidak merespons')));

    expect(find.text('Gagal Memuat Status Pengajuan'), findsOneWidget);
    expect(find.text('COBA LAGI'), findsOneWidget);
  });

  testWidgets('shows Pending view with (?) button and no edit CTA', (tester) async {
    await _pumpPage(
      tester,
      const Right(
        LinmasApplicationEntity(
          status: LinmasApplicationStatus.pending,
          canApply: false,
          offerEligible: false,
          provinceName: 'JAWA BARAT',
          villageName: 'CICALENGKA KULON',
        ),
      ),
    );

    expect(find.text('Menunggu Verifikasi Admin'), findsOneWidget);
    expect(find.byTooltip('Info dan Manfaat Aslinmas'), findsOneWidget);
    expect(find.text('AJUKAN MENJADI ASLINMAS'), findsNothing);
  });

  testWidgets('shows Rejected reason and AJUKAN ULANG button', (tester) async {
    await _pumpPage(
      tester,
      const Right(
        LinmasApplicationEntity(
          status: LinmasApplicationStatus.rejected,
          canApply: true,
          offerEligible: false,
          rejectionReason: 'Wilayah belum sesuai e-KTP.',
        ),
      ),
    );

    expect(find.text('Pengajuan Belum Disetujui'), findsOneWidget);
    expect(find.text('Wilayah belum sesuai e-KTP.'), findsOneWidget);
    expect(find.text('AJUKAN ULANG'), findsOneWidget);
  });

  testWidgets('shows Approved view with AKTIFKAN MODE ASLINMAS button', (tester) async {
    await _pumpPage(
      tester,
      const Right(
        LinmasApplicationEntity(
          status: LinmasApplicationStatus.approved,
          canApply: false,
          offerEligible: false,
          villageName: 'CICALENGKA KULON',
        ),
      ),
    );

    expect(find.text('Selamat, Pengajuan Disetujui!'), findsOneWidget);
    expect(find.text('AKTIFKAN MODE ASLINMAS'), findsOneWidget);
  });
}
