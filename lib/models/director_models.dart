import 'package:cloud_firestore/cloud_firestore.dart';

/// Director's casting project model
class CastingProject {
  final String? id;
  final String directorId;
  final String title;
  final String description;
  final String roleName;
  final String ageRange;
  final String gender;
  final int heightMin;
  final List<String> skillsRequired;
  final String location;
  final String budgetRange;
  final String experienceRequired;
  final String? scriptUrl;
  final String status; // 'active' or 'closed'
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  CastingProject({
    this.id,
    required this.directorId,
    required this.title,
    required this.description,
    required this.roleName,
    required this.ageRange,
    required this.gender,
    required this.heightMin,
    required this.skillsRequired,
    required this.location,
    this.budgetRange = '',
    this.experienceRequired = '',
    this.scriptUrl,
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'directorId': directorId,
      'title': title,
      'description': description,
      'roleName': roleName,
      'ageRange': ageRange,
      'gender': gender,
      'heightMin': heightMin,
      'skillsRequired': skillsRequired,
      'location': location,
      'budgetRange': budgetRange,
      'experienceRequired': experienceRequired,
      'scriptUrl': scriptUrl,
      'status': status,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory CastingProject.fromMap(Map<String, dynamic> map, String id) {
    return CastingProject(
      id: id,
      directorId: map['directorId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      roleName: map['roleName'] ?? '',
      ageRange: map['ageRange'] ?? '',
      gender: map['gender'] ?? '',
      heightMin: map['heightMin'] ?? 0,
      skillsRequired: List<String>.from(map['skillsRequired'] ?? []),
      location: map['location'] ?? '',
      budgetRange: map['budgetRange'] ?? '',
      experienceRequired: map['experienceRequired'] ?? '',
      scriptUrl: map['scriptUrl'],
      status: map['status'] ?? 'active',
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }
}

/// Application for a casting project
class CastingApplication {
  final String? id;
  final String projectId;
  final String actorId;
  final String actorName;
  final double matchPercentage;
  final String status; // 'pending', 'shortlisted', 'rejected'
  final Timestamp? appliedAt;
  final String? notes;

  CastingApplication({
    this.id,
    required this.projectId,
    required this.actorId,
    required this.actorName,
    required this.matchPercentage,
    this.status = 'pending',
    this.appliedAt,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'actorId': actorId,
      'actorName': actorName,
      'matchPercentage': matchPercentage,
      'status': status,
      'appliedAt': appliedAt ?? FieldValue.serverTimestamp(),
      'notes': notes,
    };
  }

  factory CastingApplication.fromMap(Map<String, dynamic> map, String id) {
    return CastingApplication(
      id: id,
      projectId: map['projectId'] ?? '',
      actorId: map['actorId'] ?? '',
      actorName: map['actorName'] ?? '',
      matchPercentage: (map['matchPercentage'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      appliedAt: map['appliedAt'],
      notes: map['notes'],
    );
  }
}
