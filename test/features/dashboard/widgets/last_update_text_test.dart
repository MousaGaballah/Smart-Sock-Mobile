import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/features/dashboard/widgets/last_update_text.dart';
import 'package:smart_thermal_sock_app/state/live_monitor_controller.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  // استبدال الـ widget بـ SizedBox.shrink() لضمان استدعاء dispose()
  // وإلغاء Timer.periodic، وعدم ترك مؤقتات معلقة بين الاختبارات.
  Future<void> tearDownWidget(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  // 1. connected + lastUpdateAt != null → "Live • updated Xs ago"
  testWidgets('connected with lastUpdateAt shows Live • updated Xs ago',
      (tester) async {
    final fixedNow = DateTime(2026, 11, 26, 14, 30, 10);
    await tester.pumpWidget(wrap(
      LastUpdateText(
        lastUpdateAt: fixedNow.subtract(const Duration(seconds: 5)),
        status: LiveMonitorStatus.connected,
        clock: () => fixedNow,
      ),
    ));
    await tester.pump();

    expect(find.textContaining('Live • updated'), findsOneWidget);
    expect(find.textContaining('5s ago'), findsOneWidget);

    await tearDownWidget(tester);
  });

  // 2. error + lastUpdateAt != null → "Connection error • last successful: HH:mm:ss"
  testWidgets('error with lastUpdateAt shows last successful HH:mm:ss',
      (tester) async {
    await tester.pumpWidget(wrap(
      LastUpdateText(
        lastUpdateAt: DateTime(2026, 11, 26, 14, 30, 15),
        status: LiveMonitorStatus.error,
      ),
    ));
    await tester.pump();

    expect(find.textContaining('Connection error'), findsOneWidget);
    expect(find.textContaining('14:30:15'), findsOneWidget);

    await tearDownWidget(tester);
  });

  // 3. permissionDenied + lastUpdateAt != null → "Permission denied • last successful: HH:mm:ss"
  testWidgets('permissionDenied with lastUpdateAt shows last successful HH:mm:ss',
      (tester) async {
    await tester.pumpWidget(wrap(
      LastUpdateText(
        lastUpdateAt: DateTime(2026, 11, 26, 14, 30, 15),
        status: LiveMonitorStatus.permissionDenied,
      ),
    ));
    await tester.pump();

    expect(find.textContaining('Permission denied'), findsOneWidget);
    expect(find.textContaining('14:30:15'), findsOneWidget);

    await tearDownWidget(tester);
  });

  // 4. loading + lastUpdateAt == null → "Connecting..."
  testWidgets('loading without lastUpdateAt shows Connecting...',
      (tester) async {
    await tester.pumpWidget(wrap(
      const LastUpdateText(
        lastUpdateAt: null,
        status: LiveMonitorStatus.loading,
      ),
    ));
    await tester.pump();

    expect(find.text('Connecting...'), findsOneWidget);

    await tearDownWidget(tester);
  });

  // 5. noData + lastUpdateAt != null → "No data • last successful: HH:mm:ss"
  testWidgets('noData with lastUpdateAt shows last successful HH:mm:ss',
      (tester) async {
    await tester.pumpWidget(wrap(
      LastUpdateText(
        lastUpdateAt: DateTime(2026, 11, 26, 14, 30, 15),
        status: LiveMonitorStatus.noData,
      ),
    ));
    await tester.pump();

    expect(find.textContaining('No data'), findsOneWidget);
    expect(find.textContaining('14:30:15'), findsOneWidget);

    await tearDownWidget(tester);
  });

  // 6. initial → "Not connected"
  testWidgets('initial state shows Not connected', (tester) async {
    await tester.pumpWidget(wrap(
      const LastUpdateText(
        lastUpdateAt: null,
        status: LiveMonitorStatus.initial,
      ),
    ));
    await tester.pump();

    expect(find.text('Not connected'), findsOneWidget);

    await tearDownWidget(tester);
  });

  // 7. status == null (توافق خلفي) + lastUpdateAt != null → "Last update: Xs ago"
  testWidgets('null status preserves backward-compatible behavior',
      (tester) async {
    final fixedNow = DateTime(2026, 11, 26, 14, 30, 10);
    await tester.pumpWidget(wrap(
      LastUpdateText(
        lastUpdateAt: fixedNow.subtract(const Duration(seconds: 5)),
        clock: () => fixedNow,
      ),
    ));
    await tester.pump();

    expect(find.textContaining('Last update:'), findsOneWidget);
    expect(find.textContaining('5s ago'), findsOneWidget);

    await tearDownWidget(tester);
  });

  // 8. Timer حتمي: النص ينتقل من "5s ago" إلى "6s ago"
  // - نستخدم clock محقون (fixedNow) لضمان الحتمية.
  // - نقدم fixedNow ثانية واحدة يدويًا.
  // - tester.pump(Duration(seconds: 1)) يشغّل Timer.periodic (FakeAsync).
  // - لا نستخدم DateTime.now() في تحديد النتيجة المتوقعة.
  testWidgets('timer deterministically advances from 5s ago to 6s ago',
      (tester) async {
    var fixedNow = DateTime(2026, 11, 26, 14, 30, 10);
    await tester.pumpWidget(wrap(
      LastUpdateText(
        lastUpdateAt: fixedNow.subtract(const Duration(seconds: 5)),
        status: LiveMonitorStatus.connected,
        clock: () => fixedNow,
      ),
    ));
    await tester.pump();

    final initialText = tester.widget<Text>(find.byType(Text)).data;
    expect(initialText, isNotNull);
    expect(initialText, contains('5s ago'));

    // نقدم clock ثانية واحدة يدويًا (حتمي)
    fixedNow = fixedNow.add(const Duration(seconds: 1));
    // نقدم FakeAsync ثانية واحدة (يشغّل Timer.periodic)
    await tester.pump(const Duration(seconds: 1));

    final updatedText = tester.widget<Text>(find.byType(Text)).data;
    expect(updatedText, isNotNull);
    expect(updatedText, contains('6s ago'));

    await tearDownWidget(tester);
  });
}