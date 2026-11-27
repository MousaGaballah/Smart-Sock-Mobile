import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/repositories/sock_repository.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_controller.dart';

void main() {
  late List<StreamController<Object?>> controllers;
  late SockRepository repository;
  late LiveMonitorController controller;

  setUp(() {
    controllers = <StreamController<Object?>>[];
    repository = SockRepository(
      rawStreamFactory: () {
        final c = StreamController<Object?>();
        controllers.add(c);
        return c.stream;
      },
    );
    controller = LiveMonitorController(repository: repository);
  });

  tearDown(() async {
    controller.dispose();
    for (final c in controllers) {
      if (!c.isClosed) {
        unawaited(c.close());
      }
    }
    controllers.clear();
  });

  /// يعيد آخر StreamController نشط. يجب أن يُستدعى فقط بعد start().
  StreamController<Object?> lastController() {
    expect(controllers, isNotEmpty, reason: 'No stream controller created');
    return controllers.last;
  }

  group('LiveMonitorController', () {
    test('starts with initial status and no data', () {
      expect(controller.status, LiveMonitorStatus.initial);
      expect(controller.lastData, isNull);
      expect(controller.lastError, isNull);
      expect(controller.lastUpdateAt, isNull);
      expect(controller.isStarted, false);
    });

    test('start transitions to loading', () {
      controller.start();
      expect(controller.status, LiveMonitorStatus.loading);
      expect(controller.isStarted, true);
      expect(controllers.length, 1);
    });

    test('first data event transitions to connected', () async {
      controller.start();
      final c = lastController();

      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5, 'difference': 0.5},
        },
      });
      await Future<void>.delayed(Duration.zero);

      expect(controller.status, LiveMonitorStatus.connected);
      expect(controller.lastData, isNotNull);
      expect(controller.lastData!.systemEnabled, true);
      expect(controller.lastData!.sensorFor('ntc1').temperature, 32.5);
      expect(controller.lastUpdateAt, isNotNull);
    });

    test('empty data event transitions to noData', () async {
      controller.start();
      final c = lastController();

      c.add(null);
      await Future<void>.delayed(Duration.zero);

      expect(controller.status, LiveMonitorStatus.noData);
      expect(controller.lastData, isNull);
      expect(controller.lastUpdateAt, isNotNull);
    });

    test('error event keeps last data and sets error status', () async {
      controller.start();
      final c = lastController();

      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);
      final dataBefore = controller.lastData;
      final updateBefore = controller.lastUpdateAt;

      c.addError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'some-error',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(controller.status, LiveMonitorStatus.error);
      expect(controller.lastData, same(dataBefore));
      expect(controller.lastUpdateAt, updateBefore);
      expect(controller.lastError, isNotNull);
    });

    test('permissionDenied event keeps last data', () async {
      controller.start();
      final c = lastController();

      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);
      final dataBefore = controller.lastData;

      c.addError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'permission-denied',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(controller.status, LiveMonitorStatus.permissionDenied);
      expect(controller.lastData, same(dataBefore));
      expect(controller.lastError!.type, SockErrorType.permissionDenied);
    });

    test('recovery after error returns to connected', () async {
      controller.start();
      final c = lastController();

      c.addError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'some-error',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(controller.status, LiveMonitorStatus.error);

      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);

      expect(controller.status, LiveMonitorStatus.connected);
      expect(controller.lastError, isNull);
    });

    test('stop cancels subscription and clears data', () async {
      controller.start();
      lastController().add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);
      expect(controller.lastData, isNotNull);

      controller.stop();
      expect(controller.isStarted, false);
      expect(controller.status, LiveMonitorStatus.initial);
      expect(controller.lastData, isNull);
      expect(controller.lastError, isNull);
      expect(controller.lastUpdateAt, isNull);
    });

    test('start twice does not create two subscriptions', () async {
      controller.start();
      controller.start();
      controller.start();

      expect(controllers.length, 1);

      final c = lastController();
      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);

      var notifyCount = 0;
      controller.addListener(() => notifyCount++);

      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 33.0},
        },
      });
      await Future<void>.delayed(Duration.zero);

      expect(notifyCount, 1);
    });

    test('dispose cancels subscription without error', () async {
      controller.start();
      controller.dispose();

      lastController().add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);
    });

    test('stop then start again works', () async {
      controller.start();
      lastController().add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);
      expect(controller.status, LiveMonitorStatus.connected);

      controller.stop();
      expect(controller.status, LiveMonitorStatus.initial);

      controller.start();
      expect(controller.status, LiveMonitorStatus.loading);
      expect(controllers.length, 2);

      lastController().add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 34.0},
        },
      });
      await Future<void>.delayed(Duration.zero);
      expect(controller.status, LiveMonitorStatus.connected);
      expect(controller.lastData!.sensorFor('ntc1').temperature, 34.0);
    });

    // ─────────────────────────────────────────────────────────────
    // Hotfix coverage for _safeNotify().
    //
    // Coverage map (4 of 5 call sites):
    //   #1 start() → loading                      : Test A
    //   #2 stop()  → initial                      : Test F
    //   #3 _onEvent ← SockDataEvent               : Test B
    //   #4 _onEvent ← SockErrorEvent (via
    //                  SockRepository.handleError): Test C
    //   #5 _onStreamError                         : NOT COVERED (see note)
    //
    // Note on #5 (_onStreamError): SockRepository.watch() wraps every raw
    // error into a data SockErrorEvent via handleError → sink.add(...), so
    // _onStreamError is unreachable through the "raw error" path. It could
    // only be reached if an exception were thrown *inside* handleData /
    // handleError / handleDone (Dart's StreamTransformer.fromHandlers
    // converts such exceptions into stream errors). No such exception is
    // expected with the current defensive parsing code, and covering it
    // would require a contrived throwing-Map fixture that does not reflect
    // production behavior. Therefore #5 is intentionally left uncovered.
    // ─────────────────────────────────────────────────────────────

    // ── Test A — _safeNotify() #1 (start → loading) ─────────────
    test('notifies listeners when start() transitions to loading', () {
      final listener = _CountingListener();
      controller.addListener(listener.call);

      controller.start();

      expect(listener.count, 1,
          reason: 'start() must notify once for the loading transition '
              '(this test FAILS before the hotfix).');
      expect(controller.status, LiveMonitorStatus.loading);
      expect(controller.isStarted, true);
    });

    // ── Test B — _safeNotify() #3 (_onEvent ← SockDataEvent) ────
    test('notifies listeners when a data event transitions to connected',
        () async {
      controller.start();
      final c = lastController();

      final listener = _CountingListener();
      controller.addListener(listener.call);
      final before = listener.count; // 0

      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5, 'difference': 0.5},
        },
      });
      await Future<void>.delayed(Duration.zero);

      expect(listener.count, before + 1,
          reason: 'data event must notify exactly once '
              '(this test FAILS before the hotfix).');
      expect(controller.status, LiveMonitorStatus.connected);
      expect(controller.lastData, isNotNull);
    });

    // ── Test C — _safeNotify() #4 (_onEvent ← SockErrorEvent) ──
    // Path: raw c.addError(FirebaseException) → SockRepository.handleError
    //       → sink.add(SockErrorEvent(permissionDenied, msg))
    //       → watch() stream yields SockErrorEvent as DATA
    //       → _onEvent() case SockErrorEvent() → _safeNotify() #4.
    test('notifies listeners when a permissionDenied error transitions state',
        () async {
      controller.start();
      final c = lastController();

      final listener = _CountingListener();
      controller.addListener(listener.call);
      final before = listener.count; // 0

      c.addError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'permission-denied',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(listener.count, before + 1,
          reason: 'error must notify exactly once '
              '(this test FAILS before the hotfix).');
      expect(controller.status, LiveMonitorStatus.permissionDenied);
      expect(controller.lastError, isNotNull);
      expect(controller.lastError!.type, SockErrorType.permissionDenied);
    });

    // ── Test F — _safeNotify() #2 (stop → initial) ─────────────
    test('notifies listeners when stop() resets state to initial', () async {
      controller.start();
      final c = lastController();
      c.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);

      final listener = _CountingListener();
      controller.addListener(listener.call);
      final before = listener.count; // 0

      controller.stop();

      expect(listener.count, before + 1,
          reason: 'stop() must notify once for the reset to initial '
              '(this test FAILS before the hotfix).');
      expect(controller.status, LiveMonitorStatus.initial);
      expect(controller.lastData, isNull);
    });
  });
}

/// عدّاد بسيط لاستخدامه كـ ChangeNotifier listener في الاختبارات.
class _CountingListener {
  int count = 0;
  void call() => count++;
}