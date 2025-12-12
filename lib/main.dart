import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'screens/categories_screen.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  await Permission.notification.request();

  const androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  const settings = InitializationSettings(android: androidSettings);

  await notificationsPlugin.initialize(settings);

  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation("Europe/Skopje"));
}

Future<void> scheduleDailyRecipeNotification() async {
  await notificationsPlugin.zonedSchedule(
    1,
      "Daily Recipe",
      "Here is your random recipe for the day!",
    _nextInstance(19, 18),
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_channel',
        'Daily Recipe Notification',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:
    UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

tz.TZDateTime _nextInstance(int hour, int minute) {
  final now = tz.TZDateTime.now(tz.local);
  var scheduled =
  tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

  if (scheduled.isBefore(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }

  return scheduled;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initNotifications();
  await scheduleDailyRecipeNotification();

  runApp(const MealApp());
}

class MealApp extends StatelessWidget {
  const MealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TheMealDB Recipes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CategoriesScreen(),
    );
  }
}
