import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===========================
  // APPLICATIONS PER PROJECT
  // ===========================

  Future<Map<String, int>> getApplicationsByProject(String directorId) async {
    if (directorId.isEmpty) return {};

    final projectsSnapshot = await _firestore
        .collection('projects')
        .where('directorId', isEqualTo: directorId)
        .get();

    Map<String, int> stats = {};

    for (var projectDoc in projectsSnapshot.docs) {
      final projectTitle = projectDoc['title'] ?? 'Unknown Project';
      final applicationsSnap = await _firestore
          .collection('projects')
          .doc(projectDoc.id)
          .collection('applications')
          .get();

      stats[projectTitle] = applicationsSnap.docs.length;
    }

    return stats;
  }

  // ===========================
  // MOST APPLIED SKILL
  // ===========================

  Future<String> getMostAppliedSkill(String directorId) async {
    if (directorId.isEmpty) return 'N/A';

    Map<String, int> skillCount = {};

    final projectsSnapshot = await _firestore
        .collection('projects')
        .where('directorId', isEqualTo: directorId)
        .get();

    for (var projectDoc in projectsSnapshot.docs) {
      final applicationsSnap = await _firestore
          .collection('projects')
          .doc(projectDoc.id)
          .collection('applications')
          .get();

      for (var appDoc in applicationsSnap.docs) {
        final actorId = appDoc['actorId'];
        final actorDoc = await _firestore.collection('actors').doc(actorId).get();

        if (actorDoc.exists) {
          final skills = List<String>.from(actorDoc['skills'] ?? []);
          for (var skill in skills) {
            skillCount[skill] = (skillCount[skill] ?? 0) + 1;
          }
        }
      }
    }

    if (skillCount.isEmpty) return 'N/A';

    // Find most common skill
    var maxSkill = skillCount.entries.first;
    for (var entry in skillCount.entries) {
      if (entry.value > maxSkill.value) {
        maxSkill = entry;
      }
    }

    return maxSkill.key;
  }

  // ===========================
  // MOST ACTIVE LOCATION
  // ===========================

  Future<String> getMostActiveLocation(String directorId) async {
    if (directorId.isEmpty) return 'N/A';

    Map<String, int> locationCount = {};

    final projectsSnapshot = await _firestore
        .collection('projects')
        .where('directorId', isEqualTo: directorId)
        .get();

    for (var projectDoc in projectsSnapshot.docs) {
      final applicationsSnap = await _firestore
          .collection('projects')
          .doc(projectDoc.id)
          .collection('applications')
          .get();

      for (var appDoc in applicationsSnap.docs) {
        final actorId = appDoc['actorId'];
        final actorDoc = await _firestore.collection('actors').doc(actorId).get();

        if (actorDoc.exists) {
          final location = actorDoc['location'] ?? 'Unknown';
          locationCount[location] = (locationCount[location] ?? 0) + 1;
        }
      }
    }

    if (locationCount.isEmpty) return 'N/A';

    // Find most common location
    var maxLocation = locationCount.entries.first;
    for (var entry in locationCount.entries) {
      if (entry.value > maxLocation.value) {
        maxLocation = entry;
      }
    }

    return maxLocation.key;
  }

  // ===========================
  // APPLICATION TRENDS
  // ===========================

  Future<Map<String, dynamic>> getApplicationTrends(String directorId) async {
    if (directorId.isEmpty) {
      return {
        'totalApplications': 0,
        'thisWeek': 0,
        'thisMonth': 0,
        'growthRate': 0.0,
      };
    }

    final projectsSnapshot = await _firestore
        .collection('projects')
        .where('directorId', isEqualTo: directorId)
        .get();

    int totalApplications = 0;
    int thisWeek = 0;
    int thisMonth = 0;

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final monthAgo = now.subtract(const Duration(days: 30));

    for (var projectDoc in projectsSnapshot.docs) {
      final applicationsSnap = await _firestore
          .collection('projects')
          .doc(projectDoc.id)
          .collection('applications')
          .get();

      totalApplications += applicationsSnap.docs.length;

      for (var appDoc in applicationsSnap.docs) {
        final appliedAt = (appDoc['appliedAt'] as Timestamp?)?.toDate();
        if (appliedAt != null) {
          if (appliedAt.isAfter(weekAgo)) thisWeek++;
          if (appliedAt.isAfter(monthAgo)) thisMonth++;
        }
      }
    }

    final growthRate = thisMonth > 0 ? (thisWeek / thisMonth) * 100 : 0.0;

    return {
      'totalApplications': totalApplications,
      'thisWeek': thisWeek,
      'thisMonth': thisMonth,
      'growthRate': growthRate,
    };
  }
}
