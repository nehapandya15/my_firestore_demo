import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_firestore_demo/constants/app_string.dart';

import '../models/patient_model.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final doctorId = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.doctorDashboard),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('patients')
            .where('doctorId', isEqualTo: doctorId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();

          final patients = snapshot.data!.docs
              .map((doc) => Patient.fromDocument(doc))
              .toList();
          if (patients.isEmpty) {
            return const Center(
              child: Text(
                AppStrings.noPatients,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }
          return ListView.builder(
            itemCount: patients.length,
            itemBuilder: (context, index) {
              final patient = patients[index];
              final isLate =
                  DateTime.now().difference(patient.lastCheckIn).inMinutes > 1;

              return ListTile(
                title: Text(patient.name),
                subtitle: Text(
                  AppStrings.lastCheckIn(
                    DateFormat(
                      'yyyy-MM-dd HH:mm',
                    ).format(patient.lastCheckIn.toLocal()),
                  ),
                ),
                trailing: Icon(
                  isLate ? Icons.warning : Icons.check_circle,
                  color: isLate ? Colors.red : Colors.green,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
