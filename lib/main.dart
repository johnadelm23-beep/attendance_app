import 'package:attendance_app/app.dart';
import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  setupServiceLocator();
  runApp(App());
}
