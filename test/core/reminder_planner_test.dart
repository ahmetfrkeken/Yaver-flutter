import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaver/core/notifications/reminder_planner.dart';
import 'package:yaver/core/notifications/reminder_settings.dart';
import 'package:yaver/core/storage/storage_utils.dart';
import 'package:yaver/features/tasks/data/models/task.dart';
import 'package:yaver/features/tasks/data/models/task_priority.dart';
import 'package:yaver/l10n/app_localizations.dart';

void main() {
  final tr = lookupAppLocalizations(const Locale('tr'));
  final en = lookupAppLocalizations(const Locale('en'));
  const settings = ReminderSettings(); // bir gün önce 20:00, son gün 09:00

  var nextId = 1;
  Task task(String title, DateTime? due, {bool done = false, TaskPriority priority = TaskPriority.normal}) => Task(
    id: nextId++,
    title: title,
    done: done,
    dueDate: due,
    priority: priority,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );

  // 4 Aralık 2026, 08:00
  final now = DateTime(2026, 12, 4, 8);

  List<PlannedReminder> plan(List<Task> tasks, {ReminderSettings s = settings, AppLocalizations? l10n}) =>
      planReminders(tasks: tasks, settings: s, now: now, l10n: l10n ?? tr);

  test('yarın son günü olan görev: bu akşam ve yarın sabah hatırlatılır', () {
    final reminders = plan([task('Rapor', DateTime(2026, 12, 5))]);

    expect(reminders.map((r) => (r.at, r.title, r.body)), [
      (DateTime(2026, 12, 4, 20), 'Yarın son gün', 'Rapor'),
      (DateTime(2026, 12, 5, 9), 'Bugün son gün', 'Rapor'),
    ]);
  });

  test('aynı gün birden çok görev tek bildirimde, öncelik sırasıyla; 3ten fazlası kısaltılır', () {
    final due = DateTime(2026, 12, 6);
    final reminders = plan([
      task('Market', due),
      task('Fatura', due, priority: TaskPriority.high),
      task('Spor', due),
      task('Kitap', due),
    ]);

    expect(reminders, hasLength(2));
    expect(reminders.first.body, '4 görev: Fatura, Kitap, Spor, …');
  });

  test('tamamlanmış, tarihsiz ve pencere dışındaki görevler hatırlatılmaz', () {
    final reminders = plan([
      task('Bitti', DateTime(2026, 12, 5), done: true),
      task('Tarihsiz', null),
      task('Çok ileride', DateTime(2026, 12, 4 + reminderWindowDays + 1)),
      task('Gecikmiş', DateTime(2026, 12, 1)),
    ]);

    expect(reminders, isEmpty);
  });

  test('saati geçmiş hatırlatıcı atlanır', () {
    // Saat 08:00: bugünkü 09:00 kurulur, bugünün "bir gün önce"si (dün 20:00) atlanır
    final today = plan([task('Bugün', DateTime(2026, 12, 4))]);
    expect(today.map((r) => r.at), [DateTime(2026, 12, 4, 9)]);

    // Saat 10:00: bugünkü de geçti
    final later = planReminders(
      tasks: [task('Bugün', DateTime(2026, 12, 4))],
      settings: settings,
      now: DateTime(2026, 12, 4, 10),
      l10n: tr,
    );
    expect(later, isEmpty);
  });

  test('kapalı hatırlatıcı kurulmaz, saat ayardan gelir', () {
    final reminders = plan(
      [task('Rapor', DateTime(2026, 12, 5))],
      s: settings.copyWith(dayBeforeEnabled: false, dueDayTime: const TimeOfDay(hour: 7, minute: 30)),
    );

    expect(reminders.map((r) => r.at), [DateTime(2026, 12, 5, 7, 30)]);
  });

  test('metinler seçili dilde', () {
    final reminders = plan([task('Report', DateTime(2026, 12, 5)), task('Bills', DateTime(2026, 12, 5))], l10n: en);

    expect(reminders.map((r) => r.title), ['Due tomorrow', 'Due today']);
    expect(reminders.first.body, '2 tasks: Bills, Report'); // listedeki sırayla: aynı öncelikte yeni olan önce
  });

  test('id gün ve türe göre sabit, pencere 64 bildirim sınırının altında', () {
    final everyDay = [for (var i = 0; i <= reminderWindowDays + 5; i++) task('G$i', DateTime(2026, 12, 4 + i))];
    final reminders = plan(everyDay);

    expect(reminders.length, lessThan(64));
    expect(reminders.map((r) => r.id).toSet(), hasLength(reminders.length));
    expect(plan([task('Rapor', DateTime(2026, 12, 5))]).map((r) => r.id), [202612051, 202612052]);
  });

  test('ayarlar kaydedilip geri okunur, bozuk kayıtta varsayılan döner', () async {
    SharedPreferences.setMockInitialValues({});
    await StorageUtils.init();
    expect(StorageUtils.getReminderSettings(), const ReminderSettings());

    final custom = settings.copyWith(dayBeforeEnabled: false, dueDayTime: const TimeOfDay(hour: 7, minute: 45));
    await StorageUtils.setReminderSettings(custom);
    expect(StorageUtils.getReminderSettings(), custom);

    SharedPreferences.setMockInitialValues({'reminder_settings': 'bozuk'});
    await StorageUtils.init();
    expect(StorageUtils.getReminderSettings(), const ReminderSettings());
  });
}
