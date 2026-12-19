import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/appointment/appointment_controller.dart';
import '../../../models/auth/user_model.dart';
import '../../../theme/app_theme.dart';
import 'book_appointment_view.dart';
import 'hospitals_view.dart';
import 'my_appointments_view.dart';

class DoctorsView extends StatefulWidget {
  final UserModel patient;
  const DoctorsView({super.key, required this.patient});

  @override
  State<DoctorsView> createState() => _DoctorsViewState();
}

class _DoctorsViewState extends State<DoctorsView> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'General',
    'Cardiologist',
    'Neurologist',
    'Pediatrician',
    'Orthopedic',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppointmentController>();
    final doctors = controller.filteredDoctors;
    if (_searchController.text != controller.doctorSearchQuery) {
      _searchController.text = controller.doctorSearchQuery;
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: controller.isLoading && controller.doctors.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: controller.loadDoctors,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Action Cards Row: My Appointments & Hospitals Directory
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => MyAppointmentsView(user: widget.patient),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryLight,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                                    ),
                                    child: const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.calendar_month, color: AppTheme.primaryDark, size: 22),
                                        SizedBox(height: 6),
                                        Text(
                                          'My Visits',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.primaryDark,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          'View statuses & Rx',
                                          style: TextStyle(fontSize: 11, color: AppTheme.primaryDark),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => HospitalsView(patient: widget.patient),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondaryLight,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.3)),
                                    ),
                                    child: const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.local_hospital_outlined, color: AppTheme.secondary, size: 22),
                                        SizedBox(height: 6),
                                        Text(
                                          'Hospitals',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.secondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          'Browse clinics & ER',
                                          style: TextStyle(fontSize: 11, color: AppTheme.secondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search doctor, specialty, or hospital...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: controller.doctorSearchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        controller.setDoctorSearchQuery('');
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: controller.setDoctorSearchQuery,
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _categories.map((cat) {
                                final isSelected = controller.selectedSpecialty == cat;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(cat),
                                    selected: isSelected,
                                    selectedColor: AppTheme.primaryLight,
                                    labelStyle: TextStyle(
                                      color: isSelected ? AppTheme.primaryDark : AppTheme.textSecondary,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                    onSelected: (val) {
                                      if (val) controller.setSelectedSpecialty(cat);
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  doctors.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.person_search_outlined, size: 60, color: Colors.grey.shade400),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No doctors found',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Try searching with a different specialty or keyword.',
                                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final doc = doctors[index];
                              return Card(
                                elevation: 1.5,
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          CircleAvatar(
                                            radius: 30,
                                            backgroundColor: AppTheme.primaryLight,
                                            backgroundImage: AssetImage(doc.avatarAsset),
                                            onBackgroundImageError: (err, stack) {},
                                            child: const SizedBox.shrink(),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  doc.name,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppTheme.textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  doc.specialization,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: AppTheme.primary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                if (doc.hospital.isNotEmpty)
                                                  Row(
                                                    children: [
                                                      const Icon(Icons.location_on_outlined,
                                                          size: 14, color: AppTheme.textSecondary),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          doc.hospital,
                                                          style: const TextStyle(
                                                              fontSize: 12, color: AppTheme.textSecondary),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      const Divider(height: 1),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.star, size: 16, color: AppTheme.accent),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${doc.rating}',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                              ),
                                              const SizedBox(width: 14),
                                              const Icon(Icons.work_history_outlined,
                                                  size: 16, color: AppTheme.textSecondary),
                                              const SizedBox(width: 4),
                                              Text(
                                                doc.experience,
                                                style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                                              ),
                                            ],
                                          ),
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                              textStyle: const TextStyle(fontSize: 13),
                                            ),
                                            icon: const Icon(Icons.calendar_month, size: 16),
                                            label: const Text('Book Visit'),
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => BookAppointmentView(
                                                    patient: widget.patient,
                                                    doctor: doc,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            childCount: doctors.length,
                          ),
                        ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }
}
