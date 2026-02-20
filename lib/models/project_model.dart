class Project {
  final String title;
  final String type;
  final String role;
  final String director;
  final String? productionHouse;
  final String year;
  final String description;
  final List<String> skills;
  final String? mediaUrl;

  Project({
    required this.title,
    required this.type,
    required this.role,
    required this.director,
    this.productionHouse,
    required this.year,
    required this.description,
    required this.skills,
    this.mediaUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'type': type,
      'role': role,
      'director': director,
      'productionHouse': productionHouse,
      'year': year,
      'description': description,
      'skills': skills,
      'mediaUrl': mediaUrl,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      title: map['title'] ?? '',
      type: map['type'] ?? '',
      role: map['role'] ?? '',
      director: map['director'] ?? '',
      productionHouse: map['productionHouse'],
      year: map['year'] ?? '',
      description: map['description'] ?? '',
      skills: List<String>.from(map['skills'] ?? []),
      mediaUrl: map['mediaUrl'],
    );
  }
}
