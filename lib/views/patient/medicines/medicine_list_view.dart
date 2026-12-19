import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/medicine/medicine_controller.dart';
import '../../../controllers/wellness/wellness_controller.dart';
import '../../../models/medicine/medicine_model.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/medicine/medicine_card.dart';
import 'add_edit_medicine_view.dart';

class MedicineListView extends StatefulWidget {
  final int userId;
  const MedicineListView({super.key, required this.userId});

  @override
  State<MedicineListView> createState() => _MedicineListViewState();
}

class _MedicineListViewState extends State<MedicineListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _deleteMedicine(MedicineModel med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Medicine'),
        content: Text('Are you sure you want to remove ${med.name} and cancel its alarm?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<MedicineController>().deleteMedicine(med);
    }
  }

  void _openAddEdit([MedicineModel? med]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMedicineView(userId: widget.userId, medicine: med),
      ),
    );
    if (mounted) {
      context.read<WellnessController>().loadAll(widget.userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MedicineController>();
    final medicines = controller.filteredMedicines;
    final total = controller.totalCount;
    final taken = controller.takenCount;
    final progress = total == 0 ? 0.0 : taken / total;

    return Scaffold(
      backgroundColor: AppTheme.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Medicine'),
        onPressed: () => _openAddEdit(),
      ),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => controller.loadMedicines(widget.userId),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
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
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            "Today's Adherence",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            '$taken / $total Taken',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: progress,
                                          minHeight: 10,
                                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        progress == 1.0 && total > 0
                                            ? 'Great job! All doses taken for today.'
                                            : '${(progress * 100).toInt()}% completed • ${controller.lowStockCount} low stock alerts',
                                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset(
                                    'assets/images/med_pills.jpg',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search medicine, dosage or type...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: controller.searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        controller.setSearchQuery('');
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: controller.setSearchQuery,
                          ),
                          const SizedBox(height: 12),

                          // Status Filter Chips
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: ['All', 'Pending', 'Taken', 'Low Stock'].map((f) {
                                final isSelected = controller.selectedFilter == f;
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
                                      if (val) controller.setFilter(f);
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Time of Day Filter Strip
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: ['All', 'Morning', 'Afternoon', 'Evening', 'Night'].map((p) {
                                final isSelected = controller.selectedTimePeriod == p;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(p == 'All' ? 'All Day' : p),
                                    selected: isSelected,
                                    selectedColor: AppTheme.secondaryLight,
                                    checkmarkColor: AppTheme.secondary,
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      color: isSelected ? AppTheme.secondary : AppTheme.textSecondary,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                    onSelected: (_) => controller.setTimePeriod(p),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  medicines.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.medication_outlined, size: 64, color: Colors.grey.shade400),
                                  const SizedBox(height: 12),
                                  Text(
                                    controller.searchQuery.isNotEmpty
                                        ? 'No medicines match "${controller.searchQuery}"'
                                        : 'No medicines in this filter',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Tap "+ Add Medicine" to schedule a dose reminder.',
                                    textAlign: TextAlign.center,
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
                              final med = medicines[index];
                              return MedicineCard(
                                medicine: med,
                                onToggleStatus: (val) async {
                                  await controller.toggleMedicineTaken(med, val);
                                  if (context.mounted) {
                                    context.read<WellnessController>().loadAll(widget.userId);
                                  }
                                },
                                onEdit: () => _openAddEdit(med),
                                onDelete: () => _deleteMedicine(med),
                                onRefill: () async {
                                  await controller.refillStock(med);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${med.name} refilled (+14 doses)!'),
                                        backgroundColor: AppTheme.success,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                            childCount: medicines.length,
                          ),
                        ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }
}
