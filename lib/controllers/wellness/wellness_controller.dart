import 'package:flutter/material.dart';
import '../../models/wellness/notification_log_model.dart';
import '../../models/wellness/water_intake_model.dart';
import '../../services/database/database_service.dart';
import '../../services/notifications/notification_service.dart';

/// MVC Controller managing Water Intake tracker & Notification Center logs.
class WellnessController extends ChangeNotifier {
  List<WaterIntakeModel> _todayIntakes = [];
  List<NotificationLogModel> _notifications = [];
  bool _isLoading = false;
  final int dailyWaterGoalMl = 2000;

  List<WaterIntakeModel> get todayIntakes => _todayIntakes;
  List<NotificationLogModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  int get totalWaterMl => _todayIntakes.fold(0, (sum, item) => sum + item.amountMl);
  double get waterProgress => (totalWaterMl / dailyWaterGoalMl).clamp(0.0, 1.0);
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  String get _todayDate {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> loadAll(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _todayIntakes =
          await DatabaseService.instance.getTodayWaterIntakes(userId, _todayDate);
      _notifications = await DatabaseService.instance.getNotificationLogs(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addWaterGlass(int userId, {int amountMl = 250}) async {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final timeStr =
        '${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} $period';

    await DatabaseService.instance.insertWaterIntake(
      WaterIntakeModel(
        userId: userId,
        amountMl: amountMl,
        date: _todayDate,
        time: timeStr,
      ),
    );
    await loadAll(userId);

    if (totalWaterMl >= dailyWaterGoalMl) {
      await NotificationService.instance.showInstantNotification(
        id: 9002,
        title: 'Daily Hydration Goal Reached! 🎉',
        body: 'Awesome! You reached $totalWaterMl ml of water today.',
      );
    }
  }

  Future<void> deleteWaterIntake(int id, int userId) async {
    await DatabaseService.instance.deleteWaterIntake(id);
    await loadAll(userId);
  }

  Future<void> sendTestNotification(int userId) async {
    final now = DateTime.now();
    final timeStr =
        'Today, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    const title = 'Medicine Reminder Alert 💊';
    const body = 'Time to take your scheduled medicine with water!';

    await NotificationService.instance.showInstantNotification(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      title: title,
      body: body,
    );

    await DatabaseService.instance.insertNotificationLog(
      NotificationLogModel(
        userId: userId,
        title: title,
        body: body,
        type: 'Medicine',
        createdAt: timeStr,
      ),
    );
    await loadAll(userId);
  }

  Future<void> scheduleHydrationReminder(int userId) async {
    await NotificationService.instance.scheduleWaterReminder();
    final now = DateTime.now();
    await DatabaseService.instance.insertNotificationLog(
      NotificationLogModel(
        userId: userId,
        title: 'Hydration Reminder Scheduled 💧',
        body: 'We will remind you to drink water in 2 hours.',
        type: 'Water',
        createdAt:
            'Today, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      ),
    );
    await loadAll(userId);
  }

  Future<void> markAllRead(int userId) async {
    await DatabaseService.instance.markAllNotificationsRead(userId);
    await loadAll(userId);
  }

  Future<void> clearNotifications(int userId) async {
    await DatabaseService.instance.clearNotificationLogs(userId);
    await loadAll(userId);
  }
}
