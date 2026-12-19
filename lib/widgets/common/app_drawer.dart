import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../controllers/wellness/wellness_controller.dart';
import '../../models/auth/user_model.dart';
import '../../theme/app_theme.dart';
import '../../views/auth/login_view.dart';
import '../../views/patient/appointments/hospitals_view.dart';
import '../../views/patient/appointments/my_appointments_view.dart';
import '../../views/patient/emergency/emergency_view.dart';
import '../../views/patient/notifications/notifications_view.dart';
import '../../views/patient/vitals/prescriptions_view.dart';
import '../../views/patient/wellness/water_tracker_view.dart';
import '../../views/profile/profile_view.dart';

class AppDrawer extends StatelessWidget {
  final UserModel user;
  final int activeIndex;
  final Function(int)? onTabSelected;

  const AppDrawer({
    super.key,
    required this.user,
    this.activeIndex = 0,
    this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDoctor = user.role == 'doctor';
    final unreadCount = context.watch<WellnessController>().unreadNotificationCount;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: AssetImage(user.avatarAsset),
              onBackgroundImageError: (err, stack) {},
              child: const SizedBox.shrink(),
            ),
            accountName: Row(
              children: [
                Expanded(
                  child: Text(
                    user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.role.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            accountEmail: Text(
              '${user.email} • Blood: ${user.bloodGroup}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (!isDoctor) ...[
                  ListTile(
                    leading: const Icon(Icons.dashboard_outlined, color: AppTheme.primary),
                    title: const Text('Dashboard'),
                    selected: activeIndex == 0,
                    onTap: () {
                      Navigator.pop(context);
                      onTabSelected?.call(0);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.medication_outlined, color: AppTheme.primary),
                    title: const Text('Medicine Reminders'),
                    selected: activeIndex == 1,
                    onTap: () {
                      Navigator.pop(context);
                      onTabSelected?.call(1);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_month_outlined, color: AppTheme.primary),
                    title: const Text('Doctors & Appointments'),
                    selected: activeIndex == 2,
                    onTap: () {
                      Navigator.pop(context);
                      onTabSelected?.call(2);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.favorite_outline, color: AppTheme.primary),
                    title: const Text('Vitals & BMI Calculator'),
                    selected: activeIndex == 3,
                    onTap: () {
                      Navigator.pop(context);
                      onTabSelected?.call(3);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.local_hospital_outlined, color: AppTheme.primaryDark),
                    title: const Text('Hospitals & Clinics'),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => HospitalsView(patient: user)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined, color: AppTheme.secondary),
                    title: const Text('Prescriptions & Lab Reports'),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PrescriptionsView(userId: user.id!)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.water_drop_outlined, color: Colors.lightBlue),
                    title: const Text('Water & Hydration Tracker'),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => WaterTrackerView(userId: user.id!)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined, color: AppTheme.accent),
                    title: const Text('Notification Center'),
                    trailing: unreadCount > 0
                        ? CircleAvatar(
                            radius: 11,
                            backgroundColor: AppTheme.danger,
                            child: Text(
                              '$unreadCount',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          )
                        : const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => NotificationsView(userId: user.id!)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.event_note, color: AppTheme.secondary),
                    title: const Text('My Appointments'),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => MyAppointmentsView(user: user)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.emergency_outlined, color: AppTheme.danger),
                    title: const Text('Emergency & SOS Help'),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EmergencyView()),
                      );
                    },
                  ),
                ] else ...[
                  ListTile(
                    leading: const Icon(Icons.dashboard_outlined, color: AppTheme.primary),
                    title: const Text('Doctor Portal & Schedule'),
                    selected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.manage_accounts_outlined, color: AppTheme.primaryDark),
                  title: const Text('Profile & Firebase Cloud Sync'),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileView()),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline, color: AppTheme.textSecondary),
                  title: const Text('About Medicare Plus'),
                  onTap: () {
                    Navigator.pop(context);
                    _showAboutDialog(context);
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.danger,
                  side: const BorderSide(color: AppTheme.danger),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                onPressed: () => _confirmLogout(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out from Medicare Plus?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthController>().logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginView()),
                (route) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.health_and_safety, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('Medicare Plus'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Mobile Application Development Semester Project\n\n'
            '• Clean MVC Directory Architecture\n'
            '• SQLite Offline Database (sqflite)\n'
            '• Firebase Core, Auth, Firestore & FCM Ready\n'
            '• Local Push Notifications & Medicine Alarms\n'
            '• Hospitals Directory, Prescriptions & Lab Reports\n'
            '• Water Hydration Tracker & BMI Calculator\n'
            '• 24/7 SOS Emergency & First Aid Guides',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}
