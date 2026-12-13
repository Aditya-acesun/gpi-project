import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/validators.dart';
import '../data/seed_data.dart';
import '../models/job_opportunity.dart';
import '../models/post.dart';
import '../models/user_profile.dart';
import 'network_repository.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  bool get isFirebaseBacked => true;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Future<UserProfile?> restoreSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data() != null) {
      return UserProfile.fromMap(doc.data()!);
    }

    final fallback = SeedData.defaultStudentProfile(
      uid: user.uid,
      fullName: user.displayName ?? 'GPI Student',
      email: user.email ?? '',
    );
    await _firestore.collection('users').doc(user.uid).set(fallback.toMap());
    return fallback;
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw AuthException('Sign-in failed. Please try again.');
      }
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data()!);
      }
      final profile = SeedData.defaultStudentProfile(
        uid: user.uid,
        fullName: user.displayName ?? 'GPI Student',
        email: user.email ?? email.trim(),
      );
      await _firestore.collection('users').doc(user.uid).set(profile.toMap());
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e.code));
    }
  }

  @override
  Future<UserProfile> signUp({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String degree,
    required String graduationYear,
    required String role,
  }) async {
    try {
      final cleanName = AppValidators.sanitizeText(fullName);
      final cleanUni = AppValidators.sanitizeText(university);
      final cleanDegree = AppValidators.sanitizeText(degree);

      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw AuthException('Account creation failed. Please try again.');
      }

      await user.updateDisplayName(cleanName);

      final profile = SeedData.defaultStudentProfile(
        uid: user.uid,
        fullName: cleanName,
        email: email.trim(),
        university: cleanUni,
        degree: cleanDegree,
        graduationYear: graduationYear.trim(),
      ).copyWith(
        role: role,
        headline: '$role • $cleanDegree @ $cleanUni',
        avatarInitials: AppValidators.extractInitials(cleanName),
        connectionsCount: 0,
        streakDays: 1,
        completedCourseIds: const [],
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(profile.toMap());
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e.code));
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e.code));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters with numbers.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment before trying again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Authentication could not be completed ($code).';
    }
  }
}

class FirestoreDataGateway implements DataGateway {
  FirestoreDataGateway({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    await _firestore
        .collection('users')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));
  }

  @override
  Future<List<FeedPost>> fetchPosts() async {
    final snapshot = await _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(40)
        .get();
    if (snapshot.docs.isEmpty) {
      return SeedData.initialPosts();
    }
    return snapshot.docs.map((d) => FeedPost.fromMap(d.data())).toList();
  }

  @override
  Future<void> createPost(FeedPost post) async {
    await _firestore.collection('posts').doc(post.id).set(post.toMap());
  }

  @override
  Future<void> updatePost(FeedPost post) async {
    await _firestore.collection('posts').doc(post.id).set(
          post.toMap(),
          SetOptions(merge: true),
        );
  }

  @override
  Future<List<JobApplication>> fetchApplications(String uid) async {
    final snapshot = await _firestore
        .collection('applications')
        .where('applicantId', isEqualTo: uid)
        .get();
    return snapshot.docs
        .map((d) => JobApplication.fromMap(d.data()))
        .toList();
  }

  @override
  Future<void> submitApplication(JobApplication application) async {
    await _firestore
        .collection('applications')
        .doc(application.id)
        .set(application.toMap());
  }
}
