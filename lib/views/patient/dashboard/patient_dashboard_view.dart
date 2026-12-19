import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/appointment/appointment_controller.dart';
import '../../../controllers/medicine/medicine_controller.dart';
import '../../../controllers/vitals/vitals_controller.dart';
import '../../../controllers/wellness/wellness_controller.dart';
import '../../../models/auth/user_model.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/stat_card.dart';
import '../../../widgets/medicine/medicine_card.dart';
import '../appointments/hospitals_view.dart';
import '../appointments/my_appointments_view.dart';
import '../emergency/emergency_view.dart';
import '../medicines/add_edit_medicine_view.dart';
import '../vitals/prescriptions_view.dart';
import '../wellness/water_tracker_view.dart';

class PatientDashboardView extends StatelessWidget {
  final UserModel patient;
  final Function(int) onNavigateTab;

  const PatientDashboardView({
    super.key,
    required this.patient,
    required this.onNavigateTab,
  });

  Future<void> _refreshAll(BuildContext context) async {
    final uid = patient.id!;
    await Future.wait([
      context.read<MedicineController>().loadMedicines(uid),
      context.read<AppointmentController>().loadPatientAppointments(uid),
      context.read<VitalsController>().loadVitals(uid),
      context.read<WellnessController>().loadAll(uid),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final medCtrl = context.watch<MedicineController>();
    final appCtrl = context.watch<AppointmentController>();
    final vitalsCtrl = context.watch<VitalsController>();
    final wellnessCtrl = context.watch<WellnessController>();

    final meds = medCtrl.allMedicines;
    final hospitals = appCtrl.hospitals;
    final upcomingApps = appCtrl.patientAppointments
        .where((a) => a.status == 'Approved' || a.status == 'Pending')
        .toList();

    if (medCtrl.isLoading && meds.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => _refreshAll(context),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Greeting & Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${patient.name.split(' ').first} 👋',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Stay on track with your medicine alarms, water goal & doctor visits!',
                        style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Blood Group: ${patient.bloodGroup} • ${medCtrl.adherenceRate}% Adherence',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  backgroundImage: AssetImage(patient.avatarAsset),
                  onBackgroundImageError: (err, stack) {},
                  child: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Overview Stats Grid
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Medicines',
                  value: '${medCtrl.takenCount}/${medCtrl.totalCount}',
                  subtitle: '${medCtrl.pendingCount} doses pending',
                  icon: Icons.medication,
                  color: AppTheme.primary,
                  onTap: () => onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Adherence',
                  value: '${medCtrl.adherenceRate}%',
                  subtitle: 'Today intake rate',
                  icon: Icons.analytics_outlined,
                  color: AppTheme.secondary,
                  onTap: () => onNavigateTab(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Appointments',
                  value: '${appCtrl.upcomingPatientCount}',
                  subtitle: 'Active visits',
                  icon: Icons.calendar_month,
                  color: AppTheme.accent,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => MyAppointmentsView(user: patient)),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Hydration',
                  value: '${wellnessCtrl.totalWaterMl}',
                  subtitle: 'of ${wellnessCtrl.dailyWaterGoalMl} ml today',
                  icon: Icons.water_drop,
                  color: Colors.lightBlue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => WaterTrackerView(userId: patient.id!)),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Quick Actions
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildQuickActionButton(
                icon: Icons.add_alarm,
                label: 'Add Dose',
                color: AppTheme.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddEditMedicineView(userId: patient.id!)),
                  );
                },
              ),
              const SizedBox(width: 8),
              _buildQuickActionButton(
                icon: Icons.person_search,
                label: 'Book Doc',
                color: AppTheme.secondary,
                onTap: () => onNavigateTab(2),
              ),
              const SizedBox(width: 8),
              _buildQuickActionButton(
                icon: Icons.local_drink,
                label: '+250ml Water',
                color: Colors.lightBlue,
                onTap: () async {
                  await wellnessCtrl.addWaterGlass(patient.id!);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('+250 ml water logged in SQLite!'),
                        backgroundColor: AppTheme.secondary,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(width: 8),
              _buildQuickActionButton(
                icon: Icons.local_hospital,
                label: 'Hospitals',
                color: AppTheme.accent,
                onTap: () async {
                  final filterSet = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => HospitalsView(patient: patient)),
                  );
                  if (filterSet == true) onNavigateTab(2);
                },
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Partner Hospitals Horizontal Photo Gallery
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Partner Hospitals & Clinics',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              TextButton(
                onPressed: () async {
                  final filterSet = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => HospitalsView(patient: patient)),
                  );
                  if (filterSet == true) onNavigateTab(2);
                },
                child: const Text('See All'),
              ),
            ],
          ),
          SizedBox(
            height: 155,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: hospitals.length,
              itemBuilder: (context, idx) {
                final h = hospitals[idx];
                return InkWell(
                  onTap: () async {
                    final filterSet = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(builder: (_) => HospitalsView(patient: patient)),
                    );
                    if (filterSet == true) onNavigateTab(2);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 215,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 92,
                          width: double.infinity,
                          child: Image.asset(h.imageAsset, fit: BoxFit.cover),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                h.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 12, color: AppTheme.primary),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Text(
                                      h.city,
                                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                    ),
                                  ),
                                  const Icon(Icons.star, size: 12, color: AppTheme.accent),
                                  const SizedBox(width: 2),
                                  Text('${h.rating}',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Hydration Quick Progress Strip
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => WaterTrackerView(userId: patient.id!)),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.secondaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.water_drop, color: AppTheme.secondary, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Daily Water Goal',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 14),
                      ),
                      const Spacer(),
                      Text(
                        '${wellnessCtrl.totalWaterMl} / ${wellnessCtrl.dailyWaterGoalMl} ml',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondary, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: wellnessCtrl.waterProgress,
                      minHeight: 8,
                      backgroundColor: Colors.white,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Today's Medicines Preview
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Medicines",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              TextButton(onPressed: () => onNavigateTab(1), child: const Text('View All')),
            ],
          ),
          if (meds.isEmpty)
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'No medicine reminders set for today.\nTap "Add Dose" above to get started.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ),
              ),
            )
          else
            ...meds.take(3).map(
                  (med) => MedicineCard(
                    medicine: med,
                    onToggleStatus: (val) async {
                      await medCtrl.toggleMedicineTaken(med, val);
                      if (context.mounted) {
                        wellnessCtrl.loadAll(patient.id!);
                      }
                    },
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditMedicineView(userId: patient.id!, medicine: med),
                        ),
                      );
                    },
                    onDelete: () => medCtrl.deleteMedicine(med),
                    onRefill: () => medCtrl.refillStock(med),
                  ),
                ),
          const SizedBox(height: 20),

          // Digital Prescriptions & Lab Reports Banner
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PrescriptionsView(userId: patient.id!)),
              );
            },
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 105,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/images/lab_checkup.jpg', fit: BoxFit.cover),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryDark.withValues(alpha: 0.88),
                            AppTheme.primary.withValues(alpha: 0.45),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          const Icon(Icons.description_outlined, color: Colors.white, size: 32),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Prescriptions & Lab Reports',
                                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${vitalsCtrl.prescriptions.length} digital records saved • Tap to view',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Upcoming Appointment Card
          if (upcomingApps.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upcoming Appointment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => MyAppointmentsView(user: patient)),
                    );
                  },
                  child: const Text('All Visits'),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.secondary.withValues(alpha: 0.12),
                    child: const Icon(Icons.event, color: AppTheme.secondary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          upcomingApps.first.doctorName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          '${upcomingApps.first.date} at ${upcomingApps.first.time} • ${upcomingApps.first.consultationType}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      upcomingApps.first.status,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Emergency Quick Banner
          InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyView()));
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.emergency, color: AppTheme.danger, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need Urgent Medical Help?',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF991B1B), fontSize: 13),
                        ),
                        Text(
                          'Tap for 24/7 Rescue 1122, Edhi 115 & First Aid Guides',
                          style: TextStyle(color: Color(0xFFB91C1C), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppTheme.danger),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11, color: AppTheme.textPrimary),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
