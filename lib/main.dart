// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'providers/theme_provider.dart';
import 'services/auth_service.dart';
import 'firebase_options.dart'; // It's good practice to keep this for firebase_cli

void main() async {
  // Ensure Flutter bindings are initialized for async operations
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider makes multiple services available to the entire widget tree.
    return MultiProvider(
      providers: [
        // 1. PROVIDE THE AUTHSERVICE INSTANCE
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        // 2. PROVIDE THE THEMEPROVIDER INSTANCE
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      // We use a Consumer here so the MaterialApp rebuilds when the theme changes.
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Chirp',
            theme: ThemeData.light(), // Base light theme
            darkTheme: ThemeData.dark(), // Base dark theme
            themeMode: themeProvider.themeMode, // This controls the active theme
            debugShowCheckedModeBanner: false,
            home: const AuthWrapper(), // The wrapper decides the first screen
          );
        },
      ),
    );
  }
}

// This widget's sole purpose is to listen to the authentication state and show the correct screen.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // A StreamBuilder is the most reliable way to handle Firebase auth state.
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show a loading spinner while checking the auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // If the snapshot has data, it means the user is logged in.
        if (snapshot.hasData) {
          return const MainScreen();
        }
        // If there's no data, the user is not logged in.
        return const AuthScreen();
      },
    );
  }
}
