import 'package:flutter/widgets.dart';

import 'live_monitor_controller.dart';

/// يوفر [LiveMonitorController] لشجرة الـ Widgets بأكملها.
///
/// يستخدم [InheritedNotifier] بحيث:
/// - الشاشات التي تستدعي [of] أو [maybeOf] تُعاد بناؤها تلقائيًا
///   عندما يستدعي [LiveMonitorController.notifyListeners].
/// - لا يُنشأ [LiveMonitorController] جديد عند الانتقال بين التبويبات
///   أو عند إعادة بناء الشاشات.
class LiveMonitorScope extends InheritedNotifier<LiveMonitorController> {
  const LiveMonitorScope({
    super.key,
    required LiveMonitorController controller,
    required super.child,
  }) : super(notifier: controller);

  static LiveMonitorController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<LiveMonitorScope>();
    assert(
      scope != null,
      'LiveMonitorScope.of() was called with a context that does not '
      'contain a LiveMonitorScope. Make sure LiveMonitorScope wraps the '
      'widget tree (e.g., above MaterialApp.router).',
    );
    return scope!.notifier!;
  }

  static LiveMonitorController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LiveMonitorScope>()
        ?.notifier;
  }
}