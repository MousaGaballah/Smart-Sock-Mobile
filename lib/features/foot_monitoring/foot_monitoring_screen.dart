import 'package:flutter/material.dart';

import '../../state/live_monitor_scope.dart';
import '../../widgets/data_status_banner.dart';
import '../dashboard/widgets/last_update_text.dart';
import 'widgets/foot_heatmap_widget.dart';

/// شاشة مراقبة القدم — body-only داخل MainShell (بدون Scaffold/AppBar).
class FootMonitoringScreen extends StatelessWidget {
  const FootMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LiveMonitorScope.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Column(
          children: [
            const DataStatusBanner(),
            const SizedBox(height: 4),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: FootHeatmapWidget(),
              ),
            ),
            const SizedBox(height: 4),
            LastUpdateText(
              lastUpdateAt: controller.lastUpdateAt,
              status: controller.status,
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}