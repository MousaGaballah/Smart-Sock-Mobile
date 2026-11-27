import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// تعريف هندسي لرسم القدم — مصدر وحيد للحسابات الهندسية.
/// يستخدمه FootPainter للرسم، ويستخدمه foot_geometry_test.dart للتحقق.
class FootGeometry {
  FootGeometry._();

  /// نقاط الجزء الثاني من منحنى الجسم العلوي (cubicTo).
  /// نقطة بداية هذا الجزء هي p0، وهي أيضًا نقطة نهاية الجزء الأول.
  static const Offset p0 = Offset(0.42, 0.145);
  static const Offset p1 = Offset(0.58, 0.15);
  static const Offset p2 = Offset(0.76, 0.18);
  static const Offset p3 = Offset(0.82, 0.28);

  /// إحداثيات الأصابع: (cx, cy, rx, ry) بنسب من عرض/ارتفاع الرسم.
  static const List<(double, double, double, double)> toeSpecs = [
    (0.42, 0.085, 0.10, 0.085), // big
    (0.55, 0.085, 0.065, 0.085), // 2nd
    (0.645, 0.100, 0.060, 0.080), // 3rd
    (0.720, 0.115, 0.055, 0.090), // 4th
    (0.785, 0.135, 0.050, 0.110), // pinky
  ];

  static double bezierX(double t) {
    final mt = 1 - t;
    return mt * mt * mt * p0.dx +
        3 * mt * mt * t * p1.dx +
        3 * mt * t * t * p2.dx +
        t * t * t * p3.dx;
  }

  static double bezierY(double t) {
    final mt = 1 - t;
    return mt * mt * mt * p0.dy +
        3 * mt * mt * t * p1.dy +
        3 * mt * t * t * p2.dy +
        t * t * t * p3.dy;
  }

  /// حل عددي لـ x(t) = xTarget (نيوتن-رافسون، دقة ~1e-9).
  static double solveTForX(double xTarget) {
    double t = 0.5;
    for (int i = 0; i < 50; i++) {
      final fx = bezierX(t) - xTarget;
      if (fx.abs() < 1e-9) break;
      final mt = 1 - t;
      final dx = 3 * mt * mt * (p1.dx - p0.dx) +
          6 * mt * t * (p2.dx - p1.dx) +
          3 * t * t * (p3.dx - p2.dx);
      if (dx.abs() < 1e-12) break;
      t = (t - fx / dx).clamp(0.0, 1.0).toDouble();
    }
    return t;
  }

  /// y عند xTarget على منحنى الجسم.
  static double bodyTopAt(double xTarget) {
    final t = solveTForX(xTarget);
    return bezierY(t);
  }

  /// Path الجسم — يستخدم p0..p3 مباشرة لنقطة نهاية الجزء الأول
  /// ونقاط الجزء الثاني.
  static Path bodyPath(Size size) {
    final w = size.width;
    final h = size.height;
    double x(double nx) => nx * w;
    double y(double ny) => ny * h;

    return Path()
      ..moveTo(x(0.16), y(0.26))
      ..cubicTo(x(0.14), y(0.16), x(0.28), y(0.13), x(p0.dx), y(p0.dy))
      ..cubicTo(
          x(p1.dx), y(p1.dy), x(p2.dx), y(p2.dy), x(p3.dx), y(p3.dy))
      ..cubicTo(x(0.88), y(0.38), x(0.86), y(0.52), x(0.80), y(0.64))
      ..cubicTo(x(0.74), y(0.76), x(0.70), y(0.84), x(0.60), y(0.92))
      ..cubicTo(x(0.50), y(0.98), x(0.38), y(0.98), x(0.30), y(0.92))
      ..cubicTo(x(0.22), y(0.84), x(0.16), y(0.76), x(0.14), y(0.64))
      ..cubicTo(x(0.10), y(0.52), x(0.12), y(0.38), x(0.16), y(0.26))
      ..close();
  }
}

/// رسم توضيحي لقدم يمنى من الأسفل (plantar).
/// الأصابع أعلى، الكعب أسفل، الإصبع الكبير على يسار الرسم (medial).
class FootPainter extends CustomPainter {
  const FootPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    double x(double nx) => nx * w;
    double y(double ny) => ny * h;

    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.navy.withValues(alpha: 0.06);

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = AppColors.navy.withValues(alpha: 0.55);

    final body = FootGeometry.bodyPath(size);

    Path combined = body;
    for (final (cx, cy, rx, ry) in FootGeometry.toeSpecs) {
      final toe = Path()
        ..addOval(Rect.fromCenter(
          center: Offset(x(cx), y(cy)),
          width: rx * 2 * w,
          height: ry * 2 * h,
        ));
      combined = Path.combine(PathOperation.union, combined, toe);
    }

    final arch = Path()
      ..moveTo(x(0.28), y(0.50))
      ..cubicTo(x(0.32), y(0.42), x(0.40), y(0.44), x(0.42), y(0.54))
      ..cubicTo(x(0.44), y(0.66), x(0.38), y(0.74), x(0.30), y(0.70))
      ..cubicTo(x(0.24), y(0.66), x(0.22), y(0.58), x(0.28), y(0.50))
      ..close();

    canvas.drawPath(combined, fill);
    canvas.drawPath(combined, outline);
    canvas.drawPath(arch, outline);
  }

  @override
  bool shouldRepaint(covariant FootPainter oldDelegate) => false;
}