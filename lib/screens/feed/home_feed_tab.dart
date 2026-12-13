import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/post.dart';
import '../../state/app_state.dart';
import '../../widgets/avatar_badge.dart';
import '../../widgets/post_card.dart';
import 'create_post_sheet.dart';

class HomeFeedTab extends StatelessWidget {
  const HomeFeedTab({
    super.key,
    required this.onOpenProfile,
  });

  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser;
    if (user == null) return const SizedBox.shrink();

    final posts = appState.filteredPosts;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        _StreakAndGrowthBanner(
          streakDays: user.streakDays,
          completedCourses: user.completedCourseIds.length,
          connectionsCount: user.connectionsCount,
          onOpenLearning: () => appState.setTab(4),
          onOpenProfile: onOpenProfile,
        ),
        const SizedBox(height: 10),
        _QuickComposerCard(
          initials: user.avatarInitials,
          colorValue: user.avatarColorValue,
          onTap: (initialCategory) => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => CreatePostSheet(initialCategory: initialCategory),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All Updates'),
                  selected: appState.feedCategoryFilter == null,
                  onSelected: (_) => appState.setFeedFilter(null),
                ),
              ),
              ...PostCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category.label),
                    selected: appState.feedCategoryFilter == category,
                    onSelected: (_) => appState.setFeedFilter(
                      appState.feedCategoryFilter == category ? null : category,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (posts.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_outlined,
                    size: 38,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No matching posts found',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Try clearing your search or category filter, or share a new update.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      appState.setSearchQuery('');
                      appState.setFeedFilter(null);
                    },
                    child: const Text('Reset Filters'),
                  ),
                ],
              ),
            ),
          )
        else
          ...posts.map(
            (post) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PostCard(
                post: post,
                currentUserId: user.uid,
                onReaction: (type) => appState.toggleReaction(post.id, type),
                onBookmark: () {
                  final wasSaved = post.isBookmarkedBy(user.uid);
                  appState.toggleBookmark(post.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        wasSaved
                            ? 'Removed from saved posts.'
                            : 'Saved post for later reference.',
                      ),
                    ),
                  );
                },
                onCommentTap: () => _openCommentsSheet(context, post),
                onShareTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Shared "${post.authorName}" update to your student clipboard.',
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  void _openCommentsSheet(BuildContext context, FeedPost post) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _CommentsSheet(postId: post.id),
    );
  }
}

class _StreakAndGrowthBanner extends StatelessWidget {
  const _StreakAndGrowthBanner({
    required this.streakDays,
    required this.completedCourses,
    required this.connectionsCount,
    required this.onOpenLearning,
    required this.onOpenProfile,
  });

  final int streakDays;
  final int completedCourses;
  final int connectionsCount;
  final VoidCallback onOpenLearning;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.local_fire_department,
              color: AppColors.accentGold,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$streakDays-Day Continuous Learning Streak',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$connectionsCount connections • $completedCourses track${completedCourses == 1 ? '' : 's'} completed',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: onOpenLearning,
            child: const Text(
              'Upskill',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickComposerCard extends StatelessWidget {
  const _QuickComposerCard({
    required this.initials,
    required this.colorValue,
    required this.onTap,
  });

  final String initials;
  final int colorValue;
  final ValueChanged<PostCategory> onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                AvatarBadge(
                  initials: initials,
                  colorValue: colorValue,
                  radius: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => onTap(PostCategory.project),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'Share a project, internship update, or mentor question...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ComposerShortcut(
                  icon: Icons.code_rounded,
                  color: AppColors.primary,
                  label: 'Project',
                  onTap: () => onTap(PostCategory.project),
                ),
                _ComposerShortcut(
                  icon: Icons.school_outlined,
                  color: AppColors.success,
                  label: 'Milestone',
                  onTap: () => onTap(PostCategory.learning),
                ),
                _ComposerShortcut(
                  icon: Icons.forum_outlined,
                  color: AppColors.purpleAccent,
                  label: 'Ask Mentor',
                  onTap: () => onTap(PostCategory.mentorship),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposerShortcut extends StatelessWidget {
  const _ComposerShortcut({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.postId});

  final String postId;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final post = appState.filteredPosts.cast<FeedPost?>().firstWhere(
          (p) => p?.id == widget.postId,
          orElse: () => null,
        );

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (context, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Discussion & Peer Feedback',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: post == null || post.comments.isEmpty
                  ? const Center(
                      child: Text(
                        'No comments yet. Start the conversation!',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(14),
                      itemCount: post.comments.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final c = post.comments[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AvatarBadge(
                              initials: c.authorInitials,
                              colorValue: c.authorColorValue,
                              radius: 17,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            c.authorName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          formatTimeAgo(c.createdAt),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      c.authorHeadline,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      c.text,
                                      style: const TextStyle(fontSize: 13.5),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentCtrl,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Write constructive feedback or a question...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send_rounded),
                    onPressed: () async {
                      final text = _commentCtrl.text.trim();
                      if (text.isEmpty) return;
                      _commentCtrl.clear();
                      await appState.addComment(widget.postId, text);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
