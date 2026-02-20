import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DummyDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> seedDirectorDashboardDataIfEmpty() async {
    try {
      await _seedUsers(); // Reuse existing user seeding or minimalistic version
      await _seedProjects();
       // Applications are seeded INSIDE _seedProjects or separately by fetching projects
      await _seedApplications();
      await _seedAuditions();
      await _seedActivityLogs();
    } catch (e) {
      debugPrint("Error seeding dummy data: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // 1. SEED USERS (Minimal needed for foreign keys)
  // ---------------------------------------------------------------------------
  Future<void> _seedUsers() async {
      final snapshot = await _firestore.collection('users').limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      debugPrint("Seeding Users...");
      // We need these users to exist for the foreign keys (actorId, directorId) to make sense if we were checking them.
      // The user instructions didn't explicitly ask for Users collection seeding in the prompt text, 
      // but 'Application 1: Actor: Aisha Khan' implies an actor entity might be needed or at least the name is used.
      // I will seed the basic users to ensure consistency.
      
      final users = [
        {'uid': 'dummy_director_1', 'name': 'Rohit Verma', 'role': 'director', 'email': 'director@test.com', 'createdAt': FieldValue.serverTimestamp()},
        {'uid': 'dummy_actor_1', 'name': 'Aisha Khan', 'role': 'actor', 'email': 'aisha@test.com', 'createdAt': FieldValue.serverTimestamp()},
        {'uid': 'dummy_actor_2', 'name': 'Arjun Mehta', 'role': 'actor', 'email': 'arjun@test.com', 'createdAt': FieldValue.serverTimestamp()},
        {'uid': 'dummy_actor_3', 'name': 'Riya Sharma', 'role': 'actor', 'email': 'riya@test.com', 'createdAt': FieldValue.serverTimestamp()},
      ];

      for (var u in users) {
          await _firestore.collection('users').doc(u['uid'] as String).set(u);
      }
  }

  // ---------------------------------------------------------------------------
  // 2. SEED PROJECTS
  // ---------------------------------------------------------------------------
  Future<void> _seedProjects() async {
    final snapshot = await _firestore.collection('projects').limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    debugPrint("Seeding Projects...");

    final projects = [
      {
        'id': 'project_1',
        'directorId': 'dummy_director_1',
        'title': 'College Love Story',
        'status': 'active',
        'description': 'Romantic drama set in college.',
        'createdAt': FieldValue.serverTimestamp(),
        // Required fields to prevent null errors in UI if any
        'roleName': 'Lead', 'ageRange': '18-25', 'location': 'Mumbai', 'experienceRequired': 'Fresher',
        'skillsRequired': ['Acting'], 'budgetRange': '5-10k'
      },
      {
        'id': 'project_2',
        'directorId': 'dummy_director_1',
        'title': 'Thriller Web Series',
        'status': 'active',
        'description': 'Suspense thriller web series.',
        'createdAt': FieldValue.serverTimestamp(),
        'roleName': 'Villain', 'ageRange': '25-35', 'location': 'Delhi', 'experienceRequired': '2 Years',
         'skillsRequired': ['Acting'], 'budgetRange': '10-20k'
      },
      {
        'id': 'project_3',
        'directorId': 'dummy_director_1',
        'title': 'Fashion Ad Campaign',
        'status': 'active',
        'description': 'High fashion advertisement.',
        'createdAt': FieldValue.serverTimestamp(),
        'roleName': 'Model', 'ageRange': '20-28', 'location': 'Bangalore', 'experienceRequired': 'Fresher',
         'skillsRequired': ['Modeling'], 'budgetRange': '50k'
      },
    ];

    for (var project in projects) {
      final pid = project['id'] as String;
      project.remove('id');
      await _firestore.collection('projects').doc(pid).set(project);
    }
  }

  // ---------------------------------------------------------------------------
  // 3. SEED APPLICATIONS
  // ---------------------------------------------------------------------------
  Future<void> _seedApplications() async {
     // We assume projects are seeded. We check if applications exist for project_1.
     // If not, we seed for ALL projects.
     final check = await _firestore.collection('projects').doc('project_1').collection('applications').limit(1).get();
     if (check.docs.isNotEmpty) return;

     debugPrint("Seeding Applications...");

     final projectIds = ['project_1', 'project_2', 'project_3'];
     
     final appsTemplate = [
       {
         'actorId': 'dummy_actor_1',
         'actorName': 'Aisha Khan',
         'status': 'shortlisted',
         'matchPercentage': 87.0,
         'actorLocation': 'Mumbai', // Added for UI safety
         'actorAge': '22',
         'actorExperience': 'Fresher',
       },
       {
         'actorId': 'dummy_actor_2',
         'actorName': 'Arjun Mehta',
         'status': 'pending',
         'matchPercentage': 76.0,
         'actorLocation': 'Delhi',
         'actorAge': '25',
         'actorExperience': '2 Years',
       },
       {
         'actorId': 'dummy_actor_3',
         'actorName': 'Riya Sharma',
         'status': 'rejected',
         'matchPercentage': 60.0,
         'actorLocation': 'Bangalore',
         'actorAge': '24',
         'actorExperience': '1 Year',
       },
     ];

     for (var pid in projectIds) {
       for (var app in appsTemplate) {
         await _firestore.collection('projects').doc(pid).collection('applications').add({
           ...app,
           'projectId': pid,
           'appliedAt': FieldValue.serverTimestamp(),
         });
       }
     }
  }

  // ---------------------------------------------------------------------------
  // 4. SEED AUDITIONS
  // ---------------------------------------------------------------------------
  Future<void> _seedAuditions() async {
    final snapshot = await _firestore.collection('auditions').limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    debugPrint("Seeding Auditions...");

    final tomorrow = DateTime.now().add(const Duration(days: 1));
    // Set specific times: 11:00 AM and 3:00 PM
    final time11am = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 11, 0);
    final time3pm = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 15, 0);

    final auditions = [
      {
        'directorId': 'dummy_director_1',
        'projectId': 'project_1',
        'projectTitle': 'College Love Story',
        'actorId': 'dummy_actor_1', // Aisha
        'actorName': 'Aisha Khan',
        'dateTime': Timestamp.fromDate(time11am),
        'location': 'Studio 1',
        'status': 'scheduled',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'directorId': 'dummy_director_1',
        'projectId': 'project_2',
        'projectTitle': 'Thriller Web Series',
        'actorId': 'dummy_actor_2', // Arjun (assuming he got an audition in this story)
        'actorName': 'Arjun Mehta',
        'dateTime': Timestamp.fromDate(time3pm),
        'location': 'Studio 2',
        'status': 'scheduled',
        'createdAt': FieldValue.serverTimestamp(),
      }
    ];

    for (var aud in auditions) {
      await _firestore.collection('auditions').add(aud);
    }
  }

  // ---------------------------------------------------------------------------
  // 5. SEED ACTIVITY LOGS
  // ---------------------------------------------------------------------------
  Future<void> _seedActivityLogs() async {
    final snapshot = await _firestore.collection('activity').limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    debugPrint("Seeding Activity Logs...");

    final activities = [
       {
         'directorId': 'dummy_director_1',
         'type': 'application',
         'description': 'New application received for College Love Story',
         'timestamp': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 1))),
       },
       {
         'directorId': 'dummy_director_1',
         'type': 'shortlist',
         'description': 'Aisha Khan shortlisted',
         'timestamp': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
       },
       {
         'directorId': 'dummy_director_1',
         'type': 'audition',
         'description': 'Audition scheduled for tomorrow',
         'timestamp': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 3))),
       },
    ];

    for (var act in activities) {
      await _firestore.collection('activity').add(act);
    }
  }
}
