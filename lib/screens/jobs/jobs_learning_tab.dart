import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../models/job_opportunity.dart';
import '../../models/learning_course.dart';
import '../../state/app_state.dart';
import '../../widgets/avatar_badge.dart';

class JobsLearningTab extends StatefulWidget {
  const JobsLearningTab({super.key});

  @override
  State<JobsLearningTab> createState() => _JobsLearningTabState();
}

class _JobsLearningTabState extends State<JobsLearningTab> {
  int _sectionIndex = 0; // 0 = Internships & Jobs, 1 = Continuous Learning
  String _jobTypeFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    icon: Icons.work_outline,
                    label: 'Internships & Jobs',
                    selected: _sectionIndex == 0,
                    onTap: () => setState(() => _sectionIndex = 0),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _SegmentButton(
                    icon: Icons.auto_stories_outlined,
                    label: 'Learning & Skills',
                    selected: _sectionIndex == 1,
                    onTap: () => setState(() => _sectionIndex = 1),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_sectionIndex == 0)
          ..._buildJobsSection(context, appState)
        else
          ..._buildLearningSection(context, appState),
      ],
    );
  }

  List<Widget> _buildJobsSection(BuildContext context, AppState appState) {
    const filters = ['All', 'Internship', 'Full-Time', 'Apprenticeship', 'Saved'];
    final jobs = appState.filteredJobs(typeFilter: _jobTypeFilter);

    return [
      SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, idx) {
            final label = filters[idx];
            return ChoiceChip(
              label: Text(label),
              selected: _jobTypeFilter == label,
              onSelected: (_) => setState(() => _jobTypeFilter = label),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      if (jobs.isEmpty)
        const Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'No matching opportunities for the current filter.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),
        )
      else
        ...jobs.map(
          (job) {
            final isSaved = appState.savedJobIds.contains(job.id);
            final application = appState.applicationForJob(job.id);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _JobCard(
                job: job,
                isSaved: isSaved,
                application: application,
                onToggleSave: () => appState.toggleSaveJob(job.id),
                onApplyTap: () => _openApplySheet(context, job),
                onDetailsTap: () => _openJobDetails(context, job),
              ),
            );
          },
        ),
    ];
  }

  List<Widget> _buildLearningSection(BuildContext context, AppState appState) {
    final user = appState.currentUser;
    final courses = appState.courses;
    final completedCount = user?.completedCourseIds.length ?? 0;

    return [
      Card(
        color: AppColors.primarySoft.withValues(alpha: 0.6),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.school,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Continuous Professional Development',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$completedCount of ${courses.length} career tracks completed • ${user?.streakDays ?? 1}-day streak',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      ...courses.map((course) {
        final progress = appState.courseProgress(course);
        final doneLessons = appState.completedLessonsForCourse(course.id);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _openCourseSheet(context, course),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Color(course.accentColorValue)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${course.category} • ${course.level}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(course.accentColorValue),
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (progress >= 1.0)
                          const Row(
                            children: [
                              Icon(
                                Icons.verified,
                                size: 16,
                                color: AppColors.success,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Completed',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            '${(progress * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${course.provider} • ${course.durationLabel} • ★ ${course.rating}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course.description,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: AppColors.surfaceMuted,
                        color: progress >= 1.0
                            ? AppColors.success
                            : Color(course.accentColorValue),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${doneLessons.length}/${course.lessons.length} modules completed',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Open Modules →',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    ];
  }

  void _openJobDetails(BuildContext context, JobOpportunity job) {
    final appState = context.read<AppState>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (sheetCtx, scrollCtrl) => Padding(
          padding: const EdgeInsets.all(18),
          child: ListView(
            controller: scrollCtrl,
            children: [
              Row(
                children: [
                  AvatarBadge(
                    initials: job.companyInitials,
                    colorValue: job.companyColorValue,
                    radius: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${job.company} • ${job.location} (${job.workMode})',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(label: Text(job.jobType)),
                  Chip(label: Text(job.stipendOrSalary)),
                  Chip(label: Text(job.deadlineLabel)),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'About this Role',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 6),
              Text(job.description, style: const TextStyle(height: 1.45)),
              const SizedBox(height: 14),
              const Text(
                'Requirements',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 6),
              ...job.requirements.map(
                (req) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontWeight: FontWeight.w700)),
                      Expanded(child: Text(req)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: appState.hasAppliedToJob(job.id)
                    ? null
                    : () {
                        Navigator.pop(sheetCtx);
                        _openApplySheet(context, job);
                      },
                child: Text(
                  appState.hasAppliedToJob(job.id)
                      ? 'Already Applied'
                      : 'Easy Apply Now',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openApplySheet(BuildContext context, JobOpportunity job) {
    final formKey = GlobalKey<FormState>();
    final noteCtrl = TextEditingController();
    final portfolioCtrl = TextEditingController(
      text: 'https://github.com/student-portfolio',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.of(sheetCtx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, 18 + bottomInset),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Easy Apply • ${job.title}',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  job.company,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: portfolioCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Portfolio / GitHub / Resume URL',
                    prefixIcon: Icon(Icons.link),
                  ),
                  validator: AppValidators.validateOptionalUrl,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteCtrl,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Short Pitch to Recruiter',
                    hintText:
                        'Highlight 1-2 relevant projects, skills, and availability...',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => AppValidators.validateRequiredText(
                    v,
                    fieldLabel: 'Application note',
                    minLength: 10,
                    maxLength: 500,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final messenger = ScaffoldMessenger.of(context);
                    final appState = context.read<AppState>();
                    Navigator.pop(sheetCtx);
                    await appState.applyToJob(
                      job: job,
                      coverNote: noteCtrl.text,
                      portfolioUrl: portfolioCtrl.text,
                    );
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Application submitted to ${job.company}!'),
                      ),
                    );
                  },
                  child: const Text('Submit Application'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openCourseSheet(BuildContext context, LearningCourse course) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _CourseModulesSheet(course: course),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    required this.isSaved,
    required this.application,
    required this.onToggleSave,
    required this.onApplyTap,
    required this.onDetailsTap,
  });

  final JobOpportunity job;
  final bool isSaved;
  final JobApplication? application;
  final VoidCallback onToggleSave;
  final VoidCallback onApplyTap;
  final VoidCallback onDetailsTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onDetailsTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AvatarBadge(
                    initials: job.companyInitials,
                    colorValue: job.companyColorValue,
                    radius: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${job.company} • ${job.location} (${job.workMode})',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${job.stipendOrSalary} • ${job.postedAgo}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isSaved ? 'Unsave' : 'Save job',
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? AppColors.primary : AppColors.textSecondary,
                    ),
                    onPressed: onToggleSave,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: job.skills
                    .map(
                      (s) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          s,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${job.applicantsCount} applicants • ${job.deadlineLabel}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (application != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 15,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            application!.status,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: onApplyTap,
                      icon: const Icon(Icons.flash_on, size: 16),
                      label: const Text('Easy Apply'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseModulesSheet extends StatelessWidget {
  const _CourseModulesSheet({required this.course});

  final LearningCourse course;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final doneIds = appState.completedLessonsForCourse(course.id);
    final progress = appState.courseProgress(course);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.92,
      builder: (_, scrollCtrl) => Padding(
        padding: const EdgeInsets.all(18),
        child: ListView(
          controller: scrollCtrl,
          children: [
            Text(
              course.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '${course.provider} • ${course.durationLabel}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.surfaceMuted,
                color: progress >= 1.0 ? AppColors.success : AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Modules (tap checkbox to track completion)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 8),
            ...course.lessons.map((lesson) {
              final isDone = doneIds.contains(lesson.id);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: isDone,
                            activeColor: AppColors.success,
                            onChanged: (_) => appState.toggleLessonCompletion(
                              course.id,
                              lesson.id,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lesson.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                Text(
                                  '${lesson.durationMinutes} mins',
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
                      Padding(
                        padding: const EdgeInsets.only(left: 12, right: 8),
                        child: Text(
                          lesson.summary,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...lesson.keyTakeaways.map(
                        (t) => Padding(
                          padding: const EdgeInsets.only(left: 12, top: 2),
                          child: Text(
                            '✓ $t',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.success,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
