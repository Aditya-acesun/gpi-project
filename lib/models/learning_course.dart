class CourseLesson {
  const CourseLesson({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.summary,
    required this.keyTakeaways,
  });

  final String id;
  final String title;
  final int durationMinutes;
  final String summary;
  final List<String> keyTakeaways;
}

class LearningCourse {
  const LearningCourse({
    required this.id,
    required this.title,
    required this.provider,
    required this.category,
    required this.level,
    required this.durationLabel,
    required this.rating,
    required this.enrolledCount,
    required this.description,
    required this.skillsGained,
    required this.lessons,
    required this.accentColorValue,
  });

  final String id;
  final String title;
  final String provider;
  final String category;
  final String level;
  final String durationLabel;
  final double rating;
  final int enrolledCount;
  final String description;
  final List<String> skillsGained;
  final List<CourseLesson> lessons;
  final int accentColorValue;
}
