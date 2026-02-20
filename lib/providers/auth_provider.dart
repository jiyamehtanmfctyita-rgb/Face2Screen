import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();

  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // ==============================
  // INITIALIZE USER
  // ==============================

  Future<void> initialize() async {
    try {
      _setLoading(true);

      final firebaseUser = _authService.currentUser;
      if (firebaseUser == null) {
        _user = null;
        return;
      }

      final doc =
          await _authService.getUserData(firebaseUser.uid);

      if (doc.exists && doc.data() != null) {
        _user = UserModel.fromMap(
          doc.data()!,
          firebaseUser.uid,
        );
      } else {
        _user = null;
      }
    } catch (e) {
      debugPrint("Initialize Error: $e");
    } finally {
      _setLoading(false);
    }
  }

  // ==============================
  // GOOGLE SIGN IN
  // ==============================

  Future<void> signInWithGoogle() async {
    try {
      _setLoading(true);

      final firebaseUser =
          await _authService.signInWithGoogle();

      if (firebaseUser == null) return;

      final doc =
          await _authService.getUserData(firebaseUser.uid);

      if (doc.exists && doc.data() != null) {
        _user = UserModel.fromMap(
          doc.data()!,
          firebaseUser.uid,
        );
      } else {
        _user = UserModel(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? '',
          username: (firebaseUser.displayName ?? 'user')
              .toLowerCase()
              .replaceAll(' ', '_'),
          role: 'Actor',
          age: '',
          height: '',
          location: '',
          skills: '',
          experience: '',
          gender: 'Any',
          languages: '',
          profileImage: '',
        );

        await _authService.updateUserData(
          firebaseUser.uid,
          {
            ..._user!.toMap(),
            'createdAt': FieldValue.serverTimestamp(),
            'uid': firebaseUser.uid,
          },
        );
      }
    } catch (e) {
      debugPrint("Google Sign In Error: $e");
    } finally {
      _setLoading(false);
    }
  }

  // ==============================
  // EMAIL SIGN IN
  // ==============================

  Future<void> signIn(String email, String password) async {
    try {
      _setLoading(true);

      final firebaseUser =
          await _authService.signIn(email, password);

      if (firebaseUser == null) return;

      final doc =
          await _authService.getUserData(firebaseUser.uid);

      if (doc.exists && doc.data() != null) {
        _user = UserModel.fromMap(
          doc.data()!,
          firebaseUser.uid,
        );
      }
    } catch (e) {
      debugPrint("Email Sign In Error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ==============================
  // SIGN UP
  // ==============================

  Future<void> signUp(
    String email,
    String password,
    String role,
    String name,
    String username,
  ) async {
    try {
      _setLoading(true);

      final firebaseUser =
          await _authService.signUp(email, password);

      if (firebaseUser == null) return;

      _user = UserModel(
        uid: firebaseUser.uid,
        email: email,
        name: name,
        username: username,
        role: role,
        age: '',
        height: '',
        location: '',
        skills: '',
        experience: '',
        gender: 'Any',
        languages: '',
        profileImage: '',
      );

      await _authService.updateUserData(
        firebaseUser.uid,
        {
          ..._user!.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
          'uid': firebaseUser.uid,
        },
      );
    } catch (e) {
      if (e.toString().contains('email-already-in-use')) {
        throw 'Account already exists. Please log in.';
      }
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ==============================
  // UPDATE USER DATA
  // ==============================

  Future<void> updateUserData(
      String uid, Map<String, dynamic> data) async {
    try {
      _setLoading(true);

      await _authService.updateUserData(uid, data);

      final doc = await _authService.getUserData(uid);

      if (doc.exists && doc.data() != null) {
        _user = UserModel.fromMap(
          doc.data()!,
          uid,
        );
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Update User Error: $e");
    } finally {
      _setLoading(false);
    }
  }

  // ==============================
  // PROFILE IMAGE
  // ==============================

  Future<void> uploadProfileImage(XFile image) async {
    if (_user == null) return;

    try {
      _setLoading(true);

      dynamic uploadData;

      if (const bool.fromEnvironment('dart.library.js_util')) {
        uploadData = await image.readAsBytes();
      } else {
        uploadData = image;
      }

      final url = await _storageService
          .uploadProfileImage(uploadData, _user!.uid);

      if (url != null) {
        await updateUserData(
          _user!.uid,
          {'profileImage': url},
        );
      }
    } catch (e) {
      debugPrint("Upload Image Error: $e");
    } finally {
      _setLoading(false);
    }
  }

  // ==============================
  // UPDATE USER ROLE
  // ==============================

  Future<void> updateUserRole(String role) async {
    if (_user == null) return;

    await _authService.updateUserData(_user!.uid, {
      'role': role,
    });

    _user = UserModel(
      uid: _user!.uid,
      email: _user!.email,
      name: _user!.name,
      username: _user!.username,
      role: role,
      age: _user!.age,
      height: _user!.height,
      location: _user!.location,
      skills: _user!.skills,
      experience: _user!.experience,
      gender: _user!.gender,
      languages: _user!.languages,
      profileImage: _user!.profileImage,
    );

    notifyListeners();
  }

  // ==============================
  // PASSWORD RESET
  // ==============================

  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> changePassword(String newPassword) async {
    try {
      _setLoading(true);
      await _authService.changePassword(newPassword);
    } finally {
      _setLoading(false);
    }
  }

  // ==============================
  // SIGN OUT
  // ==============================

  Future<void> signOut() async {
    try {
      _setLoading(true);
      await _authService.signOut();
      _user = null;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
}
