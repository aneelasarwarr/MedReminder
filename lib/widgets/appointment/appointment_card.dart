import 'package:flutter/material.dart';
import '../../models/appointment/appointment_model.dart';
import '../../theme/app_theme.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final bool isDoctorView;
  final Function(String newStatus)? onStatusChange;
  final VoidCallback? onCancel;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.isDoctorView = false,
    this.onStatusChange,
    this.onCancel,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.success;
      case 'completed':
        return AppTheme.secondary;
      case 'cancelled':
        return AppTheme.danger;
      default:
        return AppTheme.accent;
    }
  }

  String _getDoctorAvatar(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('ayesha')) return 'assets/images/doctor_ayesha.jpg';
    if (lower.contains('farhan')) return 'assets/images/doctor_farhan.jpg';
    if (lower.contains('fatima')) return 'assets/images/doctor_fatima.jpg';
    if (lower.contains('hamza')) return 'assets/images/doctor_hamza.jpg';
    return 'assets/images/doctor_ayesha.jpg';
  }

  IconData _getConsultationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'video call':
        return Icons.videocam_outlined;
      case 'home visit':
        return Icons.home_outlined;
      default:
        return Icons.local_hospital_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(appointment.status);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: statusColor.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primaryLight,
                  radius: 24,
                  backgroundImage: AssetImage(
                    isDoctorView
                        ? 'assets/images/patient_avatar.jpg'
                        : _getDoctorAvatar(appointment.doctorName),
                  ),
                  onBackgroundImageError: (err, stack) {},
                  child: const SizedBox.shrink(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDoctorView ? appointment.patientName : appointment.doctorName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isDoctorView ? 'Patient Consultation' : appointment.doctorSpecialization,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    appointment.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.secondaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getConsultationIcon(appointment.consultationType),
                    size: 14,
                    color: AppTheme.secondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    appointment.consultationType,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: AppTheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    appointment.date,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  const Icon(Icons.access_time, size: 16, color: AppTheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    appointment.time,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (appointment.problem.isNotEmpty) ...[
              Text(
                'Reason: ${appointment.problem}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.3),
              ),
              const SizedBox(height: 8),
            ],
            if (appointment.notes.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Doctor Notes: ${appointment.notes}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (isDoctorView) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (appointment.status == 'Pending') ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                        side: const BorderSide(color: AppTheme.danger),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onPressed: () => onStatusChange?.call('Cancelled'),
                      child: const Text('Reject'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onPressed: () => onStatusChange?.call('Approved'),
                      child: const Text('Approve'),
                    ),
                  ] else if (appointment.status == 'Approved') ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Complete & Prescribe'),
                      onPressed: () => onStatusChange?.call('Completed'),
                    ),
                  ],
                ],
              ),
            ] else ...[
              if (appointment.status == 'Pending' || appointment.status == 'Approved') ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Cancel Appointment'),
                    onPressed: onCancel,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
