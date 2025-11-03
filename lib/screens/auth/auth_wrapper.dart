// lib/screens/auth/auth_wrapper.dart
import 'package:chirp_app/screens/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  // This boolean will control whether we show the Login or Signup screen
  bool showLogin = true;

  // This function will be passed to both screens to allow switching
  void toggleView() {
    setState(() {
      showLogin = !showLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // Based on the authentication status, show the appropriate screen
    switch (authProvider.status) {
      case AuthStatus.authenticated:
      // If the user is authenticated, show the main app screen
        return const MainScreen();

    // ======================= THE FIX IS HERE =======================
    // The redundant 'default' keyword has been removed.
      case AuthStatus.unauthenticated:
      case AuthStatus.error:
      case AuthStatus.authenticating:
      case AuthStatus.uninitialized:
      // ===================== END OF THE FIX ======================
      // For all other statuses, show the Login/Signup toggle view
        if (showLogin) {
          return LoginScreen(onSwitchToSignup: toggleView);
        } else {
          return SignupScreen(onSwitchToLogin: toggleView);
        }
    }
  }
}
