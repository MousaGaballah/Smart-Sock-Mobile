import 'package:flutter/material.dart';

/// علامة بصرية فقط لموقع الموتور (Vibration Motor).
/// لا تحتوي على أي تفاعل، ولا تتصل بأي هاردوير.
class VibrationMarker extends StatelessWidget {
  const VibrationMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('vibration-marker'),
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFFE53935), // أحمر صريح
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 2.0,
        ),
      ),
    );
  }
}