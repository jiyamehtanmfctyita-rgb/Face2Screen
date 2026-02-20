class UserModel {
  final String uid;
  final String email;
  final String name;
  final String username;
  final String role;
  final String age;
  final String gender; // Added
  final String height;
  final String location;
  final String languages; // Added
  final String skills;
  final String experience;
  final String? profileImage;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.username,
    required this.role,
    required this.age,
    required this.gender,
    required this.height,
    required this.location,
    required this.languages,
    required this.skills,
    required this.experience,
    this.profileImage,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      name: map['name'] ?? map['displayName'] ?? '',
      username: map['username'] ?? '',
      role: map['role'] ?? '',
      age: map['age'] ?? '',
      gender: map['gender'] ?? '',
      height: map['height'] ?? '',
      location: map['location'] ?? '',
      languages: map['languages'] ?? '',
      skills: map['skills'] ?? '',
      experience: map['experience'] ?? '',
      profileImage: map['profileImage'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'displayName': name,
      'username': username,
      'role': role,
      'age': age,
      'gender': gender,
      'height': height,
      'location': location,
      'languages': languages,
      'skills': skills,
      'experience': experience,
      'profileImage': profileImage,
    };
  }
}
