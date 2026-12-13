import 'package:flutter/foundation.dart';

import '../core/utils/validators.dart';
import '../data/seed_data.dart';
import '../models/app_notification.dart';
import '../models/connection_item.dart';
import '../models/job_opportunity.dart';
import '../models/learning_course.dart';
import '../models/message_thread.dart';
import '../models/post.dart';
import '../models/user_profile.dart';
import '../services/demo_gateway.dart';
import '../services/network_repository.dart';

/// Central reactive application store driving the LinkedIn-style SPA shell,
/// authentication lifecycle, feed interactions, networking, jobs, learning,
/// messaging, and notifications.
class AppState extends ChangeNotifier {
  AppState({
    required this.authGateway,
    required this.dataGateway,
  });

  final AuthGateway authGateway;
  final DataGateway dataGateway;

  bool _isInitializing = true;
  bool _isBusy = false;
  int _activeTabIndex = 0;
  String _searchQuery = '';
  PostCategory? _feedCategoryFilter;

  UserProfile? _currentUser;
  List<FeedPost> _posts = [];
  List<NetworkPeer> _peers = [];
  List<JobOpportunity> _jobs = [];
  List<JobApplication> _applications = [];
  final Set<String> _savedJobIds = {'job_2'};
  List<LearningCourse> _courses = [];
  final Map<String, Set<String>> _completedLessonsByCourse = {
    'course_1': {'c1_l1', 'c1_l2', 'c1_l3'},
    'course_2': {'c2_l1'},
  };
  List<MessageThread> _threads = [];
  List<AppNotification> _notifications = [];

  bool get isInitializing => _isInitializing;
  bool get isBusy => _isBusy;
  bool get isAuthenticated => _currentUser != null;
  bool get isFirebaseBacked => authGateway.isFirebaseBacked;
  int get activeTabIndex => _activeTabIndex;
  String get searchQuery => _searchQuery;
  PostCategory? get feedCategoryFilter => _feedCategoryFilter;

  UserProfile? get currentUser => _currentUser;
  List<JobOpportunity> get jobs => List.unmodifiable(_jobs);
  List<JobApplication> get applications => List.unmodifiable(_applications);
  Set<String> get savedJobIds => Set.unmodifiable(_savedJobIds);
  List<LearningCourse> get courses => List.unmodifiable(_courses);
  List<MessageThread> get threads => List.unmodifiable(_threads);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  int get unreadMessagesCount =>
      _threads.fold(0, (sum, t) => sum + t.unreadCount);

  int get pendingInvitationsCount =>
      _peers.where((p) => p.status == ConnectionStatus.pendingIncoming).length;

  List<FeedPost> get filteredPosts {
    final q = _searchQuery.trim().toLowerCase();
    return _posts.where((post) {
      if (_feedCategoryFilter != null && post.category != _feedCategoryFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return post.content.toLowerCase().contains(q) ||
          post.authorName.toLowerCase().contains(q) ||
          post.authorHeadline.toLowerCase().contains(q) ||
          post.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  List<NetworkPeer> peersByStatus(ConnectionStatus status) {
    final q = _searchQuery.trim().toLowerCase();
    return _peers.where((peer) {
      if (peer.status != status) return false;
      if (q.isEmpty) return true;
      return peer.fullName.toLowerCase().contains(q) ||
          peer.headline.toLowerCase().contains(q) ||
          peer.university.toLowerCase().contains(q) ||
          peer.sharedSkills.any((s) => s.toLowerCase().contains(q));
    }).toList();
  }

  List<JobOpportunity> filteredJobs({String typeFilter = 'All'}) {
    final q = _searchQuery.trim().toLowerCase();
    return _jobs.where((job) {
      if (typeFilter == 'Saved' && !_savedJobIds.contains(job.id)) {
        return false;
      } else if (typeFilter != 'All' &&
          typeFilter != 'Saved' &&
          job.jobType != typeFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return job.title.toLowerCase().contains(q) ||
          job.company.toLowerCase().contains(q) ||
          job.location.toLowerCase().contains(q) ||
          job.skills.any((s) => s.toLowerCase().contains(q));
    }).toList();
  }

  bool hasAppliedToJob(String jobId) =>
      _applications.any((a) => a.jobId == jobId);

  JobApplication? applicationForJob(String jobId) {
    for (final app in _applications) {
      if (app.jobId == jobId) return app;
    }
    return null;
  }

  Set<String> completedLessonsForCourse(String courseId) =>
      _completedLessonsByCourse[courseId] ?? const {};

  double courseProgress(LearningCourse course) {
    if (course.lessons.isEmpty) return 0;
    final done = completedLessonsForCourse(course.id).length;
    return (done / course.lessons.length).clamp(0.0, 1.0);
  }

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();
    try {
      final restored = await authGateway.restoreSession();
      _currentUser = restored;
      await _loadWorkspaceData();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> _loadWorkspaceData() async {
    _posts = List<FeedPost>.from(await dataGateway.fetchPosts());
    _peers = List<NetworkPeer>.from(SeedData.initialPeers());
    _jobs = List<JobOpportunity>.from(SeedData.initialJobs());
    _courses = List<LearningCourse>.from(SeedData.initialCourses());
    _threads = List<MessageThread>.from(SeedData.initialThreads());
    _notifications =
        List<AppNotification>.from(SeedData.initialNotifications());

    final uid = _currentUser?.uid;
    if (uid != null) {
      _applications = List<JobApplication>.from(
        await dataGateway.fetchApplications(uid),
      );
    } else {
      _applications = [];
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      _currentUser = await authGateway.signIn(
        email: email,
        password: password,
      );
      _activeTabIndex = 0;
      await _loadWorkspaceData();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signInDemo() async {
    _setBusy(true);
    try {
      if (authGateway is DemoAuthGateway) {
        _currentUser = await (authGateway as DemoAuthGateway).signInAsDemoStudent();
      } else {
        _currentUser = SeedData.defaultStudentProfile();
      }
      _activeTabIndex = 0;
      await _loadWorkspaceData();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String degree,
    required String graduationYear,
    required String role,
  }) async {
    _setBusy(true);
    try {
      _currentUser = await authGateway.signUp(
        fullName: fullName,
        email: email,
        password: password,
        university: university,
        degree: degree,
        graduationYear: graduationYear,
        role: role,
      );
      _activeTabIndex = 0;
      await _loadWorkspaceData();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    await authGateway.sendPasswordReset(email);
  }

  Future<void> signOut() async {
    _setBusy(true);
    try {
      await authGateway.signOut();
      _currentUser = null;
      _activeTabIndex = 0;
      _searchQuery = '';
      _feedCategoryFilter = null;
    } finally {
      _setBusy(false);
    }
  }

  void setTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFeedFilter(PostCategory? category) {
    _feedCategoryFilter = category;
    notifyListeners();
  }

  Future<void> createPost({
    required PostCategory category,
    required String content,
    required List<String> tags,
    String? attachmentTitle,
    String? attachmentSubtitle,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final post = FeedPost(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      authorId: user.uid,
      authorName: user.fullName,
      authorHeadline: user.headline,
      authorUniversity: user.university,
      authorRole: user.role,
      authorInitials: user.avatarInitials,
      authorColorValue: user.avatarColorValue,
      category: category,
      content: AppValidators.sanitizeText(content),
      tags: tags,
      attachmentTitle:
          attachmentTitle?.trim().isEmpty ?? true ? null : attachmentTitle!.trim(),
      attachmentSubtitle: attachmentSubtitle?.trim().isEmpty ?? true
          ? null
          : attachmentSubtitle!.trim(),
      createdAt: DateTime.now(),
      likedBy: const [],
      celebratedBy: const [],
      insightfulBy: const [],
      bookmarkedBy: const [],
      comments: const [],
    );

    _posts.insert(0, post);
    notifyListeners();
    await dataGateway.createPost(post);
  }

  Future<void> toggleReaction(String postId, ReactionType type) async {
    final user = _currentUser;
    if (user == null) return;
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;

    final post = _posts[idx];
    final liked = List<String>.from(post.likedBy)..remove(user.uid);
    final celebrated = List<String>.from(post.celebratedBy)..remove(user.uid);
    final insightful = List<String>.from(post.insightfulBy)..remove(user.uid);

    final current = post.reactionForUser(user.uid);
    if (current != type) {
      switch (type) {
        case ReactionType.like:
          liked.add(user.uid);
        case ReactionType.celebrate:
          celebrated.add(user.uid);
        case ReactionType.insightful:
          insightful.add(user.uid);
      }
    }

    final updated = post.copyWith(
      likedBy: liked,
      celebratedBy: celebrated,
      insightfulBy: insightful,
    );
    _posts[idx] = updated;
    notifyListeners();
    await dataGateway.updatePost(updated);
  }

  Future<void> toggleBookmark(String postId) async {
    final user = _currentUser;
    if (user == null) return;
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;

    final post = _posts[idx];
    final saved = List<String>.from(post.bookmarkedBy);
    if (saved.contains(user.uid)) {
      saved.remove(user.uid);
    } else {
      saved.add(user.uid);
    }

    final updated = post.copyWith(bookmarkedBy: saved);
    _posts[idx] = updated;
    notifyListeners();
    await dataGateway.updatePost(updated);
  }

  Future<void> addComment(String postId, String rawText) async {
    final user = _currentUser;
    if (user == null) return;
    final clean = AppValidators.sanitizeText(rawText);
    if (clean.isEmpty) return;

    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;

    final post = _posts[idx];
    final comment = PostComment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      authorId: user.uid,
      authorName: user.fullName,
      authorHeadline: user.headline,
      authorInitials: user.avatarInitials,
      authorColorValue: user.avatarColorValue,
      text: clean,
      createdAt: DateTime.now(),
    );

    final updated = post.copyWith(comments: [...post.comments, comment]);
    _posts[idx] = updated;
    notifyListeners();
    await dataGateway.updatePost(updated);
  }

  void acceptConnection(String peerId) {
    final idx = _peers.indexWhere((p) => p.id == peerId);
    if (idx == -1) return;

    final peer = _peers[idx];
    _peers[idx] = peer.copyWith(status: ConnectionStatus.connected);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        connectionsCount: _currentUser!.connectionsCount + 1,
      );
    }
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        kind: NotificationKind.connection,
        title: 'You are now connected with ${peer.fullName}',
        body: 'Start a conversation or collaborate on projects together.',
        createdAt: DateTime.now(),
        isRead: false,
        targetTabIndex: 1,
      ),
    );
    notifyListeners();
  }

  void ignoreConnection(String peerId) {
    _peers.removeWhere((p) => p.id == peerId);
    notifyListeners();
  }

  void sendConnectionRequest(String peerId) {
    final idx = _peers.indexWhere((p) => p.id == peerId);
    if (idx == -1) return;
    _peers[idx] = _peers[idx].copyWith(status: ConnectionStatus.pendingOutgoing);
    notifyListeners();
  }

  void toggleSaveJob(String jobId) {
    if (_savedJobIds.contains(jobId)) {
      _savedJobIds.remove(jobId);
    } else {
      _savedJobIds.add(jobId);
    }
    notifyListeners();
  }

  Future<void> applyToJob({
    required JobOpportunity job,
    required String coverNote,
    required String portfolioUrl,
  }) async {
    final user = _currentUser;
    if (user == null || hasAppliedToJob(job.id)) return;

    final application = JobApplication(
      id: 'app_${DateTime.now().millisecondsSinceEpoch}',
      jobId: job.id,
      applicantId: user.uid,
      coverNote: AppValidators.sanitizeText(coverNote),
      portfolioUrl: portfolioUrl.trim(),
      status: 'Applied',
      appliedAt: DateTime.now(),
    );

    _applications.add(application);
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        kind: NotificationKind.job,
        title: 'Application submitted to ${job.company}',
        body: '${job.title} • Track status anytime in Jobs & Learning.',
        createdAt: DateTime.now(),
        isRead: false,
        targetTabIndex: 4,
      ),
    );
    notifyListeners();
    await dataGateway.submitApplication(application);
  }

  Future<void> toggleLessonCompletion(String courseId, String lessonId) async {
    final set = _completedLessonsByCourse.putIfAbsent(courseId, () => <String>{});
    if (set.contains(lessonId)) {
      set.remove(lessonId);
    } else {
      set.add(lessonId);
    }

    final course = _courses.firstWhere((c) => c.id == courseId);
    final user = _currentUser;
    if (user != null) {
      final completedCourses = List<String>.from(user.completedCourseIds);
      final isNowDone = set.length == course.lessons.length;
      if (isNowDone && !completedCourses.contains(courseId)) {
        completedCourses.add(courseId);
        _currentUser = user.copyWith(
          completedCourseIds: completedCourses,
          streakDays: user.streakDays + 1,
        );
        _notifications.insert(
          0,
          AppNotification(
            id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
            kind: NotificationKind.learning,
            title: 'Course Completed: ${course.title}',
            body: 'Your skill badge has been added to your student profile!',
            createdAt: DateTime.now(),
            isRead: false,
            targetTabIndex: 4,
          ),
        );
        await dataGateway.saveUserProfile(_currentUser!);
      } else if (!isNowDone && completedCourses.contains(courseId)) {
        completedCourses.remove(courseId);
        _currentUser = user.copyWith(completedCourseIds: completedCourses);
        await dataGateway.saveUserProfile(_currentUser!);
      }
    }
    notifyListeners();
  }

  MessageThread openOrStartThreadWithPeer(NetworkPeer peer) {
    final existingIdx =
        _threads.indexWhere((t) => t.participantId == peer.id);
    if (existingIdx != -1) {
      final thread = _threads[existingIdx].copyWith(unreadCount: 0);
      _threads[existingIdx] = thread;
      notifyListeners();
      return thread;
    }

    final newThread = MessageThread(
      id: 'thread_${DateTime.now().millisecondsSinceEpoch}',
      participantId: peer.id,
      participantName: peer.fullName,
      participantHeadline: peer.headline,
      participantRole: peer.role,
      participantInitials: peer.initials,
      participantColorValue: peer.colorValue,
      unreadCount: 0,
      messages: const [],
    );
    _threads.insert(0, newThread);
    notifyListeners();
    return newThread;
  }

  void markThreadRead(String threadId) {
    final idx = _threads.indexWhere((t) => t.id == threadId);
    if (idx == -1) return;
    if (_threads[idx].unreadCount == 0) return;
    _threads[idx] = _threads[idx].copyWith(unreadCount: 0);
    notifyListeners();
  }

  void sendMessage(String threadId, String rawText) {
    final user = _currentUser;
    if (user == null) return;
    final clean = AppValidators.sanitizeText(rawText);
    if (clean.isEmpty) return;

    final idx = _threads.indexWhere((t) => t.id == threadId);
    if (idx == -1) return;

    final thread = _threads[idx];
    final message = ChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      senderId: user.uid,
      text: clean,
      sentAt: DateTime.now(),
    );

    _threads[idx] = thread.copyWith(
      unreadCount: 0,
      messages: [...thread.messages, message],
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String fullName,
    required String headline,
    required String university,
    required String degree,
    required String graduationYear,
    required String location,
    required String about,
    required bool openToOpportunities,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final cleanName = AppValidators.sanitizeText(fullName);
    _currentUser = user.copyWith(
      fullName: cleanName,
      avatarInitials: AppValidators.extractInitials(cleanName),
      headline: AppValidators.sanitizeText(headline),
      university: AppValidators.sanitizeText(university),
      degree: AppValidators.sanitizeText(degree),
      graduationYear: graduationYear.trim(),
      location: AppValidators.sanitizeText(location),
      about: AppValidators.sanitizeText(about),
      openToOpportunities: openToOpportunities,
    );
    notifyListeners();
    await dataGateway.saveUserProfile(_currentUser!);
  }

  Future<void> endorseSkill(String skillName) async {
    final user = _currentUser;
    if (user == null) return;
    final updatedSkills = user.skills.map((skill) {
      if (skill.name != skillName) return skill;
      final nextEndorsed = !skill.endorsedByMe;
      return skill.copyWith(
        endorsedByMe: nextEndorsed,
        endorsements:
            nextEndorsed ? skill.endorsements + 1 : skill.endorsements - 1,
      );
    }).toList();

    _currentUser = user.copyWith(skills: updatedSkills);
    notifyListeners();
    await dataGateway.saveUserProfile(_currentUser!);
  }

  Future<void> addSkill(String rawSkill) async {
    final user = _currentUser;
    if (user == null) return;
    final clean = AppValidators.sanitizeText(rawSkill);
    if (clean.isEmpty) return;
    if (user.skills.any((s) => s.name.toLowerCase() == clean.toLowerCase())) {
      return;
    }
    _currentUser = user.copyWith(
      skills: [...user.skills, SkillEndorsement(name: clean, endorsements: 1)],
    );
    notifyListeners();
    await dataGateway.saveUserProfile(_currentUser!);
  }

  Future<void> addExperience(ExperienceItem item) async {
    final user = _currentUser;
    if (user == null) return;
    _currentUser = user.copyWith(
      experiences: [item, ...user.experiences],
    );
    notifyListeners();
    await dataGateway.saveUserProfile(_currentUser!);
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
