import 'package:flutter/material.dart';

/// Görev hatırlatıcı ayarları (cihaza özel, SharedPreferences'ta).
/// Son tarihi olan görevler için iki hatırlatma: bir gün önce akşam ve son gün sabah.
@immutable
class ReminderSettings {
  final bool dayBeforeEnabled;
  final TimeOfDay dayBeforeTime;
  final bool dueDayEnabled;
  final TimeOfDay dueDayTime;

  const ReminderSettings({
    this.dayBeforeEnabled = true,
    this.dayBeforeTime = const TimeOfDay(hour: 20, minute: 0),
    this.dueDayEnabled = true,
    this.dueDayTime = const TimeOfDay(hour: 9, minute: 0),
  });

  ReminderSettings copyWith({
    bool? dayBeforeEnabled,
    TimeOfDay? dayBeforeTime,
    bool? dueDayEnabled,
    TimeOfDay? dueDayTime,
  }) => ReminderSettings(
    dayBeforeEnabled: dayBeforeEnabled ?? this.dayBeforeEnabled,
    dayBeforeTime: dayBeforeTime ?? this.dayBeforeTime,
    dueDayEnabled: dueDayEnabled ?? this.dueDayEnabled,
    dueDayTime: dueDayTime ?? this.dueDayTime,
  );

  bool get anyEnabled => dayBeforeEnabled || dueDayEnabled;

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.dayBeforeEnabled == dayBeforeEnabled &&
      other.dayBeforeTime == dayBeforeTime &&
      other.dueDayEnabled == dueDayEnabled &&
      other.dueDayTime == dueDayTime;

  @override
  int get hashCode => Object.hash(dayBeforeEnabled, dayBeforeTime, dueDayEnabled, dueDayTime);
}
