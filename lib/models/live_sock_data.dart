import 'sensor_reading.dart';

/// حالة الجهاز الكاملة من /sock/live.
///
/// الحقول غير المعروفة تُتجاهل. المستشعرات غير الموجودة تُعامل كغير صالحة.
class LiveSockData {
  final bool systemEnabled;
  final bool calibrated;
  final bool alertActive;
  final bool anyCandidatePending;
  final bool motorState;
  final int? uptimeMs;
  final Map<String, SensorReading> sensors;

  const LiveSockData({
    required this.systemEnabled,
    required this.calibrated,
    required this.alertActive,
    required this.anyCandidatePending,
    required this.motorState,
    this.uptimeMs,
    required this.sensors,
  });

  /// خريطة فارغة عند عدم توفر أي بيانات.
  factory LiveSockData.empty() => const LiveSockData(
        systemEnabled: false,
        calibrated: false,
        alertActive: false,
        anyCandidatePending: false,
        motorState: false,
        uptimeMs: null,
        sensors: <String, SensorReading>{},
      );

  /// يعيد قراءة مستشعر معين أو invalid() إذا لم يكن موجودًا.
  SensorReading sensorFor(String firebaseKey) =>
      sensors[firebaseKey] ?? SensorReading.invalid();

  /// ينشئ من خريطة Firebase. يعيد empty() إذا كانت الخريطة غير صالحة.
  factory LiveSockData.fromMap(Object? raw) {
    if (raw is! Map) {
      return LiveSockData.empty();
    }

    final map = Map<Object?, Object?>.from(raw);

    final sensorsRaw = map['sensors'];
    final sensors = <String, SensorReading>{};

    if (sensorsRaw is Map) {
      final sensorsMap = Map<Object?, Object?>.from(sensorsRaw);
      for (final entry in sensorsMap.entries) {
        final key = entry.key;
        if (key is String) {
          sensors[key] = SensorReading.fromMap(entry.value);
        }
      }
    }

    return LiveSockData(
      systemEnabled: _asBool(map['systemEnabled']),
      calibrated: _asBool(map['calibrated']),
      alertActive: _asBool(map['alertActive']),
      anyCandidatePending: _asBool(map['anyCandidatePending']),
      motorState: _asBool(map['motorState']),
      uptimeMs: _asIntOrNull(map['uptime_ms']),
      sensors: sensors,
    );
  }

  static bool _asBool(Object? value) => value is bool ? value : false;

  /// يحوّل قيمة إلى int بأمان.
  ///
  /// - [int] → كما هو.
  /// - [double] → فقط إذا كانت finite وتمثل عددًا صحيحًا بالضبط (مثل 123456.0).
  /// - أي شيء آخر (بما فيها 123456.7، NaN، Infinity) → null.
  static int? _asIntOrNull(Object? value) {
    if (value is int) return value;
    if (value is double) {
      if (!value.isFinite) return null;
      if (value != value.truncateToDouble()) return null;
      return value.toInt();
    }
    if (value is num) {
      // num قد يكون int أو double؛ نتعامل معه بنفس القواعد.
      final d = value.toDouble();
      if (!d.isFinite) return null;
      if (d != d.truncateToDouble()) return null;
      return d.toInt();
    }
    return null;
  }

  @override
  String toString() =>
      'LiveSockData(systemEnabled: $systemEnabled, calibrated: $calibrated, '
      'alertActive: $alertActive, anyCandidatePending: $anyCandidatePending, '
      'motorState: $motorState, uptimeMs: $uptimeMs, sensors: $sensors)';
}