import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Handles local system notifications (instant & scheduled) across Android & Windows.
class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  NotificationService._init();

  Future<void> init() async {
    if (_initialized) return;

    try {
      tz_data.initializeTimeZones();
      _configureLocalTimeZone();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const linuxSettings = LinuxInitializationSettings(defaultActionName: 'Open Medicare Plus');
      const windowsSettings = WindowsInitializationSettings(
        appName: 'Medicare Plus',
        appUserModelId: 'Com.MedicarePlus.MedicineReminder',
        guid: 'a8d4f230-9f5c-4b8b-9f1c-6a2b7c3d4e5f',
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
        windows: windowsSettings,
      );

      await _plugin.initialize(settings: settings);
      await _requestPermissions();
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init notice: $e');
    }
  }

  void _configureLocalTimeZone() {
    final localOffset = DateTime.now().timeZoneOffset;
    if (localOffset.inHours == 5 &&
        localOffset.inMinutes == 300 &&
        tz.timeZoneDatabase.locations.containsKey('Asia/Karachi')) {
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));
      return;
    }
    for (final entry in tz.timeZoneDatabase.locations.entries) {
      if (entry.value.currentTimeZone.offset == localOffset) {
        tz.setLocalLocation(entry.value);
        return;
      }
    }
  }

  Future<void> _requestPermissions() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  NotificationDetails _defaultDetails({
    String channelId = 'medicare_reminders',
    String channelName = 'Medicine Reminders',
    String channelDesc = 'Scheduled reminders for your daily medicines and appointments',
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      windows: const WindowsNotificationDetails(
        duration: WindowsNotificationDuration.short,
      ),
    );
  }

  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await init();
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _defaultDetails(),
        payload: payload,
      );
    } catch (e) {
      debugPrint('showInstantNotification notice: $e');
    }
  }

  Future<void> scheduleDailyMedicineReminder({
    required int id,
    required String medicineName,
    required String dosage,
    required String timeStr,
    required String mealRelation,
  }) async {
    try {
      await init();
      final scheduledDate = _nextInstanceOfTime(timeStr);
      await _plugin.zonedSchedule(
        id: id,
        title: 'Time for $medicineName 💊',
        body: 'Take $dosage ($mealRelation). Stay consistent for faster recovery!',
        scheduledDate: scheduledDate,
        notificationDetails: _defaultDetails(
          channelId: 'medicine_alarm_channel',
          channelName: 'Medicine Alarms',
          channelDesc: 'Daily scheduled alarms for medicine intake',
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'medicine:$id',
      );
    } catch (e) {
      debugPrint('scheduleDailyMedicineReminder notice: $e');
    }
  }

  Future<void> scheduleWaterReminder() async {
    try {
      await init();
      final scheduled = tz.TZDateTime.now(tz.local).add(const Duration(hours: 2));
      await _plugin.zonedSchedule(
        id: 9001,
        title: 'Hydration Reminder 💧',
        body: 'Time to drink a glass of water (250 ml) to stay hydrated!',
        scheduledDate: scheduled,
        notificationDetails: _defaultDetails(
          channelId: 'water_reminder_channel',
          channelName: 'Hydration Reminders',
          channelDesc: 'Water intake reminders',
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'water',
      );
    } catch (e) {
      debugPrint('scheduleWaterReminder notice: $e');
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('cancelNotification notice: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(String timeStr) {
    final now = tz.TZDateTime.now(tz.local);
    int hour = 8;
    int minute = 0;

    try {
      final parts = timeStr.trim().split(' ');
      final hm = parts[0].split(':');
      hour = int.parse(hm[0]);
      minute = int.parse(hm[1]);
      if (parts.length > 1) {
        final period = parts[1].toUpperCase();
        if (period == 'PM' && hour < 12) hour += 12;
        if (period == 'AM' && hour == 12) hour = 0;
      }
    } catch (_) {}

    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
