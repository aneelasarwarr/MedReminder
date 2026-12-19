class VitalModel {
  final int? id;
  final int userId;
  final String type;
  final String value;
  final String unit;
  final String status;
  final String recordedAt;

  VitalModel({
    this.id,
    required this.userId,
    required this.type,
    required this.value,
    required this.unit,
    required this.status,
    required this.recordedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'value': value,
      'unit': unit,
      'status': status,
      'recordedAt': recordedAt,
    };
  }

  factory VitalModel.fromMap(Map<String, dynamic> map) {
    return VitalModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 1,
      type: map['type'] ?? 'Blood Pressure',
      value: map['value'] ?? '',
      unit: map['unit'] ?? '',
      status: map['status'] ?? 'Normal',
      recordedAt: map['recordedAt'] ?? '',
    );
  }
}
