import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/notifications/reminder_service.dart';
import '../../../../core/notifications/reminder_settings.dart';
import '../../../../core/notifications/reminder_settings_provider.dart';
import '../../../../l10n/app_localizations.dart';

/// Profildeki hatırlatıcı ayarları: bir gün önce ve son gün, her biri açık/kapalı ve saatli.
/// Bildirim izni kapalıysa nasıl açılacağını söyler.
class RemindersSection extends ConsumerStatefulWidget {
  const RemindersSection({super.key});

  @override
  ConsumerState<RemindersSection> createState() => _RemindersSectionState();
}

class _RemindersSectionState extends ConsumerState<RemindersSection> {
  bool _notificationsAllowed = true;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _checkPermission();
    // Kullanıcı Ayarlar'dan izni açıp geri dönünce uyarı kalksın
    _lifecycle = AppLifecycleListener(onResume: _checkPermission);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    final allowed = await getIt<ReminderService>().notificationsAllowed();
    if (mounted && allowed != _notificationsAllowed) setState(() => _notificationsAllowed = allowed);
  }

  void _update(ReminderSettings settings) => ref.read(reminderSettingsProvider.notifier).update(settings);

  Future<void> _pickTime(TimeOfDay initial, ValueChanged<TimeOfDay> onPicked) async {
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = ref.watch(reminderSettingsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.reminders, style: theme.textTheme.labelLarge),
        const SizedBox(height: 2),
        Text(
          l10n.remindersDescription,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              _ReminderTile(
                label: l10n.reminderDayBefore,
                enabled: settings.dayBeforeEnabled,
                time: settings.dayBeforeTime,
                onEnabledChanged: (value) => _update(settings.copyWith(dayBeforeEnabled: value)),
                onTimeTap: () => _pickTime(
                  settings.dayBeforeTime,
                  (time) => _update(settings.copyWith(dayBeforeTime: time)),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _ReminderTile(
                label: l10n.reminderDueDay,
                enabled: settings.dueDayEnabled,
                time: settings.dueDayTime,
                onEnabledChanged: (value) => _update(settings.copyWith(dueDayEnabled: value)),
                onTimeTap: () => _pickTime(
                  settings.dueDayTime,
                  (time) => _update(settings.copyWith(dueDayTime: time)),
                ),
              ),
            ],
          ),
        ),
        if (!_notificationsAllowed && settings.anyEnabled) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.notifications_off_outlined, size: 18, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.remindersPermissionDenied,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final String label;
  final bool enabled;
  final TimeOfDay time;
  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback onTimeTap;

  const _ReminderTile({
    required this.label,
    required this.enabled,
    required this.time,
    required this.onEnabledChanged,
    required this.onTimeTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Saat sadece hatırlatıcı açıkken değiştirilebilir
          TextButton(onPressed: enabled ? onTimeTap : null, child: Text(time.format(context))),
          Switch(value: enabled, onChanged: onEnabledChanged),
        ],
      ),
    );
  }
}
