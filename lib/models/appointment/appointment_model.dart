class AppointmentModel {
  final int? id;
  final int patientId;
  final String patientName;
  final int doctorId;
  final String doctorName;
  final String doctorSpecialization;
  final String date;
  final String time;
  final String problem;
  final String status; // 'Pending', 'Approved', 'Completed', 'Cancelled'
  final String notes;
  final String consultationType; // 'Video Call', 'In-Clinic', 'Home Visit'

  AppointmentModel({
    this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.date,
    required this.time,
    required this.problem,
    this.status = 'Pending',
    this.notes = '',
    this.consultationType = 'Video Call',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'doctorSpecialization': doctorSpecialization,
      'date': date,
      'time': time,
      'problem': problem,
      'status': status,
      'notes': notes,
      'consultationType': consultationType,
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'] as int?,
      patientId: map['patientId'] as int? ?? 1,
      patientName: map['patientName'] ?? 'Patient',
      doctorId: map['doctorId'] as int? ?? 1,
      doctorName: map['doctorName'] ?? 'Dr. Specialist',
      doctorSpecialization: map['doctorSpecialization'] ?? 'General Physician',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      problem: map['problem'] ?? '',
      status: map['status'] ?? 'Pending',
      notes: map['notes'] ?? '',
      consultationType: map['consultationType'] ?? 'Video Call',
    );
  }

  AppointmentModel copyWith({
    int? id,
    int? patientId,
    String? patientName,
    int? doctorId,
    String? doctorName,
    String? doctorSpecialization,
    String? date,
    String? time,
    String? problem,
    String? status,
    String? notes,
    String? consultationType,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      doctorSpecialization: doctorSpecialization ?? this.doctorSpecialization,
      date: date ?? this.date,
      time: time ?? this.time,
      problem: problem ?? this.problem,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      consultationType: consultationType ?? this.consultationType,
    );
  }
}
