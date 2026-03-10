import 'package:flutter/material.dart';
import 'package:my_firestore_demo/constants/app_string.dart';
import 'package:my_firestore_demo/screens/login_screen.dart';
import 'package:my_firestore_demo/screens/patient_dashboard.dart';
import 'package:my_firestore_demo/screens/role_selection_screen.dart';
import 'package:my_firestore_demo/screens/doctor_dashboard.dart';
import 'package:my_firestore_demo/screens/doctor_registration_screen.dart';
import 'package:my_firestore_demo/screens/patient_registration_screen.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/roleSelection',
      routes: {
        '/roleSelection': (context) => RoleSelectionScreen(),
        '/login': (context) => LoginScreen(),
        '/doctorRegister': (context) => DoctorRegistrationScreen(),
        '/patientRegister': (context) => PatientRegistrationScreen(),
        '/doctorDashboard': (context) => DoctorDashboardScreen(),
        '/patientDashboard': (context) => PatientDashboardScreen(),
      },
    );
  }
} /*

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:my_firestore_demo/home_page.dart';
import 'NotificationService.dart';

Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print("Background message received");
  print(message.notification?.title);
}

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

  // Initialize notification service
  await NotificationService().init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: HomePage());
  }
}
*/
