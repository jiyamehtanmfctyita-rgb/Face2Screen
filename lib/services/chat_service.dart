import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get stream of chats for a specific user
  Stream<List<ChatModel>> getChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatModel.fromMap(doc.data(), doc.id))
          .toList()
        ..sort((a, b) {
          if (a.lastMessageTime == null) return 1;
          if (b.lastMessageTime == null) return -1;
          return b.lastMessageTime!.compareTo(a.lastMessageTime!);
        });
    });
  }

  // Get stream of messages for a specific chat
  Stream<List<MessageModel>> getMessages(String chatId) {
    if (chatId.isEmpty) return Stream.value([]);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Send a message and update the parent chat document
  Future<void> sendMessage(String chatId, String senderId, String receiverId, String text) async {
    if (chatId.isEmpty || senderId.isEmpty || receiverId.isEmpty || text.trim().isEmpty) return;
    
    try {
      final chatRef = _firestore.collection('chats').doc(chatId);
      
      // Get current chat data
      final chatDoc = await chatRef.get();
      if (!chatDoc.exists) return;
      
      final List<String> participants = List<String>.from(chatDoc.data()?['participants'] ?? []);
      Map<String, int> unreadCounts = Map<String, int>.from(chatDoc.data()?['unreadCounts'] ?? {});
      
      // Update unread count for receiver only
      for (var memberId in participants) {
        if (memberId != senderId) {
          unreadCounts[memberId] = (unreadCounts[memberId] ?? 0) + 1;
        }
      }

      // Create message data
      final messageData = {
        'senderId': senderId,
        'receiverId': receiverId,
        'text': text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
      };

      // Use batch to ensure atomic operations
      final batch = _firestore.batch();
      
      // Add message to subcollection
      final messageRef = chatRef.collection('messages').doc();
      batch.set(messageRef, messageData);
      
      // Update parent chat with latest message info
      batch.update(chatRef, {
        'lastMessage': text.trim(),
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCounts': unreadCounts,
      });
      
      // Commit batch for instant update
      await batch.commit();
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }

  // Mark messages as seen for a user
  Future<void> markAsSeen(String chatId, String userId) async {
    if (chatId.isEmpty || userId.isEmpty) return;
    final chatRef = _firestore.collection('chats').doc(chatId);
    
    // Update unread count for the user in the main chat document
    final chatDoc = await chatRef.get();
    Map<String, int> unreadCounts = Map<String, int>.from(chatDoc.data()?['unreadCounts'] ?? {});
    unreadCounts[userId] = 0;
    await chatRef.update({'unreadCounts': unreadCounts});

    // Mark individual messages as read where receiverId is current user
    final messagesSnapshot = await chatRef
        .collection('messages')
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    if (messagesSnapshot.docs.isNotEmpty) {
      final batch = _firestore.batch();
      for (var doc in messagesSnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    }
  }

  // Create a new chat or return existing one between two users
  Future<String> createOrGetChat(String userId1, String userId2) async {
    // Search for existing chat with these exact participants
    final existing = await _firestore
        .collection('chats')
        .where('participants', arrayContains: userId1)
        .get();

    for (var doc in existing.docs) {
      List<String> participants = List<String>.from(doc.data()['participants']);
      if (participants.contains(userId2) && participants.length == 2) {
        return doc.id;
      }
    }

    // Create new if not found
    final docRef = await _firestore.collection('chats').add({
      'participants': [userId1, userId2],
      'lastMessage': '',
      'lastMessageTime': null,
      'unreadCounts': {userId1: 0, userId2: 0},
    });

    return docRef.id;
  }

  // Legacy method removed - use getChats(userId) instead
}
