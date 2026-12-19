import 'package:flutter/material.dart';
import '../../models/medicine/medicine_model.dart';
import '../../theme/app_theme.dart';

class MedicineCard extends StatelessWidget {
  final MedicineModel medicine;
  final ValueChanged<bool> onToggleStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onRefill;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onToggleStatus,
    required this.onEdit,
    required this.onDelete,
    this.onRefill,
  });

  @override
  Widget build(BuildContext context) {
    final isTaken = medicine.isTaken;

    return Card(
      elevation: 1.5,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isTaken ? AppTheme.success.withValues(alpha: 0.35) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      color: isTaken ? const Color(0xFFF0FDF4) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Medicine Product Picture
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isTaken
                          ? AppTheme.success.withValues(alpha: 0.4)
                          : AppTheme.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.asset(
                      medicine.typeImageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: AppTheme.primaryLight,
                        child: const Icon(Icons.medication, color: AppTheme.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              medicine.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isTaken ? const Color(0xFF166534) : AppTheme.textPrimary,
                                decoration: isTaken ? TextDecoration.lineThrough : null,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            medicine.reminderEnabled
                                ? Icons.notifications_active
                                : Icons.notifications_off_outlined,
                            size: 15,
                            color: medicine.reminderEnabled ? AppTheme.primary : Colors.grey,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${medicine.dosage} • ${medicine.type}',
                        style: TextStyle(
                          fontSize: 13,
                          color: isTaken ? const Color(0xFF15803D) : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 1.1,
                  child: Checkbox(
                    value: medicine.isTaken,
                    activeColor: AppTheme.success,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    onChanged: (val) {
                      if (val != null) onToggleStatus(val);
                    },
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: AppTheme.textSecondary, size: 20),
                  onSelected: (val) {
                    if (val == 'edit') onEdit();
                    if (val == 'delete') onDelete();
                    if (val == 'refill' && onRefill != null) onRefill!();
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18, color: AppTheme.primary),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    if (onRefill != null)
                      const PopupMenuItem(
                        value: 'refill',
                        child: Row(
                          children: [
                            Icon(Icons.add_box_outlined, size: 18, color: AppTheme.secondary),
                            SizedBox(width: 8),
                            Text('Refill Stock (+14)'),
                          ],
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: AppTheme.danger)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _buildChip(icon: Icons.access_time, label: medicine.time, color: AppTheme.primary),
                _buildChip(icon: Icons.wb_sunny_outlined, label: medicine.timeSlotPeriod, color: const Color(0xFF0284C7)),
                _buildChip(icon: Icons.restaurant, label: medicine.mealRelation, color: AppTheme.accent),
                _buildChip(
                  icon: Icons.inventory_2_outlined,
                  label: '${medicine.stockCount} left',
                  color: medicine.isLowStock ? AppTheme.danger : const Color(0xFF475569),
                ),
              ],
            ),
            if (medicine.isLowStock && onRefill != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.danger.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 16, color: AppTheme.danger),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Low Stock! Refill medicine soon.',
                        style: TextStyle(fontSize: 12, color: AppTheme.danger, fontWeight: FontWeight.w600),
                      ),
                    ),
                    InkWell(
                      onTap: onRefill,
                      child: const Text(
                        '+ Refill',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (medicine.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.note_outlined, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        medicine.notes,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChip({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
