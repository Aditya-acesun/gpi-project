import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../models/user_profile.dart';
import '../../state/app_state.dart';
import '../../widgets/avatar_badge.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _openEditProfileSheet(context, user),
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              Navigator.of(context).pop();
              await appState.signOut();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 86,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  alignment: Alignment.topRight,
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      appState.isFirebaseBacked
                          ? 'Firebase Synced'
                          : 'Local Demo Mode',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -28),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AvatarBadge(
                              initials: user.avatarInitials,
                              colorValue: user.avatarColorValue,
                              radius: 36,
                              showOpenToWorkRing: user.openToOpportunities,
                            ),
                            const Spacer(),
                            RolePill(role: user.role),
                          ],
                        ),
                      ),
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.headline,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${user.university} • ${user.location}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${user.connectionsCount} connections • ${user.streakDays}-day learning streak',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      if (user.openToOpportunities) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.successSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                color: AppColors.success,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Open to Internships & Entry-Level Roles',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.about,
                    style: const TextStyle(fontSize: 13.5, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Experience & Projects',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Add experience or project',
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _openAddExperienceDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...user.experiences.map(
                    (exp) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: exp.isProject
                                ? AppColors.purpleSoft
                                : AppColors.primarySoft,
                            child: Icon(
                              exp.isProject ? Icons.code : Icons.business_center,
                              size: 18,
                              color: exp.isProject
                                  ? AppColors.purpleAccent
                                  : AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exp.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${exp.organization} • ${exp.duration}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  exp.description,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Education',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...user.education.map(
                    (edu) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.accentGoldSoft,
                          child: Icon(
                            Icons.school,
                            size: 18,
                            color: AppColors.warning,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                edu.institution,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${edu.degree} • ${edu.fieldOfStudy}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '${edu.period}${edu.gpaOrGrade.isNotEmpty ? ' • ${edu.gpaOrGrade}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Verified Skills & Endorsements',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Add skill',
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _openAddSkillDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...user.skills.map(
                    (skill) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        skill.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${skill.endorsements} endorsement${skill.endorsements == 1 ? '' : 's'}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: OutlinedButton(
                        onPressed: () => appState.endorseSkill(skill.name),
                        child: Text(
                          skill.endorsedByMe ? 'Endorsed ✓' : 'Endorse',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openEditProfileSheet(BuildContext context, UserProfile user) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.fullName);
    final headlineCtrl = TextEditingController(text: user.headline);
    final uniCtrl = TextEditingController(text: user.university);
    final degreeCtrl = TextEditingController(text: user.degree);
    final yearCtrl = TextEditingController(text: user.graduationYear);
    final locCtrl = TextEditingController(text: user.location);
    final aboutCtrl = TextEditingController(text: user.about);
    bool openToOpps = user.openToOpportunities;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) {
          final bottomInset = MediaQuery.of(sheetCtx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(18, 16, 18, 18 + bottomInset),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                      validator: AppValidators.validateName,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: headlineCtrl,
                      decoration: const InputDecoration(labelText: 'Headline'),
                      validator: (v) => AppValidators.validateRequiredText(
                        v,
                        fieldLabel: 'Headline',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: uniCtrl,
                      decoration: const InputDecoration(labelText: 'University'),
                      validator: (v) => AppValidators.validateRequiredText(
                        v,
                        fieldLabel: 'University',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: degreeCtrl,
                            decoration: const InputDecoration(labelText: 'Degree'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: yearCtrl,
                            decoration: const InputDecoration(labelText: 'Year'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: locCtrl,
                      decoration: const InputDecoration(labelText: 'Location'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: aboutCtrl,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'About'),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Open to Internships & Jobs'),
                      value: openToOpps,
                      onChanged: (v) => setModalState(() => openToOpps = v),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final appState = context.read<AppState>();
                        Navigator.pop(sheetCtx);
                        await appState.updateProfile(
                          fullName: nameCtrl.text,
                          headline: headlineCtrl.text,
                          university: uniCtrl.text,
                          degree: degreeCtrl.text,
                          graduationYear: yearCtrl.text,
                          location: locCtrl.text,
                          about: aboutCtrl.text,
                          openToOpportunities: openToOpps,
                        );
                      },
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openAddSkillDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Add Skill'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'e.g. System Design, SQL, Figma',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final skill = ctrl.text.trim();
              Navigator.pop(dialogCtx);
              if (skill.isNotEmpty) {
                await context.read<AppState>().addSkill(skill);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _openAddExperienceDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final orgCtrl = TextEditingController();
    final durCtrl = TextEditingController(text: '2026');
    final descCtrl = TextEditingController();
    bool isProject = true;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setState) => AlertDialog(
          title: const Text('Add Project or Experience'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Role / Project Title'),
                    validator: (v) => AppValidators.validateRequiredText(
                      v,
                      fieldLabel: 'Title',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: orgCtrl,
                    decoration: const InputDecoration(labelText: 'Organization / Course'),
                    validator: (v) => AppValidators.validateRequiredText(
                      v,
                      fieldLabel: 'Organization',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: durCtrl,
                    decoration: const InputDecoration(labelText: 'Duration'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: descCtrl,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Summary'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Academic / Personal Project'),
                    value: isProject,
                    onChanged: (v) => setState(() => isProject = v ?? true),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final appState = context.read<AppState>();
                Navigator.pop(dialogCtx);
                await appState.addExperience(
                  ExperienceItem(
                    id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
                    title: AppValidators.sanitizeText(titleCtrl.text),
                    organization: AppValidators.sanitizeText(orgCtrl.text),
                    duration: AppValidators.sanitizeText(durCtrl.text),
                    description: AppValidators.sanitizeText(descCtrl.text),
                    isProject: isProject,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
