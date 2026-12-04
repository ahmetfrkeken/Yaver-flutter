import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/assistant/presentation/chat_screen.dart';
import '../../features/assistant/presentation/conversations_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/categories/presentation/categories_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/tasks/data/models/task.dart';
import '../../features/tasks/presentation/task_form_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String tasks = '/';

  /// `extra`: düzenlenecek Task, yeni görev için null
  static const String taskForm = '/task';
  static const String profile = '/profile';
  static const String categories = '/categories';

  /// Asistan sohbetleri; tek sohbet için [chat]
  static const String assistant = '/assistant';
  static String chat(int conversationId) => '$assistant/$conversationId';
}

/// `/auth` route'una `extra` olarak verilir.
class AuthScreenArgs {
  /// true ise ekranda "Oturumunuzun süresi doldu" uyarısı gösterilir (401 sonrası).
  final bool sessionExpired;

  /// true ise "Hesabın silindi" bilgisi gösterilir (hesap silme sonrası).
  final bool accountDeleted;

  const AuthScreenArgs({this.sessionExpired = false, this.accountDeleted = false});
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
        return AuthScreen(sessionExpired: args.sessionExpired, accountDeleted: args.accountDeleted);
      },
    ),
    GoRoute(
      path: AppRoutes.tasks,
      builder: (context, state) => const TasksScreen(),
    ),
    GoRoute(
      path: AppRoutes.taskForm,
      builder: (context, state) {
        final extra = state.extra;
        return TaskFormScreen(task: extra is Task ? extra : null);
      },
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: AppRoutes.categories,
      builder: (context, state) => const CategoriesScreen(),
    ),
    GoRoute(
      path: AppRoutes.assistant,
      builder: (context, state) => const ConversationsScreen(),
    ),
    GoRoute(
      path: '${AppRoutes.assistant}/:id',
      builder: (context, state) => ChatScreen(conversationId: int.parse(state.pathParameters['id']!)),
    ),
  ],
);
