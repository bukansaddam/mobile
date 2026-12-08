import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/analisis/presentation/widgets/mijel_analisis_card.dart';
import 'package:akar/features/linmas/home/presentation/widgets/home_menu_item.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/create_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/delete_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_deposits_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_locations_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/update_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_mijel_dependencies.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('HomeMenuCatalog puts Mijel at slot 4 (3x2 grid) and keeps Demografi in dailyOperations (12 total)', (tester) async {
    late List<HomeMenuItem> items;
    late AppColorScheme colors;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) {
            colors = context.appColors;
            items = HomeMenuCatalog.buildAllItems(
              context,
              onBeforeNavigate: () {},
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(items, hasLength(12));
    expect(items[0].id, 'perbarui_posisi');
    expect(items[1].id, 'laporan_harian');
    expect(items[2].id, 'laporan_insidentil');
    expect(items[3].id, 'mijel');
    expect(items[3].title, 'Mijel');
    expect(items[3].subtitle, 'Minyak jelantah');
    expect(items[3].svgIcon, AkarIconName.jerrycan);
    expect(items[3].accentColor, colors.earth);
    expect(items[4].id, 'bank_sampah');

    expect(
      items.any(
        (i) => i.id == 'demografi' && i.group == HomeMenuGroup.dailyOperations,
      ),
      isTrue,
    );
  });

  testWidgets('MijelAnalisisCard displays server metrics, switches timeframe, and has zero overflow at 320x640 @ 1.3x', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = FakeMijelRepository()
      ..onGetMyDeposits = ({
        required int page,
        required int perPage,
        required MijelSortBy sortBy,
        required MijelSortDirection sortDirection,
        int? locationId,
        String? dateFrom,
        String? dateTo,
      }) async {
        if (dateFrom == null && dateTo == null) {
          return const Right(
            MijelPaginatedDepositsEntity(
              summary: MijelSummaryEntity(
                totalDeposits: 12,
                totalVolumeLiter: 120.0,
                totalValue: 720000,
              ),
            ),
          );
        }
        return const Right(
          MijelPaginatedDepositsEntity(
            summary: MijelSummaryEntity(
              totalDeposits: 4,
              totalVolumeLiter: 48.5,
              totalValue: 291000,
            ),
          ),
        );
      };

    final bloc = MijelBloc(
      getDepositsUseCase: GetMijelDepositsUseCase(repo),
      getLocationsUseCase: GetMijelLocationsUseCase(repo),
      createDepositUseCase: CreateMijelDepositUseCase(repo),
      updateDepositUseCase: UpdateMijelDepositUseCase(repo),
      deleteDepositUseCase: DeleteMijelDepositUseCase(repo),
      positionFetcher: () async => null,
    );
    addTearDown(bloc.close);

    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: BlocProvider<MijelBloc>.value(
            value: bloc,
            child: MaterialApp(
              theme: theme,
              home: const Scaffold(
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: MijelAnalisisCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Analisis Mijel'), findsOneWidget);
      expect(find.text('4 Laporan'), findsOneWidget);
      expect(find.text('48,5 L'), findsOneWidget);
      expect(find.text('Rp 291.000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.text('Total'));
    await tester.pumpAndSettle();

    expect(find.text('12 Laporan'), findsOneWidget);
    expect(find.text('120 L'), findsOneWidget);
    expect(find.text('Rp 720.000'), findsOneWidget);
  });
}
