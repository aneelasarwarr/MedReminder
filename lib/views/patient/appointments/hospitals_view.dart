import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/appointment/appointment_controller.dart';
import '../../../models/auth/user_model.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/appointment/hospital_card.dart';

class HospitalsView extends StatefulWidget {
  final UserModel patient;
  const HospitalsView({super.key, required this.patient});

  @override
  State<HospitalsView> createState() => _HospitalsViewState();
}

class _HospitalsViewState extends State<HospitalsView> {
  String _selectedCity = 'All';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppointmentController>();
    final hospitals = controller.hospitals.where((h) {
      if (_selectedCity == 'All') return true;
      return h.city.toLowerCase() == _selectedCity.toLowerCase();
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Hospitals & Clinics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(Icons.local_hospital_rounded, color: Colors.white, size: 36),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verified Partner Hospitals',
                        style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Explore multi-specialty hospitals with 24/7 Emergency, ICU, and top specialists.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // City Filter Chips
          Row(
            children: ['All', 'Lahore', 'Islamabad'].map((city) {
              final isSelected = _selectedCity == city;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(city),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryLight,
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.primaryDark : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _selectedCity = city);
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          ...hospitals.map(
            (hospital) => HospitalCard(
              hospital: hospital,
              onBookTap: () {
                controller.setDoctorSearchQuery(hospital.name.split(' ').first);
                Navigator.pop(context, true);
              },
            ),
          ),
        ],
      ),
    );
  }
}
