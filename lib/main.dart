
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    debugPrint('✅ Firebase initialized successfully.');
  } catch (e, stackTrace) {
    debugPrint('❌ Firebase.initializeApp() failed: $e');
    debugPrintStack(stackTrace: stackTrace);
    rethrow;
  }

  runApp(const SmartThermalSockApp());
}
