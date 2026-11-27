
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'repositories/auth_repository.dart';
import 'repositories/sock_repository.dart';
import 'state/auth_controller.dart';
import 'state/live_monitor_controller.dart';
import 'state/live_monitor_scope.dart';

class SmartThermalSockApp extends StatefulWidget {
  const SmartThermalSockApp({super.key});

  @override
  State<SmartThermalSockApp> createState() => _SmartThermalSockAppState();
}

class _SmartThermalSockAppState extends State<SmartThermalSockApp> {
  late final AuthController _authController;
  late final AuthRepository _authRepository;
  late final SockRepository _sockRepository;
  late final LiveMonitorController _liveMonitor;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    _authController = AuthController();
    _authRepository = AuthRepository();
    _sockRepository = SockRepository();
    _liveMonitor = LiveMonitorController(repository: _sockRepository);

    _authController.addListener(_onAuthChanged);

    _router = buildRouter(
      authController: _authController,
      authRepository: _authRepository,
    );

    _onAuthChanged();
  }

  void _onAuthChanged() {
    final status = _authController.status;

    if (status == AuthStatus.loggedIn) {
      if (!_liveMonitor.isStarted) {
        _liveMonitor.start();
      }
    } else if (status == AuthStatus.loggedOut) {
      if (_liveMonitor.isStarted) {
        _liveMonitor.stop();
      }
    }
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChanged);
    _liveMonitor.dispose();
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LiveMonitorScope(
      controller: _liveMonitor,
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
