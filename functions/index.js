const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();
const messaging = admin.messaging();

// Run every 5 minutes
exports.checkMissedCheckIns = functions.pubsub
  .schedule("every 5 minutes")
  .onRun(async (context) => {
    const now = admin.firestore.Timestamp.now();
    const oneHourAgo = new Date(now.toDate().getTime() - 60 * 60 * 1000);

    const patientsSnapshot = await db.collection("patients").get();

    const notifications = [];

    patientsSnapshot.forEach((doc) => {
      const data = doc.data();
      const lastCheckIn = data.lastCheckIn ? data.lastCheckIn.toDate() : new Date(0);

      // If patient missed check-in
      if (lastCheckIn < oneHourAgo) {
        const doctorId = data.doctorId;
        const patientName = data.name;

        notifications.push({ doctorId, patientName });
      }
    });

    // Send FCM to each doctor
    for (const n of notifications) {
      const doctorDoc = await db.collection("doctors").doc(n.doctorId).get();
      if (!doctorDoc.exists) continue;

      const fcmToken = doctorDoc.data().fcmToken;
      if (!fcmToken) continue;

      const message = {
        token: fcmToken,
        notification: {
          title: "Missed Patient Check-In",
          body: `${n.patientName} has not checked in for over 1 hour`,
        },
      };

      try {
        await messaging.send(message);
        console.log(`Notification sent to doctor ${n.doctorId}`);
      } catch (err) {
        console.error("Error sending FCM:", err);
      }
    }

    return null;
  });