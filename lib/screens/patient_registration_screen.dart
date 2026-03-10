import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_firestore_demo/constants/app_string.dart';

import '../models/patient_model.dart';

class PatientRegistrationScreen extends StatefulWidget {
  const PatientRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<PatientRegistrationScreen> createState() =>
      _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState extends State<PatientRegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? selectedDoctorId;
  bool isLoading = false;

  Future<void> registerPatient() async {
    final name = _nameController.text.trim();

    if (name.isEmpty || selectedDoctorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.emptyPatientDetails)),
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      DocumentReference docRef =
      FirebaseFirestore.instance.collection('patients').doc();

      Patient patient = Patient(
        patientId: docRef.id,
        name: _nameController.text.trim(),
        doctorId: selectedDoctorId!,
        lastCheckIn: DateTime.now(),
      );

      await docRef.set(patient.toMap());

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/patientDashboard', (route) => false,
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
        title: const Text(AppStrings.patientRegistration),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: AppStrings.patientName,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('doctors').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final doctors = snapshot.data!.docs;

                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: AppStrings.selectDoctor,
                    border: OutlineInputBorder(),
                  ),
                  value: selectedDoctorId,
                  items: doctors.map((doc) {
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(doc['name']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedDoctorId = value;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : registerPatient,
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
