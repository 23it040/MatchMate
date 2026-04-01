import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'email_notification_service.dart';

/// Authentication service for managing user login, registration, and logout
/// Keep all Firebase logic separate from UI code
class AuthService {
  static final AuthService _instance = AuthService._internal();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AuthService._internal();

  /// Get singleton instance of AuthService
  factory AuthService() {
    return _instance;
  }

  /// Get the current authenticated user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Check if user is currently authenticated
  bool get isUserSignedIn => _firebaseAuth.currentUser != null;

  /// Sign in with email and password
  /// 
  /// Throws [FirebaseAuthException] on authentication failure
  /// Returns the authenticated User on success
  Future<User?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final UserCredential userCredential =
        await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    
    // Send login notification
    if (userCredential.user != null && userCredential.user!.email != null) {
      await EmailNotificationService().sendAccountActivityNotification(
        userCredential.user!.email!, 
        "Successful Login"
      );
    }
    
    return userCredential.user;
  }

  /// Register new user with email and password
  /// 
  /// Throws [FirebaseAuthException] on registration failure
  /// Returns the newly created User on success
  Future<User?> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    final UserCredential userCredential =
        await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    
    if (userCredential.user != null) {
      // Store user profile data in Firestore
      final user = UserModel(
        id: userCredential.user!.uid,
        name: name,
        email: email.trim(),
        createdAt: DateTime.now(),
      );
      
      await _db.collection('users').doc(user.id).set(user.toMap());

      // Send registration notification
      await EmailNotificationService().sendAccountActivityNotification(
        user.email, 
        "Account Created Successfully"
      );
    }
    
    return userCredential.user;
  }

  /// Get user data from Firestore
  Future<UserModel?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  /// Update user profile
  Future<void> updateProfile({required String name}) async {
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      await _db.collection('users').doc(user.uid).update({
        'name': name,
      });
    }
  }

  /// Sign out the current user
  /// 
  /// Throws exception if sign out fails
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Get user-friendly error message from FirebaseAuthException
  static String getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'This email is already registered. Please login.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}

