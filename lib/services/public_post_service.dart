import 'package:cloud_firestore/cloud_firestore.dart';

class PublicPostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> getUserPosts(String uid) {
    return _firestore
        .collection('posts')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['postId'] = doc.id;
        return data;
      }).toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getActorPosts(String actorId) {
    return _firestore
        .collection('posts')
        .where('userId', isEqualTo: actorId)
        .where('postType', isEqualTo: 'experience')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['postId'] = doc.id;
        return data;
      }).toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getDirectorCastingPosts(String directorId) {
    return _firestore
        .collection('posts')
        .where('userId', isEqualTo: directorId)
        .where('postType', isEqualTo: 'casting')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['postId'] = doc.id;
        return data;
      }).toList();
    });
  }
}
