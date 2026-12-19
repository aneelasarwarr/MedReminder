class PrescriptionModel {
  final int? id;
  final int userId;
  final String doctorName;
  final String hospitalName;
  final String diagnosis;
  final String medicinesList;
  final String date;
  final String notes;
  final String category; // 'Prescription' or 'Lab Report'

  PrescriptionModel({
    this.id,
    required this.userId,
    required this.doctorName,
    required this.hospitalName,
    required this.diagnosis,
    required this.medicinesList,
    required this.date,
    this.notes = '',
    this.category = 'Prescription',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'doctorName': doctorName,
      'hospitalName': hospitalName,
      'diagnosis': diagnosis,
      'medicinesList': medicinesList,
      'date': date,
      'notes': notes,
      'category': category,
    };
  }

  factory PrescriptionModel.fromMap(Map<String, dynamic> map) {
    return PrescriptionModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 1,
      doctorName: map['doctorName'] ?? '',
      hospitalName: map['hospitalName'] ?? '',
      diagnosis: map['diagnosis'] ?? '',
      medicinesList: map['medicinesList'] ?? '',
      date: map['date'] ?? '',
      notes: map['notes'] ?? '',
      category: map['category'] ?? 'Prescription',
    );
  }
}
