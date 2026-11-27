/// قراءة مستشعر واحد من ESP32.
///
/// - [valid] هو المصدر الوحيد للحقيقة: إذا كان false، لا تُعتبر
///   [temperature] أو [difference] صالحة حتى لو كانتا موجودتين في JSON.
/// - الحقول غير المعروفة في الخريطة تُتجاهل.
class SensorReading {
  final bool valid;
  final double? temperature;
  final double? difference;

  const SensorReading({
    required this.valid,
    this.temperature,
    this.difference,
  });

  /// قراءة غير صالحة (للاستخدام عندما يكون الحقل مفقودًا أو نوعه خاطئ).
  factory SensorReading.invalid() => const SensorReading(valid: false);

  /// ينشئ قراءة من خريطة Firebase.
  /// يتعامل بأمان مع null، الحقول المفقودة، والأنواع غير المتوقعة.
  factory SensorReading.fromMap(Object? raw) {
    if (raw is! Map) {
      return SensorReading.invalid();
    }

    final map = Map<Object?, Object?>.from(raw);

    final validRaw = map['valid'];
    final valid = validRaw is bool ? validRaw : false;

    final temperature = _toDoubleOrNull(map['temperature']);
    final difference = _toDoubleOrNull(map['difference']);

    if (!valid) {
      // لا نعرض قيمًا غير موثوقة.
      return SensorReading(valid: false);
    }

    return SensorReading(
      valid: true,
      temperature: temperature,
      difference: difference,
    );
  }

  /// يعيد null إذا كانت القيمة ليست رقمًا صالحًا.
  static double? _toDoubleOrNull(Object? value) {
    if (value is double) {
      return value.isFinite ? value : null;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is num) {
      final d = value.toDouble();
      return d.isFinite ? d : null;
    }
    // Firebase قد يعيد String في حالات نادرة، لكننا لا نحوله
    // لأن هذا قد يخفي مشاكل في ESP32.
    return null;
  }

  /// للعرض: "--" إذا كانت القراءة غير صالحة أو الحرارة مفقودة.
  String get displayTemperature {
    if (!valid || temperature == null) return '--';
    return '${temperature!.toStringAsFixed(1)} °C';
  }

  /// للعرض: "--" إذا كانت القراءة غير صالحة أو الفرق مفقود.
  String get displayDifference {
    if (!valid || difference == null) return '--';
    return '${difference!.toStringAsFixed(1)} °C';
  }

  @override
  String toString() =>
      'SensorReading(valid: $valid, temperature: $temperature, difference: $difference)';
}