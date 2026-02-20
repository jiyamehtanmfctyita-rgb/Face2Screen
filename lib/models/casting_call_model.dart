import 'package:cloud_firestore/cloud_firestore.dart';

class CastingCall {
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
  final String? mediaUrl;
  final String status; // 'active', 'closed'
  final Timestamp? createdAt;

  CastingCall({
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
    this.mediaUrl,
    this.status = 'active',
    this.createdAt,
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
      'mediaUrl': mediaUrl,
      'status': status,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  factory CastingCall.fromMap(Map<String, dynamic> map, String id) {
    return CastingCall(
      id: id,
      directorId: map['directorId'] ?? map['userId'] ?? '',
      title: map['title'] ?? map['projectTitle'] ?? '',
      description: map['description'] ?? map['content'] ?? '',
      roleName: map['roleName'] ?? map['role'] ?? '',
      ageRange: map['ageRange'] ?? '',
      gender: map['gender'] ?? 'Any',
      heightMin: map['heightMin'] ?? 0,
      skillsRequired: List<String>.from(map['skillsRequired'] ?? []),
      location: map['location'] ?? '',
      budgetRange: map['budgetRange'] ?? '',
      experienceRequired: map['experienceRequired'] ?? '',
      scriptUrl: map['scriptUrl'],
      mediaUrl: map['mediaUrl'] ?? map['imageUrl'],
      status: map['status'] ?? 'active',
      createdAt: map['createdAt'],
    );
  }
}
