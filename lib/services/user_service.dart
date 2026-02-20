import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Real-time search for users by name or username (excluding current user)
  Stream<List<UserModel>> searchUsers(String query, {String? currentUserId}) {
    if (query.isEmpty) return Stream.value([]);
    
    final q = query.toLowerCase();
    
    return _firestore
        .collection('users')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .where((user) {
                // Exclude current user from search results
                if (currentUserId != null && user.uid == currentUserId) {
                  return false;
                }
                return user.name.toLowerCase().contains(q) || 
                       user.username.toLowerCase().contains(q);
              })
              .toList();
        });
  }

  // Fetch a single user's public data
  Stream<UserModel?> getUserProfile(String uid) {
    if (uid.isEmpty) return Stream.value(null);
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return null;
          return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        });
  }
}
