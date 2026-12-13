/// Domain models representing higher-education students, mentors, recruiters,
/// skills with endorsements, academic background, and project/internship experience.
class SkillEndorsement {
  const SkillEndorsement({
    required this.name,
    required this.endorsements,
    this.endorsedByMe = false,
  });

  final String name;
  final int endorsements;
  final bool endorsedByMe;

  SkillEndorsement copyWith({
    String? name,
    int? endorsements,
    bool? endorsedByMe,
  }) {
    return SkillEndorsement(
      name: name ?? this.name,
      endorsements: endorsements ?? this.endorsements,
      endorsedByMe: endorsedByMe ?? this.endorsedByMe,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'endorsements': endorsements,
        'endorsedByMe': endorsedByMe,
      };

  factory SkillEndorsement.fromMap(Map<String, dynamic> map) {
    return SkillEndorsement(
      name: (map['name'] ?? '') as String,
      endorsements: (map['endorsements'] as num?)?.toInt() ?? 0,
      endorsedByMe: (map['endorsedByMe'] as bool?) ?? false,
    );
  }
}

class ExperienceItem {
  const ExperienceItem({
    required this.id,
    required this.title,
    required this.organization,
    required this.duration,
    required this.description,
    this.isProject = false,
  });

  final String id;
  final String title;
  final String organization;
  final String duration;
  final String description;
  final bool isProject;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'organization': organization,
        'duration': duration,
        'description': description,
        'isProject': isProject,
      };

  factory ExperienceItem.fromMap(Map<String, dynamic> map) {
    return ExperienceItem(
      id: (map['id'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      organization: (map['organization'] ?? '') as String,
      duration: (map['duration'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      isProject: (map['isProject'] as bool?) ?? false,
    );
  }
}

class EducationItem {
  const EducationItem({
    required this.id,
    required this.institution,
    required this.degree,
    required this.fieldOfStudy,
    required this.period,
    this.gpaOrGrade = '',
  });

  final String id;
  final String institution;
  final String degree;
  final String fieldOfStudy;
  final String period;
  final String gpaOrGrade;

  Map<String, dynamic> toMap() => {
        'id': id,
        'institution': institution,
        'degree': degree,
        'fieldOfStudy': fieldOfStudy,
        'period': period,
        'gpaOrGrade': gpaOrGrade,
      };

  factory EducationItem.fromMap(Map<String, dynamic> map) {
    return EducationItem(
      id: (map['id'] ?? '') as String,
      institution: (map['institution'] ?? '') as String,
      degree: (map['degree'] ?? '') as String,
      fieldOfStudy: (map['fieldOfStudy'] ?? '') as String,
      period: (map['period'] ?? '') as String,
      gpaOrGrade: (map['gpaOrGrade'] ?? '') as String,
    );
  }
}

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.headline,
    required this.university,
    required this.degree,
    required this.graduationYear,
    required this.location,
    required this.about,
    required this.role,
    required this.openToOpportunities,
    required this.avatarInitials,
    required this.avatarColorValue,
    required this.skills,
    required this.experiences,
    required this.education,
    required this.connectionsCount,
    required this.streakDays,
    required this.completedCourseIds,
    required this.createdAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String headline;
  final String university;
  final String degree;
  final String graduationYear;
  final String location;
  final String about;
  final String role; // 'Student' | 'Alumni Mentor' | 'Recruiter'
  final bool openToOpportunities;
  final String avatarInitials;
  final int avatarColorValue;
  final List<SkillEndorsement> skills;
  final List<ExperienceItem> experiences;
  final List<EducationItem> education;
  final int connectionsCount;
  final int streakDays;
  final List<String> completedCourseIds;
  final DateTime createdAt;

  UserProfile copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? headline,
    String? university,
    String? degree,
    String? graduationYear,
    String? location,
    String? about,
    String? role,
    bool? openToOpportunities,
    String? avatarInitials,
    int? avatarColorValue,
    List<SkillEndorsement>? skills,
    List<ExperienceItem>? experiences,
    List<EducationItem>? education,
    int? connectionsCount,
    int? streakDays,
    List<String>? completedCourseIds,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      headline: headline ?? this.headline,
      university: university ?? this.university,
      degree: degree ?? this.degree,
      graduationYear: graduationYear ?? this.graduationYear,
      location: location ?? this.location,
      about: about ?? this.about,
      role: role ?? this.role,
      openToOpportunities: openToOpportunities ?? this.openToOpportunities,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      skills: skills ?? this.skills,
      experiences: experiences ?? this.experiences,
      education: education ?? this.education,
      connectionsCount: connectionsCount ?? this.connectionsCount,
      streakDays: streakDays ?? this.streakDays,
      completedCourseIds: completedCourseIds ?? this.completedCourseIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'headline': headline,
        'university': university,
        'degree': degree,
        'graduationYear': graduationYear,
        'location': location,
        'about': about,
        'role': role,
        'openToOpportunities': openToOpportunities,
        'avatarInitials': avatarInitials,
        'avatarColorValue': avatarColorValue,
        'skills': skills.map((s) => s.toMap()).toList(),
        'experiences': experiences.map((e) => e.toMap()).toList(),
        'education': education.map((e) => e.toMap()).toList(),
        'connectionsCount': connectionsCount,
        'streakDays': streakDays,
        'completedCourseIds': completedCourseIds,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final rawSkills = (map['skills'] as List<dynamic>?) ?? const [];
    final rawExp = (map['experiences'] as List<dynamic>?) ?? const [];
    final rawEdu = (map['education'] as List<dynamic>?) ?? const [];
    final rawCourses = (map['completedCourseIds'] as List<dynamic>?) ?? const [];

    return UserProfile(
      uid: (map['uid'] ?? '') as String,
      fullName: (map['fullName'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      headline: (map['headline'] ?? '') as String,
      university: (map['university'] ?? '') as String,
      degree: (map['degree'] ?? '') as String,
      graduationYear: (map['graduationYear'] ?? '') as String,
      location: (map['location'] ?? '') as String,
      about: (map['about'] ?? '') as String,
      role: (map['role'] ?? 'Student') as String,
      openToOpportunities: (map['openToOpportunities'] as bool?) ?? true,
      avatarInitials: (map['avatarInitials'] ?? 'ST') as String,
      avatarColorValue: (map['avatarColorValue'] as num?)?.toInt() ?? 0xFF0A66C2,
      skills: rawSkills
          .whereType<Map<String, dynamic>>()
          .map(SkillEndorsement.fromMap)
          .toList(),
      experiences: rawExp
          .whereType<Map<String, dynamic>>()
          .map(ExperienceItem.fromMap)
          .toList(),
      education: rawEdu
          .whereType<Map<String, dynamic>>()
          .map(EducationItem.fromMap)
          .toList(),
      connectionsCount: (map['connectionsCount'] as num?)?.toInt() ?? 0,
      streakDays: (map['streakDays'] as num?)?.toInt() ?? 1,
      completedCourseIds: rawCourses.map((e) => e.toString()).toList(),
      createdAt: DateTime.tryParse((map['createdAt'] ?? '') as String) ??
          DateTime.now(),
    );
  }
}
