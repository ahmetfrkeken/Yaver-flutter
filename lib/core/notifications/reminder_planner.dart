import 'package:flutter/material.dart';

import '../../features/tasks/data/models/task.dart';
import '../../l10n/app_localizations.dart';
import 'reminder_settings.dart';

/// Kaç gün ilerisi için hatırlatıcı kurulur. Günde en fazla 2 bildirim, yani en fazla 30:
/// iOS'un 64 bekleyen bildirim sınırının rahatça altında. Uygulama açıldıkça pencere ilerler.
const reminderWindowDays = 14;

/// Bildirimde en fazla bu kadar görev başlığı yazılır, gerisi "…" olur.
const _maxTitlesInBody = 3;

/// Kurulacak tek bir bildirim. [at] cihazın yerel saatidir.
@immutable
class PlannedReminder {
  final int id;
  final DateTime at;
  final String title;
  final String body;

  const PlannedReminder({required this.id, required this.at, required this.title, required this.body});

  @override
  String toString() => 'PlannedReminder($id, $at, $title, $body)';
}

/// Hangi gün, saat kaçta, ne yazan bildirim kurulacağını hesaplar (bildirim API'sine dokunmaz).
///
/// Her gün için tek özet bildirim: o gün son günü olan, tamamlanmamış görevler.
/// - Son gün sabah: "Bugün son gün: Rapor"
/// - Bir gün önce akşam: "Yarın son gün: Rapor"
/// Saati geçmiş bildirimler atlanır.
List<PlannedReminder> planReminders({
  required List<Task> tasks,
  required ReminderSettings settings,
  required DateTime now,
  required AppLocalizations l10n,
}) {
  final today = DateUtils.dateOnly(now);
  final result = <PlannedReminder>[];

  for (var offset = 0; offset <= reminderWindowDays; offset++) {
    final day = DateUtils.addDaysToDate(today, offset);
    final due = tasks.where((t) => !t.done && t.dueDate != null && DateUtils.isSameDay(t.dueDate, day)).toList()
      ..sort(compareTasks);
    if (due.isEmpty) continue;

    final body = _body(due, l10n);

    if (settings.dayBeforeEnabled) {
      final at = _at(DateUtils.addDaysToDate(day, -1), settings.dayBeforeTime);
      if (at.isAfter(now)) {
        result.add(PlannedReminder(id: _id(day, 1), at: at, title: l10n.reminderTomorrowTitle, body: body));
      }
    }
    if (settings.dueDayEnabled) {
      final at = _at(day, settings.dueDayTime);
      if (at.isAfter(now)) {
        result.add(PlannedReminder(id: _id(day, 2), at: at, title: l10n.reminderTodayTitle, body: body));
      }
    }
  }

  return result..sort((a, b) => a.at.compareTo(b.at));
}

String _body(List<Task> due, AppLocalizations l10n) {
  if (due.length == 1) return due.single.title;
  final titles = due.take(_maxTitlesInBody).map((t) => t.title).join(', ');
  return l10n.reminderManyTasks(due.length, due.length > _maxTitlesInBody ? '$titles, …' : titles);
}

DateTime _at(DateTime day, TimeOfDay time) => DateTime(day.year, day.month, day.day, time.hour, time.minute);

/// Aynı gün ve tür için hep aynı id: yeniden kurulumda eskisinin üstüne yazılır. Örn. 2026-12-04 son gün → 202612042.
int _id(DateTime dueDay, int kind) => (dueDay.year * 10000 + dueDay.month * 100 + dueDay.day) * 10 + kind;
