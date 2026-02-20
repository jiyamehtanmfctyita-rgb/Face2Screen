import 'package:cloud_firestore/cloud_firestore.dart';

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createPost({
    required String actorId,
    required String actorName,
    required String projectTitle,
    required String projectType,
    required String roleName,
    required String director,
    required String year,
    required String description,
    String? imageUrl,
  }) async {
    if (actorId.isEmpty) return;
    await _firestore.collection('posts').add({
      'userId': actorId,
      'actorId': actorId,
      'actorName': actorName,
      'userRole': 'actor',
      'postType': 'experience',
      'content': description,
      'projectTitle': projectTitle,
      'projectType': projectType,
      'roleName': roleName,
      'director': director,
      'year': year,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getAllPosts() {
    return _firestore
        .collection('posts')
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
    if (actorId.isEmpty) return Stream.value([]);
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

  // --- CASTING POSTS (FOR DIRECTORS) ---

  Future<void> createCastingPost({
    required String directorId,
    required String directorName,
    required String projectTitle,
    required String role,
    required String ageRange,
    required String description,
    String? imageUrl,
  }) async {
    if (directorId.isEmpty) return;
    await _firestore.collection('posts').add({
      'userId': directorId,
      'directorId': directorId,
      'directorName': directorName,
      'userRole': 'director',
      'postType': 'casting',
      'content': description,
      'projectTitle': projectTitle,
      'role': role,
      'ageRange': ageRange,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getDirectorCastingPosts(String directorId) {
    if (directorId.isEmpty) return Stream.value([]);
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

  Stream<List<Map<String, dynamic>>> getAllCastingPosts() {
    return _firestore
        .collection('posts')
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

  Future<void> seedDummyPostsIfEmpty() async {
    try {
      final snapshot = await _firestore.collection('posts').limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      final List<Map<String, dynamic>> dummyPosts = [
        {
          'userId': 'actor_1',
          'userName': 'Aarav Sharma',
          'actorName': 'Aarav Sharma',
          'userRole': 'actor',
          'postType': 'experience',
          'content': 'Completed a short film project. Looking forward to OTT auditions!',
          'projectTitle': 'Short Film Project',
          'roleName': 'Lead',
          'description': 'Completed a short film project. Looking forward to OTT auditions!',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'userId': 'actor_2',
          'userName': 'Riya Mehta',
          'actorName': 'Riya Mehta',
          'userRole': 'actor',
          'postType': 'experience',
          'content': 'Theatre background. Available for lead and supporting roles.',
          'projectTitle': 'Theatre Play',
          'roleName': 'Supporting',
          'description': 'Theatre background. Available for lead and supporting roles.',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'userId': 'director_1',
          'userName': 'Karan Malhotra',
          'directorName': 'Karan Malhotra',
          'userRole': 'director',
          'postType': 'casting',
          'content': 'Casting for crime web series. Age 22-30. Mumbai based actors.',
          'projectTitle': 'Crime Web Series',
          'title': 'Crime Web Series',
          'role': 'Protagonist',
          'roleName': 'Protagonist',
          'ageRange': '22-30',
          'location': 'Mumbai',
          'description': 'Casting for crime web series. Age 22-30. Mumbai based actors.',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'userId': 'director_2',
          'userName': 'Ananya Kapoor',
          'directorName': 'Ananya Kapoor',
          'userRole': 'director',
          'postType': 'casting',
          'content': 'Ad film casting. Fresh faces welcome.',
          'projectTitle': 'Ad Film',
          'title': 'Ad Film',
          'role': 'Fresh Face',
          'roleName': 'Fresh Face',
          'ageRange': '18-25',
          'location': 'Mumbai',
          'description': 'Ad film casting. Fresh faces welcome.',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'userId': 'actor_3',
          'userName': 'Vivaan Singh',
          'actorName': 'Vivaan Singh',
          'userRole': 'actor',
          'postType': 'experience',
          'content': 'Worked in 2 TV serials. Strong emotional roles preferred.',
          'projectTitle': 'TV Serial',
          'roleName': 'Main Lead',
          'description': 'Worked in 2 TV serials. Strong emotional roles preferred.',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'userId': 'director_3',
          'userName': 'Rohit Verma',
          'directorName': 'Rohit Verma',
          'userRole': 'director',
          'postType': 'casting',
          'content': 'Short film casting for supporting male role.',
          'projectTitle': 'Short Film',
          'title': 'Short Film',
          'role': 'Supporting Male',
          'roleName': 'Supporting Male',
          'ageRange': '25-35',
          'location': 'Mumbai',
          'description': 'Short film casting for supporting male role.',
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];

      for (var post in dummyPosts) {
        await _firestore.collection('posts').add(post);
      }
    } catch (e) {
      print("Error seeding posts: $e");
    }
  }
}
