class AppStrings {

  //Titles
  static const String appTitle = "Doctor Patient Check-In";
  static const String selectRole = "Select Role";
  static const String registerDoctor = "Register as Doctor";
  static const String registerPatient = "Register as Patient";
  static const String doctorRegistration = "Doctor Registration";
  static const String patientRegistration = "Patient Registration";
  static const String welcome = "Welcome";
  static const String doctorDashboard = "Doctor Dashboard";
  static const String patientDashboard = "Patient Dashboard";

  //Strings
  static const String doctorName ="Doctor Name";
  static const String patientName ="Patient Name";
  static const String register ="Register";
  static const String selectDoctor ="Select Doctor";
  static const String login ="Login";
  static const String doctor = "Doctor";
  static const String patient = "Patient";
  static const String alreadyHaveAccount = "Already have an account? Login";
  static const String dontHaveAccount = "Don't have an account? Register";

  //Dynamic strings
  static String lastCheckIn(String time) => "Last Check-In: $time";

  //Error messages
  static const String emptyDoctorName = "Please enter doctor name";
  static const String emptyPatientDetails = "Enter name and select doctor";
  static const String noPatients = "No patients assigned yet";
  static const String selectUser = "Please select a user to login";
}