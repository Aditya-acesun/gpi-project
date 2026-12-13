import '../models/app_notification.dart';
import '../models/connection_item.dart';
import '../models/job_opportunity.dart';
import '../models/learning_course.dart';
import '../models/message_thread.dart';
import '../models/post.dart';
import '../models/user_profile.dart';

/// Realistic seed dataset tailored for higher-education students, alumni
/// mentors, and internship/talent recruiters on GPI Connect.
class SeedData {
  SeedData._();

  static UserProfile defaultStudentProfile({
    String uid = 'demo_student_1',
    String fullName = 'Aarav Kulkarni',
    String email = 'aarav.kulkarni@university.edu',
    String university = 'Pune Institute of Computer Technology',
    String degree = 'B.E. Computer Engineering',
    String graduationYear = '2027',
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName,
      email: email,
      headline:
          'Final-Year CS Student • Flutter & Cloud Developer • GPI Fellow',
      university: university,
      degree: degree,
      graduationYear: graduationYear,
      location: 'Pune, India',
      about:
          'Passionate about building mobile-first products with Flutter and Firebase, learning scalable system design, and collaborating with peers on real-world industry projects. Currently completing the Global Professional Internship (GPI) track.',
      role: 'Student',
      openToOpportunities: true,
      avatarInitials: _initials(fullName),
      avatarColorValue: 0xFF0A66C2,
      skills: const [
        SkillEndorsement(name: 'Flutter', endorsements: 14),
        SkillEndorsement(name: 'Dart', endorsements: 11),
        SkillEndorsement(name: 'Firebase Auth & Firestore', endorsements: 9),
        SkillEndorsement(name: 'REST APIs', endorsements: 8),
        SkillEndorsement(name: 'UI/UX Prototyping', endorsements: 7),
        SkillEndorsement(name: 'Git & Agile Workflow', endorsements: 6),
      ],
      experiences: const [
        ExperienceItem(
          id: 'exp_1',
          title: 'Mobile App Development Intern (GPI)',
          organization: 'Cloud Counselage Pvt. Ltd.',
          duration: 'Present • 120-Hour Track',
          description:
              'Designed and architected a LinkedIn-inspired professional networking SPA for higher education students using Flutter SDK and Cloud Firestore.',
        ),
        ExperienceItem(
          id: 'exp_2',
          title: 'Campus Placement Readiness Tracker',
          organization: 'Academic Capstone Project',
          duration: 'Aug 2025 – Dec 2025',
          description:
              'Built an analytics dashboard helping 240+ undergrads track DSA streaks, mock interviews, and internship applications.',
          isProject: true,
        ),
      ],
      education: [
        EducationItem(
          id: 'edu_1',
          institution: university,
          degree: degree,
          fieldOfStudy: 'Computer Science & Engineering',
          period: '2023 – $graduationYear',
          gpaOrGrade: '8.9 CGPA',
        ),
      ],
      connectionsCount: 48,
      streakDays: 7,
      completedCourseIds: const ['course_1'],
      createdAt: DateTime(2026, 10, 1),
    );
  }

  static List<FeedPost> initialPosts() {
    final now = DateTime.now();
    return [
      FeedPost(
        id: 'post_1',
        authorId: 'mentor_1',
        authorName: 'Dr. Meera Deshmukh',
        authorHeadline: 'Principal Cloud Architect • Alumni Mentor @ Cloud Counselage',
        authorUniversity: 'COEP Technological University (Alumna)',
        authorRole: 'Alumni Mentor',
        authorInitials: 'MD',
        authorColorValue: 0xFF057642,
        category: PostCategory.mentorship,
        content:
            '3 things hiring managers look for in student Flutter portfolios:\n\n1. Clean separation between UI widgets, state management, and Firebase/DB repositories.\n2. Thoughtful error handling and form validation (never trust raw input!).\n3. Clear documentation of packages, architecture decisions, and real-world edge cases.\n\nDrop your GitHub repo link or questions below if you want a quick portfolio review this week!',
        tags: const ['#Flutter', '#StudentMentorship', '#GPI', '#CareerAdvice'],
        attachmentTitle: 'GPI Portfolio Readiness Checklist',
        attachmentSubtitle: '7 evaluation criteria • Architecture, Security & UX',
        createdAt: now.subtract(const Duration(hours: 2)),
        likedBy: const ['peer_1', 'peer_2', 'peer_3'],
        celebratedBy: const ['peer_4'],
        insightfulBy: const ['demo_student_1', 'peer_5'],
        bookmarkedBy: const ['demo_student_1'],
        comments: [
          PostComment(
            id: 'c_1',
            authorId: 'peer_1',
            authorName: 'Riya Sharma',
            authorHeadline: 'B.Tech IT • NIT Surathkal',
            authorInitials: 'RS',
            authorColorValue: 0xFF5E35B1,
            text:
                'Thank you ma’am! Structuring Firestore rules separately from the UI really helped me pass my technical screening.',
            createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
          ),
        ],
      ),
      FeedPost(
        id: 'post_2',
        authorId: 'recruiter_1',
        authorName: 'Cloud Counselage Talent Hub',
        authorHeadline: 'Workforce Readiness & Global Professional Internship Program',
        authorUniversity: 'Industry Partner Network',
        authorRole: 'Recruiter',
        authorInitials: 'CC',
        authorColorValue: 0xFFB24020,
        category: PostCategory.internship,
        content:
            'We are expanding our Summer 2027 Engineering & Product Cohorts! Higher-education students who demonstrate strong continuous learning streaks, documented project work, and peer collaboration are invited to apply via the Jobs & Learning tab.',
        tags: const ['#Internships', '#HiringStudents', '#CloudCounselage', '#Flutter'],
        attachmentTitle: 'Now Open: Flutter & Cloud Product Internships',
        attachmentSubtitle: 'Remote • Mentorship + Certificate + PPO Track',
        createdAt: now.subtract(const Duration(hours: 5)),
        likedBy: const ['peer_1', 'peer_3', 'peer_5'],
        celebratedBy: const ['peer_2', 'peer_4'],
        insightfulBy: const [],
        bookmarkedBy: const [],
        comments: const [],
      ),
      FeedPost(
        id: 'post_3',
        authorId: 'peer_1',
        authorName: 'Riya Sharma',
        authorHeadline: 'B.Tech IT ’27 • Mobile & AI Enthusiast',
        authorUniversity: 'NIT Surathkal',
        authorRole: 'Student',
        authorInitials: 'RS',
        authorColorValue: 0xFF5E35B1,
        category: PostCategory.project,
        content:
            'Just shipped v1.0 of my Campus Study-Group Matcher built with Flutter and Firebase! Students can filter peers by course, target internships, and timezone. Looking for 2 beta testers from other colleges to share UX feedback.',
        tags: const ['#BuildInPublic', '#FlutterDev', '#CollegeProjects'],
        attachmentTitle: 'Campus Study-Group Matcher (Open Beta)',
        attachmentSubtitle: 'Flutter 3.x • Cloud Firestore • Material 3',
        createdAt: now.subtract(const Duration(hours: 11)),
        likedBy: const ['demo_student_1', 'peer_2'],
        celebratedBy: const ['mentor_1'],
        insightfulBy: const ['peer_3'],
        bookmarkedBy: const [],
        comments: [
          PostComment(
            id: 'c_2',
            authorId: 'mentor_1',
            authorName: 'Dr. Meera Deshmukh',
            authorHeadline: 'Principal Cloud Architect • Alumni Mentor',
            authorInitials: 'MD',
            authorColorValue: 0xFF057642,
            text:
                'Love the clear problem scope, Riya! Make sure your Firestore rules restrict write access to authenticated students only.',
            createdAt: now.subtract(const Duration(hours: 9)),
          ),
        ],
      ),
      FeedPost(
        id: 'post_4',
        authorId: 'peer_2',
        authorName: 'Kabir Verma',
        authorHeadline: 'MBA Tech Management ’26 • Product Analytics',
        authorUniversity: 'NMIMS Mumbai',
        authorRole: 'Student',
        authorInitials: 'KV',
        authorColorValue: 0xFF0077B5,
        category: PostCategory.learning,
        content:
            'Completed the "Product Discovery & User Metrics for Engineers" learning track today! Big takeaway: tracking engagement quality (meaningful connections & course completions) matters far more than vanity sign-ups.',
        tags: const ['#ContinuousLearning', '#ProductManagement', '#Upskilling'],
        attachmentTitle: 'Certificate Earned: Product Metrics Foundations',
        attachmentSubtitle: '4 Modules Completed • 100% Assessment Score',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        likedBy: const ['peer_1'],
        celebratedBy: const ['demo_student_1', 'peer_4'],
        insightfulBy: const ['mentor_1'],
        bookmarkedBy: const [],
        comments: const [],
      ),
    ];
  }

  static List<NetworkPeer> initialPeers() {
    return const [
      NetworkPeer(
        id: 'peer_3',
        fullName: 'Ananya Iyer',
        headline: 'M.Sc Data Science ’27 • Python, SQL & ML Pipelines',
        university: 'IIT Madras BS Program',
        location: 'Chennai, India',
        role: 'Student',
        initials: 'AI',
        colorValue: 0xFF00838F,
        mutualConnections: 9,
        sharedSkills: ['Python', 'SQL', 'System Design'],
        status: ConnectionStatus.pendingIncoming,
        reason: '9 mutual connections • Wants to collaborate on capstone projects',
      ),
      NetworkPeer(
        id: 'mentor_2',
        fullName: 'Vikramaditya Rao',
        headline: 'Staff Mobile Engineer • Mentors Higher-Ed Flutter Devs',
        university: 'BITS Pilani (Alumnus)',
        location: 'Bengaluru, India',
        role: 'Alumni Mentor',
        initials: 'VR',
        colorValue: 0xFF2E7D32,
        mutualConnections: 4,
        sharedSkills: ['Flutter', 'Dart', 'Firebase Auth & Firestore'],
        status: ConnectionStatus.pendingIncoming,
        reason: 'Alumni Mentor • Matches your Flutter & Mobile career track',
      ),
      NetworkPeer(
        id: 'peer_1',
        fullName: 'Riya Sharma',
        headline: 'B.Tech IT ’27 • Mobile & AI Enthusiast',
        university: 'NIT Surathkal',
        location: 'Mangaluru, India',
        role: 'Student',
        initials: 'RS',
        colorValue: 0xFF5E35B1,
        mutualConnections: 12,
        sharedSkills: ['Flutter', 'Firebase Auth & Firestore', 'UI/UX Prototyping'],
        status: ConnectionStatus.connected,
        reason: 'Connected • Shared Flutter & Firebase interests',
      ),
      NetworkPeer(
        id: 'mentor_1',
        fullName: 'Dr. Meera Deshmukh',
        headline: 'Principal Cloud Architect • Alumni Mentor @ Cloud Counselage',
        university: 'COEP Technological University',
        location: 'Pune, India',
        role: 'Alumni Mentor',
        initials: 'MD',
        colorValue: 0xFF057642,
        mutualConnections: 6,
        sharedSkills: ['Cloud Architecture', 'REST APIs', 'Security'],
        status: ConnectionStatus.connected,
        reason: 'Connected • GPI Technical Mentor',
      ),
      NetworkPeer(
        id: 'peer_2',
        fullName: 'Kabir Verma',
        headline: 'MBA Tech Management ’26 • Product Analytics',
        university: 'NMIMS Mumbai',
        location: 'Mumbai, India',
        role: 'Student',
        initials: 'KV',
        colorValue: 0xFF0077B5,
        mutualConnections: 5,
        sharedSkills: ['Product Thinking', 'UI/UX Prototyping'],
        status: ConnectionStatus.connected,
        reason: 'Connected • Product & Engineering cohort',
      ),
      NetworkPeer(
        id: 'peer_4',
        fullName: 'Sneha Nair',
        headline: 'B.Tech CSE ’27 • Cloud Security & DevOps Explorer',
        university: 'VIT Vellore',
        location: 'Vellore, India',
        role: 'Student',
        initials: 'SN',
        colorValue: 0xFFC62828,
        mutualConnections: 7,
        sharedSkills: ['Firebase Auth & Firestore', 'Git & Agile Workflow'],
        status: ConnectionStatus.suggested,
        reason: '7 mutual connections • Active in Security & Cloud tracks',
      ),
      NetworkPeer(
        id: 'peer_5',
        fullName: 'Devansh Patel',
        headline: 'MCA ’26 • Full-Stack Dart, Flutter Web & Node.js',
        university: 'DAIICT Gandhinagar',
        location: 'Ahmedabad, India',
        role: 'Student',
        initials: 'DP',
        colorValue: 0xFF6A1B9A,
        mutualConnections: 3,
        sharedSkills: ['Flutter', 'Dart', 'REST APIs'],
        status: ConnectionStatus.suggested,
        reason: 'Shared skill: Flutter & Dart • Graduating cohort 2026',
      ),
      NetworkPeer(
        id: 'recruiter_2',
        fullName: 'Nandini Bose',
        headline: 'Campus Recruiting Lead • Early Careers & Internships',
        university: 'FinEdge Labs',
        location: 'Hyderabad, India',
        role: 'Recruiter',
        initials: 'NB',
        colorValue: 0xFFAD1457,
        mutualConnections: 2,
        sharedSkills: ['Internship Hiring', 'Portfolio Reviews'],
        status: ConnectionStatus.suggested,
        reason: 'Hiring Flutter & Frontend interns for Summer 2027',
      ),
    ];
  }

  static List<JobOpportunity> initialJobs() {
    return const [
      JobOpportunity(
        id: 'job_1',
        title: 'Flutter Mobile App Intern (GPI Track)',
        company: 'Cloud Counselage Pvt. Ltd.',
        companyInitials: 'CC',
        companyColorValue: 0xFF0A66C2,
        location: 'Mumbai / Remote',
        workMode: 'Remote',
        jobType: 'Internship',
        stipendOrSalary: '₹15,000 – ₹22,000 / month + PPO',
        postedAgo: '2 days ago',
        deadlineLabel: 'Apply by 30 Dec 2026',
        description:
            'Join our product engineering pod to build cross-platform Flutter applications, integrate Firebase Auth and Cloud Firestore, and learn production release workflows with weekly mentor code reviews.',
        requirements: [
          'Pursuing B.E./B.Tech/MCA/M.Sc in Computer Science or related field',
          'Strong grasp of Dart, Flutter widget tree, and state management',
          'Familiarity with Firebase Auth, Firestore rules, and REST APIs',
        ],
        skills: ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
        isEasyApply: true,
        applicantsCount: 34,
        isFeatured: true,
      ),
      JobOpportunity(
        id: 'job_2',
        title: 'Associate Product & UI/UX Intern',
        company: 'FinEdge Labs',
        companyInitials: 'FE',
        companyColorValue: 0xFF5E35B1,
        location: 'Bengaluru, India',
        workMode: 'Hybrid',
        jobType: 'Internship',
        stipendOrSalary: '₹20,000 / month',
        postedAgo: '4 days ago',
        deadlineLabel: 'Apply by 10 Jan 2027',
        description:
            'Collaborate with designers and Flutter engineers to craft intuitive onboarding, career discovery, and mobile dashboard experiences for Gen-Z professionals.',
        requirements: [
          'Portfolio showcasing mobile UI flows or Figma prototypes',
          'Understanding of Material 3 design tokens and accessibility',
        ],
        skills: ['UI/UX Prototyping', 'Figma', 'Product Thinking'],
        isEasyApply: true,
        applicantsCount: 52,
        isFeatured: true,
      ),
      JobOpportunity(
        id: 'job_3',
        title: 'Junior Cloud & Backend Apprentice',
        company: 'ScaleGrid Systems',
        companyInitials: 'SG',
        companyColorValue: 0xFF057642,
        location: 'Pune, India',
        workMode: 'On-site',
        jobType: 'Apprenticeship',
        stipendOrSalary: '₹4.8 – ₹6.2 LPA (after 3-mo training)',
        postedAgo: '1 week ago',
        deadlineLabel: 'Apply by 18 Jan 2027',
        description:
            'Work alongside senior SREs on authentication gateways, database schema optimization, automated CI checks, and observability.',
        requirements: [
          'Final-year student or 2026 graduate with strong SQL/NoSQL basics',
          'Hands-on project demonstrating secure auth & database design',
        ],
        skills: ['Database Design', 'Security', 'Node.js', 'SQL'],
        isEasyApply: true,
        applicantsCount: 27,
      ),
      JobOpportunity(
        id: 'job_4',
        title: 'Graduate Software Engineer (Mobile)',
        company: 'EduBridge Global',
        companyInitials: 'EB',
        companyColorValue: 0xFFB24020,
        location: 'Remote (India)',
        workMode: 'Remote',
        jobType: 'Full-Time',
        stipendOrSalary: '₹7.5 – ₹9.5 LPA',
        postedAgo: '6 days ago',
        deadlineLabel: 'Apply by 25 Jan 2027',
        description:
            'Build high-engagement learning apps serving 500k+ higher-education students across South Asia. Own feature modules from architecture spec to Play Store release.',
        requirements: [
          '2026/2027 graduating batch with 1+ shipped Flutter or mobile app',
          'Experience writing widget/unit tests and clean modular code',
        ],
        skills: ['Flutter', 'Testing', 'Clean Architecture', 'Git'],
        isEasyApply: true,
        applicantsCount: 68,
      ),
    ];
  }

  static List<LearningCourse> initialCourses() {
    return const [
      LearningCourse(
        id: 'course_1',
        title: 'Flutter Architecture & State Mastery',
        provider: 'Cloud Counselage Academy',
        category: 'Mobile Engineering',
        level: 'Intermediate',
        durationLabel: '4h 15m • 3 Modules',
        rating: 4.9,
        enrolledCount: 1840,
        description:
            'Master clean Flutter project structure, Provider state management, responsive Material 3 layouts, and widget testing for production apps.',
        skillsGained: ['Flutter', 'Dart', 'Provider', 'Widget Testing'],
        accentColorValue: 0xFF0A66C2,
        lessons: [
          CourseLesson(
            id: 'c1_l1',
            title: 'Single-Page Shell & Navigation State',
            durationMinutes: 45,
            summary:
                'Preserve tab scroll positions and build LinkedIn-style persistent bottom navigation using IndexedStack and reactive state.',
            keyTakeaways: [
              'Avoid unnecessary widget rebuilds across tab transitions',
              'Centralize cross-tab navigation triggers in AppState',
            ],
          ),
          CourseLesson(
            id: 'c1_l2',
            title: 'Repository Pattern for Dual-Mode Apps',
            durationMinutes: 65,
            summary:
                'Abstract Cloud Firestore behind clean repository interfaces so your UI stays testable and works offline.',
            keyTakeaways: [
              'Decouple Firebase SDK types from domain models',
              'Write deterministic unit and widget tests without network flakiness',
            ],
          ),
          CourseLesson(
            id: 'c1_l3',
            title: 'Production Form Validation & Accessibility',
            durationMinutes: 50,
            summary:
                'Implement defensive input sanitization, semantic labels, and responsive layouts across phone and tablet viewports.',
            keyTakeaways: [
              'Sanitize free-text fields before persistence',
              'Provide clear inline validation and snackbar confirmations',
            ],
          ),
        ],
      ),
      LearningCourse(
        id: 'course_2',
        title: 'Firebase Security, Auth & Firestore Schema Design',
        provider: 'GPI Cloud Track',
        category: 'Cloud & Security',
        level: 'Intermediate',
        durationLabel: '3h 30m • 3 Modules',
        rating: 4.8,
        enrolledCount: 1420,
        description:
            'Design normalized NoSQL collections for social graphs, job boards, and real-time chat while enforcing strict Firestore Security Rules.',
        skillsGained: ['Firebase Auth', 'Firestore Rules', 'Database Design', 'Security'],
        accentColorValue: 0xFF057642,
        lessons: [
          CourseLesson(
            id: 'c2_l1',
            title: 'Designing Social & Career Collections',
            durationMinutes: 55,
            summary:
                'Model users, posts, comments, connections, and job applications for fast read queries and bounded document sizes.',
            keyTakeaways: [
              'Use subcollections for unbounded comments and chat messages',
              'Denormalize author display snapshots carefully for feed speed',
            ],
          ),
          CourseLesson(
            id: 'c2_l2',
            title: 'Enforcing Least-Privilege Security Rules',
            durationMinutes: 70,
            summary:
                'Prevent unauthorized profile tampering, spoofed author IDs, and private message leaks using request.auth rules.',
            keyTakeaways: [
              'Validate request.auth.uid == resource.data.authorId on writes',
              'Restrict chat thread reads to listed participants only',
            ],
          ),
          CourseLesson(
            id: 'c2_l3',
            title: 'Secure Authentication UX Flows',
            durationMinutes: 45,
            summary:
                'Handle sign-up, password strength checks, password reset emails, and graceful Firebase error mapping.',
            keyTakeaways: [
              'Never expose raw stack traces to end users',
              'Support instant password reset recovery',
            ],
          ),
        ],
      ),
      LearningCourse(
        id: 'course_3',
        title: 'Internship Interview & Portfolio Storytelling',
        provider: 'Higher-Ed Career Lab',
        category: 'Career Readiness',
        level: 'Beginner',
        durationLabel: '2h 20m • 2 Modules',
        rating: 4.9,
        enrolledCount: 2310,
        description:
            'Turn academic capstones and internship problem statements into high-impact LinkedIn profiles, case studies, and STAR interview stories.',
        skillsGained: ['Career Storytelling', 'Technical Interviews', 'Networking'],
        accentColorValue: 0xFF5E35B1,
        lessons: [
          CourseLesson(
            id: 'c3_l1',
            title: 'Crafting an Opportunity-Ready Student Profile',
            durationMinutes: 40,
            summary:
                'Write a crisp headline, quantifiable project bullets, and skill keywords that recruiters actually search for.',
            keyTakeaways: [
              'Lead with outcomes and tech stack rather than generic buzzwords',
              'Highlight continuous learning badges and peer endorsements',
            ],
          ),
          CourseLesson(
            id: 'c3_l2',
            title: 'Cold Outreach to Alumni Mentors',
            durationMinutes: 45,
            summary:
                'Send respectful, specific connection notes that get replies and turn informational chats into referrals.',
            keyTakeaways: [
              'Reference shared university or technical interests',
              'Ask one focused question rather than a vague favor',
            ],
          ),
        ],
      ),
    ];
  }

  static List<MessageThread> initialThreads() {
    final now = DateTime.now();
    return [
      MessageThread(
        id: 'thread_1',
        participantId: 'mentor_1',
        participantName: 'Dr. Meera Deshmukh',
        participantHeadline: 'Principal Cloud Architect • Alumni Mentor',
        participantRole: 'Alumni Mentor',
        participantInitials: 'MD',
        participantColorValue: 0xFF057642,
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'm_1',
            senderId: 'demo_student_1',
            text:
                'Hello Dr. Deshmukh! I am building the GPI Connect Flutter app and would love your advice on structuring the Firestore schema.',
            sentAt: now.subtract(const Duration(hours: 4)),
          ),
          ChatMessage(
            id: 'm_2',
            senderId: 'mentor_1',
            text:
                'Great initiative, Aarav! Keep posts, jobs, and courses top-level, and store comments/messages in subcollections with participant security rules. Feel free to share your progress!',
            sentAt: now.subtract(const Duration(minutes: 42)),
          ),
        ],
      ),
      MessageThread(
        id: 'thread_2',
        participantId: 'peer_1',
        participantName: 'Riya Sharma',
        participantHeadline: 'B.Tech IT ’27 • NIT Surathkal',
        participantRole: 'Student',
        participantInitials: 'RS',
        participantColorValue: 0xFF5E35B1,
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'm_3',
            senderId: 'peer_1',
            text:
                'Hey Aarav! Saw your comment on my study-group app. Want to swap widget test patterns this weekend?',
            sentAt: now.subtract(const Duration(days: 1, hours: 2)),
          ),
        ],
      ),
    ];
  }

  static List<AppNotification> initialNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'notif_1',
        kind: NotificationKind.mentor,
        title: 'Dr. Meera Deshmukh replied to your message',
        body: '"Keep posts, jobs, and courses top-level, and store comments..."',
        createdAt: now.subtract(const Duration(minutes: 42)),
        isRead: false,
        targetTabIndex: 0,
      ),
      AppNotification(
        id: 'notif_2',
        kind: NotificationKind.connection,
        title: '2 new connection requests waiting',
        body: 'Ananya Iyer (IIT Madras) and Vikramaditya Rao (BITS Pilani) want to connect.',
        createdAt: now.subtract(const Duration(hours: 3)),
        isRead: false,
        targetTabIndex: 1,
      ),
      AppNotification(
        id: 'notif_3',
        kind: NotificationKind.job,
        title: 'New internship match: Flutter Mobile App Intern',
        body: 'Cloud Counselage Pvt. Ltd. matches 4 of your profile skills.',
        createdAt: now.subtract(const Duration(hours: 6)),
        isRead: false,
        targetTabIndex: 4,
      ),
      AppNotification(
        id: 'notif_4',
        kind: NotificationKind.learning,
        title: '7-Day Learning Streak!',
        body: 'You completed "Flutter Architecture & State Mastery". Keep going!',
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
        targetTabIndex: 4,
      ),
    ];
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ST';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
