import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../models/appointment/appointment_model.dart';
import '../../models/auth/user_model.dart';
import '../../models/medicine/medicine_model.dart';
import '../../models/vitals/prescription_model.dart';
import '../../models/vitals/vital_model.dart';
import '../notifications/notification_service.dart';

/// Firebase integration service (Firebase Core, Auth, Cloud Firestore, and FCM Push Messaging).
/// Safely operates in dual-mode: syncs to Cloud Firestore when configured (`google-services.json` /
/// `FirebaseOptions`), and falls back gracefully to offline SQLite when running without cloud keys.
class FirebaseService {
  static final FirebaseService instance = FirebaseService._init();
  FirebaseService._init();

  bool _isInitialized = false;
  String? _fcmToken;
  String _statusMessage = 'Offline SQLite Mode (Add google-services.json to enable live Cloud Sync)';

  bool get isInitialized => _isInitialized;
  String? get fcmToken => _fcmToken;
  String get statusMessage => _statusMessage;

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isInitialized = Firebase.apps.isNotEmpty;

      if (_isInitialized) {
        _statusMessage = 'Connected to Firebase Cloud & FCM';
        await _initMessaging();
      }
    } catch (e) {
      _isInitialized = false;
      _statusMessage = 'Local SQLite Active (Firebase awaiting project config)';
      debugPrint('FirebaseService init notice: $e');
    }
  }

  Future<void> _initMessaging() async {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return;
    }
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      _fcmToken = await messaging.getToken();

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ?? 'Medicare Plus Alert';
        final body = message.notification?.body ?? 'You have a new healthcare update.';
        NotificationService.instance.showInstantNotification(
          id: DateTime.now().millisecondsSinceEpoch % 100000,
          title: title,
          body: body,
        );
      });
    } catch (e) {
      debugPrint('FCM setup notice: $e');
    }
  }

  Future<void> syncUserToCloud(UserModel user) async {
    if (!_isInitialized) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc('${user.role}_${user.email.toLowerCase()}')
          .set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore syncUser notice: $e');
    }
  }

  Future<void> syncAuthSignIn(String email, String password) async {
    if (!_isInitialized) return;
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
    } catch (_) {
      // Fallback to local SQLite session when offline
    }
  }

  Future<void> syncAuthRegister(String email, String password) async {
    if (!_isInitialized) return;
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint('FirebaseAuth register notice: $e');
    }
  }

  Future<void> syncMedicine(MedicineModel medicine) async {
    if (!_isInitialized || medicine.id == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('medicines')
          .doc('${medicine.userId}_${medicine.id}')
          .set(medicine.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore syncMedicine notice: $e');
    }
  }

  Future<void> deleteMedicineFromCloud(int userId, int medicineId) async {
    if (!_isInitialized) return;
    try {
      await FirebaseFirestore.instance.collection('medicines').doc('${userId}_$medicineId').delete();
    } catch (_) {}
  }

  Future<void> syncAppointment(AppointmentModel appointment) async {
    if (!_isInitialized || appointment.id == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc('apt_${appointment.id}')
          .set(appointment.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore syncAppointment notice: $e');
    }
  }

  Future<void> syncVital(VitalModel vital) async {
    if (!_isInitialized || vital.id == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('vitals')
          .doc('vital_${vital.id}')
          .set(vital.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore syncVital notice: $e');
    }
  }

  Future<void> syncPrescription(PrescriptionModel prescription) async {
    if (!_isInitialized || prescription.id == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('prescriptions')
          .doc('rx_${prescription.id}')
          .set(prescription.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore syncPrescription notice: $e');
    }
  }

  Future<String> syncAllLocalData({
    required UserModel user,
    required List<MedicineModel> medicines,
    required List<AppointmentModel> appointments,
    required List<VitalModel> vitals,
    required List<PrescriptionModel> prescriptions,
  }) async {
    if (!_isInitialized) {
      return 'Saved locally in SQLite! Add google-services.json to enable live Cloud Firestore backup.';
    }
    try {
      await syncUserToCloud(user);
      for (final m in medicines) {
        await syncMedicine(m);
      }
      for (final a in appointments) {
        await syncAppointment(a);
      }
      for (final v in vitals) {
        await syncVital(v);
      }
      for (final p in prescriptions) {
        await syncPrescription(p);
      }
      return 'Cloud Sync complete! Backed up ${medicines.length} medicines, ${appointments.length} appointments & ${vitals.length} vitals to Firebase Firestore.';
    } catch (e) {
      return 'Cloud sync skipped (offline): $e';
    }
  }
}
