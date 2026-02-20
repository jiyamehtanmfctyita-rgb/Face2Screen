import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send a notification
  Future<void> sendNotification({
    required String recipientId,
    required String title,
    required String body,
    required String type,
    String? relatedId,
  }) async {
    if (recipientId.isEmpty) return;

    try {
      final notification = NotificationModel(
        id: '',
        recipientId: recipientId,
        title: title,
        body: body,
        type: type,
        isRead: false, // Default to unread
        timestamp: DateTime.now(),
        relatedId: relatedId,
      );

      await _firestore.collection('notifications').add(notification.toMap());
    } catch (e) {
      // Fail silently for notifications to not disrupt main flow
      print("Error sending notification: $e");
    }
  }

  // Stream of notifications for a user
  Stream<List<NotificationModel>> getUserNotifications(String userId) {
    if (userId.isEmpty) return Stream.value([]);
    
    return _firestore
        .collection('notifications')
        .where('recipientId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    if (notificationId.isEmpty) return;
    await _firestore
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }
  
  // Mark all as read
  Future<void> markAllAsRead(String userId) async {
     if (userId.isEmpty) return;
     final batch = _firestore.batch();
     final unread = await _firestore
         .collection('notifications')
         .where('recipientId', isEqualTo: userId)
         .where('isRead', isEqualTo: false)
         .get();
         
     for (var doc in unread.docs) {
       batch.update(doc.reference, {'isRead': true});
     }
     await batch.commit();
  }
  
  // Get unread count
  Stream<int> getUnreadCount(String userId) {
    if (userId.isEmpty) return Stream.value(0);
    return _firestore
        .collection('notifications')
        .where('recipientId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
