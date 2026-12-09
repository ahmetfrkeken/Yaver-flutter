import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/di/injection.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/storage/storage_utils.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import 'widgets/delete_account_dialog.dart';
import 'widgets/reminders_section.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: l10n.logoutConfirmation,
      confirmText: l10n.logout,
      icon: Icons.logout_rounded,
      isDestructive: true,
    );
    if (confirmed != true) return;

    await getIt<AuthRepository>().logout();
    if (context.mounted) context.go(AppRoutes.auth);
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final deleted = await showDeleteAccountDialog(context);
    if (deleted && context.mounted) {
      context.go(AppRoutes.auth, extra: const AuthScreenArgs(accountDeleted: true));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = ref.watch(localeProvider);
    final email = StorageUtils.getUser()?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: colorScheme.primaryContainer,
              child: Text(
                email.isNotEmpty ? email[0].toUpperCase() : '?',
                style: theme.textTheme.headlineMedium?.copyWith(color: colorScheme.onPrimaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(email, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
          const SizedBox(height: 32),

          Text(l10n.language, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'tr', label: Text(l10n.languageTurkish)),
              ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
            ],
            selected: {locale.languageCode},
            onSelectionChanged: (selection) async {
              await ref.read(localeProvider.notifier).setLocale(selection.first);
              // Hatırlatıcı metinleri de yeni dilde olsun
              await getIt<ReminderService>().reschedule();
            },
          ),
          const SizedBox(height: 24),

          const RemindersSection(),
          const SizedBox(height: 24),

          Card(
            child: ListTile(
              leading: const Icon(Icons.label_outline_rounded),
              title: Text(l10n.categories),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.categories),
            ),
          ),
          const SizedBox(height: 40),

          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.logout),
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error.withValues(alpha: 0.5)),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _deleteAccount(context),
            style: TextButton.styleFrom(foregroundColor: colorScheme.error),
            child: Text(l10n.deleteAccount),
          ),
        ],
      ),
    );
  }
}
