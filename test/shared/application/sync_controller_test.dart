import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/sync_controller.dart';

const _tick = Duration(seconds: 15);
const _second = Duration(seconds: 1);

/// A load that tests finish by hand.
class _Loads {
  final pending = <Completer<void>>[];
  var count = 0;

  Future<void> call() {
    count++;
    final completer = Completer<void>();
    pending.add(completer);
    return completer.future;
  }

  void succeed() => pending.removeAt(0).complete();
  void fail([Exception? error]) =>
      pending.removeAt(0).completeError(error ?? Exception('offline'));
}

void main() {
  late _Loads loads;
  late SyncController sync;
  late int changes;

  // `testWidgets` gives a clock that moves only when the test says so.
  void start() {
    loads = _Loads();
    changes = 0;
    sync = SyncController(load: loads.call, onChanged: () => changes++)
      ..start();
    addTearDown(sync.dispose);
  }

  testWidgets('loads every 15 seconds, counted from the previous load', (
    tester,
  ) async {
    start();
    await tester.pump(_tick - _second);
    expect(loads.count, 0);
    await tester.pump(_second);
    expect(loads.count, 1);
    expect(sync.showsProgress, isFalse);

    // Nothing else is requested while the answer is on its way.
    await tester.pump(_tick * 3);
    expect(loads.count, 1);

    loads.succeed();
    await tester.pump(_tick - _second);
    expect(loads.count, 1);
    await tester.pump(_second);
    expect(loads.count, 2);
    loads.succeed();
    sync.dispose();
  });

  testWidgets('joins the load already on its way', (tester) async {
    start();
    var finished = 0;
    sync.refresh().then((_) => finished++);
    sync.refresh().then((_) => finished++);
    sync.refresh(showProgress: false).then((_) => finished++);

    expect(loads.count, 1);
    expect(sync.showsProgress, isTrue);
    loads.succeed();
    await tester.pump();

    expect(finished, 3);
    expect(sync.showsProgress, isFalse);
    sync.dispose();
  });

  testWidgets('keeps the error until a load succeeds', (tester) async {
    start();
    final error = Exception('offline');
    sync.refresh();
    loads.fail(error);
    await tester.pump();

    expect(sync.error, same(error));
    await tester.pump(_tick);
    expect(sync.error, same(error), reason: 'still unknown while loading');
    loads.succeed();
    await tester.pump();

    expect(sync.error, isNull);
    sync.dispose();
  });

  testWidgets('works again after a load that fails at once', (tester) async {
    var count = 0;
    final sync = SyncController(
      load: () {
        count++;
        throw Exception('broken');
      },
      onChanged: () {},
    )..start();

    sync.refresh();
    await tester.pump();
    sync.refresh();
    await tester.pump();

    expect(count, 2);
    sync.dispose();
  });

  testWidgets('requests nothing in the background', (tester) async {
    start();
    sync.pause();
    await tester.pump(_tick * 4);
    await sync.refresh();
    expect(loads.count, 0);

    sync.resume();
    expect(loads.count, 1, reason: 'loads as soon as the app returns');
    loads.succeed();
    await tester.pump(_tick);
    expect(loads.count, 2);
    loads.succeed();
    sync.dispose();
  });

  testWidgets('a load that ends in the background schedules nothing', (
    tester,
  ) async {
    start();
    sync.refresh();
    sync.pause();
    loads.succeed();
    await tester.pump(_tick * 2);

    expect(loads.count, 1);
  });

  testWidgets('stops for good when disposed', (tester) async {
    start();
    sync.refresh();
    sync.dispose();
    final before = changes;
    loads.fail();
    await tester.pump(_tick * 2);
    await sync.resume();

    expect(loads.count, 1);
    expect(changes, before);
  });

  group('after a write', () {
    testWidgets('does not take the load on its way as confirmation', (
      tester,
    ) async {
      start();
      sync.refresh();
      bool? confirmed;
      sync.refreshAfterWrite().then((value) => confirmed = value);

      loads.succeed();
      await tester.pump();
      expect(loads.count, 2, reason: 'a newer load follows');
      expect(confirmed, isNull);

      loads.succeed();
      await tester.pump();
      expect(confirmed, isTrue);
      sync.dispose();
    });

    testWidgets('says when the data could not be loaded', (tester) async {
      start();
      bool? confirmed;
      sync.refreshAfterWrite().then((value) => confirmed = value);

      loads.fail();
      await tester.pump();

      expect(confirmed, isFalse);
      sync.dispose();
    });

    testWidgets('loads even if the app went to the background', (tester) async {
      start();
      sync.pause();
      bool? confirmed;
      sync.refreshAfterWrite().then((value) => confirmed = value);

      expect(loads.count, 1);
      loads.succeed();
      await tester.pump();
      expect(confirmed, isTrue);

      // Nothing else is requested until the app returns.
      await tester.pump(_tick * 2);
      expect(loads.count, 1);
    });
  });
}
