class HospitalModel {
  final int id;
  final String name;
  final String city;
  final String address;
  final String phone;
  final double rating;
  final String imageAsset;
  final List<String> departments;
  final bool is24Hours;
  final String emergencyWard;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.phone,
    required this.rating,
    required this.imageAsset,
    required this.departments,
    this.is24Hours = true,
    this.emergencyWard = '24/7 Trauma & ICU',
  });

  static const List<HospitalModel> directory = [
    HospitalModel(
      id: 1,
      name: 'City Health Hospital',
      city: 'Lahore',
      address: 'Main Boulevard, Gulberg III, Lahore',
      phone: '+92 42 3578 1122',
      rating: 4.9,
      imageAsset: 'assets/images/hospital_city.jpg',
      departments: ['Cardiology', 'General Medicine', 'Emergency', 'Diagnostics'],
      emergencyWard: '24/7 Cardiac & Trauma',
    ),
    HospitalModel(
      id: 2,
      name: 'National Hospital & Medical Center',
      city: 'Lahore',
      address: 'DHA Phase 1, Sector L, Lahore',
      phone: '+92 42 3572 8899',
      rating: 4.8,
      imageAsset: 'assets/images/hospital_national.jpg',
      departments: ['Neurology', 'ICU', 'MRI & Lab', 'Cardiology'],
      emergencyWard: '24/7 Neuro & Critical Care',
    ),
    HospitalModel(
      id: 3,
      name: 'Children Care Hospital',
      city: 'Islamabad',
      address: 'Sector F-8/4, Jinnah Avenue, Islamabad',
      phone: '+92 51 226 4455',
      rating: 4.9,
      imageAsset: 'assets/images/hospital_children.jpg',
      departments: ['Pediatrics', 'NICU', 'Vaccination', 'Child Nutrition'],
      emergencyWard: '24/7 Pediatric Emergency',
    ),
    HospitalModel(
      id: 4,
      name: 'Shifa International Hospital',
      city: 'Islamabad',
      address: 'Sector H-8/4, Pitras Bukhari Road, Islamabad',
      phone: '+92 51 846 4646',
      rating: 4.8,
      imageAsset: 'assets/images/hospital_shifa.jpg',
      departments: ['Orthopedics', 'Surgery', 'Oncology', 'Physiotherapy'],
      emergencyWard: '24/7 Orthopedic & Trauma',
    ),
  ];
}
