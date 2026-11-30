import 'dart:async';

import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';

sealed class _TestEvent {
  const _TestEvent();
}

final class _TriggerEvent extends _TestEvent {
  final int id;
  final Completer<void>? gate;

  const _TriggerEvent(this.id, {this.gate});
}

class _TestBloc extends Bloc<_TestEvent, List<int>> {
  int handlerCalls = 0;

  _TestBloc() : super(const []) {
    on<_TriggerEvent>(_onTrigger, transformer: droppableTransformer());
  }

  Future<void> _onTrigger(_TriggerEvent event, Emitter<List<int>> emit) async {
    handlerCalls++;
    if (event.gate != null) {
      await event.gate!.future;
    }
    if (!emit.isDone) {
      emit([...state, event.id]);
    }
  }
}

void main() {
  group('droppableTransformer', () {
    test(
      'drops concurrent duplicate events while first handler is active',
      () async {
        final bloc = _TestBloc();
        addTearDown(bloc.close);

        final gate = Completer<void>();
        bloc.add(_TriggerEvent(1, gate: gate));
        bloc.add(const _TriggerEvent(2));
        bloc.add(const _TriggerEvent(3));
        await pumpEventQueue();

        expect(bloc.handlerCalls, 1);

        gate.complete();
        await expectLater(bloc.stream, emits([1]));
        await pumpEventQueue();

        expect(bloc.handlerCalls, 1);
        expect(bloc.state, [1]);
      },
    );

    test('runs subsequent event after active handler completes', () async {
      final bloc = _TestBloc();
      addTearDown(bloc.close);

      final firstGate = Completer<void>();
      bloc.add(_TriggerEvent(1, gate: firstGate));
      bloc.add(const _TriggerEvent(2));
      await pumpEventQueue();

      firstGate.complete();
      await expectLater(bloc.stream, emits([1]));

      bloc.add(const _TriggerEvent(3));
      await expectLater(bloc.stream, emits([1, 3]));
      expect(bloc.handlerCalls, 2);
    });

    test(
      'await bloc.close() mid-flight completes immediately without deadlock',
      () async {
        final bloc = _TestBloc();
        final gate = Completer<void>();
        addTearDown(() {
          if (!gate.isCompleted) {
            gate.complete();
          }
        });

        bloc.add(_TriggerEvent(1, gate: gate));
        await pumpEventQueue();
        expect(bloc.handlerCalls, 1);

        await expectLater(
          bloc.close().timeout(const Duration(seconds: 2)),
          completes,
        );
        expect(bloc.isClosed, isTrue);
      },
    );
  });
}
