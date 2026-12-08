import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Web-demo compile-time stub for [DefaultFirebaseOptions].
///
/// Contains zero Firebase API keys, app IDs, or project IDs so no Firebase
/// credentials are compiled into the web JS bundle.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'DefaultFirebaseOptions are excluded from web demo builds.',
    );
  }
}
