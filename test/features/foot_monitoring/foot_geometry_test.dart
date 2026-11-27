import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_thermal_sock_app/features/foot_monitoring/widgets/foot_painter.dart';

void main() {
  // ─── 1. Bézier solve x(t) = x_target, then y(t) ────────────────────
  //
  // القيم المرجعية محسوبة بدقة ≥ 1e-10 من نقاط التحكم في FootGeometry:
  //   p0=(0.42, 0.145), p1=(0.58, 0.15), p2=(0.76, 0.18), p3=(0.82, 0.28)
  //
  // List of (xTarget, tRef, yRef) بدل const Map<double, ...> لأن Dart
  // يمنع استخدام double كمفتاح في const Map.
  test('bezier point at x matches numeric solution (tolerance 1e-6)', () {
    const reference = <(double, double, double)>[
      (0.550, 0.2674718006, 0.1552387503),
      (0.645, 0.4715363188, 0.1734670325),
      (0.720, 0.6528886631, 0.1992867208),
      (0.785, 0.8486646178, 0.2392529215),
    ];

    for (final (xTarget, tRef, yRef) in reference) {
      expect((FootGeometry.bezierX(tRef) - xTarget).abs(), lessThan(1e-6),
          reason: 'reference tRef=$tRef inconsistent with bezierX '
              '(diff ${(FootGeometry.bezierX(tRef) - xTarget).abs()})');
      expect((FootGeometry.bezierY(tRef) - yRef).abs(), lessThan(1e-6),
          reason: 'reference yRef=$yRef inconsistent with bezierY '
              '(diff ${(FootGeometry.bezierY(tRef) - yRef).abs()})');

      final tSolved = FootGeometry.solveTForX(xTarget);
      expect((tSolved - tRef).abs(), lessThan(1e-6),
          reason: 'solveTForX($xTarget)=$tSolved should match $tRef '
              '(diff ${(tSolved - tRef).abs()})');

      final ySolved = FootGeometry.bezierY(tSolved);
      expect((ySolved - yRef).abs(), lessThan(1e-6),
          reason: 'bezierY(solveTForX($xTarget))=$ySolved should match '
              '$yRef (diff ${(ySolved - yRef).abs()})');

      expect((FootGeometry.bezierX(tSolved) - xTarget).abs(), lessThan(1e-6),
          reason: 'bezierX(solveTForX($xTarget)) should equal $xTarget '
              '(diff ${(FootGeometry.bezierX(tSolved) - xTarget).abs()})');
    }
  });

  // ─── 2. Each toe ellipse contains the body point at its cx ─────────
  test('each toe ellipse contains the body curve point at its cx', () {
    for (var i = 0; i < FootGeometry.toeSpecs.length; i++) {
      final (cx, cy, rx, ry) = FootGeometry.toeSpecs[i];
      final px = cx;
      final py = FootGeometry.bodyTopAt(cx);

      final inside = math.pow((px - cx) / rx, 2) +
          math.pow((py - cy) / ry, 2);

      expect(inside, lessThanOrEqualTo(1.0),
          reason: 'toe #$i (cx=$cx, cy=$cy, rx=$rx, ry=$ry): '
              'body point ($px, $py) is outside ellipse '
              '(inside metric: $inside)');

      expect(cy - ry, greaterThanOrEqualTo(0.0),
          reason: 'toe #$i: cy - ry = ${cy - ry} < 0');
    }
  });

  // ─── 3. Structural sanity ──────────────────────────────────────────
  test('toeSpecs has exactly five entries', () {
    expect(FootGeometry.toeSpecs.length, 5);
  });

  // ─── 4. bodyTopAt monotonic over toe cx range ──────────────────────
  test('bodyTopAt increases monotonically across toe cx range', () {
    double? prev;
    for (final (cx, _, _, _) in FootGeometry.toeSpecs) {
      final y = FootGeometry.bodyTopAt(cx);
      if (prev != null) {
        expect(y, greaterThanOrEqualTo(prev - 1e-9),
            reason: 'bodyTopAt($cx)=$y should be >= previous $prev');
      }
      prev = y;
    }
  });
}