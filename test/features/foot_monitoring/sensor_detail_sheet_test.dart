import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/sensor_detail_sheet.dart';
import 'package:smart_thermal_sock_app/models/sensor_reading.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_controller.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  SensorDetailSheet buildSheet({
    required LiveMonitorStatus status,
    required SensorReading? reading,
    DateTime? lastUpdateAt,
  }) {
    return SensorDetailSheet(
      sensorId: 'NTC1',
      sensorName: 'Heel',
      sensorLocation: 'Heel',
      status: status,
      reading: reading,
      lastUpdateAt: lastUpdateAt,
    );
  }

  testWidgets('valid reading displays temperature, difference and Valid',
      (tester) async {
    await tester.pumpWidget(
      wrap(buildSheet(
        status: LiveMonitorStatus.connected,
        reading: const SensorReading(
          valid: true,
          temperature: 32.5,
          difference: 0.8,
        ),
        lastUpdateAt: DateTime(2026, 11, 26, 14, 30, 15),
      )),
    );

    expect(find.text('32.5 °C'), findsOneWidget);
    expect(find.text('0.8 °C'), findsOneWidget);
    expect(find.text('Valid'), findsOneWidget);
    expect(find.text('Last successful update'), findsOneWidget);
    expect(find.text('14:30:15'), findsOneWidget);
  });

  testWidgets('invalid reading displays "--" and Unavailable',
      (tester) async {
    await tester.pumpWidget(
      wrap(buildSheet(
        status: LiveMonitorStatus.connected,
        reading: const SensorReading(valid: false),
      )),
    );

    expect(find.text('--'), findsNWidgets(3));
    expect(find.text('Unavailable'), findsOneWidget);
  });

  testWidgets('permissionDenied shows status and no live values',
      (tester) async {
    await tester.pumpWidget(
      wrap(buildSheet(
        status: LiveMonitorStatus.permissionDenied,
        reading: null,
        lastUpdateAt: DateTime(2026, 11, 26, 14, 30, 15),
      )),
    );

    expect(find.text('Permission denied'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(2));
    expect(find.text('14:30:15'), findsOneWidget);
  });

  testWidgets('loading displays Loading and placeholders', (tester) async {
    await tester.pumpWidget(
      wrap(buildSheet(status: LiveMonitorStatus.loading, reading: null)),
    );

    expect(find.text('Loading'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(3));
  });

  testWidgets('noData displays No data and placeholders', (tester) async {
    await tester.pumpWidget(
      wrap(buildSheet(status: LiveMonitorStatus.noData, reading: null)),
    );

    expect(find.text('No data'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(3));
  });

  testWidgets('initial displays Not connected and placeholders',
      (tester) async {
    await tester.pumpWidget(
      wrap(buildSheet(status: LiveMonitorStatus.initial, reading: null)),
    );

    expect(find.text('Not connected'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(3));
  });
}