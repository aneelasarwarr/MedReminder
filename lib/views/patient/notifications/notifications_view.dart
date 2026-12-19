import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/wellness/wellness_controller.dart';
import '../../../theme/app_theme.dart';

class NotificationsView extends StatefulWidget {
  final int userId;
  const NotificationsView({super.key, required this.userId});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<WellnessController>();
      ctrl.loadAll(widget.userId);
      ctrl.markAllRead(widget.userId);
    });
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'medicine':
        return Icons.medication;
      case 'appointment':
        return Icons.calendar_month;
      case 'water':
        return Icons.water_drop;
      default:
        return Icons.notifications;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'medicine':
        return AppTheme.primary;
      case 'appointment':
        return AppTheme.secondary;
      case 'water':
        return Colors.lightBlue;
      default:
        return AppTheme.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WellnessController>();
    final logs = controller.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Center'),
        actions: [
          if (logs.isNotEmpty)
            IconButton(
              tooltip: 'Clear All',
              icon: const Icon(Icons.delete_sweep_outlined, color: AppTheme.danger),
              onPressed: () => controller.clearNotifications(widget.userId),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.notifications_active, color: Colors.white, size: 26),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Live Push Notification Engine',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Medicine alarms, Firebase alerts, and appointment updates trigger real notifications. Tap below to test one live!',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryDark,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Send Test Reminder Notification'),
                  onPressed: () async {
                    await controller.sendTestNotification(widget.userId);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notification dispatched! Check system tray / notification bar.'),
                          backgroundColor: AppTheme.success,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Notification History',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              Text('${logs.length} alerts',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            ],
          ),
          const SizedBox(height: 10),

          if (logs.isEmpty)
            Container(
              padding: const EdgeInsets.all(40),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.notifications_none, size: 56, color: Colors.grey.shade400),
                  const SizedBox(height: 10),
                  const Text(
                    'No notifications yet',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            )
          else
            ...logs.map((n) {
              final color = _getTypeColor(n.type);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.12),
                    child: Icon(_getTypeIcon(n.type), color: color, size: 22),
                  ),
                  title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(n.body, style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Text(n.createdAt, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
