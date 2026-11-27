import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../state/live_monitor_controller.dart';
import '../state/live_monitor_scope.dart';

/// شريط علوي يعرض حالة LiveMonitorController.
/// يستخدم LiveMonitorScope.of(context) للتحديث التلقائي.
class DataStatusBanner extends StatelessWidget {
  const DataStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LiveMonitorScope.of(context);
    final status = controller.status;

    final (color, icon, text) = _resolve(controller, status);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          if (status == LiveMonitorStatus.loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            )
          else
            Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  (Color, IconData, String) _resolve(
    LiveMonitorController controller,
    LiveMonitorStatus status,
  ) {
    switch (status) {
      case LiveMonitorStatus.initial:
        return (AppColors.offline, Icons.wifi_off, 'Not connected');
      case LiveMonitorStatus.loading:
        return (AppColors.textSecondary, Icons.sync, 'Connecting to device...');
      case LiveMonitorStatus.connected:
        final seconds = controller.lastUpdateAt == null
            ? 0
            : DateTime.now().difference(controller.lastUpdateAt!).inSeconds;
        return (
          AppColors.normal,
          Icons.check_circle,
          'Live • updated ${seconds}s ago',
        );
      case LiveMonitorStatus.noData:
        return (
          AppColors.warning,
          Icons.info_outline,
          'No data. Ensure ESP32 is running.',
        );
      case LiveMonitorStatus.permissionDenied:
        return (
          AppColors.alert,
          Icons.lock,
          'Permission denied. Unable to read device data.',
        );
      case LiveMonitorStatus.error:
        return (
          AppColors.alert,
          Icons.error_outline,
          'Connection error. Check your network.',
        );
    }
  }
}