import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/core/constants/app_constants.dart';
import 'package:smart_thermal_sock_app/repositories/sock_repository.dart';

void main() {
  group('SockRepository.path', () {
    test('defaults to AppConstants.liveDataPath', () {
      final repo = SockRepository(
        rawStreamFactory: () => const Stream.empty(),
      );
      expect(repo.path, AppConstants.liveDataPath);
    });

    test('accepts a custom path', () {
      final repo = SockRepository(
        path: '/custom/path',
        rawStreamFactory: () => const Stream.empty(),
      );
      expect(repo.path, '/custom/path');
    });
  });

  group('SockRepository.mapRawToEvent', () {
    test('null raw maps to SockDataEvent with empty LiveSockData', () {
      final event = SockRepository.mapRawToEvent(null);
      expect(event, isA<SockDataEvent>());
      final data = (event as SockDataEvent).data;
      expect(data.sensors, isEmpty);
      expect(data.systemEnabled, false);
    });

    test('valid Map maps to SockDataEvent with parsed data', () {
      final event = SockRepository.mapRawToEvent({
        'systemEnabled': true,
        'calibrated': true,
        'alertActive': false,
        'anyCandidatePending': false,
        'motorState': false,
        'uptime_ms': 1000,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5, 'difference': 0.5},
        },
      });
      expect(event, isA<SockDataEvent>());
      final data = (event as SockDataEvent).data;
      expect(data.systemEnabled, true);
      expect(data.uptimeMs, 1000);
      expect(data.sensorFor('ntc1').temperature, 32.5);
    });

    test('non-Map raw returns empty LiveSockData', () {
      final event = SockRepository.mapRawToEvent('not a map');
      expect(event, isA<SockDataEvent>());
      expect((event as SockDataEvent).data.sensors, isEmpty);
    });
  });

  group('SockRepository.mapError', () {
    test('permission-denied maps to permissionDenied', () {
      final event = SockRepository.mapError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'permission-denied',
        ),
      );
      expect(event, isA<SockErrorEvent>());
      expect((event as SockErrorEvent).type, SockErrorType.permissionDenied);
      expect(event.message, contains('Permission denied'));
    });

    test('network-request-failed maps to network', () {
      final event = SockRepository.mapError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'network-request-failed',
        ),
      );
      expect(event, isA<SockErrorEvent>());
      expect((event as SockErrorEvent).type, SockErrorType.network);
      expect(event.message, contains('Network error'));
    });

    test('other FirebaseException maps to unknown', () {
      final event = SockRepository.mapError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'some-other-error',
        ),
      );
      expect(event, isA<SockErrorEvent>());
      expect((event as SockErrorEvent).type, SockErrorType.unknown);
    });

    test('non-Firebase exception maps to unknown', () {
      final event = SockRepository.mapError(Exception('boom'));
      expect(event, isA<SockErrorEvent>());
      expect((event as SockErrorEvent).type, SockErrorType.unknown);
      expect(event.message, isNotEmpty);
    });

    test('does not leak Firebase error code in message', () {
      final event = SockRepository.mapError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'internal-sensitive-code',
        ),
      ) as SockErrorEvent;
      expect(event.message.contains('internal-sensitive-code'), false);
    });
  });

  group('SockRepository.watch (with injected stream)', () {
    test('emits SockDataEvent for each raw value', () async {
      final controller = StreamController<Object?>();
      final repo = SockRepository(
        rawStreamFactory: () => controller.stream,
      );

      final events = <SockStreamEvent>[];
      final sub = repo.watch().listen(events.add);

      controller.add({
        'systemEnabled': true,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      await Future<void>.delayed(Duration.zero);

      controller.add(null);
      await Future<void>.delayed(Duration.zero);

      await sub.cancel();
      await controller.close();

      expect(events.length, 2);
      expect(events[0], isA<SockDataEvent>());
      expect((events[0] as SockDataEvent).data.systemEnabled, true);
      expect(events[1], isA<SockDataEvent>());
      expect((events[1] as SockDataEvent).data.sensors, isEmpty);
    });

    test('emits SockErrorEvent on FirebaseException', () async {
      final controller = StreamController<Object?>();
      final repo = SockRepository(
        rawStreamFactory: () => controller.stream,
      );

      final events = <SockStreamEvent>[];
      final sub = repo.watch().listen(events.add);

      controller.addError(
        FirebaseException(
          plugin: 'firebase_database',
          code: 'permission-denied',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      await sub.cancel();
      await controller.close();

      expect(events.length, 1);
      expect(events[0], isA<SockErrorEvent>());
      expect((events[0] as SockErrorEvent).type, SockErrorType.permissionDenied);
    });

    test('continues after a transient error is mapped', () async {
      final controller = StreamController<Object?>();
      final repo = SockRepository(
        rawStreamFactory: () => controller.stream,
      );

      final events = <SockStreamEvent>[];
      final sub = repo.watch().listen(events.add);

      controller.add({'systemEnabled': true});
      await Future<void>.delayed(Duration.zero);
      controller.addError(
        FirebaseException(plugin: 'firebase_database', code: 'unknown-x'),
      );
      await Future<void>.delayed(Duration.zero);
      controller.add({'systemEnabled': false});
      await Future<void>.delayed(Duration.zero);

      await sub.cancel();
      await controller.close();

      expect(events.length, 3);
      expect(events[0], isA<SockDataEvent>());
      expect(events[1], isA<SockErrorEvent>());
      expect(events[2], isA<SockDataEvent>());
    });
  });
}