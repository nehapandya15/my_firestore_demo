import 'package:cloud_firestore/cloud_firestore.dart';

class Doctor {
  final String doctorId;
  final String name;
  final String fcmToken;

  Doctor({
    required this.doctorId,
    required this.name,
    required this.fcmToken,
  });

  factory Doctor.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Doctor(
      doctorId: data['doctorId'] ?? doc.id,
      name: data['name'] ?? '',
      fcmToken: data['fcmToken'] ?? '',
    );
  }

  // Convert Doctor object to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'doctorId': doctorId,
      'name': name,
      'fcmToken': fcmToken,
    };
  }
}