import 'package:flutter/material.dart';

import '../../../core/constants/sensor_definitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/sensor_reading.dart';
import '../../../state/live_monitor_controller.dart';

/// بطاقة مستشعر واحد.
class SensorTile extends StatelessWidget {
  final SensorDefinition definition;
  final SensorReading reading;
  final LiveMonitorStatus status;

  const SensorTile({
    super.key,
    required this.definition,
    required this.reading,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isConnected = status == LiveMonitorStatus.connected;
    final isLoading = status == LiveMonitorStatus.loading;
    final isValid = isConnected && reading.valid;

    final temperatureText = isValid
        ? '${reading.temperature?.toStringAsFixed(1) ?? '--'} °C'
        : (isLoading ? '...' : '--');

    final differenceText = isValid
        ? '${reading.difference?.toStringAsFixed(1) ?? '--'} °C'
        : (isLoading ? '...' : '--');

    final (statusLabel, statusColor, statusBg) = _statusChip(
      isConnected: isConnected,
      isValid: isValid,
      isLoading: isLoading,
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surface),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                definition.id,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  definition.location,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _metric(
                  label: 'Temperature',
                  value: temperatureText,
                  valueColor: isValid ? AppColors.normal : AppColors.unavailable,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _metric(
                  label: 'Difference',
                  value: differenceText,
                  valueColor:
                      isValid ? AppColors.textPrimary : AppColors.unavailable,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: valueColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  (String, Color, Color) _statusChip({
    required bool isConnected,
    required bool isValid,
    required bool isLoading,
  }) {
    if (isLoading) {
      return ('Loading', AppColors.textSecondary, AppColors.surface);
    }
    if (!isConnected) {
      return ('No data', AppColors.unavailable, AppColors.surface);
    }
    if (isValid) {
      return (
        'Valid',
        AppColors.normal,
        AppColors.normal.withValues(alpha: 0.10),
      );
    }
    return (
      'Unavailable',
      AppColors.unavailable,
      AppColors.surface,
    );
  }
}