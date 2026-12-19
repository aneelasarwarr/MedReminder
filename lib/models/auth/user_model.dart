class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String role; // 'patient' or 'doctor'
  final String phone;
  final String specialization;
  final String hospital;
  final double rating;
  final String experience;
  final String bloodGroup;
  final String age;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone = '',
    this.specialization = '',
    this.hospital = '',
    this.rating = 4.8,
    this.experience = '5+ years',
    this.bloodGroup = 'O+',
    this.age = '24',
  });

  String get avatarAsset {
    if (role == 'patient') {
      return 'assets/images/patient_avatar.jpg';
    }
    final lower = name.toLowerCase();
    if (lower.contains('ayesha')) return 'assets/images/doctor_ayesha.jpg';
    if (lower.contains('farhan')) return 'assets/images/doctor_farhan.jpg';
    if (lower.contains('fatima')) return 'assets/images/doctor_fatima.jpg';
    if (lower.contains('hamza')) return 'assets/images/doctor_hamza.jpg';
    return 'assets/images/doctor_ayesha.jpg';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
      'specialization': specialization,
      'hospital': hospital,
      'rating': rating,
      'experience': experience,
      'bloodGroup': bloodGroup,
      'age': age,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      role: map['role'] ?? 'patient',
      phone: map['phone'] ?? '',
      specialization: map['specialization'] ?? '',
      hospital: map['hospital'] ?? '',
      rating: (map['rating'] != null) ? (map['rating'] as num).toDouble() : 4.8,
      experience: map['experience'] ?? '5+ years',
      bloodGroup: map['bloodGroup'] ?? 'O+',
      age: map['age'] ?? '24',
    );
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? role,
    String? phone,
    String? specialization,
    String? hospital,
    double? rating,
    String? experience,
    String? bloodGroup,
    String? age,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      specialization: specialization ?? this.specialization,
      hospital: hospital ?? this.hospital,
      rating: rating ?? this.rating,
      experience: experience ?? this.experience,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      age: age ?? this.age,
    );
  }
}
