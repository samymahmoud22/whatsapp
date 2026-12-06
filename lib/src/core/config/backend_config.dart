import 'package:firebase_core/firebase_core.dart';

/// Production is the default. Demo data must be explicitly enabled at build time.
abstract final class BackendConfig {
  static const demoMode = bool.fromEnvironment('DEMO_MODE');

  static Future<void> initialize() async {
    if (demoMode) return;
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
    if ([projectId, appId, apiKey, senderId].any((s) => s.isEmpty)) {
      throw StateError(
          'Firebase is not configured. Complete config/firebase.json '
          'using config/firebase.example.json, then run with '
          '--dart-define-from-file=config/firebase.json. '
          'For a local preview use --dart-define=DEMO_MODE=true.');
    }
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: senderId,
        projectId: projectId,
        authDomain: const String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
        storageBucket: const String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
        iosBundleId: const String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID'),
      ),
    );
  }
}
