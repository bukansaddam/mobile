import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/create_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/delete_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_deposits_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_locations_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/update_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/pages/mijel_form_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_mijel_dependencies.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  MijelBloc buildBloc(FakeMijelRepository repo) => MijelBloc(
    getDepositsUseCase: GetMijelDepositsUseCase(repo),
    getLocationsUseCase: GetMijelLocationsUseCase(repo),
    createDepositUseCase: CreateMijelDepositUseCase(repo),
    updateDepositUseCase: UpdateMijelDepositUseCase(repo),
    deleteDepositUseCase: DeleteMijelDepositUseCase(repo),
    positionFetcher: () async => null,
  );

  Widget wrap(Widget child, {required MijelBloc bloc, ThemeData? theme}) {
    return BlocProvider<MijelBloc>.value(
      value: bloc,
      child: MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        home: child,
      ),
    );
  }

  testWidgets('MijelFormPage auto-selects nearest location, calculates dynamic rate, and shows server fallback when rate is null', (tester) async {
    final repo = FakeMijelRepository()
      ..nextLocationsResult = const Right(
        MijelLocationsResultEntity(
          defaultPricePerLiter: 6000,
          locations: [
            MijelLocationEntity(
              id: 1,
              name: 'Titik Kumpul RW 04 Sukamaju',
              address: 'Jl. Melati Raya No. 14',
            ),
          ],
        ),
      );
    final bloc = buildBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(wrap(const MijelFormPage(), bloc: bloc));
    await tester.pumpAndSettle();

    expect(find.text('Catat Setoran Mijel'), findsOneWidget);
    expect(find.text('Titik Kumpul RW 04 Sukamaju'), findsOneWidget);
    expect(find.text('Rp 6.000 / L'), findsOneWidget);

    await tester.tap(find.text('+10 L'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 60.000'), findsOneWidget);

    // Null rate fallback (offline cold start without cache)
    final repoNoRate = FakeMijelRepository()
      ..nextLocationsResult = const Right(
        MijelLocationsResultEntity(
          locations: [
            MijelLocationEntity(
              id: 1,
              name: 'Titik Kumpul RW 04 Sukamaju',
              address: 'Jl. Melati Raya No. 14',
            ),
          ],
        ),
      );
    final blocNoRate = buildBloc(repoNoRate);
    addTearDown(blocNoRate.close);

    await tester.pumpWidget(wrap(const MijelFormPage(), bloc: blocNoRate));
    await tester.pumpAndSettle();

    expect(find.text('Tarif mengikuti server'), findsOneWidget);
  });

  testWidgets('MijelFormPage preserves user input and displays 422 field errors below fields without popping', (tester) async {
    final repo = FakeMijelRepository()
      ..nextLocationsResult = const Right(
        MijelLocationsResultEntity(
          defaultPricePerLiter: 6000,
          locations: [
            MijelLocationEntity(
              id: 1,
              name: 'Titik Kumpul RW 04 Sukamaju',
              address: 'Jl. Melati Raya No. 14',
            ),
          ],
        ),
      )
      ..nextCreateResult = const Left(
        ValidationFailure(
          'Validasi gagal',
          statusCode: 422,
          fieldErrors: {
            'volume_liter': ['Volume tidak valid dari server.'],
          },
        ),
      );
    final bloc = buildBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(wrap(const MijelFormPage(), bloc: bloc));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+5 L'));
    await tester.pumpAndSettle();

    final submitBtn = find.text('Simpan Laporan');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Catat Setoran Mijel'), findsOneWidget);
    expect(find.text('Volume tidak valid dari server.'), findsOneWidget);
  });

  testWidgets('MijelFormPage edit mode sends removePhoto=true when existing photo is removed', (tester) async {
    final repo = FakeMijelRepository()
      ..nextLocationsResult = const Right(
        MijelLocationsResultEntity(
          defaultPricePerLiter: 6000,
          locations: [
            MijelLocationEntity(
              id: 2,
              name: 'Titik Kumpul RW 02 Cempaka',
              address: 'Balai Warga RW 02',
            ),
          ],
        ),
      );
    final bloc = buildBloc(repo);
    addTearDown(bloc.close);

    final initial = sampleDeposit(
      id: 41,
      locationId: 2,
      locationName: 'Titik Kumpul RW 02 Cempaka',
      volumeLiter: 8.0,
      photoUrl: 'https://api.example.go.id/storage/mijel/41.webp',
      notes: 'Catatan lama',
    );

    await tester.pumpWidget(
      wrap(MijelFormPage(initialDeposit: initial), bloc: bloc),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Ubah Setoran Mijel'), findsOneWidget);
    expect(find.text('Foto Setoran Tersimpan'), findsOneWidget);

    final removeBtn = find.text('Hapus Foto');
    await tester.ensureVisible(removeBtn);
    await tester.tap(removeBtn);
    await tester.pumpAndSettle();

    final submitBtn = find.text('Simpan Perubahan');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(repo.lastUpdateId, 41);
    expect(repo.lastUpdateRemovePhoto, isTrue);
  });

  testWidgets('MijelFormPage has zero overflow at 320x640 with 1.3x textScale in Light and Dark modes', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = FakeMijelRepository()
      ..nextLocationsResult = const Right(
        MijelLocationsResultEntity(
          defaultPricePerLiter: 6000,
          locations: [
            MijelLocationEntity(
              id: 1,
              name: 'Titik Kumpul RW 04 Sukamaju',
              address: 'Jl. Melati Raya No. 14',
            ),
          ],
        ),
      );
    final bloc = buildBloc(repo);
    addTearDown(bloc.close);

    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: wrap(const MijelFormPage(), bloc: bloc, theme: theme),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
