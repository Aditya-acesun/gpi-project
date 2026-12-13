import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/shell/app_shell.dart';
import 'services/demo_gateway.dart';
import 'services/firebase_gateway.dart';
import 'services/network_repository.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }
  }

  final AuthGateway authGateway =
      firebaseReady ? FirebaseAuthGateway() : DemoAuthGateway();
  final DataGateway dataGateway =
      firebaseReady ? FirestoreDataGateway() : DemoDataGateway();

  runApp(
    GpiConnectApp(
      authGateway: authGateway,
      dataGateway: dataGateway,
    ),
  );
}

class GpiConnectApp extends StatelessWidget {
  const GpiConnectApp({
    super.key,
    required this.authGateway,
    required this.dataGateway,
  });

  final AuthGateway authGateway;
  final DataGateway dataGateway;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(
        authGateway: authGateway,
        dataGateway: dataGateway,
      )..initialize(),
      child: MaterialApp(
        title: 'GPI Connect',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _RootGate(),
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (appState.isInitializing) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!appState.isAuthenticated) {
      return const AuthScreen();
    }

    return const AppShell();
  }
}
