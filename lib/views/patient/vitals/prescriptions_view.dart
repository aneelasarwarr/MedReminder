import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/vitals/vitals_controller.dart';
import '../../../models/vitals/prescription_model.dart';
import '../../../theme/app_theme.dart';

class PrescriptionsView extends StatefulWidget {
  final int userId;
  const PrescriptionsView({super.key, required this.userId});

  @override
  State<PrescriptionsView> createState() => _PrescriptionsViewState();
}

class _PrescriptionsViewState extends State<PrescriptionsView> {
  String _selectedCategory = 'All';

  void _showAddPrescriptionDialog() {
    String category = 'Prescription';
    final docCtrl = TextEditingController();
    final hospCtrl = TextEditingController();
    final diagCtrl = TextEditingController();
    final medsCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: const Text('Add Medical Record'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: ['Prescription', 'Lab Report'].map((c) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          onSelected: (val) {
                            if (val) setDialogState(() => category = c);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: diagCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title / Diagnosis',
                      hintText: 'e.g. Seasonal Flu or CBC Blood Report',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: docCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Doctor / Lab Name',
                      hintText: 'e.g. Dr. Ayesha Malik / Chughtai Lab',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: hospCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Hospital / Clinic',
                      hintText: 'e.g. City Health Hospital',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: medsCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Medicines / Lab Findings',
                      hintText: 'e.g. Panadol 500mg TDS or Hb 14.2 g/dL',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'Notes (Optional)'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (diagCtrl.text.trim().isEmpty || medsCtrl.text.trim().isEmpty) return;
                  final now = DateTime.now();
                  final dateStr =
                      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

                  final item = PrescriptionModel(
                    userId: widget.userId,
                    doctorName: docCtrl.text.trim().isEmpty ? 'Self Uploaded' : docCtrl.text.trim(),
                    hospitalName: hospCtrl.text.trim().isEmpty ? 'Medicare Records' : hospCtrl.text.trim(),
                    diagnosis: diagCtrl.text.trim(),
                    medicinesList: medsCtrl.text.trim(),
                    date: dateStr,
                    notes: notesCtrl.text.trim(),
                    category: category,
                  );

                  Navigator.pop(ctx);
                  await this.context.read<VitalsController>().addPrescription(item);
                },
                child: const Text('Save Record'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VitalsController>();
    final items = controller.prescriptions.where((p) {
      if (_selectedCategory == 'All') return true;
      return p.category == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Prescriptions & Lab Reports')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('Add Record'),
        onPressed: _showAddPrescriptionDialog,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Banner with lab_checkup.jpg
          Container(
            height: 130,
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
                          AppTheme.primaryDark.withValues(alpha: 0.85),
                          AppTheme.primary.withValues(alpha: 0.35),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Digital Medical Vault',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Access doctor prescriptions and lab checkup reports anytime offline.',
                          style: TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: ['All', 'Prescription', 'Lab Report'].map((cat) {
              final isSelected = _selectedCategory == cat;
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
                    if (val) setState(() => _selectedCategory = cat);
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'No medical records found in this category.',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            ...items.map((rx) {
              final isLab = rx.category == 'Lab Report';
              final badgeColor = isLab ? AppTheme.secondary : AppTheme.primary;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              rx.category,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeColor),
                            ),
                          ),
                          const Spacer(),
                          Text(rx.date, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                            onPressed: () {
                              if (rx.id != null) controller.deletePrescription(rx.id!, widget.userId);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        rx.diagnosis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${rx.doctorName} • ${rx.hospitalName}',
                        style: const TextStyle(fontSize: 12.5, color: AppTheme.primaryDark, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Text(
                          rx.medicinesList,
                          style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, height: 1.4),
                        ),
                      ),
                      if (rx.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Note: ${rx.notes}',
                          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppTheme.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
