import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';

class PortfolioProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // Add a new project to Firestore
  Future<void> addProject(String userId, Project project) async {
    if (userId.isEmpty) return;
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final projectData = project.toMap();
      projectData['userId'] = userId;
      projectData['ownerId'] = userId;
      projectData['userRole'] = 'actor';
      projectData['postType'] = 'experience';
      projectData['content'] = project.description;
      projectData['createdAt'] = FieldValue.serverTimestamp();

      // 1. Save to user's private projects subcollection
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('projects')
          .add(projectData);

      // 2. Save to global 'posts' collection for discovery/feed
      await _firestore.collection('posts').add(projectData);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      debugPrint("Error adding project: $e");
      notifyListeners();
      rethrow;
    }
  }

  Stream<List<Project>> getProjectsStream(String userId) {
    if (userId.isEmpty) return Stream.value([]);
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('projects')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Project.fromMap(doc.data())).toList());
  }
}
