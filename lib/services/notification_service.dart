import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  // --- Firestore CRUD ---
  Future<void> addNotification(CampusNotification notification) async {
    await _db.collection('notifications').add(notification.toMap());
  }

  Stream<List<CampusNotification>> getNotifications() {
    return _db.collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => CampusNotification.fromFirestore(doc))
        .toList());
  }

  Future<void> deleteNotification(String id) async {
    await _db.collection('notifications').doc(id).delete();
  }

  // Unread Count & Mark as Read ---
  Stream<int> getUnreadCount() {
    return _db.collection('notifications')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<void> markAsRead(String id) async {
    await _db.collection('notifications').doc(id).update({'isRead': true});
  }

  // --- FCM Setup ---
  Future<void> initializeFCM() async {
    await _fcm.requestPermission();

    String? token = await _fcm.getToken();
    print("Token received: $token");

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showLocalNotification(
          message.notification!.title ?? 'New Alert',
          message.notification!.body ?? '',
        );
      }
    });
  }

  void _showLocalNotification(String title, String body) {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'campusos_channel', 'CampusOS Notifications',
      importance: Importance.max, priority: Priority.high,
    );

    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

    _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformDetails,
    );
  }
}