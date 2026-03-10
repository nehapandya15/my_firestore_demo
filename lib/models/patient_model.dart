import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String patientId;
  final String name;
  final String doctorId;
  final DateTime lastCheckIn;

  Patient({
    required this.patientId,
    required this.name,
    required this.doctorId,
    required this.lastCheckIn,
  });

  factory Patient.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Patient(
      patientId: data['patientId'] ?? doc.id,
      name: data['name'] ?? '',
      doctorId: data['doctorId'] ?? '',
      lastCheckIn: (data['lastCheckIn'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'name': name,
      'doctorId': doctorId,
      'lastCheckIn': Timestamp.fromDate(lastCheckIn),
    };
  }

  Patient copyWith({
    String? patientId,
    String? name,
    String? doctorId,
    DateTime? lastCheckIn,
  }) {
    return Patient(
      patientId: patientId ?? this.patientId,
      name: name ?? this.name,
      doctorId: doctorId ?? this.doctorId,
      lastCheckIn: lastCheckIn ?? this.lastCheckIn,
    );
  }
}