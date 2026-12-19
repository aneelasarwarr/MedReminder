import 'package:flutter/material.dart';
import '../../models/medicine/medicine_model.dart';
import '../../models/wellness/notification_log_model.dart';
import '../../services/database/database_service.dart';
import '../../services/firebase/firebase_service.dart';
import '../../services/notifications/notification_service.dart';

/// MVC Controller managing medicines CRUD, stock tracking, time-of-day grouping, and alarms.
class MedicineController extends ChangeNotifier {
  List<MedicineModel> _medicines = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedFilter = 'All';
  String _selectedTimePeriod = 'All'; // All, Morning, Afternoon, Evening, Night

  List<MedicineModel> get allMedicines => _medicines;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedFilter => _selectedFilter;
  String get selectedTimePeriod => _selectedTimePeriod;

  int get totalCount => _medicines.length;
  int get takenCount => _medicines.where((m) => m.isTaken).length;
  int get pendingCount => totalCount - takenCount;
  int get lowStockCount => _medicines.where((m) => m.isLowStock).length;
  int get adherenceRate => totalCount == 0 ? 100 : ((takenCount / totalCount) * 100).round();

  List<MedicineModel> get filteredMedicines {
    var result = List<MedicineModel>.from(_medicines);

    if (_selectedFilter == 'Pending') {
      result = result.where((m) => !m.isTaken).toList();
    } else if (_selectedFilter == 'Taken') {
      result = result.where((m) => m.isTaken).toList();
    } else if (_selectedFilter == 'Low Stock') {
      result = result.where((m) => m.isLowStock).toList();
    }

    if (_selectedTimePeriod != 'All') {
      result = result.where((m) => m.timeSlotPeriod == _selectedTimePeriod).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((m) =>
              m.name.toLowerCase().contains(q) ||
              m.dosage.toLowerCase().contains(q) ||
              m.type.toLowerCase().contains(q))
          .toList();
    }
    return result;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void setTimePeriod(String period) {
    _selectedTimePeriod = period;
    notifyListeners();
  }

  Future<void> loadMedicines(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _medicines = await DatabaseService.instance.getMedicines(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addOrUpdateMedicine(MedicineModel med) async {
    int medId;
    final isEditing = med.id != null;

    if (isEditing) {
      await DatabaseService.instance.updateMedicine(med);
      medId = med.id!;
    } else {
      medId = await DatabaseService.instance.insertMedicine(med);
    }

    final savedMed = med.copyWith(id: medId);
    await FirebaseService.instance.syncMedicine(savedMed);

    if (med.reminderEnabled) {
      await NotificationService.instance.scheduleDailyMedicineReminder(
        id: medId,
        medicineName: med.name,
        dosage: med.dosage,
        timeStr: med.time,
        mealRelation: med.mealRelation,
      );
      await _logNotification(
        userId: med.userId,
        title: isEditing ? 'Reminder Updated ⏰' : 'Reminder Scheduled ⏰',
        body: '${med.name} (${med.dosage}) set for ${med.time} • ${med.mealRelation}.',
        type: 'Medicine',
      );
    } else {
      await NotificationService.instance.cancelNotification(medId);
    }

    await loadMedicines(med.userId);
  }

  Future<void> toggleMedicineTaken(MedicineModel med, bool isTaken) async {
    if (med.id == null) return;
    int updatedStock = med.stockCount;
    if (isTaken && updatedStock > 0) {
      updatedStock -= 1;
    } else if (!isTaken) {
      updatedStock += 1;
    }

    await DatabaseService.instance.toggleMedicineTaken(med.id!, isTaken, updatedStock);
    await FirebaseService.instance.syncMedicine(med.copyWith(isTaken: isTaken, stockCount: updatedStock));

    if (isTaken && updatedStock <= 5) {
      await NotificationService.instance.showInstantNotification(
        id: 5000 + med.id!,
        title: 'Low Medicine Stock Alert ⚠️',
        body: 'Only $updatedStock doses left for ${med.name}. Please refill soon!',
      );
      await _logNotification(
        userId: med.userId,
        title: 'Low Stock Alert ⚠️',
        body: 'Only $updatedStock doses remaining for ${med.name}.',
        type: 'Medicine',
      );
    }

    await loadMedicines(med.userId);
  }

  Future<void> refillStock(MedicineModel med, {int addAmount = 14}) async {
    if (med.id == null) return;
    final newStock = med.stockCount + addAmount;
    await DatabaseService.instance.refillMedicineStock(med.id!, newStock);
    await FirebaseService.instance.syncMedicine(med.copyWith(stockCount: newStock));
    await loadMedicines(med.userId);
  }

  Future<void> deleteMedicine(MedicineModel med) async {
    if (med.id == null) return;
    await DatabaseService.instance.deleteMedicine(med.id!);
    await FirebaseService.instance.deleteMedicineFromCloud(med.userId, med.id!);
    await NotificationService.instance.cancelNotification(med.id!);
    await loadMedicines(med.userId);
  }

  Future<void> _logNotification({
    required int userId,
    required String title,
    required String body,
    required String type,
  }) async {
    final now = DateTime.now();
    final timeStr =
        'Today, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    await DatabaseService.instance.insertNotificationLog(
      NotificationLogModel(
        userId: userId,
        title: title,
        body: body,
        type: type,
        createdAt: timeStr,
      ),
    );
  }
}
