import 'package:flutter/material.dart';
import '../../models/vitals/prescription_model.dart';
import '../../models/vitals/vital_model.dart';
import '../../services/database/database_service.dart';
import '../../services/firebase/firebase_service.dart';

/// MVC Controller managing health vitals, digital prescriptions/lab reports, and BMI calculation.
class VitalsController extends ChangeNotifier {
  List<VitalModel> _vitals = [];
  List<PrescriptionModel> _prescriptions = [];
  bool _isLoading = false;

  List<VitalModel> get vitals => _vitals;
  List<PrescriptionModel> get prescriptions => _prescriptions;
  bool get isLoading => _isLoading;

  Future<void> loadVitals(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _vitals = await DatabaseService.instance.getVitals(userId);
      _prescriptions = await DatabaseService.instance.getPrescriptions(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addVital(VitalModel vital) async {
    final id = await DatabaseService.instance.insertVital(vital);
    await FirebaseService.instance.syncVital(
      VitalModel(
        id: id,
        userId: vital.userId,
        type: vital.type,
        value: vital.value,
        unit: vital.unit,
        status: vital.status,
        recordedAt: vital.recordedAt,
      ),
    );
    await loadVitals(vital.userId);
  }

  Future<void> deleteVital(int id, int userId) async {
    await DatabaseService.instance.deleteVital(id);
    await loadVitals(userId);
  }

  Future<void> addPrescription(PrescriptionModel item) async {
    final id = await DatabaseService.instance.insertPrescription(item);
    await FirebaseService.instance.syncPrescription(
      PrescriptionModel(
        id: id,
        userId: item.userId,
        doctorName: item.doctorName,
        hospitalName: item.hospitalName,
        diagnosis: item.diagnosis,
        medicinesList: item.medicinesList,
        date: item.date,
        notes: item.notes,
        category: item.category,
      ),
    );
    await loadVitals(item.userId);
  }

  Future<void> deletePrescription(int id, int userId) async {
    await DatabaseService.instance.deletePrescription(id);
    await loadVitals(userId);
  }

  /// Calculates Body Mass Index and returns score + clinical category.
  Map<String, dynamic> calculateBmi({required double weightKg, required double heightCm}) {
    if (heightCm <= 0) {
      return {'bmi': 0.0, 'category': 'Invalid', 'status': 'Normal'};
    }
    final heightM = heightCm / 100.0;
    final bmi = weightKg / (heightM * heightM);

    String category;
    String status;
    if (bmi < 18.5) {
      category = 'Underweight';
      status = 'Low';
    } else if (bmi < 25.0) {
      category = 'Normal Weight';
      status = 'Normal';
    } else if (bmi < 30.0) {
      category = 'Overweight';
      status = 'Warning';
    } else {
      category = 'Obese';
      status = 'High';
    }

    return {
      'bmi': bmi,
      'category': category,
      'status': status,
    };
  }
}
