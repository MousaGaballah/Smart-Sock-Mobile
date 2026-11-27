import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/features/dashboard/widgets/last_update_text.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/foot_monitoring_screen.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/foot_heatmap_widget.dart';
import 'package:smart_thermal_sock_app/models/live_sock_data.dart';
import 'package:smart_thermal_sock_app/repositories/sock_repository.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_controller.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_scope.dart';
import 'package:smart_thermal_sock_app/widgets/data_status_banner.dart';

// Mock Controller بسيط للاختبار
class MockLiveMonitorController extends ChangeNotifier
    implements LiveMonitorController {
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

  Widget buildScreen() {
    return MaterialApp(
      home: Scaffold(
        body: LiveMonitorScope(
          controller: mockController,
          child: const FootMonitoringScreen(),
        ),
      ),
    );
  }

  // 1. يعرض DataStatusBanner
  testWidgets('FootMonitoringScreen displays DataStatusBanner', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.byType(DataStatusBanner), findsOneWidget);
  });

  // 2. يعرض FootHeatmapWidget
  testWidgets('FootMonitoringScreen displays FootHeatmapWidget', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.byType(FootHeatmapWidget), findsOneWidget);
  });

  // 3. يعرض LastUpdateText
  testWidgets('FootMonitoringScreen displays LastUpdateText', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.byType(LastUpdateText), findsOneWidget);
  });

  // 4. لا يعرض Scaffold أو AppBar
  testWidgets('FootMonitoringScreen does not contain Scaffold or AppBar', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    // Scaffold موجود في MaterialApp/Scaffold الخارجي (في buildScreen)،
    // لذا نتحقق من أن FootMonitoringScreen نفسه لا يضيف Scaffold.
    // نستخدم find.descendant للتحقق من عدم وجود Scaffold داخل FootMonitoringScreen.
    final descendants = find.descendant(
      of: find.byType(FootMonitoringScreen),
      matching: find.byType(Scaffold),
    );
    expect(descendants, findsNothing);

    // لا AppBar داخل FootMonitoringScreen
    final appBarDescendants = find.descendant(
      of: find.byType(FootMonitoringScreen),
      matching: find.byType(AppBar),
    );
    expect(appBarDescendants, findsNothing);
  });
}