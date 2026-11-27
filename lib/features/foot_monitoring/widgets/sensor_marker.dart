import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// علامة تفاعلية لحساس واحد.
/// - الدائرة في أعلى المستطيل، مركزها عند (width/2, circleRadius).
/// - نص الحرارة أسفلها.
/// - الأبعاد ثابتة معلنة.
/// - `circleKey` يُستخدم لاختبار موضع مركز الدائرة مباشرةً.
class SensorMarker extends StatelessWidget {
  static const double width = 56;
  static const double circleDiameter = 32;
  static const double circleRadius = circleDiameter / 2; // 16
  static const double gap = 2;
  static const double height = circleDiameter + gap + 20; // 54

  final String id;
  final String valueText;
  final Color color;
  final VoidCallback onTap;
  final Key? circleKey;

  const SensorMarker({
    super.key,
    required this.id,
    required this.valueText,
    required this.color,
    required this.onTap,
    this.circleKey,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(circleRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: circleKey,
              width: circleDiameter,
              height: circleDiameter,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1.6),
              ),
              child: Text(
                id,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: gap),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.unavailable.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                valueText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}