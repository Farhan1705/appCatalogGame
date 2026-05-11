import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  Future<User?> registerWithEmail(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await result.user?.updateDisplayName(name);
      await result.user?.reload();

      await _firestore.collection('users').doc(result.user!.uid).set({
        'uid': result.user!.uid,
        'name': name,
        'email': email,
        'favoriteGames': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      return result.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(_getErrorMessage(e.code));
    }
  }

  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(_getErrorMessage(e.code));
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load profile: $e');
    }
  }

  Future<void> addToFavorites(String uid, int gameId) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'favoriteGames': FieldValue.arrayUnion([gameId]),
      });
    } catch (e) {
      throw Exception('Failed to add to favorites: $e');
    }
  }

  Future<void> removeFromFavorites(String uid, int gameId) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'favoriteGames': FieldValue.arrayRemove([gameId]),
      });
    } catch (e) {
      throw Exception('Failed to remove from favorites: $e');
    }
  }

  Future<void> submitReview(int gameId, String uid, String userName, double rating, String review) async {
    await _firestore
        .collection('reviews')
        .doc(gameId.toString())
        .collection('userReviews')
        .doc(uid)
        .set({
      'uid': uid,
      'userName': userName,
      'rating': rating,
      'review': review,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getReviews(int gameId) {
    return _firestore
        .collection('reviews')
        .doc(gameId.toString())
        .collection('userReviews')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }   

  Future<Map<String, dynamic>?> getUserReview(int gameId, String uid) async {
    final doc = await _firestore
        .collection('reviews')
        .doc(gameId.toString())
        .collection('userReviews')
        .doc(uid)
        .get();
    return doc.exists ? doc.data() : null;
  }

  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'invalid-email':
        return 'Email tidak valid';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter)';
      case 'user-not-found':
        return 'User tidak ditemukan';
      case 'wrong-password':
        return 'Password salah';
      default:
        return 'Terjadi kesalahan. Silakan coba lagi.';
    }
  }
}