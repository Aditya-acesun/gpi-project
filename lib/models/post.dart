enum PostCategory {
  project('Project Showcase'),
  internship('Internship & Career'),
  mentorship('Ask a Mentor'),
  learning('Learning Milestone');

  const PostCategory(this.label);
  final String label;

  static PostCategory fromName(String name) {
    return PostCategory.values.firstWhere(
      (e) => e.name == name,
      orElse: () => PostCategory.project,
    );
  }
}

enum ReactionType {
  like('Like'),
  celebrate('Celebrate'),
  insightful('Insightful');

  const ReactionType(this.label);
  final String label;
}

class PostComment {
  const PostComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHeadline,
    required this.authorInitials,
    required this.authorColorValue,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String authorHeadline;
  final String authorInitials;
  final int authorColorValue;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'authorId': authorId,
        'authorName': authorName,
        'authorHeadline': authorHeadline,
        'authorInitials': authorInitials,
        'authorColorValue': authorColorValue,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PostComment.fromMap(Map<String, dynamic> map) {
    return PostComment(
      id: (map['id'] ?? '') as String,
      authorId: (map['authorId'] ?? '') as String,
      authorName: (map['authorName'] ?? '') as String,
      authorHeadline: (map['authorHeadline'] ?? '') as String,
      authorInitials: (map['authorInitials'] ?? 'U') as String,
      authorColorValue: (map['authorColorValue'] as num?)?.toInt() ?? 0xFF0A66C2,
      text: (map['text'] ?? '') as String,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '') as String) ??
          DateTime.now(),
    );
  }
}

class FeedPost {
  const FeedPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHeadline,
    required this.authorUniversity,
    required this.authorRole,
    required this.authorInitials,
    required this.authorColorValue,
    required this.category,
    required this.content,
    required this.tags,
    this.attachmentTitle,
    this.attachmentSubtitle,
    required this.createdAt,
    required this.likedBy,
    required this.celebratedBy,
    required this.insightfulBy,
    required this.bookmarkedBy,
    required this.comments,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String authorHeadline;
  final String authorUniversity;
  final String authorRole;
  final String authorInitials;
  final int authorColorValue;
  final PostCategory category;
  final String content;
  final List<String> tags;
  final String? attachmentTitle;
  final String? attachmentSubtitle;
  final DateTime createdAt;
  final List<String> likedBy;
  final List<String> celebratedBy;
  final List<String> insightfulBy;
  final List<String> bookmarkedBy;
  final List<PostComment> comments;

  int get totalReactions =>
      likedBy.length + celebratedBy.length + insightfulBy.length;

  ReactionType? reactionForUser(String uid) {
    if (likedBy.contains(uid)) return ReactionType.like;
    if (celebratedBy.contains(uid)) return ReactionType.celebrate;
    if (insightfulBy.contains(uid)) return ReactionType.insightful;
    return null;
  }

  bool isBookmarkedBy(String uid) => bookmarkedBy.contains(uid);

  FeedPost copyWith({
    List<String>? likedBy,
    List<String>? celebratedBy,
    List<String>? insightfulBy,
    List<String>? bookmarkedBy,
    List<PostComment>? comments,
  }) {
    return FeedPost(
      id: id,
      authorId: authorId,
      authorName: authorName,
      authorHeadline: authorHeadline,
      authorUniversity: authorUniversity,
      authorRole: authorRole,
      authorInitials: authorInitials,
      authorColorValue: authorColorValue,
      category: category,
      content: content,
      tags: tags,
      attachmentTitle: attachmentTitle,
      attachmentSubtitle: attachmentSubtitle,
      createdAt: createdAt,
      likedBy: likedBy ?? this.likedBy,
      celebratedBy: celebratedBy ?? this.celebratedBy,
      insightfulBy: insightfulBy ?? this.insightfulBy,
      bookmarkedBy: bookmarkedBy ?? this.bookmarkedBy,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'authorId': authorId,
        'authorName': authorName,
        'authorHeadline': authorHeadline,
        'authorUniversity': authorUniversity,
        'authorRole': authorRole,
        'authorInitials': authorInitials,
        'authorColorValue': authorColorValue,
        'category': category.name,
        'content': content,
        'tags': tags,
        'attachmentTitle': attachmentTitle,
        'attachmentSubtitle': attachmentSubtitle,
        'createdAt': createdAt.toIso8601String(),
        'likedBy': likedBy,
        'celebratedBy': celebratedBy,
        'insightfulBy': insightfulBy,
        'bookmarkedBy': bookmarkedBy,
        'comments': comments.map((c) => c.toMap()).toList(),
      };

  factory FeedPost.fromMap(Map<String, dynamic> map) {
    final rawComments = (map['comments'] as List<dynamic>?) ?? const [];
    return FeedPost(
      id: (map['id'] ?? '') as String,
      authorId: (map['authorId'] ?? '') as String,
      authorName: (map['authorName'] ?? '') as String,
      authorHeadline: (map['authorHeadline'] ?? '') as String,
      authorUniversity: (map['authorUniversity'] ?? '') as String,
      authorRole: (map['authorRole'] ?? 'Student') as String,
      authorInitials: (map['authorInitials'] ?? 'U') as String,
      authorColorValue: (map['authorColorValue'] as num?)?.toInt() ?? 0xFF0A66C2,
      category: PostCategory.fromName((map['category'] ?? 'project') as String),
      content: (map['content'] ?? '') as String,
      tags: ((map['tags'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      attachmentTitle: map['attachmentTitle'] as String?,
      attachmentSubtitle: map['attachmentSubtitle'] as String?,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '') as String) ??
          DateTime.now(),
      likedBy: ((map['likedBy'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      celebratedBy: ((map['celebratedBy'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      insightfulBy: ((map['insightfulBy'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      bookmarkedBy: ((map['bookmarkedBy'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      comments: rawComments
          .whereType<Map<String, dynamic>>()
          .map(PostComment.fromMap)
          .toList(),
    );
  }
}
