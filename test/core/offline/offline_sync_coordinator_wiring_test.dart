import 'package:akar/core/di/injection_container.dart' as di;
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/create_jaga_tanah_bloc/create_jaga_tanah_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/ronda_malam/presentation/bloc/ronda_bloc/ronda_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/create_complaint_bloc/create_complaint_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await di.sl.reset();
    SharedPreferences.setMockInitialValues({});
    await di.init();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  test('di.init() registers all 7 feature sync handlers into OfflineSyncCoordinator', () {
    final coordinator = di.sl<OfflineSyncCoordinator>();

    expect(coordinator.handlers.length, equals(7));
    expect(coordinator.hasHandlerFor(OfflineFeatureType.ronda), isTrue);
    expect(coordinator.hasHandlerFor(OfflineFeatureType.jagaTanah), isTrue);
    expect(coordinator.hasHandlerFor(OfflineFeatureType.complaint), isTrue);
    expect(coordinator.hasHandlerFor(OfflineFeatureType.bankSampah), isTrue);
    expect(coordinator.hasHandlerFor(OfflineFeatureType.mijel), isTrue);
    expect(coordinator.hasHandlerFor(OfflineFeatureType.activation), isTrue);
    expect(coordinator.hasHandlerFor(OfflineFeatureType.bansos), isTrue);
  });

  test('di.init() wires offline-capable BLoCs without errors', () async {
    final rondaBloc = di.sl<RondaBloc>();
    final jagaTanahBloc = di.sl<CreateJagaTanahBloc>();
    final complaintBloc = di.sl<CreateComplaintBloc>();
    final bankSampahBloc = di.sl<BankSampahBloc>();
    final mijelBloc = di.sl<MijelBloc>();
    final activationBloc = di.sl<ActivationBloc>();
    final bansosBloc = di.sl<BansosBloc>();

    expect(rondaBloc, isNotNull);
    expect(jagaTanahBloc, isNotNull);
    expect(complaintBloc, isNotNull);
    expect(bankSampahBloc, isNotNull);
    expect(mijelBloc, isNotNull);
    expect(activationBloc, isNotNull);
    expect(bansosBloc, isNotNull);

    await rondaBloc.close();
    await jagaTanahBloc.close();
    await complaintBloc.close();
    await bankSampahBloc.close();
    await mijelBloc.close();
    await activationBloc.close();
    await bansosBloc.close();
  });
}
