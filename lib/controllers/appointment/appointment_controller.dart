import 'package:flutter/material.dart';
import '../../models/appointment/appointment_model.dart';
import '../../models/appointment/hospital_model.dart';
import '../../models/auth/user_model.dart';
import '../../models/wellness/notification_log_model.dart';
import '../../services/database/database_service.dart';
import '../../services/firebase/firebase_service.dart';
import '../../services/notifications/notification_service.dart';

/// MVC Controller managing hospitals directory, doctor discovery, booking, and doctor portal.
class AppointmentController extends ChangeNotifier {
  List<UserModel> _doctors = [];
  List<AppointmentModel> _patientAppointments = [];
  List<AppointmentModel> _doctorAppointments = [];
  bool _isLoading = false;

  String _doctorSearchQuery = '';
  String _selectedSpecialty = 'All';

  List<UserModel> get doctors => _doctors;
  List<HospitalModel> get hospitals => HospitalModel.directory;
  List<AppointmentModel> get patientAppointments => _patientAppointments;
  List<AppointmentModel> get doctorAppointments => _doctorAppointments;
  bool get isLoading => _isLoading;
  String get doctorSearchQuery => _doctorSearchQuery;
  String get selectedSpecialty => _selectedSpecialty;

  int get upcomingPatientCount => _patientAppointments
      .where((a) => a.status == 'Approved' || a.status == 'Pending')
      .length;

  List<UserModel> get filteredDoctors {
    var result = List<UserModel>.from(_doctors);
    if (_selectedSpecialty != 'All') {
      result = result
          .where((d) =>
              d.specialization.toLowerCase().contains(_selectedSpecialty.toLowerCase()))
          .toList();
    }
    if (_doctorSearchQuery.trim().isNotEmpty) {
      final q = _doctorSearchQuery.toLowerCase();
      result = result
          .where((d) =>
              d.name.toLowerCase().contains(q) ||
              d.specialization.toLowerCase().contains(q) ||
              d.hospital.toLowerCase().contains(q))
          .toList();
    }
    return result;
  }

  void setDoctorSearchQuery(String q) {
    _doctorSearchQuery = q;
    notifyListeners();
  }

  void setSelectedSpecialty(String specialty) {
    _selectedSpecialty = specialty;
    notifyListeners();
  }

  Future<void> loadDoctors() async {
    _isLoading = true;
    notifyListeners();
    try {
      _doctors = await DatabaseService.instance.getDoctors();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPatientAppointments(int patientId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _patientAppointments =
          await DatabaseService.instance.getPatientAppointments(patientId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDoctorAppointments(int doctorId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _doctorAppointments =
          await DatabaseService.instance.getDoctorAppointments(doctorId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> bookAppointment(AppointmentModel appointment) async {
    final id = await DatabaseService.instance.insertAppointment(appointment);
    await FirebaseService.instance.syncAppointment(appointment.copyWith(id: id));

    await NotificationService.instance.showInstantNotification(
      id: 7000 + id,
      title: 'Appointment Request Sent 📅',
      body:
          '${appointment.consultationType} with ${appointment.doctorName} on ${appointment.date} at ${appointment.time}.',
    );

    final now = DateTime.now();
    await DatabaseService.instance.insertNotificationLog(
      NotificationLogModel(
        userId: appointment.patientId,
        title: 'Appointment Booked 📅',
        body:
            'Requested ${appointment.consultationType} with ${appointment.doctorName} (${appointment.date}, ${appointment.time}).',
        type: 'Appointment',
        createdAt:
            'Today, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      ),
    );

    await loadPatientAppointments(appointment.patientId);
  }

  Future<void> updateStatus({
    required AppointmentModel appointment,
    required String newStatus,
    String? notes,
    required bool isDoctorActor,
  }) async {
    if (appointment.id == null) return;
    await DatabaseService.instance.updateAppointmentStatus(
      appointment.id!,
      newStatus,
      notes: notes,
    );
    await FirebaseService.instance.syncAppointment(
      appointment.copyWith(status: newStatus, notes: notes ?? appointment.notes),
    );

    await NotificationService.instance.showInstantNotification(
      id: 8000 + appointment.id!,
      title: 'Appointment $newStatus',
      body: isDoctorActor
          ? 'Updated ${appointment.patientName}\'s appointment to $newStatus.'
          : 'Your appointment with ${appointment.doctorName} was marked $newStatus.',
    );

    final now = DateTime.now();
    await DatabaseService.instance.insertNotificationLog(
      NotificationLogModel(
        userId: appointment.patientId,
        title: 'Appointment $newStatus',
        body: '${appointment.doctorName} (${appointment.date}) is now $newStatus.',
        type: 'Appointment',
        createdAt:
            'Today, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      ),
    );

    if (isDoctorActor) {
      await loadDoctorAppointments(appointment.doctorId);
    } else {
      await loadPatientAppointments(appointment.patientId);
    }
  }
}
