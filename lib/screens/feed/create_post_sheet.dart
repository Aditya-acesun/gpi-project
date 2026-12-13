import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../models/post.dart';
import '../../state/app_state.dart';
import '../../widgets/avatar_badge.dart';

class CreatePostSheet extends StatefulWidget {
  const CreatePostSheet({
    super.key,
    this.initialCategory = PostCategory.project,
  });

  final PostCategory initialCategory;

  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<CreatePostSheet> {
  final _formKey = GlobalKey<FormState>();
  final _contentCtrl = TextEditingController();
  final _attachmentCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController(text: '#Flutter, #GPI, #Learning');
  late PostCategory _category;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _attachmentCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isPosting = true);

    final tags = _tagsCtrl.text
        .split(RegExp(r'[,\s]+'))
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .map((t) => t.startsWith('#') ? t : '#$t')
        .take(5)
        .toList();

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    await context.read<AppState>().createPost(
          category: _category,
          content: _contentCtrl.text,
          tags: tags,
          attachmentTitle: _attachmentCtrl.text.trim().isEmpty
              ? null
              : _attachmentCtrl.text.trim(),
          attachmentSubtitle: _attachmentCtrl.text.trim().isEmpty
              ? null
              : '${_category.label} • Attached by student',
        );

    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Post published to the GPI Connect feed!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (user != null) ...[
                    AvatarBadge(
                      initials: user.avatarInitials,
                      colorValue: user.avatarColorValue,
                      radius: 20,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Student',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const Text(
                          'Posting to Higher-Ed Network',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _isPosting ? null : _publish,
                    child: const Text('Post'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: PostCategory.values
                    .map(
                      (c) => ChoiceChip(
                        label: Text(c.label),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentCtrl,
                minLines: 4,
                maxLines: 7,
                decoration: const InputDecoration(
                  hintText:
                      'What did you build, learn, or want mentor advice on today?',
                  alignLabelWithHint: true,
                ),
                validator: (v) => AppValidators.validateRequiredText(
                  v,
                  fieldLabel: 'Post content',
                  minLength: 10,
                  maxLength: 1000,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _attachmentCtrl,
                decoration: const InputDecoration(
                  labelText: 'Project / Certificate Highlight (Optional)',
                  hintText: 'e.g. GitHub Repo: Campus Placement Tracker',
                  prefixIcon: Icon(Icons.link),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tagsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Skill Hashtags',
                  hintText: '#Flutter, #Internships, #DatabaseDesign',
                  prefixIcon: Icon(Icons.tag),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
