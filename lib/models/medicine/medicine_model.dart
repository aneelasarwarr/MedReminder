class MedicineModel {
  final int? id;
  final int userId;
  final String name;
  final String dosage;
  final String type; // Tablet, Capsule, Syrup, Injection, Drops
  final String time; // e.g. "08:00 AM"
  final String frequency; // Daily, Twice daily, Weekly, As needed
  final String mealRelation; // Before Food, After Food, With Food
  final String startDate;
  final String endDate;
  final bool isTaken;
  final String notes;
  final int stockCount;
  final bool reminderEnabled;

  MedicineModel({
    this.id,
    required this.userId,
    required this.name,
    required this.dosage,
    required this.type,
    required this.time,
    this.frequency = 'Daily',
    this.mealRelation = 'After Food',
    this.startDate = '',
    this.endDate = '',
    this.isTaken = false,
    this.notes = '',
    this.stockCount = 14,
    this.reminderEnabled = true,
  });

  bool get isLowStock => stockCount <= 5;

  /// Returns a dedicated product visual asset based on medicine type.
  String get typeImageAsset {
    switch (type.toLowerCase()) {
      case 'syrup':
      case 'drops':
        return 'assets/images/med_syrup.jpg';
      case 'injection':
        return 'assets/images/med_emergency.jpg';
      default:
        return 'assets/images/med_pills.jpg';
    }
  }

  /// Returns time period category ('Morning', 'Afternoon', 'Evening', 'Night').
  String get timeSlotPeriod {
    try {
      final parts = time.trim().split(' ');
      final hm = parts[0].split(':');
      int hour = int.parse(hm[0]);
      if (parts.length > 1) {
        final period = parts[1].toUpperCase();
        if (period == 'PM' && hour < 12) hour += 12;
        if (period == 'AM' && hour == 12) hour = 0;
      }
      if (hour >= 5 && hour < 12) return 'Morning';
      if (hour >= 12 && hour < 17) return 'Afternoon';
      if (hour >= 17 && hour < 21) return 'Evening';
      return 'Night';
    } catch (_) {
      return 'Morning';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'type': type,
      'time': time,
      'frequency': frequency,
      'mealRelation': mealRelation,
      'startDate': startDate,
      'endDate': endDate,
      'isTaken': isTaken ? 1 : 0,
      'notes': notes,
      'stockCount': stockCount,
      'reminderEnabled': reminderEnabled ? 1 : 0,
    };
  }

  factory MedicineModel.fromMap(Map<String, dynamic> map) {
    return MedicineModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 1,
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      type: map['type'] ?? 'Tablet',
      time: map['time'] ?? '08:00 AM',
      frequency: map['frequency'] ?? 'Daily',
      mealRelation: map['mealRelation'] ?? 'After Food',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
      isTaken: (map['isTaken'] == 1 || map['isTaken'] == true),
      notes: map['notes'] ?? '',
      stockCount: map['stockCount'] as int? ?? 14,
      reminderEnabled:
          map['reminderEnabled'] == null ? true : (map['reminderEnabled'] == 1 || map['reminderEnabled'] == true),
    );
  }

  MedicineModel copyWith({
    int? id,
    int? userId,
    String? name,
    String? dosage,
    String? type,
    String? time,
    String? frequency,
    String? mealRelation,
    String? startDate,
    String? endDate,
    bool? isTaken,
    String? notes,
    int? stockCount,
    bool? reminderEnabled,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      type: type ?? this.type,
      time: time ?? this.time,
      frequency: frequency ?? this.frequency,
      mealRelation: mealRelation ?? this.mealRelation,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isTaken: isTaken ?? this.isTaken,
      notes: notes ?? this.notes,
      stockCount: stockCount ?? this.stockCount,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }
}
