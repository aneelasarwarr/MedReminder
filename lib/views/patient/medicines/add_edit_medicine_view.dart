import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/medicine/medicine_controller.dart';
import '../../../models/medicine/medicine_model.dart';
import '../../../theme/app_theme.dart';

class AddEditMedicineView extends StatefulWidget {
  final int userId;
  final MedicineModel? medicine;

  const AddEditMedicineView({
    super.key,
    required this.userId,
    this.medicine,
  });

  @override
  State<AddEditMedicineView> createState() => _AddEditMedicineViewState();
}

class _AddEditMedicineViewState extends State<AddEditMedicineView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _dosageController;
  late TextEditingController _stockController;
  late TextEditingController _notesController;

  String _selectedType = 'Tablet';
  String _selectedFrequency = 'Daily';
  String _selectedMeal = 'After Food';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  bool _reminderEnabled = true;
  bool _isSaving = false;

  final List<String> _types = ['Tablet', 'Capsule', 'Syrup', 'Injection', 'Drops'];
  final List<String> _frequencies = [
    'Daily',
    'Twice daily',
    'Three times daily',
    'Every 8 Hours',
    'Weekly',
    'As needed',
  ];
  final List<String> _meals = [
    'Before Food',
    'After Food',
    'With Food',
    'Empty Stomach',
    'Before Sleep',
  ];

  String get _previewImageAsset {
    switch (_selectedType.toLowerCase()) {
      case 'syrup':
      case 'drops':
        return 'assets/images/med_syrup.jpg';
      case 'injection':
        return 'assets/images/med_emergency.jpg';
      default:
        return 'assets/images/med_pills.jpg';
    }
  }

  @override
  void initState() {
    super.initState();
    final med = widget.medicine;
    _nameController = TextEditingController(text: med?.name ?? '');
    _dosageController = TextEditingController(text: med?.dosage ?? '');
    _stockController = TextEditingController(text: '${med?.stockCount ?? 14}');
    _notesController = TextEditingController(text: med?.notes ?? '');

    if (med != null) {
      _selectedType = _types.contains(med.type) ? med.type : 'Tablet';
      _selectedFrequency = _frequencies.contains(med.frequency) ? med.frequency : 'Daily';
      _selectedMeal = _meals.contains(med.mealRelation) ? med.mealRelation : 'After Food';
      _reminderEnabled = med.reminderEnabled;
      _parseTimeString(med.time);
    }
  }

  void _parseTimeString(String timeStr) {
    try {
      final parts = timeStr.split(' ');
      final hm = parts[0].split(':');
      int hour = int.parse(hm[0]);
      int minute = int.parse(hm[1]);
      if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && hour < 12) {
        hour += 12;
      } else if (parts.length > 1 && parts[1].toUpperCase() == 'AM' && hour == 12) {
        hour = 0;
      }
      _selectedTime = TimeOfDay(hour: hour, minute: minute);
    } catch (_) {}
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _stockController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 7));
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _endDate = picked);
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final isEditing = widget.medicine != null;
      final stock = int.tryParse(_stockController.text.trim()) ?? 14;
      final med = MedicineModel(
        id: widget.medicine?.id,
        userId: widget.userId,
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        type: _selectedType,
        time: _formatTimeOfDay(_selectedTime),
        frequency: _selectedFrequency,
        mealRelation: _selectedMeal,
        startDate: _formatDate(_startDate),
        endDate: _formatDate(_endDate),
        isTaken: widget.medicine?.isTaken ?? false,
        notes: _notesController.text.trim(),
        stockCount: stock,
        reminderEnabled: _reminderEnabled,
      );

      await context.read<MedicineController>().addOrUpdateMedicine(med);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Medicine & notification updated!'
                : 'Medicine saved & notification scheduled!',
          ),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving medicine: $e'), backgroundColor: AppTheme.danger),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.medicine != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Medicine' : 'Add Medicine Reminder')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Visual Header Preview
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(_previewImageAsset, fit: BoxFit.cover),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.55),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 14,
                        child: Text(
                          '$_selectedType Reminder Setup',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              const Text('Medicine Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Panadol, Augmentin, Insulin',
                  prefixIcon: Icon(Icons.medication),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter medicine name' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Dosage', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _dosageController,
                          decoration: const InputDecoration(
                            hintText: 'e.g. 500 mg (1 Tab)',
                            prefixIcon: Icon(Icons.numbers),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Enter dosage' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Stock Qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _stockController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: '14',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text('Medicine Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _types.map((type) {
                  final isSelected = _selectedType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryLight,
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryDark : AppTheme.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedType = type);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              const Text('Reminder Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickTime,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Text(
                        _formatTimeOfDay(_selectedTime),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      const Text('Change', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppTheme.border),
                ),
                tileColor: Colors.white,
                activeThumbColor: AppTheme.primary,
                title: const Text(
                  'Enable Daily Alarm Notification',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: const Text(
                  'Get a local push notification every day at this time',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                value: _reminderEnabled,
                onChanged: (val) => setState(() => _reminderEnabled = val),
              ),
              const SizedBox(height: 20),

              const Text('Frequency', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedFrequency,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.repeat)),
                items: _frequencies
                    .map((freq) => DropdownMenuItem(value: freq, child: Text(freq)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedFrequency = val);
                },
              ),
              const SizedBox(height: 20),

              const Text('Intake Routine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _meals.map((meal) {
                  final isSelected = _selectedMeal == meal;
                  return ChoiceChip(
                    label: Text(meal),
                    selected: isSelected,
                    selectedColor: AppTheme.accent.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.deepOrange : AppTheme.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedMeal = meal);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Start Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickStartDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 16, color: AppTheme.primary),
                                const SizedBox(width: 8),
                                Text(_formatDate(_startDate), style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('End Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickEndDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.event, size: 16, color: AppTheme.primary),
                                const SizedBox(width: 8),
                                Text(_formatDate(_endDate), style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text('Doctor Notes / Extra Instructions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'e.g. Drink lots of water, avoid dairy, etc.',
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveMedicine,
                  icon: const Icon(Icons.check),
                  label: Text(isEditing ? 'Update Reminder' : 'Save & Schedule Reminder'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
