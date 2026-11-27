import 'package:flutter/material.dart';

import '../../core/constants/sensor_definitions.dart';
import '../../core/theme/app_colors.dart';
import '../../models/live_sock_data.dart';
import '../../models/sensor_reading.dart';
import '../../state/live_monitor_controller.dart';
import '../../state/live_monitor_scope.dart';
import '../../widgets/data_status_banner.dart';
import 'widgets/last_update_text.dart';
import 'widgets/sensor_tile.dart';
import 'widgets/status_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LiveMonitorScope.of(context);
    final status = controller.status;
    final data = controller.lastData;
    final isConnected = status == LiveMonitorStatus.connected;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const DataStatusBanner(),
          _statusGrid(data, isConnected),
          const _SectionHeader(title: 'Sensors'),
          ..._sensorList(data, status),
          const SizedBox(height: 16),
          LastUpdateText(lastUpdateAt: controller.lastUpdateAt),
        ],
      ),
    );
  }

  Widget _statusGrid(LiveSockData? data, bool isConnected) {
    final systemEnabled = isConnected ? data?.systemEnabled : null;
    final calibrated = isConnected ? data?.calibrated : null;
    final alertActive = isConnected ? data?.alertActive : null;
    final motorState = isConnected ? data?.motorState : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: StatusCard(
                  icon: Icons.power_settings_new,
                  title: 'System',
                  value: systemEnabled == null
                      ? 'Unknown'
                      : (systemEnabled ? 'Enabled' : 'Disabled'),
                  valueColor: systemEnabled == null
                      ? AppColors.unavailable
                      : (systemEnabled ? AppColors.normal : AppColors.offline),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatusCard(
                  icon: Icons.tune,
                  title: 'Calibrated',
                  value: calibrated == null
                      ? '--'
                      : (calibrated ? 'Yes' : 'No'),
                  valueColor: calibrated == null
                      ? AppColors.unavailable
                      : (calibrated ? AppColors.normal : AppColors.warning),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatusCard(
                  icon: Icons.warning_amber_rounded,
                  title: 'Alert',
                  value: alertActive == null
                      ? '--'
                      : (alertActive ? 'Active' : 'None'),
                  valueColor: alertActive == null
                      ? AppColors.unavailable
                      : (alertActive ? AppColors.alert : AppColors.normal),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatusCard(
                  icon: Icons.settings_input_component,
                  title: 'Motor',
                  value: motorState == null
                      ? '--'
                      : (motorState ? 'On' : 'Off'),
                  valueColor: motorState == null
                      ? AppColors.unavailable
                      : (motorState ? AppColors.teal : AppColors.offline),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _sensorList(LiveSockData? data, LiveMonitorStatus status) {
    return sensorDefinitions.map((def) {
      final reading =
          data?.sensorFor(def.firebaseKey) ?? SensorReading.invalid();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: SensorTile(
          definition: def,
          reading: reading,
          status: status,
        ),
      );
    }).toList();
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
    );
  }
}