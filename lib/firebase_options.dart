import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Matches [ios/Runner/GoogleService-Info.plist]. Regenerate with FlutterFire CLI after Firebase changes.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Configure Firebase for web to run on web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Add DefaultFirebaseOptions for this platform or run flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAD9zJld3uNwIMqa7JQkbyyu5MwK-VEzmw',
    appId: '1:426478375414:ios:11c9bb1351a94c4dbf37d7',
    messagingSenderId: '426478375414',
    projectId: 'boots-8a48c',
    storageBucket: 'boots-8a48c.firebasestorage.app',
    iosBundleId: 'com.codingminds.flutterBootstrap',
  );
}
