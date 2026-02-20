import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadProfileImage(dynamic imageFile, String uid) async {
    try {
      Reference ref = _storage.ref().child('profile_images').child('$uid.jpg');
      
      UploadTask uploadTask;
      if (kIsWeb) {
        // For web, imageFile should be Uint8List or similar
        uploadTask = ref.putData(imageFile);
      } else {
        uploadTask = ref.putFile(File(imageFile.path));
      }
      
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint("Error uploading image: $e");
      return null;
    }
  }
}
