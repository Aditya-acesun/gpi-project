# GPI Connect — Technical Project Report

**Program**: Global Professional Internship (GPI) — Cloud Counselage  
**Problem Statement**: *Unavailability of a Professional Networking Platform for Higher Education Students for Continuous Professional Development*  
**Platform**: Cross-Platform Mobile Application (Flutter SDK)

---

## 1. Scope & Objectives

Higher-education students often lack a dedicated, distraction-free environment tailored specifically to early-career networking, academic project showcasing, mentor feedback, internship discovery, and structured continuous learning.

**GPI Connect** addresses this gap with a LinkedIn-inspired Single-Page Application (SPA) designed around the 7 core engineering evaluation pillars:

1. **Functionality** — End-to-end authentication, feed creation & reactions, network invitation management, internship Easy Apply workflows, learning module tracking, 1-on-1 messaging, notifications, and profile editing.
2. **User Experience (UX)** — Material 3 design system with Trust Blue (`#0A66C2`) and warm stone neutral canvas (`#F4F2EE`), persistent SPA navigation (`IndexedStack`), responsive `720px` content constraints, inline validation, and immediate feedback.
3. **Security** — Password complexity checks, regex email/URL validation, control-character text sanitization (`AppValidators`), Firebase Authentication error mapping, and strict `firestore.rules`.
4. **Database Design** — Normalized Cloud Firestore collections (`users`, `posts`, `connections`, `jobs`, `applications`, `conversations/messages`).
5. **Application Workflow** — Clean repository pattern (`AuthGateway`, `DataGateway`) decoupled from `AppState` (`ChangeNotifier`), enabling both live Firebase execution and deterministic testing.
6. **Documentation** — Comprehensive `README.md`, inline docstrings, Firestore security rules, and this report.
7. **User Engagement** — Daily Continuous Learning Streak tracker, interactive course completion badges, peer skill endorsements, multi-type reactions, and actionable notifications.

---

## 2. Packages, Tools & Why Each Was Used

| Package / Tool | Version | Purpose & Justification |
|---|---|---|
| **Flutter SDK** | 3.50.1 (Dart 3.14.0) | Mandatory cross-platform UI toolkit for compiling native Android, iOS, and Web experiences from one codebase. |
| **`firebase_core`** | `^5.2.0` | Initializes the Firebase application instance across Android, iOS, macOS, Windows, and Web via `DefaultFirebaseOptions`. |
| **`firebase_auth`** | `^7.1.0` | Handles secure student/mentor/recruiter registration, sign-in, session restoration, and password reset emails. |
| **`cloud_firestore`** | `^7.2.0` | Cloud NoSQL document database storing profiles, posts, and internship applications with offline caching support. |
| **`provider`** | `^6.1.5+1` | Lightweight, idiomatic reactive state management exposing `AppState` across all SPA tabs without prop-drilling. |
| **`intl`** | `^0.20.2` | Locale-aware date and time utilities for formatting activity timestamps and deadlines. |
| **`path_provider`** | `^2.1.5` | Cross-platform filesystem path resolution for local storage extensions. |
| **`flutter_lints`** | `^6.0.0` | Enforces strict Dart static analysis rules and clean code hygiene. |
| **FlutterFire CLI** | — | Generates platform-specific `firebase_options.dart` securely without committing credentials in source templates. |

---

## 3. Methodology & Architecture

The project was engineered using a **Feature-First Layered Architecture**:

```
lib/
├── core/
│   ├── theme/app_theme.dart          # Design tokens (AppColors, AppTheme)
│   └── utils/validators.dart         # Input validation & sanitization
├── data/
│   └── seed_data.dart                # Realistic higher-education seed data
├── models/                           # Strongly-typed immutable domain models
├── services/
│   ├── network_repository.dart       # Abstract AuthGateway & DataGateway
│   ├── firebase_gateway.dart         # Live Firebase Auth + Cloud Firestore
│   └── demo_gateway.dart             # Offline/Emulator Demo implementation
├── state/
│   └── app_state.dart                # Reactive ChangeNotifier store
├── screens/                          # Auth, SPA Shell, Feed, Network, Jobs/Learning, Alerts, Chat, Profile
└── widgets/                          # Reusable UI atoms (AvatarBadge, PostCard)
```

### Why the Gateway / Dual-Mode Pattern?
Calling `Firebase.initializeApp()` on an unconfigured clone normally crashes before the first frame renders. By inspecting `DefaultFirebaseOptions.isConfigured`, `main.dart` seamlessly binds `FirebaseAuthGateway` + `FirestoreDataGateway` when Firebase keys are present, and binds `DemoAuthGateway` + `DemoDataGateway` otherwise. This guarantees evaluators can test every feature immediately on an emulator and also deploy to live Firebase with zero refactoring.

---

## 4. Database Design (Cloud Firestore Schema)

| Collection Path | Primary Fields | Access Control (`firestore.rules`) |
|---|---|---|
| `users/{uid}` | `uid`, `fullName`, `email`, `headline`, `university`, `degree`, `graduationYear`, `role`, `openToOpportunities`, `skills[]`, `experiences[]`, `education[]`, `streakDays`, `completedCourseIds[]` | Read: any signed-in user; Create/Update: owner (`request.auth.uid == uid`) only. |
| `posts/{postId}` | `id`, `authorId`, `authorName`, `category`, `content`, `tags[]`, `likedBy[]`, `celebratedBy[]`, `insightfulBy[]`, `bookmarkedBy[]`, `comments[]`, `createdAt` | Read: signed-in; Create: `authorId == auth.uid` with length bounds; Update: author or reaction/comment diff only; Delete: author only. |
| `connections/{connId}` | `requesterId`, `recipientId`, `status`, `createdAt` | Read/Write: only `requesterId` or `recipientId`. |
| `jobs/{jobId}` | `id`, `title`, `company`, `workMode`, `jobType`, `stipendOrSalary`, `skills[]`, `deadlineLabel` | Read: signed-in; Write: Admin/Recruiter backend only. |
| `applications/{appId}` | `id`, `jobId`, `applicantId`, `coverNote`, `portfolioUrl`, `status`, `appliedAt` | Read/Create: private to `applicantId == request.auth.uid`. |
| `conversations/{threadId}/messages/{msgId}` | `senderId`, `text`, `sentAt` | Read/Create: restricted to `request.auth.uid in participantIds`. |

---

## 5. Application Workflow

1. **Onboarding & Authentication**: Student signs up with university, degree, graduation year, and role (or uses Quick Demo Login in offline mode).
2. **Continuous Engagement Loop**:
   - Lands on **Home Feed** showing daily learning streak, quick post shortcuts, and filterable community updates.
   - Connects with alumni mentors and classmates in **Network** and chats 1-on-1 in **Messaging**.
   - Discovers internships & completes career modules in **Jobs & Learning**, automatically incrementing their streak and awarding verified badges on their **Profile**.
