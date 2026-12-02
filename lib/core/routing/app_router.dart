import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String tasks = '/';
  static const String profile = '/profile';
}

/// `/auth` route'una `extra` olarak verilir.
class AuthScreenArgs {
  /// true ise ekranda "Oturumunuzun süresi doldu" uyarısı gösterilir (401 sonrası).
  final bool sessionExpired;
  const AuthScreenArgs({this.sessionExpired = false});
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: kDebugMode,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.auth,
      builder: (context, state) {
        final extra = state.extra;
        final args = extra is AuthScreenArgs ? extra : const AuthScreenArgs();
        return AuthScreen(sessionExpired: args.sessionExpired);
      },
    ),
    GoRoute(
      path: AppRoutes.tasks,
      builder: (context, state) => const TasksScreen(),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
