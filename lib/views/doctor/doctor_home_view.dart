import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/appointment/appointment_controller.dart';
import '../../controllers/vitals/vitals_controller.dart';
import '../../models/appointment/appointment_model.dart';
import '../../models/auth/user_model.dart';
import '../../models/vitals/prescription_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/appointment/appointment_card.dart';
import '../../widgets/common/app_drawer.dart';

class DoctorHomeView extends StatefulWidget {
  final UserModel user;
  const DoctorHomeView({super.key, required this.user});

  @override
  State<DoctorHomeView> createState() => _DoctorHomeViewState();
}

class _DoctorHomeViewState extends State<DoctorHomeView> {
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentController>().loadDoctorAppointments(widget.user.id!);
    });
  }

  Future<void> _updateStatus(AppointmentModel app, String newStatus) async {
    if (newStatus == 'Completed') {
      _showAddDoctorNotesDialog(app);
      return;
    }

    await context.read<AppointmentController>().updateStatus(
          appointment: app,
          newStatus: newStatus,
          isDoctorActor: true,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appointment marked as $newStatus'),
        backgroundColor: newStatus == 'Approved' ? AppTheme.success : AppTheme.danger,
      ),
    );
  }

  void _showAddDoctorNotesDialog(AppointmentModel app) {
    final diagnosisController = TextEditingController();
    final medsController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Complete & Issue Prescription'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Patient: ${app.patientName}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextFormField(
                controller: diagnosisController,
                decoration: const InputDecoration(labelText: 'Diagnosis (e.g. Seasonal Flu)'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: medsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Prescribed Medicines',
                  hintText: 'e.g. Panadol 500mg TDS, Syrup 10ml',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Advice & Follow-up Notes',
                  hintText: 'e.g. 5 days rest, warm fluids',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final notes = notesController.text.trim();
              final diag = diagnosisController.text.trim().isEmpty
                  ? 'General Consultation'
                  : diagnosisController.text.trim();
              final meds = medsController.text.trim().isEmpty
                  ? 'As advised by doctor'
                  : medsController.text.trim();

              Navigator.pop(ctx);

              await context.read<AppointmentController>().updateStatus(
                    appointment: app,
                    newStatus: 'Completed',
                    notes: notes.isEmpty ? 'Prescription issued: $meds' : notes,
                    isDoctorActor: true,
                  );

              if (!mounted) return;
              await context.read<VitalsController>().addPrescription(
                    PrescriptionModel(
                      userId: app.patientId,
                      doctorName: widget.user.name,
                      hospitalName: widget.user.hospital.isEmpty
                          ? 'City Health Hospital'
                          : widget.user.hospital,
                      diagnosis: diag,
                      medicinesList: meds,
                      date: app.date,
                      notes: notes,
                      category: 'Prescription',
                    ),
                  );
            },
            child: const Text('Complete & Send Rx'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppointmentController>();
    final appointments = controller.doctorAppointments;

    final pendingCount = appointments.where((a) => a.status == 'Pending').length;
    final approvedCount = appointments.where((a) => a.status == 'Approved').length;
    final completedCount = appointments.where((a) => a.status == 'Completed').length;

    var filtered = appointments;
    if (_selectedFilter != 'All') {
      filtered =
          appointments.where((a) => a.status.toLowerCase() == _selectedFilter.toLowerCase()).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Portal')),
      drawer: AppDrawer(user: widget.user),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => controller.loadDoctorAppointments(widget.user.id!),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white,
                          backgroundImage: AssetImage(widget.user.avatarAsset),
                          onBackgroundImageError: (err, stack) {},
                          child: const SizedBox.shrink(),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.user.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.user.specialization,
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.user.hospital,
                                style: const TextStyle(color: Colors.white60, fontSize: 11),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _buildMiniStat('Pending', '$pendingCount', AppTheme.accent),
                      const SizedBox(width: 10),
                      _buildMiniStat('Approved', '$approvedCount', AppTheme.success),
                      const SizedBox(width: 10),
                      _buildMiniStat('Completed', '$completedCount', AppTheme.secondary),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Patient Appointments',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      Text(
                        '${filtered.length} total',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Pending', 'Approved', 'Completed', 'Cancelled'].map((f) {
                        final isSelected = _selectedFilter == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: isSelected,
                            selectedColor: AppTheme.primaryLight,
                            labelStyle: TextStyle(
                              color: isSelected ? AppTheme.primaryDark : AppTheme.textSecondary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _selectedFilter = f);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      alignment: Alignment.center,
                      child: Column(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 50, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'No $_selectedFilter appointments found',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filtered.map((app) {
                      return AppointmentCard(
                        appointment: app,
                        isDoctorView: true,
                        onStatusChange: (status) => _updateStatus(app, status),
                      );
                    }),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
