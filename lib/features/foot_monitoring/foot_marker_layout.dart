import 'package:flutter/material.dart';

/// أبعاد الصورة الأصلية (يجب أن تطابق assets/images/foot_plantar.png)
const double kFootImageWidth = 1024.0;
const double kFootImageHeight = 1536.0;

/// إحداثيات الحساسات النسبية (nx, ny) حيث nx, ny ∈ [0, 1]
/// المفاتيح هي SensorDefinition.id (String)
const Map<String, Offset> kSensorMarkerPositions = {
  'NTC1': Offset(0.50, 0.86), // Heel
  'NTC2': Offset(0.72, 0.08), // Big Toe
  'NTC3': Offset(0.72, 0.25), // Forefoot
  'NTC4': Offset(0.60, 0.55), // Inner Midfoot
  'NTC5': Offset(0.36, 0.55), // Outer Midfoot
  'NTC6': Offset(0.34, 0.28), // Metatarsal
};

/// إحداثيات الموتور النسبية
const Offset kVibrationMarkerPosition = Offset(0.65, 0.44);

/// حساب مستطيل الصورة الفعلي بعد تطبيق BoxFit.contain
Rect computeImageRect(Size sourceSize, Size destinationSize) {
  final fitted = applyBoxFit(BoxFit.contain, sourceSize, destinationSize);
  return Alignment.center.inscribe(fitted.destination, Offset.zero & destinationSize);
}