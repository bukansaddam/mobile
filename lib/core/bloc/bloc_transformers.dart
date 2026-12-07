import 'dart:async';

import 'package:bloc/bloc.dart';

/// Drops incoming events while an active event handler subscription is running.
EventTransformer<E> droppableTransformer<E>() {
  return (events, mapper) {
    late final StreamController<E> controller;
    StreamSubscription<E>? activeSubscription;
    StreamSubscription<E>? sourceSubscription;
    var isSourceDone = false;

    controller = StreamController<E>.broadcast(
      sync: true,
      onListen: () {
        sourceSubscription = events.listen(
          (event) {
            if (activeSubscription != null) return;
            var isDone = false;
            activeSubscription = mapper(event).listen(
              controller.add,
              onError: controller.addError,
              onDone: () {
                isDone = true;
                activeSubscription = null;
                if (isSourceDone && !controller.isClosed) {
                  controller.close();
                }
              },
            );
            if (isDone) {
              activeSubscription = null;
            }
          },
          onError: controller.addError,
          onDone: () {
            isSourceDone = true;
            sourceSubscription = null;
            if (activeSubscription == null && !controller.isClosed) {
              controller.close();
            }
          },
        );
      },
      onCancel: () async {
        await activeSubscription?.cancel();
        activeSubscription = null;
        await sourceSubscription?.cancel();
        sourceSubscription = null;
        if (!controller.isClosed) {
          await controller.close();
        }
      },
    );

    return controller.stream;
  };
}
