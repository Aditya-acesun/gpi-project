import '../models/job_opportunity.dart';
import '../models/post.dart';
import '../models/user_profile.dart';

/// Abstraction layer separating UI/State from Cloud Firestore / Firebase Auth
/// so the app runs cleanly both with live Firebase and in Local Demo Mode.
abstract class AuthGateway {
  bool get isFirebaseBacked;
  String? get currentUid;

  Future<UserProfile?> restoreSession();

  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<UserProfile> signUp({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String degree,
    required String graduationYear,
    required String role,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}

abstract class DataGateway {
  Future<void> saveUserProfile(UserProfile profile);

  Future<List<FeedPost>> fetchPosts();
  Future<void> createPost(FeedPost post);
  Future<void> updatePost(FeedPost post);

  Future<List<JobApplication>> fetchApplications(String uid);
  Future<void> submitApplication(JobApplication application);
}
