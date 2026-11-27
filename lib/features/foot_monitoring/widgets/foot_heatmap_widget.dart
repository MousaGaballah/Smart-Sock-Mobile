import 'package:flutter/material.dart';

import '../../../core/constants/sensor_definitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/live_sock_data.dart';
import '../../../models/sensor_reading.dart';
import '../../../state/live_monitor_controller.dart';
import '../../../state/live_monitor_scope.dart';
import '../foot_marker_layout.dart';
import 'sensor_detail_sheet.dart';
import 'sensor_marker.dart';
import 'vibration_marker.dart';

class FootHeatmapWidget extends StatelessWidget {
  // معاملات اختبار فقط (افتراضياً null)
  final Map<String, Offset>? markerOverrides;
  final Offset? vibrationOverride;

  const FootHeatmapWidget({
    super.key,
    this.markerOverrides,
    this.vibrationOverride,
  });

  @override
  Widget build(BuildContext context) {
    final liveMonitor = LiveMonitorScope.of(context);
    final status = liveMonitor.status;
    final lastData = liveMonitor.lastData;
    final lastUpdateAt = liveMonitor.lastUpdateAt;

    final effectivePositions = {
      ...kSensorMarkerPositions,
      ...?markerOverrides,
    };

    final effectiveVibration = vibrationOverride ?? kVibrationMarkerPosition;

    final showTemperature = status == LiveMonitorStatus.connected;

    return AspectRatio(
      aspectRatio: kFootImageWidth / kFootImageHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final imageRect = computeImageRect(
            Size(kFootImageWidth, kFootImageHeight),
            constraints.biggest,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/foot_plantar.png',
                fit: BoxFit.contain,
              ),
              ..._buildSensorMarkers(
                context,
                effectivePositions,
                imageRect,
                lastData,
                showTemperature,
                status,
                lastUpdateAt,
              ),
              _buildVibrationMarker(effectiveVibration, imageRect),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildSensorMarkers(
    BuildContext context,
    Map<String, Offset> positions,
    Rect imageRect,
    LiveSockData? lastData,
    bool showTemperature,
    LiveMonitorStatus status,
    DateTime? lastUpdateAt,
  ) {
    return positions.entries.map((entry) {
      final id = entry.key;
      final normalized = entry.value;
      final cx = imageRect.left + normalized.dx * imageRect.width;
      final cy = imageRect.top + normalized.dy * imageRect.height;

      // نقل تعريف sensorDef قبل استخدام reading (لإصلاح bug firebaseKey)
      final sensorDef = sensorDefinitions.firstWhere(
        (s) => s.id == id,
        orElse: () => sensorDefinitions.first,
      );

      // استخدام firebaseKey بدلاً من id (إصلاح bug firebaseKey)
      final reading = lastData?.sensorFor(sensorDef.firebaseKey);
      final isValid = showTemperature && reading != null && reading.valid;
      final valueText = isValid ? reading.displayTemperature : '--';

      final color = isValid ? AppColors.normal : AppColors.unavailable;

      return Positioned(
        left: cx - 28, // نصف عرض SensorMarker (56/2)
        top: cy - 16, // نصف قطر الدائرة (32/2)
        width: 56,
        height: 54,
        child: KeyedSubtree(
          key: ValueKey('sensor-wrapper-$id'),
          child: SensorMarker(
            id: id,
            valueText: valueText,
            color: color,
            onTap: () => _openDetailSheet(
              context,
              id,
              sensorDef,
              status,
              reading,
              lastUpdateAt,
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildVibrationMarker(Offset normalized, Rect imageRect) {
    final cx = imageRect.left + normalized.dx * imageRect.width;
    final cy = imageRect.top + normalized.dy * imageRect.height;

    return Positioned(
      left: cx - 24, // نصف 48
      top: cy - 24,
      width: 48,
      height: 48,
      child: AbsorbPointer(
        key: const ValueKey('vibration-absorb'),
        absorbing: true,
        child: const Center(
          child: VibrationMarker(),
        ),
      ),
    );
  }

  void _openDetailSheet(
    BuildContext context,
    String id,
    SensorDefinition sensorDef,
    LiveMonitorStatus status,
    SensorReading? reading,
    DateTime? lastUpdateAt,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SensorDetailSheet(
        sensorId: id,
        sensorName: sensorDef.label,
        sensorLocation: sensorDef.location,
        status: status,
        reading: reading,
        lastUpdateAt: lastUpdateAt,
      ),
    );
  }
}