class JobOpportunity {
  const JobOpportunity({
    required this.id,
    required this.title,
    required this.company,
    required this.companyInitials,
    required this.companyColorValue,
    required this.location,
    required this.workMode,
    required this.jobType,
    required this.stipendOrSalary,
    required this.postedAgo,
    required this.deadlineLabel,
    required this.description,
    required this.requirements,
    required this.skills,
    required this.isEasyApply,
    required this.applicantsCount,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String company;
  final String companyInitials;
  final int companyColorValue;
  final String location;
  final String workMode; // Remote, Hybrid, On-site
  final String jobType; // Internship, Full-Time, Apprenticeship
  final String stipendOrSalary;
  final String postedAgo;
  final String deadlineLabel;
  final String description;
  final List<String> requirements;
  final List<String> skills;
  final bool isEasyApply;
  final int applicantsCount;
  final bool isFeatured;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'company': company,
        'companyInitials': companyInitials,
        'companyColorValue': companyColorValue,
        'location': location,
        'workMode': workMode,
        'jobType': jobType,
        'stipendOrSalary': stipendOrSalary,
        'postedAgo': postedAgo,
        'deadlineLabel': deadlineLabel,
        'description': description,
        'requirements': requirements,
        'skills': skills,
        'isEasyApply': isEasyApply,
        'applicantsCount': applicantsCount,
        'isFeatured': isFeatured,
      };

  factory JobOpportunity.fromMap(Map<String, dynamic> map) {
    return JobOpportunity(
      id: (map['id'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      company: (map['company'] ?? '') as String,
      companyInitials: (map['companyInitials'] ?? 'CO') as String,
      companyColorValue: (map['companyColorValue'] as num?)?.toInt() ?? 0xFF0A66C2,
      location: (map['location'] ?? '') as String,
      workMode: (map['workMode'] ?? 'Remote') as String,
      jobType: (map['jobType'] ?? 'Internship') as String,
      stipendOrSalary: (map['stipendOrSalary'] ?? '') as String,
      postedAgo: (map['postedAgo'] ?? '') as String,
      deadlineLabel: (map['deadlineLabel'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      requirements: ((map['requirements'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      skills: ((map['skills'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      isEasyApply: (map['isEasyApply'] as bool?) ?? true,
      applicantsCount: (map['applicantsCount'] as num?)?.toInt() ?? 0,
      isFeatured: (map['isFeatured'] as bool?) ?? false,
    );
  }
}

class JobApplication {
  const JobApplication({
    required this.id,
    required this.jobId,
    required this.applicantId,
    required this.coverNote,
    required this.portfolioUrl,
    required this.status,
    required this.appliedAt,
  });

  final String id;
  final String jobId;
  final String applicantId;
  final String coverNote;
  final String portfolioUrl;
  final String status; // Applied, Under Review, Shortlisted
  final DateTime appliedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'jobId': jobId,
        'applicantId': applicantId,
        'coverNote': coverNote,
        'portfolioUrl': portfolioUrl,
        'status': status,
        'appliedAt': appliedAt.toIso8601String(),
      };

  factory JobApplication.fromMap(Map<String, dynamic> map) {
    return JobApplication(
      id: (map['id'] ?? '') as String,
      jobId: (map['jobId'] ?? '') as String,
      applicantId: (map['applicantId'] ?? '') as String,
      coverNote: (map['coverNote'] ?? '') as String,
      portfolioUrl: (map['portfolioUrl'] ?? '') as String,
      status: (map['status'] ?? 'Applied') as String,
      appliedAt: DateTime.tryParse((map['appliedAt'] ?? '') as String) ??
          DateTime.now(),
    );
  }
}
