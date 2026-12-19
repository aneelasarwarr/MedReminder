class WaterIntakeModel {
  final int? id;
  final int userId;
  final int amountMl;
  final String date;
  final String time;

  WaterIntakeModel({
    this.id,
    required this.userId,
    required this.amountMl,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'amountMl': amountMl,
      'date': date,
      'time': time,
    };
  }

  factory WaterIntakeModel.fromMap(Map<String, dynamic> map) {
    return WaterIntakeModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 1,
      amountMl: map['amountMl'] as int? ?? 250,
      date: map['date'] ?? '',
      time: map['time'] ?? '',
    );
  }
}
