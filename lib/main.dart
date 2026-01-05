import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (optional - will skip if credentials are invalid)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialized successfully');
  } catch (e) {
    debugPrint('⚠️ Firebase initialization failed: $e');
    debugPrint(
      '📝 App will run without Firebase features (authentication, cloud storage)',
    );
    debugPrint(
      '💡 To enable Firebase, configure proper credentials in firebase_options.dart',
    );
  }

  runApp(const ProviderScope(child: ParadoxifyApp()));
}
