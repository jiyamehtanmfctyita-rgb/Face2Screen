import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/casting_call_model.dart';
import 'notification_service.dart';

class CastingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // ==============================
  // 1. CREATE CASTING CALL
  // ==============================
  Future<void> createCastingCall(CastingCall call) async {
    final data = call.toMap();
    await _firestore.collection('projects').add(data);
  }

  // ==============================
  // 2. GET DIRECTOR CASTINGS
  // ==============================
  Stream<List<CastingCall>> getDirectorCastingCalls(String directorId) {
    if (directorId.isEmpty) return const Stream.empty();

    return _firestore
        .collection('projects')
        .where('directorId', isEqualTo: directorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return CastingCall.fromMap(data, doc.id);
      }).toList();
    });
  }

  // ==============================
  // 3. GET ALL CASTINGS (For Actors)
  // ==============================
  Stream<List<CastingCall>> getAllCastingCalls() {
    return _firestore
        .collection('projects')
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return CastingCall.fromMap(data, doc.id);
      }).toList();
    });
  }

  // ==============================
  // 4. APPLY TO CASTING
  // ==============================
  Future<void> applyToCasting({
    required String castingId,
    required String actorId,
    required String actorName,
    required double matchPercentage,
    String? actorLocation,
    int? actorAge,
    String? actorGender,
    String? actorExperience,
  }) async {
    if (castingId.isEmpty || actorId.isEmpty) return;

    final applicationsRef = _firestore
        .collection('projects')
        .doc(castingId)
        .collection('applications');

    // Check duplicate
    final existing = await applicationsRef
        .where('actorId', isEqualTo: actorId)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception('Already Applied');
    }

    await applicationsRef.add({
      'actorId': actorId,
      'actorName': actorName,
      'matchPercentage': matchPercentage,
      'status': 'pending',
      'appliedAt': FieldValue.serverTimestamp(),
      // De-normalized fields for filtering
      'actorLocation': actorLocation ?? '',
      'actorAge': actorAge ?? 0,
      'actorGender': actorGender ?? '',
      'actorExperience': actorExperience ?? '',
    });
  }

  // ==============================
  // 5. GET ACTOR APPLICATIONS
  // ==============================
  Stream<List<Map<String, dynamic>>> getActorApplications(String actorId) {
    if (actorId.isEmpty) return const Stream.empty();

    // Applications are subcollections in projects, so we can't easily query ALL of them 
    // without a CollectionGroup query or a separate 'applications' root collection.
    // However, the prompt request implies we should just have this method. 
    // If the data structure is: projects/{projectId}/applications/{appId}
    // We MUST use collectionGroup to find applications by actorId.
    
    return _firestore
        .collectionGroup('applications')
        .where('actorId', isEqualTo: actorId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        // data['projectId'] might be missing if we didn't store it. 
        // We should store projectId in applyToCasting if we rely on collectionGroup.
        // But for now, returning what we have.
        // Note: applyToCasting didn't add projectId in the map above (just parent doc has it).
        // Let's add projectId to the map returned here if possible using doc.reference.parent.parent?.id
        final projectId = doc.reference.parent.parent?.id ?? '';
        
        return {
          ...data,
          'id': doc.id,
          'projectId': projectId, 
        };
      }).toList();
    });
  }

    // ==============================
  // 5.1 GET CASTING APPLICATIONS (Helper for Director)
  // ==============================
  Stream<List<Map<String, dynamic>>> getCastingApplications(String castingId) {
     if (castingId.isEmpty) return const Stream.empty();
     
     return _firestore
        .collection('projects')
        .doc(castingId)
        .collection('applications')
        .orderBy('matchPercentage', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }


  // ==============================
  // 6. UPDATE APPLICATION STATUS
  // ==============================
  Future<void> updateApplicationStatus({
    required String projectId,
    required String applicationId,
    required String status,
  }) async {
    if (projectId.isEmpty || applicationId.isEmpty) return;

    final appRef = _firestore
        .collection('projects')
        .doc(projectId)
        .collection('applications')
        .doc(applicationId);

    final appDoc = await appRef.get();
    if (!appDoc.exists) return;

    await appRef.update({'status': status});

    final data = appDoc.data();
    if (data == null) return;

    final actorId = data['actorId'];
    
     String title = "Application Update";
    String body = "Your application status has been updated to: ${status.toUpperCase()}";

    if (status == 'shortlisted') {
      title = "Congratulations! 🎉";
      body = "You have been shortlisted for a role! Check your applications.";
    } else if (status == 'rejected') {
      body = "Thank you for applying. Unfortunately, you were not selected.";
    }

    try {
      await _notificationService.sendNotification(
        recipientId: actorId,
        title: title,
        body: body,
        type: 'application_update',
        relatedId: projectId,
      );
    } catch (e) {
      debugPrint("Notification error: $e");
    }
  }

  // ==============================
  // 7. GET DIRECTOR STATS
  // ==============================
  Future<Map<String, int>> getDirectorStats(String directorId) async {
    if (directorId.isEmpty) {
      return {'posts': 0, 'applications': 0, 'projects': 0};
    }

    try {
      // Projects
      final projectsQuery = await _firestore
          .collection('projects')
          .where('directorId', isEqualTo: directorId)
          .get();
          
      final projectsCount = projectsQuery.docs.length;
      
      int applicationsCount = 0;
      for (var doc in projectsQuery.docs) {
          final apps = await doc.reference.collection('applications').count().get();
          applicationsCount += apps.count ?? 0;
      }
      
      // 'posts' can be considered synonymous with projects or distinct 'posts' collection
      final postsQuery = await _firestore
          .collection('posts')
          .where('userId', isEqualTo: directorId)
          .count()
          .get();
      final postsCountVal = postsQuery.count ?? 0;

      return {
        'posts': postsCountVal,
        'applications': applicationsCount,
        'projects': projectsCount,
      };
    } catch (e) {
      debugPrint("Error getting director stats: $e");
      return {'posts': 0, 'applications': 0, 'projects': 0};
    }
  }
}
