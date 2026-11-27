
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../state/live_monitor_controller.dart';

/// نص آخر تحديث يتحدث تلقائيًا كل ثانية.
class LastUpdateText extends StatefulWidget {
  final DateTime? lastUpdateAt;
  final LiveMonitorStatus? status;

  /// مصدر وقت اختياري للاختبارات الحتمية.
  /// عند عدم تمريره، يستخدم التطبيق DateTime.now().
  final DateTime Function()? clock;

  const LastUpdateText({
    super.key,
    required this.lastUpdateAt,
    this.status,
    this.clock,
  });

  @override
  State<LastUpdateText> createState() => _LastUpdateTextState();
}

class _LastUpdateTextState extends State<LastUpdateText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  DateTime _now() => widget.clock?.call() ?? DateTime.now();

  String _relativeTime(DateTime last) {
    final seconds = _now().difference(last).inSeconds;

    if (seconds < 0) return '--';
    if (seconds < 60) return '${seconds}s ago';

    final minutes = seconds ~/ 60;
    if (minutes < 60) return '${minutes}m ago';

    final hours = minutes ~/ 60;
    return '${hours}h ago';
  }

  String _formatClockTime(DateTime last) {
    final local = last.toLocal();

    String two(int n) => n.toString().padLeft(2, '0');

    return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }

  String _format() {
    final last = widget.lastUpdateAt;
    final status = widget.status;

    // الحفاظ على السلوك الأصلي للـ Dashboard.
    if (status == null) {
      if (last == null) return 'Last update: --';
      return 'Last update: ${_relativeTime(last)}';
    }

    switch (status) {
      case LiveMonitorStatus.connected:
        if (last == null) return 'Live • waiting for update';
        return 'Live • updated ${_relativeTime(last)}';

      case LiveMonitorStatus.error:
        if (last == null) {
          return 'Connection error • no successful update yet';
        }
        return 'Connection error • last successful: ${_formatClockTime(last)}';

      case LiveMonitorStatus.permissionDenied:
        if (last == null) {
          return 'Permission denied • no successful update yet';
        }
        return 'Permission denied • last successful: ${_formatClockTime(last)}';

      case LiveMonitorStatus.loading:
        if (last == null) return 'Connecting...';
        return 'Connecting • last successful: ${_formatClockTime(last)}';

      case LiveMonitorStatus.noData:
        if (last == null) return 'No data';
        return 'No data • last successful: ${_formatClockTime(last)}';

      case LiveMonitorStatus.initial:
        return 'Not connected';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _format(),
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 12,
        color: AppColors.textSecondary,
      ),
    );
  }
}
