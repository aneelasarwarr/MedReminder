import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/vitals/vitals_controller.dart';
import '../../../models/vitals/vital_model.dart';
import '../../../theme/app_theme.dart';
import 'prescriptions_view.dart';

class VitalsView extends StatefulWidget {
  final int userId;
  const VitalsView({super.key, required this.userId});

  @override
  State<VitalsView> createState() => _VitalsViewState();
}

class _VitalsViewState extends State<VitalsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  double _heightCm = 170;
  double _weightKg = 68;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddVitalDialog() {
    String selectedType = 'Blood Pressure';
    final valueController = TextEditingController();
    String selectedStatus = 'Normal';

    final types = [
      {'name': 'Blood Pressure', 'unit': 'mmHg', 'hint': 'e.g. 120/80'},
      {'name': 'Blood Sugar', 'unit': 'mg/dL', 'hint': 'e.g. 95 or 140'},
      {'name': 'Heart Rate', 'unit': 'bpm', 'hint': 'e.g. 72'},
      {'name': 'Body Weight', 'unit': 'kg', 'hint': 'e.g. 70.5'},
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final currentTypeObj = types.firstWhere((t) => t['name'] == selectedType);

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: const Text('Log Health Vital'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Vital Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.favorite_outline)),
                    items: types.map((t) {
                      return DropdownMenuItem(value: t['name'], child: Text('${t['name']} (${t['unit']})'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedType = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Measured Value', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: valueController,
                    decoration: InputDecoration(
                      hintText: currentTypeObj['hint'],
                      suffixText: currentTypeObj['unit'],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Status Indicator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: ['Normal', 'Warning', 'High', 'Low'].map((s) {
                      final isSelected = selectedStatus == s;
                      return ChoiceChip(
                        label: Text(s),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) setDialogState(() => selectedStatus = s);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (valueController.text.trim().isEmpty) return;
                  final now = DateTime.now();
                  final timeStr =
                      'Today, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

                  final newVital = VitalModel(
                    userId: widget.userId,
                    type: selectedType,
                    value: valueController.text.trim(),
                    unit: currentTypeObj['unit']!,
                    status: selectedStatus,
                    recordedAt: timeStr,
                  );

                  Navigator.pop(ctx);
                  await this.context.read<VitalsController>().addVital(newVital);
                },
                child: const Text('Save Vital'),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'normal':
      case 'ideal':
        return AppTheme.success;
      case 'high':
      case 'obese':
        return AppTheme.danger;
      case 'low':
      case 'warning':
        return AppTheme.accent;
      default:
        return AppTheme.secondary;
    }
  }

  IconData _getVitalIcon(String type) {
    switch (type.toLowerCase()) {
      case 'blood pressure':
        return Icons.speed;
      case 'blood sugar':
        return Icons.water_drop_outlined;
      case 'heart rate':
        return Icons.favorite;
      case 'body weight':
        return Icons.monitor_weight_outlined;
      case 'bmi score':
        return Icons.calculate_outlined;
      default:
        return Icons.analytics_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VitalsController>();
    final vitals = controller.vitals;

    return Scaffold(
      backgroundColor: AppTheme.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Log Vital'),
        onPressed: _showAddVitalDialog,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.primary,
              tabs: const [
                Tab(icon: Icon(Icons.monitor_heart_outlined, size: 18), text: 'Vitals History'),
                Tab(icon: Icon(Icons.calculate_outlined, size: 18), text: 'BMI Calculator'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVitalsHistoryTab(controller, vitals),
                _buildBmiTab(controller),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalsHistoryTab(VitalsController controller, List<VitalModel> vitals) {
    if (controller.isLoading && vitals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => controller.loadVitals(widget.userId),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Health Checkup Banner with health_banner.jpg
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
                  Image.asset('assets/images/health_banner.jpg', fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryDark.withValues(alpha: 0.88),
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
                          'Daily Health Vitals',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Monitor blood pressure, sugar, heart rate & BMI.',
                          style: TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Quick Link to Prescriptions & Lab Reports
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PrescriptionsView(userId: widget.userId)),
              );
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.secondaryLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined, color: AppTheme.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Prescriptions & Lab Reports',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondary, fontSize: 14),
                        ),
                        Text(
                          '${controller.prescriptions.length} saved medical records',
                          style: const TextStyle(fontSize: 11.5, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.secondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Measurements',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              Text('${vitals.length} records',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),

          if (vitals.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.favorite_border, size: 54, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    'No vitals logged yet',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            )
          else
            ...vitals.map((v) {
              final statusColor = _getStatusColor(v.status);
              return Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryLight,
                    child: Icon(_getVitalIcon(v.type), color: AppTheme.primary, size: 22),
                  ),
                  title: Row(
                    children: [
                      Text(v.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const Spacer(),
                      Text(
                        '${v.value} ${v.unit}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryDark),
                      ),
                    ],
                  ),
                  subtitle: Row(
                    children: [
                      Text(v.recordedAt, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          v.status,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
                        ),
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                    onPressed: () {
                      if (v.id != null) controller.deleteVital(v.id!, widget.userId);
                    },
                  ),
                ),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildBmiTab(VitalsController controller) {
    final result = controller.calculateBmi(weightKg: _weightKg, heightCm: _heightCm);
    final bmi = (result['bmi'] as double);
    final category = result['category'] as String;
    final status = result['status'] as String;
    final color = _getStatusColor(status);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Column(
            children: [
              const Text(
                'Your Body Mass Index (BMI)',
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(bmi.toStringAsFixed(1),
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: color)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(category, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
              ),
              const SizedBox(height: 16),
              const Text(
                'Healthy BMI Range: 18.5 - 24.9 kg/m²',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Height', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('${_heightCm.round()} cm',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 16)),
                  ],
                ),
                Slider(
                  value: _heightCm,
                  min: 120,
                  max: 220,
                  activeColor: AppTheme.primary,
                  onChanged: (val) => setState(() => _heightCm = val),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Weight', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('${_weightKg.toStringAsFixed(1)} kg',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondary, fontSize: 16)),
                  ],
                ),
                Slider(
                  value: _weightKg,
                  min: 30,
                  max: 150,
                  activeColor: AppTheme.secondary,
                  onChanged: (val) => setState(() => _weightKg = val),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.save_alt),
            label: const Text('Save BMI to Health Vitals'),
            onPressed: () async {
              final now = DateTime.now();
              final timeStr =
                  'Today, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
              await controller.addVital(
                VitalModel(
                  userId: widget.userId,
                  type: 'BMI Score',
                  value: bmi.toStringAsFixed(1),
                  unit: 'kg/m²',
                  status: status,
                  recordedAt: timeStr,
                ),
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('BMI score saved to Vitals History!'),
                    backgroundColor: AppTheme.success,
                  ),
                );
                _tabController.animateTo(0);
              }
            },
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}
