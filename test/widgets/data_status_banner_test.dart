import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/repositories/sock_repository.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_controller.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_scope.dart';
import 'package:smart_thermal_sock_app/widgets/data_status_banner.dart';

void main() {
  late StreamController<Object?> rawController;
  late SockRepository repository;
  late LiveMonitorController controller;

  setUp(() {
    rawController = StreamController<Object?>();
    repository = SockRepository(
      rawStreamFactory: () => rawController.stream,
    );
    controller = LiveMonitorController(repository: repository);
  });

  tearDown(() async {
    controller.dispose();
    if (!rawController.isClosed) {
      unawaited(rawController.close());
    }
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: LiveMonitorScope(
          controller: controller,
          child: child,
        ),
      ),
    );
  }

  testWidgets('initial state shows "Not connected"', (tester) async {
    await tester.pumpWidget(wrap(const DataStatusBanner()));
    expect(find.text('Not connected'), findsOneWidget);
  });

  testWidgets('loading state shows CircularProgressIndicator',
      (tester) async {
    controller.start();
    await tester.pumpWidget(wrap(const DataStatusBanner()));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Connecting to device...'), findsOneWidget);
  });

  testWidgets('connected state shows "Live"', (tester) async {
    controller.start();
    await tester.pumpWidget(wrap(const DataStatusBanner()));
    await tester.pump();

    rawController.add({
      'systemEnabled': true,
      'sensors': {
        'ntc1': {'valid': true, 'temperature': 32.5},
      },
    });
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Live'), findsOneWidget);
  });

  testWidgets('noData state shows "No data"', (tester) async {
    controller.start();
    await tester.pumpWidget(wrap(const DataStatusBanner()));
    await tester.pump();

    rawController.add(null);
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('No data'), findsOneWidget);
  });

  testWidgets('permissionDenied state shows "Permission denied"',
      (tester) async {
    controller.start();
    await tester.pumpWidget(wrap(const DataStatusBanner()));
    await tester.pump();

    rawController.addError(
      FirebaseException(
        plugin: 'firebase_database',
        code: 'permission-denied',
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Permission denied'), findsOneWidget);
  });
}