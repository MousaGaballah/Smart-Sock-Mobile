import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/repositories/sock_repository.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_controller.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_scope.dart';

void main() {
  /// ينشئ controller جديد مع repository محقون وبث فارغ (لا يستخدم في هذه الاختبارات).
  LiveMonitorController makeController() {
    final repository = SockRepository(
      rawStreamFactory: () => const Stream<Object?>.empty(),
    );
    return LiveMonitorController(repository: repository);
  }

  group('LiveMonitorScope', () {
    testWidgets('of() returns the controller', (tester) async {
      final controller = makeController();
      addTearDown(controller.dispose);

      late LiveMonitorController retrieved;
      await tester.pumpWidget(
        LiveMonitorScope(
          controller: controller,
          child: Builder(
            builder: (context) {
              retrieved = LiveMonitorScope.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(identical(retrieved, controller), true);
    });

    testWidgets('maybeOf() returns null when absent', (tester) async {
      LiveMonitorController? retrieved;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            retrieved = LiveMonitorScope.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      );

      expect(retrieved, isNull);
    });

    testWidgets('widget rebuilds when controller notifies', (tester) async {
      final controller = makeController();
      addTearDown(controller.dispose);

      var buildCount = 0;

      await tester.pumpWidget(
        LiveMonitorScope(
          controller: controller,
          child: Builder(
            builder: (context) {
              LiveMonitorScope.of(context);
              buildCount++;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(buildCount, 1);

      // نُطلق notifyListeners مباشرة (بدون stream).
      // LiveMonitorController لا يوفر notifyListeners عامًا، لذا نستخدم
      // start()/stop() لتغيير الحالة وإطلاق الإشعار.
      controller.start();
      await tester.pump();

      expect(buildCount, 2);

      controller.stop();
      await tester.pump();

      expect(buildCount, 3);
    });

    testWidgets('replacing controller updates of() to the new controller',
        (tester) async {
      final controllerA = makeController();
      final controllerB = makeController();
      addTearDown(controllerA.dispose);
      addTearDown(controllerB.dispose);

      LiveMonitorController? current;

      Widget buildScope(LiveMonitorController c) {
        return LiveMonitorScope(
          controller: c,
          child: Builder(
            builder: (context) {
              current = LiveMonitorScope.of(context);
              return const SizedBox.shrink();
            },
          ),
        );
      }

      await tester.pumpWidget(buildScope(controllerA));
      expect(identical(current, controllerA), true);

      await tester.pumpWidget(buildScope(controllerB));
      expect(identical(current, controllerB), true);
      expect(identical(current, controllerA), false);
    });
  });
}