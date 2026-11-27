import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/foot_marker_layout.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/foot_heatmap_widget.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/sensor_detail_sheet.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/sensor_marker.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/vibration_marker.dart';
import 'package:smart_thermal_sock_app/models/live_sock_data.dart';
import 'package:smart_thermal_sock_app/models/sensor_reading.dart';
import 'package:smart_thermal_sock_app/repositories/sock_repository.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_controller.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_scope.dart';

// Mock Controller for testing
class MockLiveMonitorController extends ChangeNotifier implements LiveMonitorController {
  LiveMonitorStatus _status = LiveMonitorStatus.initial;
  LiveSockData? _lastData;
  DateTime? _lastUpdateAt;

  @override
  LiveMonitorStatus get status => _status;

  @override
  LiveSockData? get lastData => _lastData;

  @override
  DateTime? get lastUpdateAt => _lastUpdateAt;

  @override
  SockErrorEvent? get lastError => null;

  @override
  bool get isStarted => false;

  void setStatus(LiveMonitorStatus status) {
    _status = status;
    notifyListeners();
  }

  void setData(LiveSockData? data) {
    _lastData = data;
    _lastUpdateAt = data != null ? DateTime.now() : null;
    notifyListeners();
  }

  @override
  void start() {}
  @override
  void stop() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late MockLiveMonitorController mockController;

  setUp(() {
    mockController = MockLiveMonitorController();
  });

  Widget buildTestWidget({
    Map<String, Offset>? markerOverrides,
    Offset? vibrationOverride,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: LiveMonitorScope(
          controller: mockController,
          child: FootHeatmapWidget(
            markerOverrides: markerOverrides,
            vibrationOverride: vibrationOverride,
          ),
        ),
      ),
    );
  }

  // بيانات اختبار بمفاتيح Firebase الحقيقية (lowercase)
  LiveSockData createData({
    bool ntc1Valid = true,
    double ntc1Temp = 32.5,
    bool ntc4Valid = true,
    double ntc4Temp = 33.0,
  }) {
    return LiveSockData(
      sensors: {
        'ntc1': SensorReading(valid: ntc1Valid, temperature: ntc1Temp, difference: 0.0),
        'ntc2': SensorReading(valid: true, temperature: 31.0, difference: 0.0),
        'ntc3': SensorReading(valid: true, temperature: 31.5, difference: 0.0),
        'ntc4': SensorReading(valid: ntc4Valid, temperature: ntc4Temp, difference: 0.0),
        'ntc5': SensorReading(valid: true, temperature: 31.2, difference: 0.0),
        'ntc6': SensorReading(valid: true, temperature: 31.8, difference: 0.0),
      },
      alertActive: false,
      anyCandidatePending: false,
      calibrated: true,
      motorState: false,
      systemEnabled: true,
      uptimeMs: 120000,
    );
  }

  // 1. shows real temperature when connected and NTC1 valid
  testWidgets('shows real temperature when connected and NTC1 valid', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('32.5 °C'), findsOneWidget);
  });

  // 2. transition valid → invalid removes prior temperature display
  testWidgets('transition valid → invalid removes prior temperature display', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('32.5 °C'), findsOneWidget);

    mockController.setData(createData(ntc1Valid: false));
    await tester.pumpAndSettle();

    expect(find.text('32.5 °C'), findsNothing);
    expect(find.text('--'), findsWidgets);
  });

  // 3. transition connected → permissionDenied hides live values
  testWidgets('transition connected → permissionDenied hides live values', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('32.5 °C'), findsOneWidget);

    mockController.setStatus(LiveMonitorStatus.permissionDenied);
    await tester.pumpAndSettle();

    expect(find.text('32.5 °C'), findsNothing);
    expect(find.text('--'), findsWidgets);
  });

  // 4. tapping NTC1 opens the bottom sheet for the correct sensor
  testWidgets('tapping NTC1 opens the bottom sheet for the correct sensor', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('sensor-wrapper-NTC1')));
    await tester.pumpAndSettle();

    expect(find.byType(SensorDetailSheet), findsOneWidget);
    expect(find.text('NTC1'), findsWidgets);
  });

  // 5. loading state shows "--"
  testWidgets('loading state shows "--"', (tester) async {
    mockController.setStatus(LiveMonitorStatus.loading);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('--'), findsWidgets);
  });

  // 6. noData state after null payload
  testWidgets('noData state after null payload', (tester) async {
    mockController.setStatus(LiveMonitorStatus.noData);
    mockController.setData(null);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('--'), findsWidgets);
  });

  // 7. marker circles match alignment relative to Stack box
  testWidgets('marker circles match alignment relative to Stack box', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final stackBox = tester.getRect(find.byType(Stack).first);
    final imageRect = computeImageRect(
      Size(kFootImageWidth, kFootImageHeight),
      stackBox.size,
    );

    final markerFinder = find.byKey(const ValueKey('sensor-wrapper-NTC1'));
    final markerRect = tester.getRect(markerFinder);

    expect(markerRect.center.dx, greaterThanOrEqualTo(imageRect.left));
    expect(markerRect.center.dx, lessThanOrEqualTo(imageRect.right));
    expect(markerRect.center.dy, greaterThanOrEqualTo(imageRect.top));
    expect(markerRect.center.dy, lessThanOrEqualTo(imageRect.bottom));
  });

  // 8. narrow screen horizontal scroll/tap target
  testWidgets('narrow screen horizontal scroll/tap target', (tester) async {
    tester.view.physicalSize = const Size(288, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.byType(SensorMarker), findsNWidgets(6));
    expect(find.byType(VibrationMarker), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sensor-wrapper-NTC1')));
    await tester.pumpAndSettle();
    expect(find.byType(SensorDetailSheet), findsOneWidget);
  });

  // 9. rebuilds from loading → temperature → invalid
  testWidgets('rebuilds from loading → temperature → invalid', (tester) async {
    mockController.setStatus(LiveMonitorStatus.loading);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    expect(find.text('--'), findsWidgets);

    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpAndSettle();
    expect(find.text('32.5 °C'), findsOneWidget);

    mockController.setData(createData(ntc1Valid: false));
    await tester.pumpAndSettle();
    expect(find.text('32.5 °C'), findsNothing);
    expect(find.text('--'), findsWidgets);
  });

  // 10. no marker overlap at operatingMinWidth 288
  testWidgets('no marker overlap at operatingMinWidth 288', (tester) async {
    tester.view.physicalSize = const Size(288, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final markers = <String, Rect>{};
    for (final id in kSensorMarkerPositions.keys) {
      final finder = find.byKey(ValueKey('sensor-wrapper-$id'));
      markers[id] = tester.getRect(finder);
    }

    final ids = markers.keys.toList();
    for (int i = 0; i < ids.length; i++) {
      for (int j = i + 1; j < ids.length; j++) {
        final rect1 = markers[ids[i]]!;
        final rect2 = markers[ids[j]]!;
        expect(rect1.overlaps(rect2), isFalse, reason: '${ids[i]} overlaps ${ids[j]}');
      }
    }
  });

  // N1: 6 SensorMarkers + 1 VibrationMarker
  testWidgets('renders exactly 6 SensorMarkers + 1 VibrationMarker', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    expect(find.byType(SensorMarker), findsNWidgets(6));
    expect(find.byType(VibrationMarker), findsOneWidget);
  });

  // N2: tapping NTC2 opens sheet with identity NTC2
  testWidgets('tapping NTC2 opens sheet with identity NTC2', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sensor-wrapper-NTC2')));
    await tester.pumpAndSettle();
    expect(find.byType(SensorDetailSheet), findsOneWidget);
    expect(find.text('NTC2'), findsWidgets);
  });

  // N3: tapping NTC3 opens sheet with identity NTC3
  testWidgets('tapping NTC3 opens sheet with identity NTC3', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sensor-wrapper-NTC3')));
    await tester.pumpAndSettle();
    expect(find.byType(SensorDetailSheet), findsOneWidget);
    expect(find.text('NTC3'), findsWidgets);
  });

  // N4: tapping NTC4 opens sheet with identity NTC4
  testWidgets('tapping NTC4 opens sheet with identity NTC4', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sensor-wrapper-NTC4')));
    await tester.pumpAndSettle();
    expect(find.byType(SensorDetailSheet), findsOneWidget);
    expect(find.text('NTC4'), findsWidgets);
  });

  // N5: tapping NTC5 opens sheet with identity NTC5
  testWidgets('tapping NTC5 opens sheet with identity NTC5', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sensor-wrapper-NTC5')));
    await tester.pumpAndSettle();
    expect(find.byType(SensorDetailSheet), findsOneWidget);
    expect(find.text('NTC5'), findsWidgets);
  });

  // N6: tapping NTC6 opens sheet with identity NTC6
  testWidgets('tapping NTC6 opens sheet with identity NTC6', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sensor-wrapper-NTC6')));
    await tester.pumpAndSettle();
    expect(find.byType(SensorDetailSheet), findsOneWidget);
    expect(find.text('NTC6'), findsWidgets);
  });

  // N7: Initial state shows '--' and no temperature
  testWidgets('Initial state shows -- and no temperature', (tester) async {
    mockController.setStatus(LiveMonitorStatus.initial);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    expect(find.text('--'), findsWidgets);
    expect(find.textContaining('°C'), findsNothing);
  });

  // N8: Error state shows '--' and no live value
  testWidgets('Error state shows -- and no live value', (tester) async {
    mockController.setStatus(LiveMonitorStatus.error);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    expect(find.text('--'), findsWidgets);
    expect(find.textContaining('°C'), findsNothing);
  });

  // N9: transition Connected → Error hides prior reading
  testWidgets('transition Connected → Error hides prior reading', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(createData());
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    expect(find.text('32.5 °C'), findsOneWidget);

    mockController.setStatus(LiveMonitorStatus.error);
    await tester.pumpAndSettle();
    expect(find.text('32.5 °C'), findsNothing);
    expect(find.text('--'), findsWidgets);
  });

  // N10: A0 touch area verification + intercept behavior
  testWidgets('N10: A0 touch area verification + intercept behavior', (tester) async {
    await tester.pumpWidget(buildTestWidget(
      vibrationOverride: const Offset(0.1, 0.1),
    ));
    await tester.pumpAndSettle();

    final wrapperFinder = find.byKey(const ValueKey('sensor-wrapper-NTC4'));
    final inkWellFinder = find.descendant(
      of: wrapperFinder,
      matching: find.byType(InkWell),
    );
    final inkWellRect = tester.getRect(inkWellFinder);
    final center = inkWellRect.center;

    // فحص هندسي فقط (بدون assertion) — لعرض الأبعاد الفعلية
    debugPrint('NTC4 InkWell size: ${inkWellRect.size}');
    debugPrint('NTC4 InkWell rect: $inkWellRect');

    final points = <Offset>[
      center,
      center + const Offset(22, 0),
      center + const Offset(-22, 0),
      center + const Offset(0, -22),
      center + const Offset(0, 22),
    ];

    for (final point in points) {
      await tester.tapAt(point);
      await tester.pumpAndSettle();
      expect(find.byType(SensorDetailSheet), findsOneWidget, reason: 'Point $point failed');

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(buildTestWidget(
      vibrationOverride: const Offset(0.60, 0.55),
    ));
    await tester.pumpAndSettle();

    final wrapperFinder2 = find.byKey(const ValueKey('sensor-wrapper-NTC4'));
    final inkWellFinder2 = find.descendant(
      of: wrapperFinder2,
      matching: find.byType(InkWell),
    );
    final inkWellRect2 = tester.getRect(inkWellFinder2);
    final center2 = inkWellRect2.center;

    await tester.tapAt(center2);
    await tester.pumpAndSettle();
    expect(find.byType(SensorDetailSheet), findsNothing, reason: 'VibrationMarker did not block tap');
  });

  // N10b: Q outside AbsorbPointer but inside NTC4 touch area opens NTC4
  testWidgets('N10b: tap outside absorb pointer opens NTC4', (tester) async {
    await tester.pumpWidget(buildTestWidget(
      vibrationOverride: const Offset(0.60, 0.55),
    ));
    await tester.pumpAndSettle();

    final wrapperFinder = find.byKey(const ValueKey('sensor-wrapper-NTC4'));
    final inkWellFinder = find.descendant(
      of: wrapperFinder,
      matching: find.byType(InkWell),
    );
    final inkWellRect = tester.getRect(inkWellFinder);

    final absorbFinder = find.byKey(const ValueKey('vibration-absorb'));
    final absorbRect = tester.getRect(absorbFinder);

    expect(absorbRect.size, const Size(48, 48));

    final qPoint = Offset(inkWellRect.left + 2, inkWellRect.top + 2);

    expect(inkWellRect.contains(qPoint), isTrue);
    expect(absorbRect.contains(qPoint), isFalse);

    await tester.tapAt(qPoint);
    await tester.pumpAndSettle();

    expect(find.byType(SensorDetailSheet), findsOneWidget);
  });

  // اختبار جديد: بيانات Firebase lowercase تظهر القراءات الصحيحة
  testWidgets('lowercase firebase keys (ntc1) show correct readings', (tester) async {
    mockController.setStatus(LiveMonitorStatus.connected);
    mockController.setData(LiveSockData(
      sensors: {
        'ntc1': const SensorReading(valid: true, temperature: 32.5, difference: 0.0),
        'ntc2': const SensorReading(valid: true, temperature: 31.0, difference: 0.0),
        'ntc3': const SensorReading(valid: true, temperature: 31.5, difference: 0.0),
        'ntc4': const SensorReading(valid: true, temperature: 33.0, difference: 0.0),
        'ntc5': const SensorReading(valid: true, temperature: 31.2, difference: 0.0),
        'ntc6': const SensorReading(valid: true, temperature: 31.8, difference: 0.0),
      },
      alertActive: false,
      anyCandidatePending: false,
      calibrated: true,
      motorState: false,
      systemEnabled: true,
      uptimeMs: 120000,
    ));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // يجب أن تظهر 32.5°C على NTC1 (وليس '--')
    expect(find.text('32.5 °C'), findsOneWidget);
    // يجب أن تظهر 33.0°C على NTC4
    expect(find.text('33.0 °C'), findsOneWidget);
  });
}