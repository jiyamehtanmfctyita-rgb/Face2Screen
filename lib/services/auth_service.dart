import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==============================
  // GOOGLE SIGN-IN (WEB SAFE)
  // ==============================

  Future<User?> signInWithGoogle() async {
    final provider = GoogleAuthProvider();
    final credential = await _auth.signInWithPopup(provider);
    return credential.user;
  }

  // ==============================
  // EMAIL SIGN-IN
  // ==============================

  Future<User?> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user;
  }

  // ==============================
  // EMAIL SIGN-UP
  // ==============================

  Future<User?> signUp(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user;
  }

  // ==============================
  // PASSWORD RESET
  // ==============================

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ==============================
  // CHANGE PASSWORD
  // ==============================

  Future<void> changePassword(String newPassword) async {
    await _auth.currentUser?.updatePassword(newPassword);
  }

  // ==============================
  // UPDATE USER DATA
  // ==============================

  Future<void> updateUserData(
      String uid, Map<String, dynamic> data) async {
    if (uid.isEmpty) return;

    await _firestore
        .collection('users')
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }

  // ==============================
  // GET USER DATA (FIXED FOR FIRESTORE v6)
  // ==============================

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserData(
      String uid) async {
    return await _firestore
        .collection('users')
        .doc(uid)
        .get();
  }

  // ==============================
  // SIGN OUT
  // ==============================

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ==============================
  // CURRENT USER
  // ==============================

  User? get currentUser => _auth.currentUser;
}
