import 'package:cloud_firestore/cloud_firestore.dart';

class SocialService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> followUser(String followerId, String followingId) async {
    if (followerId.isEmpty || followingId.isEmpty) return;
    final batch = _firestore.batch();

    // Add to following of follower
    final followingRef = _firestore
        .collection('following')
        .doc(followerId)
        .collection('userFollowing')
        .doc(followingId);
    batch.set(followingRef, {'timestamp': FieldValue.serverTimestamp()});

    // Add to followers of followed
    final followersRef = _firestore
        .collection('followers')
        .doc(followingId)
        .collection('userFollowers')
        .doc(followerId);
    batch.set(followersRef, {'timestamp': FieldValue.serverTimestamp()});

    await batch.commit();
  }

  Future<void> unfollowUser(String followerId, String followingId) async {
    if (followerId.isEmpty || followingId.isEmpty) return;
    final batch = _firestore.batch();

    final followingRef = _firestore
        .collection('following')
        .doc(followerId)
        .collection('userFollowing')
        .doc(followingId);
    batch.delete(followingRef);

    final followersRef = _firestore
        .collection('followers')
        .doc(followingId)
        .collection('userFollowers')
        .doc(followerId);
    batch.delete(followersRef);

    await batch.commit();
  }

  Stream<bool> isFollowing(String followerId, String followingId) {
    if (followerId.isEmpty || followingId.isEmpty) return Stream.value(false);
    return _firestore
        .collection('following')
        .doc(followerId)
        .collection('userFollowing')
        .doc(followingId)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  Stream<Map<String, int>> getFollowStats(String uid) {
    if (uid.isEmpty) return Stream.value({'followers': 0, 'following': 0});
    return _firestore
        .collection('followers')
        .doc(uid)
        .collection('userFollowers')
        .snapshots()
        .asyncMap((followersSnap) async {
      final followingSnap = await _firestore
          .collection('following')
          .doc(uid)
          .collection('userFollowing')
          .get();
          
      return {
        'followers': followersSnap.docs.length,
        'following': followingSnap.docs.length,
      };
    });
  }
}
