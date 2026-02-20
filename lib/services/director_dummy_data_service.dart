import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DirectorDummyDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> seedDirectorDataIfEmpty(String directorId) async {
    try {
      if (directorId.isEmpty) return;

      // Check if projects exist for this director
      final projectCheck = await _firestore
          .collection('projects')
          .where('directorId', isEqualTo: directorId)
          .limit(1)
          .get();

      if (projectCheck.docs.isNotEmpty) {
        debugPrint("Director data already exists. Skipping seed.");
        return;
      }

      debugPrint("Seeding director data for $directorId...");

      // 1. SEED PROJECTS
      final projectIds = await _seedProjects(directorId);

      // 2. SEED APPLICATIONS
      await _seedApplications(directorId, projectIds);

      // 3. SEED AUDITIONS
      await _seedAuditions(directorId);

      // 4. SEED ACTIVITY
      await _seedActivity(directorId);

      debugPrint("Director data seeding complete.");
    } catch (e) {
      debugPrint("Error seeding director data: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // 1. PROJECTS
  // ---------------------------------------------------------------------------
  Future<List<String>> _seedProjects(String directorId) async {
    final List<String> createdIds = [];

    final projects = [
      {
        'directorId': directorId,
        'title': 'College Love Story',
        'type': 'Movie',
        'location': 'Mumbai',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        // Extra fields for UI safety
        'roleName': 'Lead Actress',
        'ageRange': '18-24',
        'description': 'Romantic college drama.',
        'gender': 'Female',
        'skillsRequired': ['Acting'],
      },
      {
        'directorId': directorId,
        'title': 'Thriller Web Series',
        'type': 'Web Series',
        'location': 'Delhi',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        'roleName': 'Villain',
        'ageRange': '25-35',
        'description': 'Dark suspense thriller.',
        'gender': 'Male',
        'skillsRequired': ['Acting', 'Action'],
      },
      {
        'directorId': directorId,
        'title': 'Fashion Ad Campaign',
        'type': 'Advertisement',
        'location': 'Bangalore',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        'roleName': 'Model',
        'ageRange': '20-28',
        'description': 'High-end fashion shoot.',
        'gender': 'Any',
        'skillsRequired': ['Modeling'],
      },
    ];

    for (var p in projects) {
      final ref = await _firestore.collection('projects').add(p);
      createdIds.add(ref.id);
    }
    return createdIds;
  }

  // ---------------------------------------------------------------------------
  // 2. APPLICATIONS
  // ---------------------------------------------------------------------------
  Future<void> _seedApplications(String directorId, List<String> projectIds) async {
    // Total 9 apps (3 per project). Total 3 shortlisted across all.
    // Project 1: 1 Shortlisted, 1 Pending, 1 Rejected
    // Project 2: 1 Shortlisted, 1 Pending, 1 Rejected
    // Project 3: 1 Shortlisted, 1 Pending, 1 Rejected
    // Total = 3 Shortlisted. Perfect.

    for (var projectId in projectIds) {
      final apps = [
        {
          'actorName': 'Aisha Khan',
          'actorId': 'demoActor1',
          'status': 'shortlisted',
          'matchPercentage': 87,
          'createdAt': FieldValue.serverTimestamp(),
          'actorLocation': 'Mumbai',
        },
        {
          'actorName': 'Arjun Mehta',
          'actorId': 'demoActor2',
          'status': 'pending',
          'matchPercentage': 76,
          'createdAt': FieldValue.serverTimestamp(),
          'actorLocation': 'Delhi',
        },
        {
          'actorName': 'Riya Sharma',
          'actorId': 'demoActor3',
          'status': 'rejected',
          'matchPercentage': 60,
          'createdAt': FieldValue.serverTimestamp(),
          'actorLocation': 'Bangalore',
        },
      ];

      for (var app in apps) {
        await _firestore
            .collection('projects')
            .doc(projectId)
            .collection('applications')
            .add({
          ...app,
          'projectId': projectId,
          'directorId': directorId,
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 3. AUDITIONS
  // ---------------------------------------------------------------------------
  Future<void> _seedAuditions(String directorId) async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final tomorrowStart = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);

    final auditions = [
      {
        'directorId': directorId,
        'projectTitle': 'College Love Story',
        'date': Timestamp.fromDate(tomorrowStart),
        'time': '11:00 AM',
        'status': 'scheduled',
        'location': 'Studio 1',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'directorId': directorId,
        'projectTitle': 'Thriller Web Series',
        'date': Timestamp.fromDate(tomorrowStart),
        'time': '3:00 PM',
        'status': 'scheduled',
        'location': 'Studio 2',
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var a in auditions) {
      await _firestore.collection('auditions').add(a);
    }
  }

  // ---------------------------------------------------------------------------
  // 4. ACTIVITY LOGS
  // ---------------------------------------------------------------------------
  Future<void> _seedActivity(String directorId) async {
    final activities = [
      {
        'directorId': directorId,
        'description': 'New application received for College Love Story',
        'type': 'application',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'directorId': directorId,
        'description': 'Aisha Khan shortlisted',
        'type': 'shortlist',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'directorId': directorId,
        'description': 'Audition scheduled for tomorrow',
        'type': 'audition',
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var act in activities) {
      await _firestore.collection('director_activity').add(act);
    }
  }
}
