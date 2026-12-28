import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'data.dart';

/// Penjadwalan alarm. ID notifikasi = idItem * 10 + urutan (9 = tunda).
class Notif {
  static final _p = FlutterLocalNotificationsPlugin();
  static final changed = ValueNotifier(0);
  static AndroidFlutterLocalNotificationsPlugin? get _android => _p
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    await _p.initialize(
        const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher')),
        onDidReceiveNotificationResponse: _onAction);
    await _android?.requestNotificationsPermission();
    await _android?.requestExactAlarmsPermission();
    final launch = await _p.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      await _onAction(launch!.notificationResponse!);
    }
  }

  static Future<void> _onAction(NotificationResponse r) async {
    final item = await Store.find(int.parse(r.payload ?? '0'));
    if (item == null) return;
    if (r.actionId == 'done') {
      item.status = 2;
      await Store.save(item);
      await cancel(item.id!);
    } else if (r.actionId == 'snooze') {
      await _at(item.id! * 10 + 9, item, 'Ditunda 10 menit',
          DateTime.now().add(const Duration(minutes: 10)));
    }
    changed.value++;
  }

  static Future<void> cancel(int id) async {
    for (var k = 0; k < 10; k++) {
      await _p.cancel(id * 10 + k);
    }
  }

  static Future<void> schedule(Item i) async {
    await cancel(i.id!);
    if (i.done) return;
    final plan = <(String, Duration)>[
      if (i.isTask) ...[
        ('H-3 deadline', const Duration(days: 3)),
        ('H-1 deadline', const Duration(days: 1)),
        ('1 jam lagi', const Duration(hours: 1)),
        ('Deadline sekarang', Duration.zero),
      ] else ...[
        ('15 menit lagi', const Duration(minutes: 15)),
        ('Kegiatan dimulai', Duration.zero),
      ],
      if (i.custom > 0) ('${i.custom} menit lagi', Duration(minutes: i.custom)),
    ];
    for (var k = 0; k < plan.length; k++) {
      final when = i.at.subtract(plan[k].$2);
      if (when.isAfter(DateTime.now())) {
        await _at(i.id! * 10 + k, i, plan[k].$1, when);
      }
    }
  }

  static Future<void> _at(int nid, Item i, String label, DateTime when) async {
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    await _p.zonedSchedule(
      nid,
      i.title,
      label,
      tz.TZDateTime.from(when, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'dayora_alarm', 'Alarm Whilora',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          sound: const UriAndroidNotificationSound('content://settings/system/alarm_alert'),
          enableVibration: true,
          additionalFlags: Int32List.fromList([4]), // bunyi berulang sampai ditanggapi
          actions: const [
            AndroidNotificationAction('snooze', 'Tunda 10 menit', showsUserInterface: true),
            AndroidNotificationAction('done', 'Selesai', showsUserInterface: true),
          ],
        ),
      ),
      payload: '${i.id}',
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
