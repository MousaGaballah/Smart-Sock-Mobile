import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/models/live_sock_data.dart';

void main() {
  group('LiveSockData.fromMap', () {
    test('full valid payload parses correctly', () {
      final data = LiveSockData.fromMap({
        'systemEnabled': true,
        'calibrated': true,
        'alertActive': false,
        'anyCandidatePending': false,
        'motorState': false,
        'uptime_ms': 123456,
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5, 'difference': 0.5},
          'ntc2': {'valid': true, 'temperature': 33.1, 'difference': 1.1},
          'ntc3': {'valid': true, 'temperature': 32.8, 'difference': 0.8},
          'ntc4': {'valid': true, 'temperature': 32.2, 'difference': 0.2},
          'ntc5': {'valid': true, 'temperature': 32.6, 'difference': 0.6},
          'ntc6': {'valid': true, 'temperature': 33.0, 'difference': 1.0},
        },
      });

      expect(data.systemEnabled, true);
      expect(data.calibrated, true);
      expect(data.alertActive, false);
      expect(data.anyCandidatePending, false);
      expect(data.motorState, false);
      expect(data.uptimeMs, 123456);
      expect(data.sensors.length, 6);
      expect(data.sensorFor('ntc1').temperature, 32.5);
      expect(data.sensorFor('ntc6').temperature, 33.0);
    });

    test('missing optional fields default safely', () {
      final data = LiveSockData.fromMap({
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      expect(data.systemEnabled, false);
      expect(data.calibrated, false);
      expect(data.alertActive, false);
      expect(data.anyCandidatePending, false);
      expect(data.motorState, false);
      expect(data.uptimeMs, isNull);
      expect(data.sensors.length, 1);
      expect(data.sensorFor('ntc1').valid, true);
    });

    test('null input returns empty()', () {
      final data = LiveSockData.fromMap(null);
      expect(data.systemEnabled, false);
      expect(data.sensors, isEmpty);
      expect(data.uptimeMs, isNull);
    });

    test('non-map input returns empty()', () {
      expect(LiveSockData.fromMap('string').sensors, isEmpty);
      expect(LiveSockData.fromMap(42).sensors, isEmpty);
      expect(LiveSockData.fromMap([1, 2]).sensors, isEmpty);
    });

    test('missing sensors map results in empty sensors', () {
      final data = LiveSockData.fromMap({'systemEnabled': true});
      expect(data.sensors, isEmpty);
      expect(data.systemEnabled, true);
    });

    test('invalid sensor does not expose temperature', () {
      final data = LiveSockData.fromMap({
        'sensors': {
          'ntc1': {'valid': false, 'temperature': 99.9},
          'ntc2': {'valid': true, 'temperature': 32.5},
        },
      });
      expect(data.sensorFor('ntc1').valid, false);
      expect(data.sensorFor('ntc1').temperature, isNull);
      expect(data.sensorFor('ntc2').temperature, 32.5);
    });

    test('missing sensor returns invalid reading', () {
      final data = LiveSockData.fromMap({
        'sensors': {
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      final missing = data.sensorFor('ntc6');
      expect(missing.valid, false);
      expect(missing.temperature, isNull);
    });

    test('non-bool system flags default to false', () {
      final data = LiveSockData.fromMap({
        'systemEnabled': 'true',
        'calibrated': 1,
        'alertActive': null,
      });
      expect(data.systemEnabled, false);
      expect(data.calibrated, false);
      expect(data.alertActive, false);
    });

    test('uptime_ms as int is preserved', () {
      final data = LiveSockData.fromMap({'uptime_ms': 123456});
      expect(data.uptimeMs, 123456);
    });

    test('uptime_ms as whole double is converted to int', () {
      final data = LiveSockData.fromMap({'uptime_ms': 123456.0});
      expect(data.uptimeMs, 123456);
    });

    test('uptime_ms as double with fractional part is rejected', () {
      final data = LiveSockData.fromMap({'uptime_ms': 123456.7});
      expect(data.uptimeMs, isNull);
    });

    test('uptime_ms as NaN is rejected', () {
      final data = LiveSockData.fromMap({'uptime_ms': double.nan});
      expect(data.uptimeMs, isNull);
    });

    test('uptime_ms as Infinity is rejected', () {
      expect(
        LiveSockData.fromMap({'uptime_ms': double.infinity}).uptimeMs,
        isNull,
      );
      expect(
        LiveSockData.fromMap({'uptime_ms': double.negativeInfinity}).uptimeMs,
        isNull,
      );
    });

    test('uptime_ms as invalid type is null', () {
      final data = LiveSockData.fromMap({'uptime_ms': 'not a number'});
      expect(data.uptimeMs, isNull);
    });

    test('sensors with non-string keys are skipped', () {
      final data = LiveSockData.fromMap({
        'sensors': {
          1: {'valid': true, 'temperature': 32.5},
          'ntc1': {'valid': true, 'temperature': 32.5},
        },
      });
      expect(data.sensors.containsKey('1'), false);
      expect(data.sensors.containsKey('ntc1'), true);
      expect(data.sensors.length, 1);
    });

    test('unknown top-level fields are ignored', () {
      final data = LiveSockData.fromMap({
        'systemEnabled': true,
        'unknownField': 'ignored',
        'anotherUnknown': {'nested': true},
      });
      expect(data.systemEnabled, true);
    });

    test('empty() has no sensors and safe defaults', () {
      final data = LiveSockData.empty();
      expect(data.systemEnabled, false);
      expect(data.sensors, isEmpty);
      expect(data.sensorFor('ntc1').valid, false);
    });
  });
}