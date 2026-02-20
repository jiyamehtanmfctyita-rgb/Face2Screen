import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/director_models.dart';

class ApplicationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===========================
  // GET APPLICATIONS
  // ===========================

  Stream<List<CastingApplication>> getProjectApplications(
    String projectId, {
    String? ageFilter,
    String? locationFilter,
    String? experienceFilter,
    String sortBy = 'recent', // 'recent' or 'match'
  }) {
    if (projectId.isEmpty) return Stream.value([]);

    Query query = _firestore
        .collection('projects')
        .doc(projectId)
        .collection('applications');

    // Apply sorting
    if (sortBy == 'recent') {
      query = query.orderBy('appliedAt', descending: true);
    } else if (sortBy == 'match') {
      query = query.orderBy('matchPercentage', descending: true);
    }

    return query.snapshots().asyncMap((snapshot) async {
      var applications = snapshot.docs
          .map((doc) => CastingApplication.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // Client-side filtering (since we can't query on actor properties directly)
      if (ageFilter != null || locationFilter != null || experienceFilter != null) {
        applications = await _filterApplications(
          applications,
          ageFilter: ageFilter,
          locationFilter: locationFilter,
          experienceFilter: experienceFilter,
        );
      }

      return applications;
    });
  }

  Future<List<CastingApplication>> _filterApplications(
    List<CastingApplication> applications, {
    String? ageFilter,
    String? locationFilter,
    String? experienceFilter,
  }) async {
    List<CastingApplication> filtered = [];

    for (var app in applications) {
      // Fetch actor data
      final actorDoc = await _firestore.collection('actors').doc(app.actorId).get();
      if (!actorDoc.exists) continue;

      final actorData = actorDoc.data()!;

      bool matches = true;

      // Age filter
      if (ageFilter != null && ageFilter.isNotEmpty) {
        final actorAge = actorData['age'] ?? 0;
        if (!_matchesAgeRange(actorAge, ageFilter)) {
          matches = false;
        }
      }

      // Location filter
      if (locationFilter != null && locationFilter.isNotEmpty) {
        final actorLocation = (actorData['location'] ?? '').toString().toLowerCase();
        if (!actorLocation.contains(locationFilter.toLowerCase())) {
          matches = false;
        }
      }

      // Experience filter
      if (experienceFilter != null && experienceFilter.isNotEmpty) {
        final actorExperience = (actorData['experience'] ?? '').toString().toLowerCase();
        if (!actorExperience.contains(experienceFilter.toLowerCase())) {
          matches = false;
        }
      }

      if (matches) {
        filtered.add(app);
      }
    }

    return filtered;
  }

  bool _matchesAgeRange(int age, String ageRange) {
    // Parse range like "20-30"
    final parts = ageRange.split('-');
    if (parts.length == 2) {
      final min = int.tryParse(parts[0].trim()) ?? 0;
      final max = int.tryParse(parts[1].trim()) ?? 999;
      return age >= min && age <= max;
    }
    return true;
  }

  // ===========================
  // APPLICATION ACTIONS
  // ===========================

  Future<void> shortlistApplication(String projectId, String applicationId, String directorId) async {
    await _firestore
        .collection('projects')
        .doc(projectId)
        .collection('applications')
        .doc(applicationId)
        .update({
      'status': 'shortlisted',
      'shortlistedAt': FieldValue.serverTimestamp(),
    });

    // Log activity
    await _firestore.collection('activity').add({
      'directorId': directorId,
      'type': 'application_shortlisted',
      'description': 'Shortlisted an application',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rejectApplication(String projectId, String applicationId, String directorId) async {
    await _firestore
        .collection('projects')
        .doc(projectId)
        .collection('applications')
        .doc(applicationId)
        .update({
      'status': 'rejected',
      'rejectedAt': FieldValue.serverTimestamp(),
    });

    // Log activity
    await _firestore.collection('activity').add({
      'directorId': directorId,
      'type': 'application_rejected',
      'description': 'Rejected an application',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addNotes(String projectId, String applicationId, String notes) async {
    await _firestore
        .collection('projects')
        .doc(projectId)
        .collection('applications')
        .doc(applicationId)
        .update({'notes': notes});
  }

  // ===========================
  // AUDITION SCHEDULING
  // ===========================

  Future<void> scheduleAudition({
    required String directorId,
    required String projectId,
    required String applicationId,
    required String actorId,
    required DateTime dateTime,
    required String location,
  }) async {
    await _firestore.collection('auditions').add({
      'directorId': directorId,
      'projectId': projectId,
      'applicationId': applicationId,
      'actorId': actorId,
      'dateTime': Timestamp.fromDate(dateTime),
      'location': location,
      'status': 'scheduled',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Log activity
    await _firestore.collection('activity').add({
      'directorId': directorId,
      'type': 'audition_scheduled',
      'description': 'Scheduled an audition',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // ===========================
  // SHORTLISTED ACTORS
  // ===========================

  Stream<List<CastingApplication>> getShortlistedActors(String directorId) {
    if (directorId.isEmpty) return Stream.value([]);

    return _firestore
        .collectionGroup('applications')
        .where('status', isEqualTo: 'shortlisted')
        .snapshots()
        .asyncMap((snapshot) async {
      List<CastingApplication> shortlisted = [];

      for (var doc in snapshot.docs) {
        // Verify this application belongs to director's project
        final projectId = doc.reference.parent.parent!.id;
        final projectDoc = await _firestore.collection('projects').doc(projectId).get();

        if (projectDoc.exists && projectDoc['directorId'] == directorId) {
          shortlisted.add(CastingApplication.fromMap(doc.data() as Map<String, dynamic>, doc.id));
        }
      }

      return shortlisted;
    });
  }
}
