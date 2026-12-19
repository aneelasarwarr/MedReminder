import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/appointment/appointment_controller.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../controllers/medicine/medicine_controller.dart';
import '../../controllers/vitals/vitals_controller.dart';
import '../../services/firebase/firebase_service.dart';
import '../../theme/app_theme.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _ageController;
  late TextEditingController _specController;
  late TextEditingController _hospitalController;
  String _bloodGroup = 'O+';
  bool _isSyncing = false;

  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthController>().currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _ageController = TextEditingController(text: user?.age ?? '24');
    _specController = TextEditingController(text: user?.specialization ?? '');
    _hospitalController = TextEditingController(text: user?.hospital ?? '');
    _bloodGroup = _bloodGroups.contains(user?.bloodGroup) ? user!.bloodGroup : 'O+';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _specController.dispose();
    _hospitalController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthController>();
    final current = auth.currentUser;
    if (current == null) return;

    final updated = current.copyWith(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      age: _ageController.text.trim(),
      bloodGroup: _bloodGroup,
      specialization: current.role == 'doctor' ? _specController.text.trim() : current.specialization,
      hospital: current.role == 'doctor' ? _hospitalController.text.trim() : current.hospital,
    );

    final ok = await auth.updateProfile(updated);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved to SQLite & synced!'),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _triggerCloudSync() async {
    final user = context.read<AuthController>().currentUser;
    if (user == null) return;

    setState(() => _isSyncing = true);
    final meds = context.read<MedicineController>().allMedicines;
    final apps = context.read<AppointmentController>().patientAppointments;
    final vitals = context.read<VitalsController>().vitals;
    final rx = context.read<VitalsController>().prescriptions;

    final msg = await FirebaseService.instance.syncAllLocalData(
      user: user,
      medicines: meds,
      appointments: apps,
      vitals: vitals,
      prescriptions: rx,
    );

    if (!mounted) return;
    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppTheme.secondary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final user = auth.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('No user logged in')));
    }

    final isDoctor = user.role == 'doctor';
    final fb = FirebaseService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Firebase Sync')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppTheme.primaryLight,
                backgroundImage: AssetImage(user.avatarAsset),
                onBackgroundImageError: (err, stack) {},
                child: const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              Text(user.email, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 6),
              Chip(
                label: Text(user.role.toUpperCase()),
                backgroundColor: AppTheme.primaryLight,
                labelStyle: const TextStyle(
                  color: AppTheme.primaryDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),

              // Firebase Cloud Sync Status Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: fb.isInitialized ? const Color(0xFFF0FDF4) : AppTheme.secondaryLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: fb.isInitialized
                        ? AppTheme.success.withValues(alpha: 0.4)
                        : AppTheme.secondary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          fb.isInitialized ? Icons.cloud_done : Icons.cloud_sync_outlined,
                          color: fb.isInitialized ? AppTheme.success : AppTheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Firebase Cloud Firestore & FCM',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      fb.statusMessage,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: _isSyncing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.sync, size: 18),
                        label: const Text('Sync Local SQLite to Cloud'),
                        onPressed: _isSyncing ? null : _triggerCloudSync,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Age',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _bloodGroup,
                      decoration: const InputDecoration(
                        labelText: 'Blood Group',
                        prefixIcon: Icon(Icons.bloodtype_outlined),
                      ),
                      items: _bloodGroups
                          .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _bloodGroup = val);
                      },
                    ),
                  ),
                ],
              ),
              if (isDoctor) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _specController,
                  decoration: const InputDecoration(
                    labelText: 'Specialization',
                    prefixIcon: Icon(Icons.medical_services_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _hospitalController,
                  decoration: const InputDecoration(
                    labelText: 'Hospital / Clinic',
                    prefixIcon: Icon(Icons.local_hospital_outlined),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: auth.isLoading ? null : _saveProfile,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
