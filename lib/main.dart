git initimport 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'controllers/appointment/appointment_controller.dart';
import 'controllers/auth/auth_controller.dart';
import 'controllers/medicine/medicine_controller.dart';
import 'controllers/vitals/vitals_controller.dart';
import 'controllers/wellness/wellness_controller.dart';
import 'services/database/database_service.dart';
import 'services/firebase/firebase_service.dart';
import 'services/notifications/notification_service.dart';
import 'theme/app_theme.dart';
import 'views/splash/splash_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  try {
    await DatabaseService.instance.database;
    await NotificationService.instance.init();
    await FirebaseService.instance.init();
  } catch (e) {
    debugPrint('Startup service notice: $e');
  }

  runApp(const MedicareApp());
}

class MedicareApp extends StatelessWidget {
  const MedicareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => MedicineController()),
        ChangeNotifierProvider(create: (_) => AppointmentController()),
        ChangeNotifierProvider(create: (_) => VitalsController()),
        ChangeNotifierProvider(create: (_) => WellnessController()),
      ],
      child: MaterialApp(
        title: 'Medicare Plus - Medicine Reminder & Healthcare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashView(),
      ),
    );
  }
}
