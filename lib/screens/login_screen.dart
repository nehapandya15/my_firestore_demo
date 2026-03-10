import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:my_firestore_demo/constants/app_string.dart';

import '../components/RoleSegmentSelector.dart';

Future<void> _onDoctorLogin(BuildContext context, String doctorId) async {
  final token = await FirebaseMessaging.instance.getToken();

  if (token != null) {
    await FirebaseFirestore.instance.collection('doctors').doc(doctorId).update(
      {'fcmToken': token},
    );
  }

  Navigator.pushNamedAndRemoveUntil(
    context,
    '/doctorDashboard',
    (route) => false,
    arguments: doctorId,
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  UserRole selectedRole = UserRole.doctor;
  String? selectedUserId;
  bool isLoading = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Navigate to dashboard based on role
  void login() {
    if (selectedUserId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppStrings.selectUser)));
      return;
    } else {
      if (selectedRole == UserRole.doctor) {
        _onDoctorLogin(context, selectedUserId ?? "");
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/patientDashboard',
          (route) => false,
          arguments: selectedUserId,
        );
      }
    }
  }

  // Toggle between login and registration
  void goToRegistration() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/roleSelection',
      (route) => false,
    ); // existing registration flow
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade500,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),

                  RoleSegmentSelector(
                    initialRole: selectedRole,
                    onRoleChanged: (role) {
                      setState(() {
                        selectedRole = role;
                        selectedUserId = null; // reset dropdown
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // User dropdown (depends on selectedRole)
                  StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection(
                          selectedRole == UserRole.doctor
                              ? 'doctors'
                              : 'patients',
                        )
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final users = snapshot.data!.docs;

                      return DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: selectedRole == UserRole.doctor
                              ? "Select Doctor"
                              : "Select Patient",
                          border: const OutlineInputBorder(),
                        ),
                        value: selectedUserId,
                        items: users.map((doc) {
                          final name = doc['name'] ?? '';
                          return DropdownMenuItem(
                            value: doc.id,
                            child: Text(name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedUserId = value;
                          });
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // Login button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : login,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(AppStrings.login),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Toggle to Registration
                  TextButton(
                    onPressed: goToRegistration,
                    child: const Text(AppStrings.dontHaveAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
