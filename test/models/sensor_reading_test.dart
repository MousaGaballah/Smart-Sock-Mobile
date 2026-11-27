import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/models/sensor_reading.dart';

void main() {
  group('SensorReading.fromMap', () {
    test('valid=true with temperature and difference', () {
      final reading = SensorReading.fromMap({
        'valid': true,
        'temperature': 32.5,
        'difference': 0.5,
      });
      expect(reading.valid, true);
      expect(reading.temperature, 32.5);
      expect(reading.difference, 0.5);
    });

    test('valid=true with int temperature is converted to double', () {
      final reading = SensorReading.fromMap({
        'valid': true,
        'temperature': 32,
        'difference': 0,
      });
      expect(reading.valid, true);
      expect(reading.temperature, 32.0);
      expect(reading.difference, 0.0);
    });

    test('valid=true with missing temperature and difference', () {
      final reading = SensorReading.fromMap({'valid': true});
      expect(reading.valid, true);
      expect(reading.temperature, isNull);
      expect(reading.difference, isNull);
    });

    test('valid=false drops temperature and difference', () {
      final reading = SensorReading.fromMap({
        'valid': false,
        'temperature': 99.9,
        'difference': 5.0,
      });
      expect(reading.valid, false);
      expect(reading.temperature, isNull);
      expect(reading.difference, isNull);
    });

    test('missing valid defaults to invalid', () {
      final reading = SensorReading.fromMap({
        'temperature': 32.5,
      });
      expect(reading.valid, false);
      expect(reading.temperature, isNull);
    });

    test('null map returns invalid', () {
      final reading = SensorReading.fromMap(null);
      expect(reading.valid, false);
      expect(reading.temperature, isNull);
    });

    test('non-map input returns invalid', () {
      expect(SensorReading.fromMap('not a map').valid, false);
      expect(SensorReading.fromMap(42).valid, false);
      expect(SensorReading.fromMap([1, 2, 3]).valid, false);
    });

    test('valid is not bool defaults to invalid', () {
      final reading = SensorReading.fromMap({
        'valid': 'true',
        'temperature': 32.5,
      });
      expect(reading.valid, false);
    });

    test('temperature as string is ignored', () {
      final reading = SensorReading.fromMap({
        'valid': true,
        'temperature': '32.5',
      });
      expect(reading.valid, true);
      expect(reading.temperature, isNull);
    });

    test('unknown fields are ignored', () {
      final reading = SensorReading.fromMap({
        'valid': true,
        'temperature': 32.5,
        'difference': 0.5,
        'extra_field': 'ignored',
        'another': 123,
      });
      expect(reading.valid, true);
      expect(reading.temperature, 32.5);
      expect(reading.difference, 0.5);
    });

    test('displayTemperature returns -- when invalid', () {
      final reading = SensorReading.invalid();
      expect(reading.displayTemperature, '--');
      expect(reading.displayDifference, '--');
    });

    test('displayTemperature formats valid reading', () {
      final reading = SensorReading.fromMap({
        'valid': true,
        'temperature': 32.567,
        'difference': 0.456,
      });
      expect(reading.displayTemperature, '32.6 °C');
      expect(reading.displayDifference, '0.5 °C');
    });

    test('infinite values are treated as null', () {
      final reading = SensorReading.fromMap({
        'valid': true,
        'temperature': double.infinity,
        'difference': double.nan,
      });
      expect(reading.valid, true);
      expect(reading.temperature, isNull);
      expect(reading.difference, isNull);
    });
  });
}