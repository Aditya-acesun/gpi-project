# GPI Connect — Higher-Education Professional Networking & Continuous Learning Platform

Built with **Flutter** for the **Cloud Counselage Global Professional Internship (GPI)** problem statement:
> *"Unavailability of a professional networking platform for higher education students for continuous professional development."*

## Project Scope & Objectives

1. **LinkedIn-Style Single-Page Application (SPA)**: Persistent top search bar, user profile avatar drawer, messaging hub, and a 5-slot bottom navigation bar (`Home`, `Network`, `Post`, `Alerts`, `Jobs & Learning`) preserving state seamlessly with `IndexedStack`.
2. **Student-First Career & Learning Ecosystem**:
   - **Home Feed**: Project showcases, internship updates, mentor Q&As, learning milestones, multi-reactions (`Like`, `Celebrate`, `Insightful`), comments, bookmarks, and category filters.
   - **My Network**: Pending invitations (`Accept` / `Ignore`), skill- & university-matched peer/mentor/recruiter recommendations, and direct messaging from connections.
   - **Jobs & Learning Hub**:
     - **Internships & Jobs**: Searchable opportunities with `Easy Apply` cover-note & URL validation, saved jobs, and live application status tracking.
     - **Continuous Learning**: Career tracks with interactive module checklists, progress bars, completion badges, and daily learning streaks.
   - **Student Profile**: Cover banner, "Open to Internships" indicator, editable bio/education, projects & experiences, and endorsable skills.
   - **Security & Database Design**: Firebase Auth + Cloud Firestore dual-mode architecture (`AuthGateway` / `DataGateway`), defensive input validation/sanitization, and least-privilege `firestore.rules`.

## Dual-Mode Execution (Immediate Emulator Run + Live Firebase)

- **Out-of-the-Box Local Demo Mode**: Before connecting a live Firebase project, `DefaultFirebaseOptions.isConfigured` detects placeholder keys and automatically launches `DemoAuthGateway` + `DemoDataGateway` with realistic seeded higher-education data.
- **Connecting Your Live Firebase Project**:
  1. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
  2. Configure Firebase in `gpi_connect/`:
     ```bash
     flutterfire configure
     ```
  3. Enable **Email/Password** authentication in the Firebase Console.
  4. Deploy `firestore.rules` to Cloud Firestore.
  5. Re-run the app — it will automatically switch to `FirebaseAuthGateway` and `FirestoreDataGateway`.

## Running & Testing Locally

```bash
cd gpi_connect
flutter pub get
flutter analyze
flutter test
flutter run
```

See [docs/PROJECT_REPORT.md](docs/PROJECT_REPORT.md) for the complete technical report covering packages, tools, methodology, database schema, security architecture, and workflow design.
