import 'dart:async';

/// One subscription to each input, with cancellation propagated to both.
Stream<R> combineLatest<A, B, R>(
  Stream<A> first,
  Stream<B> second,
  R Function(A, B) combine,
) {
  late StreamController<R> controller;
  StreamSubscription<A>? aSubscription;
  StreamSubscription<B>? bSubscription;
  A? a;
  B? b;
  var hasA = false;
  var hasB = false;
  var completed = 0;
  void emit() {
    if (!hasA || !hasB) return;
    try {
      controller.add(combine(a as A, b as B));
    } catch (error, stack) {
      controller.addError(error, stack);
    }
  }

  void done() {
    if (++completed == 2) controller.close();
  }

  controller = StreamController<R>(
    onListen: () {
      aSubscription = first.listen((value) {
        a = value;
        hasA = true;
        emit();
      }, onError: controller.addError, onDone: done);
      bSubscription = second.listen((value) {
        b = value;
        hasB = true;
        emit();
      }, onError: controller.addError, onDone: done);
    },
    onPause: () {
      aSubscription?.pause();
      bSubscription?.pause();
    },
    onResume: () {
      aSubscription?.resume();
      bSubscription?.resume();
    },
    onCancel: () async {
      await aSubscription?.cancel();
      await bSubscription?.cancel();
    },
  );
  return controller.stream;
}
