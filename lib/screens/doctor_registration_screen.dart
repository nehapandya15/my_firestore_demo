import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:my_firestore_demo/constants/app_string.dart';

import '../models/doctor_model.dart';

Future<String?> getFcmToken() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  String? token = await messaging.getToken();
  return token;
}

class DoctorRegistrationScreen extends StatefulWidget {
  const DoctorRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<DoctorRegistrationScreen> createState() =>
      _DoctorRegistrationScreenState();
}

class _DoctorRegistrationScreenState extends State<DoctorRegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;

  Future<void> registerDoctor() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppStrings.emptyDoctorName)));
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      DocumentReference docRef = FirebaseFirestore.instance
          .collection('doctors')
          .doc();

      Doctor doctor = Doctor(
        doctorId: docRef.id,
        name: _nameController.text.trim(),
        fcmToken: await fcmToken ?? '',
      );

      await docRef.set(doctor.toMap());

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/doctorDashboard',
        (route) => false,
        arguments: docRef.id,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.doctorRegistration),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 40),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: AppStrings.doctorName,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : registerDoctor,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(AppStrings.register),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
