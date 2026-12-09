import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../di/injection.dart';
import '../storage/storage_utils.dart';
import 'reminder_service.dart';
import 'reminder_settings.dart';

part 'reminder_settings_provider.g.dart';

/// Profildeki hatırlatıcı ayarları. Değişince kayıt edilir ve hatırlatıcılar yeniden kurulur.
@Riverpod(keepAlive: true)
class ReminderSettingsNotifier extends _$ReminderSettingsNotifier {
  @override
  ReminderSettings build() => StorageUtils.getReminderSettings();

  Future<void> update(ReminderSettings settings) async {
    if (settings == state) return;
    state = settings;
    await StorageUtils.setReminderSettings(settings);
    await getIt<ReminderService>().reschedule();
  }
}
