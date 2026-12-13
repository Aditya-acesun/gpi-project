import '../core/utils/validators.dart';
import '../data/seed_data.dart';
import '../models/job_opportunity.dart';
import '../models/post.dart';
import '../models/user_profile.dart';
import 'firebase_gateway.dart';
import 'network_repository.dart';

/// Self-contained local authentication & data repository used when Firebase
/// has not yet been configured via `flutterfire configure`.
class DemoAuthGateway implements AuthGateway {
  DemoAuthGateway() {
    final demo = SeedData.defaultStudentProfile();
    _accounts[demo.email] = _DemoAccount(profile: demo, password: 'DemoPassword1');
  }

  final Map<String, _DemoAccount> _accounts = {};
  UserProfile? _activeProfile;

  @override
  bool get isFirebaseBacked => false;

  @override
  String? get currentUid => _activeProfile?.uid;

  @override
  Future<UserProfile?> restoreSession() async => _activeProfile;

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final existing = _accounts[normalized];
    if (existing == null || existing.password != password) {
      throw AuthException('Invalid credentials. Use the Demo Sign-In button or register a new student account.');
    }
    _activeProfile = existing.profile;
    return existing.profile;
  }

  Future<UserProfile> signInAsDemoStudent() async {
    final demo = _accounts.values.first.profile;
    _activeProfile = demo;
    return demo;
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
    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      throw AuthException('An account with this email is already registered.');
    }
    final cleanName = AppValidators.sanitizeText(fullName);
    final cleanUni = AppValidators.sanitizeText(university);
    final cleanDegree = AppValidators.sanitizeText(degree);
    final uid = 'student_${DateTime.now().millisecondsSinceEpoch}';

    final profile = SeedData.defaultStudentProfile(
      uid: uid,
      fullName: cleanName,
      email: normalized,
      university: cleanUni,
      degree: cleanDegree,
      graduationYear: graduationYear.trim(),
    ).copyWith(
      role: role,
      headline: '$role • $cleanDegree @ $cleanUni',
      avatarInitials: AppValidators.extractInitials(cleanName),
      createdAt: DateTime.now(),
    );

    _accounts[normalized] = _DemoAccount(profile: profile, password: password);
    _activeProfile = profile;
    return profile;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    // Simulated no-op in offline mode.
  }

  @override
  Future<void> signOut() async {
    _activeProfile = null;
  }
}

class _DemoAccount {
  _DemoAccount({required this.profile, required this.password});
  UserProfile profile;
  final String password;
}

class DemoDataGateway implements DataGateway {
  final List<FeedPost> _posts = List<FeedPost>.from(SeedData.initialPosts());
  final List<JobApplication> _applications = [];

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    // Profile state lives in memory for the current demo session.
  }

  @override
  Future<List<FeedPost>> fetchPosts() async => List<FeedPost>.unmodifiable(_posts);

  @override
  Future<void> createPost(FeedPost post) async {
    _posts.insert(0, post);
  }

  @override
  Future<void> updatePost(FeedPost post) async {
    final idx = _posts.indexWhere((p) => p.id == post.id);
    if (idx != -1) {
      _posts[idx] = post;
    }
  }

  @override
  Future<List<JobApplication>> fetchApplications(String uid) async {
    return _applications.where((a) => a.applicantId == uid).toList();
  }

  @override
  Future<void> submitApplication(JobApplication application) async {
    _applications.add(application);
  }
}
