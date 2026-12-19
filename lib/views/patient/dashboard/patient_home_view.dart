import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/appointment/appointment_controller.dart';
import '../../../controllers/auth/auth_controller.dart';
import '../../../controllers/medicine/medicine_controller.dart';
import '../../../controllers/vitals/vitals_controller.dart';
import '../../../controllers/wellness/wellness_controller.dart';
import '../../../models/auth/user_model.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/app_drawer.dart';
import '../appointments/doctors_view.dart';
import '../emergency/emergency_view.dart';
import '../medicines/medicine_list_view.dart';
import '../notifications/notifications_view.dart';
import '../vitals/vitals_view.dart';
import 'patient_dashboard_view.dart';

class PatientHomeView extends StatefulWidget {
  final UserModel user;
  const PatientHomeView({super.key, required this.user});

  @override
  State<PatientHomeView> createState() => _PatientHomeViewState();
}

class _PatientHomeViewState extends State<PatientHomeView> {
  int _currentIndex = 0;

  final List<String> _titles = [
    'Medicare Dashboard',
    'Medicine Reminders',
    'Doctors & Hospitals',
    'Health Vitals & BMI',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = widget.user.id!;
      context.read<MedicineController>().loadMedicines(uid);
      context.read<AppointmentController>().loadDoctors();
      context.read<AppointmentController>().loadPatientAppointments(uid);
      context.read<VitalsController>().loadVitals(uid);
      context.read<WellnessController>().loadAll(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeUser = context.watch<AuthController>().currentUser ?? widget.user;
    final unreadCount = context.watch<WellnessController>().unreadNotificationCount;

    final tabs = [
      PatientDashboardView(
        patient: activeUser,
        onNavigateTab: (idx) => setState(() => _currentIndex = idx),
      ),
      MedicineListView(userId: activeUser.id!),
      DoctorsView(patient: activeUser),
      VitalsView(userId: activeUser.id!),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => NotificationsView(userId: activeUser.id!)),
                  );
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppTheme.danger, shape: BoxShape.circle),
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Emergency SOS',
            icon: const Icon(Icons.emergency_outlined, color: AppTheme.danger),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EmergencyView()),
              );
            },
          ),
        ],
      ),
      drawer: AppDrawer(
        user: activeUser,
        activeIndex: _currentIndex,
        onTabSelected: (idx) => setState(() => _currentIndex = idx),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.medication_outlined),
              activeIcon: Icon(Icons.medication),
              label: 'Medicines',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              activeIcon: Icon(Icons.calendar_month),
              label: 'Doctors',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline),
              activeIcon: Icon(Icons.favorite),
              label: 'Vitals',
            ),
          ],
        ),
      ),
    );
  }
}
