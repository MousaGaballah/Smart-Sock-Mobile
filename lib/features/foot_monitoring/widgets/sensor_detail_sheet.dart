import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/sensor_reading.dart';
import '../../../state/live_monitor_controller.dart';

/// تفاصيل حساس واحد في BottomSheet.
/// - يستقبل كل شيء كـ parameters (لا Firebase، لا Controller).
/// - لا Timer.
/// - تسمية آخر تحديث: "Last successful update".
class SensorDetailSheet extends StatelessWidget {
  final String sensorId;
  final String sensorName;
  final String sensorLocation;
  final LiveMonitorStatus status;
  final SensorReading? reading;
  final DateTime? lastUpdateAt;

  const SensorDetailSheet({
    super.key,
    required this.sensorId,
    required this.sensorName,
    required this.sensorLocation,
    required this.status,
    required this.reading,
    required this.lastUpdateAt,
  });

  @override
  Widget build(BuildContext context) {
    final statusLabel = _statusLabel();
    final statusColor = _statusColor();
    final hasLive = _hasLiveValue();
    final temperatureText = hasLive ? reading!.displayTemperature : '--';
    final differenceText = hasLive ? reading!.displayDifference : '--';
    final lastSuccessText =
        lastUpdateAt == null ? '--' : _formatTime(lastUpdateAt!);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.unavailable,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sensorId,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sensorName,
                        softWrap: true,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sensorLocation,
                        softWrap: true,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      statusLabel,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _DetailRow(label: 'Temperature', value: temperatureText),
            const SizedBox(height: 8),
            _DetailRow(label: 'Difference', value: differenceText),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Last successful update',
              value: lastSuccessText,
            ),
          ],
        ),
      ),
    );
  }

  bool _hasLiveValue() =>
      status == LiveMonitorStatus.connected &&
      reading != null &&
      reading!.valid;

  String _statusLabel() {
    switch (status) {
      case LiveMonitorStatus.initial:
        return 'Not connected';
      case LiveMonitorStatus.loading:
        return 'Loading';
      case LiveMonitorStatus.connected:
        if (reading == null || !reading!.valid) return 'Unavailable';
        return 'Valid';
      case LiveMonitorStatus.noData:
        return 'No data';
      case LiveMonitorStatus.permissionDenied:
        return 'Permission denied';
      case LiveMonitorStatus.error:
        return 'Error';
    }
  }

  Color _statusColor() {
    switch (status) {
      case LiveMonitorStatus.initial:
        return AppColors.offline;
      case LiveMonitorStatus.loading:
        return AppColors.textSecondary;
      case LiveMonitorStatus.connected:
        if (reading == null || !reading!.valid) return AppColors.warning;
        return AppColors.normal;
      case LiveMonitorStatus.noData:
        return AppColors.warning;
      case LiveMonitorStatus.permissionDenied:
        return AppColors.alert;
      case LiveMonitorStatus.error:
        return AppColors.alert;
    }
  }

  String _formatTime(DateTime t) {
    final local = t.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}