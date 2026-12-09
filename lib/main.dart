import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/injection.dart';
import 'core/notifications/reminder_service.dart';
import 'core/providers/locale_provider.dart';
import 'core/routing/app_router.dart';
import 'core/session/session_manager.dart';
import 'core/storage/storage_utils.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sıra önemli: önce depolama, sonra kayıtlı token RAM'e, sonra DI
  await StorageUtils.init();
  await SessionManager.restore();
  configureDependencies();
  // Çıkış, hesap silme ve oturum süresinin dolması: bu cihazdaki hatırlatıcılar da silinsin
  SessionManager.onLogout = getIt<ReminderService>().clear;

  runApp(const ProviderScope(child: YaverApp()));
}

class YaverApp extends ConsumerWidget {
  const YaverApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      routerConfig: appRouter,
    );
  }
}
