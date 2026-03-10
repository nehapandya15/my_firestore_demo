import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init() async {

    // Request permission
    NotificationSettings settings =
    await _messaging.requestPermission();

    print("Permission: ${settings.authorizationStatus}");

    // Get device token
    String? token = await _messaging.getToken();

    print("FCM Token: $token");

    // Foreground message listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {

      print("Notification Received");

      if (message.notification != null) {
        print("Title: ${message.notification!.title}");
        print("Body: ${message.notification!.body}");
      }
    });
  }
}