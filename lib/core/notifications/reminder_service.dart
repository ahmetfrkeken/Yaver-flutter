import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/tasks/data/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../config/app_config.dart';
import '../storage/storage_utils.dart';
import 'reminder_planner.dart';

/// Görev hatırlatıcılarını cihazda kurar (yerel bildirim, sunucu gerekmez).
///
/// Görev listesi, dil ya da hatırlatıcı ayarları değişince bekleyen bildirimlerin hepsi silinip
/// [planReminders]'a göre baştan kurulur. Çıkışta hepsi silinir.
@lazySingleton
class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;

  /// Giriş yapılmışken bilinen son görev listesi; null ise henüz liste gelmedi ya da çıkış yapıldı.
  List<Task>? _tasks;

  /// Kurulumlar sırayla çalışsın: üst üste gelen iki güncelleme birbirinin bildirimlerini karıştırmasın.
  Future<void> _queue = Future.value();

  /// Görev listesi değişti (ekleme, düzenleme, tamamlama, asistan, yenileme).
  Future<void> syncTasks(List<Task> tasks) {
    _tasks = List.unmodifiable(tasks);
    return _enqueue(_reschedule);
  }

  /// Ayar ya da dil değişti: son bilinen listeyle yeniden kur.
  Future<void> reschedule() => _enqueue(_reschedule);

  /// Çıkış / hesap silme: bekleyen ve bildirim merkezindeki tüm hatırlatıcıları sil.
  Future<void> clear() {
    _tasks = null;
    return _enqueue(() async {
      await _ensureInitialized();
      await _plugin.cancelAll();
    });
  }

  /// Bildirim izni var mı? (Profilde uyarı göstermek için.) Bilinmiyorsa true.
  Future<bool> notificationsAllowed() async {
    try {
      await _ensureInitialized();
      if (Platform.isIOS) {
        final options = await _plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.checkPermissions();
        return options?.isEnabled ?? true;
      }
      if (Platform.isAndroid) {
        return await _plugin
                .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
                ?.areNotificationsEnabled() ??
            true;
      }
    } catch (e) {
      debugPrint('Bildirim izni okunamadı: $e');
    }
    return true;
  }

  Future<void> _enqueue(Future<void> Function() job) {
    final next = _queue.then((_) => job()).catchError((Object e) {
      // Hatırlatıcı kurulamaması uygulamanın geri kalanını etkilemesin
      debugPrint('Hatırlatıcılar kurulamadı: $e');
    });
    _queue = next;
    return next;
  }

  Future<void> _reschedule() async {
    final tasks = _tasks;
    if (tasks == null) return;

    final languageCode = StorageUtils.getLanguageCode() ?? AppConfig.defaultLanguageCode;
    final l10n = lookupAppLocalizations(Locale(languageCode));
    final planned = planReminders(
      tasks: tasks,
      settings: StorageUtils.getReminderSettings(),
      now: DateTime.now(),
      l10n: l10n,
    );

    await _ensureInitialized();
    if (planned.isNotEmpty) await _requestPermissionOnce();

    // Sadece bekleyenler silinir; bildirim merkezinde duranlar kalır
    await _plugin.cancelAllPendingNotifications();

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminders',
        l10n.reminderChannelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (final reminder in planned) {
      final at = reminder.at;
      await _plugin.zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour, at.minute),
        notificationDetails: details,
        // Günlük hatırlatıcı için birkaç dakika sapma sorun değil; tam zaman izni (exact alarm) istemeyelim
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// İlk kez kurulacak hatırlatıcı olduğunda izin istenir (bağlamı belli olsun diye açılışta değil).
  Future<void> _requestPermissionOnce() async {
    if (StorageUtils.notificationPermissionAsked) return;
    await StorageUtils.setNotificationPermissionAsked();
    if (Platform.isIOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, sound: true, badge: false);
    } else if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  Future<void> _ensureInitialized() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (e) {
      // Bilinmeyen bölge: UTC kalır, hatırlatıcılar saat farkı kadar kayabilir
      debugPrint('Saat dilimi alınamadı: $e');
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // İzin açılışta değil, ilk hatırlatıcı kurulurken istenir
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }
}
