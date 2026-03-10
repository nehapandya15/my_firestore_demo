import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_firestore_demo/constants/app_string.dart';

import '../models/doctor_model.dart';
import '../models/patient_model.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late String patientId;
  Patient? patientData;
  bool isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    patientId = ModalRoute.of(context)!.settings.arguments as String;
    _loadPatientData();
  }

  Future<void> _loadPatientData() async {
    final doc = await _firestore.collection('patients').doc(patientId).get();
    if (doc.exists) {
      setState(() {
        patientData = Patient.fromDocument(doc);
      });
      _checkMissedCheckIn(patientData!);
    }
  }

  Future<void> _checkIn() async {
    setState(() => isLoading = true);

    final now = DateTime.now();

    await _firestore.collection('patients').doc(patientId).update({
      'lastCheckIn': now,
    });

    setState(() {
      patientData = patientData!.copyWith(lastCheckIn: now);
      isLoading = false;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Check-in recorded!")));
  }

  Future<void> _checkMissedCheckIn(Patient patient) async {
    final lastCheckIn = patient.lastCheckIn;
    final now = DateTime.now();

    if (now.difference(lastCheckIn).inMinutes > 60) {
      final doctorDoc = await _firestore
          .collection('doctors')
          .doc(patient.doctorId)
          .get();
      if (doctorDoc.exists) {
        final doctor = Doctor.fromDocument(doctorDoc);
        final fcmToken = doctor.fcmToken;
        if (fcmToken.isNotEmpty) {
          await _sendPushNotification(fcmToken, patient.name);
        }
      }
    }
  }

  Future<void> _sendPushNotification(String token, String patientName) async {
    print("Send FCM to doctor $token: $patientName missed check-in!");
  }

  @override
  Widget build(BuildContext context) {
    if (patientData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final lastCheckInFormatted = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(patientData!.lastCheckIn.toLocal());

    return Scaffold(
      appBar: AppBar(title: const Text("Patient Dashboard"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Card with patient info
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Patient name
                    Text(
                      patientData!.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Last check-in
                    Text(
                      AppStrings.lastCheckIn(lastCheckInFormatted),
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 50),

            // "I'm OK" button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : _checkIn,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.cyan,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("I'm OK", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
