import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/post.dart';
import 'avatar_badge.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.onReaction,
    required this.onBookmark,
    required this.onCommentTap,
    required this.onShareTap,
  });

  final FeedPost post;
  final String currentUserId;
  final ValueChanged<ReactionType> onReaction;
  final VoidCallback onBookmark;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    final activeReaction = post.reactionForUser(currentUserId);
    final isSaved = post.isBookmarkedBy(currentUserId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AvatarBadge(
                  initials: post.authorInitials,
                  colorValue: post.authorColorValue,
                  radius: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            post.authorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          RolePill(role: post.authorRole),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        post.authorHeadline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${post.authorUniversity} • ${formatTimeAgo(post.createdAt)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isSaved ? 'Remove bookmark' : 'Save post',
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? AppColors.primary : AppColors.textSecondary,
                  ),
                  onPressed: onBookmark,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                post.category.label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              post.content,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: post.tags
                    .map(
                      (tag) => Text(
                        tag.startsWith('#') ? tag : '#$tag',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (post.attachmentTitle != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.attachmentTitle!,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (post.attachmentSubtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              post.attachmentSubtitle!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (post.totalReactions > 0) ...[
                  const Icon(Icons.thumb_up, size: 14, color: AppColors.primary),
                  const SizedBox(width: 3),
                  const Icon(Icons.celebration, size: 14, color: AppColors.accentGold),
                  const SizedBox(width: 6),
                  Text(
                    '${post.totalReactions} reactions',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ] else
                  const Text(
                    'Be the first to react',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                const Spacer(),
                Text(
                  '${post.comments.length} comment${post.comments.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ReactionButton(
                  activeReaction: activeReaction,
                  onTap: () => onReaction(activeReaction ?? ReactionType.like),
                  onSelected: onReaction,
                ),
                _PostActionButton(
                  icon: Icons.mode_comment_outlined,
                  label: 'Comment',
                  onTap: onCommentTap,
                ),
                _PostActionButton(
                  icon: Icons.share_outlined,
                  label: 'Share',
                  onTap: onShareTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.activeReaction,
    required this.onTap,
    required this.onSelected,
  });

  final ReactionType? activeReaction;
  final VoidCallback onTap;
  final ValueChanged<ReactionType> onSelected;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String label, Color color) = switch (activeReaction) {
      ReactionType.like => (Icons.thumb_up, 'Liked', AppColors.primary),
      ReactionType.celebrate => (Icons.celebration, 'Celebrated', AppColors.accentGold),
      ReactionType.insightful => (Icons.lightbulb, 'Insightful', AppColors.purpleAccent),
      null => (Icons.thumb_up_outlined, 'Like', AppColors.textSecondary),
    };

    return PopupMenuButton<ReactionType>(
      tooltip: 'Hold or pick reaction',
      onSelected: onSelected,
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: ReactionType.like,
          child: Row(
            children: [
              Icon(Icons.thumb_up, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Text('Like'),
            ],
          ),
        ),
        PopupMenuItem(
          value: ReactionType.celebrate,
          child: Row(
            children: [
              Icon(Icons.celebration, color: AppColors.accentGold, size: 18),
              SizedBox(width: 8),
              Text('Celebrate'),
            ],
          ),
        ),
        PopupMenuItem(
          value: ReactionType.insightful,
          child: Row(
            children: [
              Icon(Icons.lightbulb, color: AppColors.purpleAccent, size: 18),
              SizedBox(width: 8),
              Text('Insightful'),
            ],
          ),
        ),
      ],
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      activeReaction != null ? FontWeight.w700 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostActionButton extends StatelessWidget {
  const _PostActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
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
