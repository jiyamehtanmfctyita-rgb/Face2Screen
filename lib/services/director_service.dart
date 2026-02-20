import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/director_models.dart';
import 'package:flutter/foundation.dart';
class DirectorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> checkAndSeedData() async {
    // Seeding is now handled in main.dart via DummyDataService
    return;
  }

  // ===========================
  // DIRECTOR STATS
  // ===========================

  Stream<Map<String, int>> getDirectorStats(String directorId) {
    if (directorId.isEmpty) return Stream.value({});

    return _firestore
        .collection('projects')
        .where('directorId', isEqualTo: directorId)
        .snapshots()
        .asyncMap((projectsSnapshot) async {
      int activeProjects = projectsSnapshot.docs.where((doc) => doc['status'] == 'active').length;

      int totalApplications = 0;
      int totalShortlisted = 0;

      for (var projectDoc in projectsSnapshot.docs) {
        final applicationsSnap = await _firestore
            .collection('projects')
            .doc(projectDoc.id)
            .collection('applications')
            .get();

        totalApplications += applicationsSnap.docs.length;
        totalShortlisted += applicationsSnap.docs
            .where((app) => app['status'] == 'shortlisted')
            .length;
      }

      // Count upcoming auditions (Step 7: date >= today)
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final auditionsSnap = await _firestore
          .collection('auditions')
          .where('directorId', isEqualTo: directorId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(today))
          .get();

      return {
        'activeProjects': activeProjects,
        'totalApplications': totalApplications,
        'totalShortlisted': totalShortlisted,
        'upcomingAuditions': auditionsSnap.docs.length,
      };
    });
  }

  Stream<List<Map<String, dynamic>>> getRecentActivity(String directorId, {int limit = 10}) {
    if (directorId.isEmpty) return Stream.value([]);

    return _firestore
        .collection('director_activity') // Step 5 & 7 requirement
        .where('directorId', isEqualTo: directorId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // ===========================
  // PROJECTS MANAGEMENT
  // ===========================

  Stream<List<CastingProject>> getDirectorProjects(String directorId) {
    if (directorId.isEmpty) return Stream.value([]);

    return _firestore
        .collection('projects')
        .where('directorId', isEqualTo: directorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CastingProject.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<String> createProject(CastingProject project) async {
    final docRef = await _firestore.collection('projects').add(project.toMap());

    // Log activity
    await _firestore.collection('activity').add({
      'directorId': project.directorId,
      'type': 'project_created',
      'description': 'Created new project: ${project.title}',
      'timestamp': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  Future<void> updateProject(String projectId, Map<String, dynamic> updates) async {
    updates['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('projects').doc(projectId).update(updates);
  }

  Future<void> closeProject(String projectId) async {
    await _firestore.collection('projects').doc(projectId).update({
      'status': 'closed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> openProject(String projectId) async {
    await _firestore.collection('projects').doc(projectId).update({
      'status': 'active',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ===========================
  // DRAFT MANAGEMENT
  // ===========================

  Future<void> saveDraft(String directorId, Map<String, dynamic> draftData) async {
    await _firestore.collection('drafts').doc(directorId).set({
      ...draftData,
      'lastSaved': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getDraft(String directorId) async {
    final doc = await _firestore.collection('drafts').doc(directorId).get();
    return doc.exists ? doc.data() : null;
  }

  Future<void> clearDraft(String directorId) async {
    await _firestore.collection('drafts').doc(directorId).delete();
  }
  
  // ===========================
  // ANALYTICS DATA
  // ===========================

  Future<Map<String, dynamic>> getAnalyticsData(String directorId) async {
    if (directorId.isEmpty) return {};

    try {
      final projectsQuery = await _firestore
          .collection('projects')
          .where('directorId', isEqualTo: directorId)
          .get();

      Map<String, int> appsPerProject = {};
      Map<String, int> locations = {};
      Map<String, int> topSkills = {};

      for (var doc in projectsQuery.docs) {
        final projectTitle = doc['title'] as String? ?? 'Untitled';
        // Skills demanded
        final skills = List<String>.from(doc['skillsRequired'] ?? []);
        for (var skill in skills) {
          topSkills[skill] = (topSkills[skill] ?? 0) + 1;
        }

        // Applications count & locations
        final apps = await _firestore
            .collection('projects')
            .doc(doc.id)
            .collection('applications')
            .get();
        
        appsPerProject[projectTitle] = apps.docs.length;

        for (var app in apps.docs) {
          final data = app.data();
          final loc = (data['actorLocation'] ?? '').toString();
          if (loc.isNotEmpty) {
             locations[loc] = (locations[loc] ?? 0) + 1;
          }
        }
      }

      // Sort Locations
      var sortedLocations = locations.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      
      // Sort Skills
      var sortedSkills = topSkills.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return {
        'appsPerProject': appsPerProject,
        'locations': Map.fromEntries(sortedLocations.take(5)), // Top 5
        'skills': Map.fromEntries(sortedSkills.take(5)), // Top 5
      };
    } catch (e) {
      debugPrint("Error fetching analytics: $e");
      return {};
    }
  }

}
