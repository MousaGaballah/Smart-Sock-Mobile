import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/vibration_marker.dart';

void main() {
  testWidgets('VibrationMarker renders in red', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: VibrationMarker()),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find.byKey(const ValueKey('vibration-marker')),
    );
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFE53935));
    expect(decoration.shape, BoxShape.circle);
  });
}