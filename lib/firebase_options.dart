import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC7wZL34K-PLACEHOLDER-REPLACE-WITH-YOUR-KEY',
    appId: '1:123456789:web:placeholder',
    messagingSenderId: '123456789',
    projectId: 'paradoxify-demo',
    authDomain: 'paradoxify-demo.firebaseapp.com',
    storageBucket: 'paradoxify-demo.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC7wZL34K-PLACEHOLDER-REPLACE-WITH-YOUR-KEY',
    appId: '1:123456789:android:placeholder',
    messagingSenderId: '123456789',
    projectId: 'paradoxify-demo',
    storageBucket: 'paradoxify-demo.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC7wZL34K-PLACEHOLDER-REPLACE-WITH-YOUR-KEY',
    appId: '1:123456789:ios:placeholder',
    messagingSenderId: '123456789',
    projectId: 'paradoxify-demo',
    iosBundleId: 'com.paradoxify.app',
    storageBucket: 'paradoxify-demo.appspot.com',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC7wZL34K-PLACEHOLDER-REPLACE-WITH-YOUR-KEY',
    appId: '1:123456789:macos:placeholder',
    messagingSenderId: '123456789',
    projectId: 'paradoxify-demo',
    iosBundleId: 'com.paradoxify.app',
    storageBucket: 'paradoxify-demo.appspot.com',
  );
}
