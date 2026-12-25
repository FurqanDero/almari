import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/medicine.dart';

class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails('medicines', 'Medicine reminders',
        importance: Importance.high, priority: Priority.high),
  );

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }

  static Future<void> askPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> _at(
      int id, DateTime when, String title, String body) async {
    if (!when.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.UTC),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancel(int id) async {
    for (var i = 0; i < 3; i++) {
      await _plugin.cancel(id: id * 3 + i);
    }
  }

  static Future<void> update(Medicine m, int id) async {
    await cancel(id);
    final e = DateTime.parse(m.expiry);
    await _at(id * 3, DateTime(e.year, e.month, e.day - 30, 9), m.name,
        'Expires on ${m.expiry}');
    await _at(id * 3 + 1, DateTime(e.year, e.month, e.day, 9), m.name,
        'Expires today');
    if (m.quantity <= m.lowStockAt) {
      await _plugin.show(
        id: id * 3 + 2,
        title: m.name,
        body: 'Low stock',
        notificationDetails: _details,
      );
    }
  }

  static Future<void> test() => _at(
      0,
      DateTime.now().add(const Duration(minutes: 1)),
      'Almari',
      'Test reminder');
}