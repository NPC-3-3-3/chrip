// File generated manually using your google-services.json.
// This bypasses the broken flutterfire CLI tool.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        return windows;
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

  // Configuration for Web, Android, iOS, and macOS
  // using the values from your new google-services.json file.

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCbX8OaaPbEc3N8QbgG2Hj8lslJgBh_AlQ',
    appId: '1:599727239673:web:202a0bc6e2a839be41cd28',
    messagingSenderId: '599727239673',
    projectId: 'chrip-89112',
    authDomain: 'chrip-89112.firebaseapp.com',
    storageBucket: 'chrip-89112.firebasestorage.app',
    measurementId: 'G-48CHDXKFXN',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCzobpLuCzg7fMA2sTbcni5_xf77jylX5c',
    appId: '1:599727239673:android:56e00c76700745e641cd28',
    messagingSenderId: '599727239673',
    projectId: 'chrip-89112',
    storageBucket: 'chrip-89112.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC4qxFpVX2kt2i3S_3sZVFquG9La0vaa_8',
    appId: '1:599727239673:ios:a527e8971446633441cd28',
    messagingSenderId: '599727239673',
    projectId: 'chrip-89112',
    storageBucket: 'chrip-89112.firebasestorage.app',
    iosClientId: '599727239673-5r3u8o8glbe4522mvvm02b2olt5uvh8u.apps.googleusercontent.com',
    iosBundleId: 'com.example.chrip',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC4qxFpVX2kt2i3S_3sZVFquG9La0vaa_8',
    appId: '1:599727239673:ios:a527e8971446633441cd28',
    messagingSenderId: '599727239673',
    projectId: 'chrip-89112',
    storageBucket: 'chrip-89112.firebasestorage.app',
    iosClientId: '599727239673-5r3u8o8glbe4522mvvm02b2olt5uvh8u.apps.googleusercontent.com',
    iosBundleId: 'com.example.chrip',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCbX8OaaPbEc3N8QbgG2Hj8lslJgBh_AlQ',
    appId: '1:599727239673:web:9c73b7f8c14977db41cd28',
    messagingSenderId: '599727239673',
    projectId: 'chrip-89112',
    authDomain: 'chrip-89112.firebaseapp.com',
    storageBucket: 'chrip-89112.firebasestorage.app',
    measurementId: 'G-CR52L7P24K',
  );

}