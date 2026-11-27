
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_loading_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/foot_monitoring/foot_monitoring_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../repositories/auth_repository.dart';
import '../../state/auth_controller.dart';

GoRouter buildRouter({
  required AuthController authController,
  required AuthRepository authRepository,
}) {
  return GoRouter(
    initialLocation: '/auth-loading',
    refreshListenable: authController,
    redirect: (context, state) {
      final status = authController.status;
      final location = state.uri.path;

      final isAuthRoute = location == '/login' ||
          location == '/forgot-password' ||
          location == '/auth-loading';

      if (status == AuthStatus.unknown) {
        if (location != '/auth-loading') return '/auth-loading';
        return null;
      }

      if (status == AuthStatus.loggedOut) {
        if (location == '/login' || location == '/forgot-password') {
          return null;
        }
        return '/login';
      }

      if (isAuthRoute) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth-loading',
        builder: (context, state) => const AuthLoadingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(repository: authRepository),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) =>
            ForgotPasswordScreen(repository: authRepository),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/foot',
            builder: (context, state) => const FootMonitoringScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
}
