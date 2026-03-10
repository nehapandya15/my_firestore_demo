import 'package:flutter/material.dart';
import 'package:my_firestore_demo/constants/app_string.dart';

enum UserRole { doctor, patient }

class RoleSegmentSelector extends StatefulWidget {
  final ValueChanged<UserRole> onRoleChanged;
  final UserRole initialRole; // allow default selection from parent

  const RoleSegmentSelector({
    super.key,
    required this.onRoleChanged,
    this.initialRole = UserRole.doctor, // default Doctor
  });

  @override
  State<RoleSegmentSelector> createState() => _RoleSegmentSelectorState();
}

class _RoleSegmentSelectorState extends State<RoleSegmentSelector> {
  late UserRole selectedRole;

  @override
  void initState() {
    super.initState();
    selectedRole = widget.initialRole;
  }

  @override
  Widget build(BuildContext context) {
    return ToggleButtons(
      isSelected: [
        selectedRole == UserRole.doctor,
        selectedRole == UserRole.patient,
      ],
      borderRadius: BorderRadius.circular(8),
      selectedColor: Colors.white,
      fillColor: Colors.cyan,
      color: Colors.black87,
      textStyle: const TextStyle(fontWeight: FontWeight.w500),
      onPressed: (index) {
        setState(() {
          selectedRole = index == 0 ? UserRole.doctor : UserRole.patient;
        });
        widget.onRoleChanged(selectedRole); // notify parent
      },
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(AppStrings.doctor),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(AppStrings.patient),
        ),
      ],
    );
  }
}