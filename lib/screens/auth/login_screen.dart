// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // <<<--- IMPORT THIS
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

// ... (Rest of the class definition remains the same as before)
class LoginScreen extends StatefulWidget {
  final VoidCallback onSwitchToSignup;
  const LoginScreen({super.key, required this.onSwitchToSignup});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isGoogleLoading = false;
  bool _isEmailLoading = false;

  Future<void> _submitEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isEmailLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.signIn(_emailController.text, _passwordController.text);
    if (mounted) setState(() => _isEmailLoading = false);
  }

  Future<void> _submitGoogle() async {
    setState(() => _isGoogleLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.signInWithGoogle();
    if (mounted) setState(() => _isGoogleLoading = false);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAuthenticating = _isEmailLoading || _isGoogleLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.flutter_dash, size: 80, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 20),
                    const Text('Log in to Chirp', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    const SizedBox(height: 30),

                    // ==================== FIX STEP 3 ====================
                    // Use SvgPicture.asset and the correct path
                    _LoadingElevatedButton(
                      isLoading: _isGoogleLoading,
                      onPressed: isAuthenticating ? null : _submitGoogle,
                      icon: SvgPicture.asset(
                        'assets/images/google_logo.svg', // <<<--- USE THE SVG
                        height: 20.0,
                      ),
                      label: const Flexible(child: Text('Sign in with Google')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.grey),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                    // ====================================================

                    const SizedBox(height: 16),
                    const Row(children: [ Expanded(child: Divider()), Padding( padding: EdgeInsets.symmetric(horizontal: 12.0), child: Text('OR', style: TextStyle(color: Colors.grey)),), Expanded(child: Divider()),]),
                    const SizedBox(height: 16),
                    TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress, validator: (v) => (v == null || !v.contains('@')) ? 'Please enter a valid email' : null,),
                    const SizedBox(height: 12),
                    TextFormField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true, validator: (v) => (v == null || v.length < 6) ? 'Password must be at least 6 characters' : null,),
                    const SizedBox(height: 20),
                    if (authProvider.status == AuthStatus.error && authProvider.errorMessage != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(authProvider.errorMessage!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center,),),
                    _LoadingElevatedButton(isLoading: _isEmailLoading, onPressed: isAuthenticating ? null : _submitEmail, label: const Text('Log In')),
                    const SizedBox(height: 20),
                    TextButton(onPressed: isAuthenticating ? null : widget.onSwitchToSignup, child: const Text("Don't have an account? Sign up")),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Helper class remains unchanged
class _LoadingElevatedButton extends StatelessWidget {
  const _LoadingElevatedButton({required this.isLoading, required this.onPressed, required this.label, this.icon, this.style,});
  final bool isLoading;
  final VoidCallback? onPressed;
  final Widget label;
  final Widget? icon;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    if (icon != null) {
      return ElevatedButton.icon(style: style, onPressed: onPressed, icon: isLoading ? const SizedBox.shrink() : icon!, label: isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : label);
    }
    return ElevatedButton(style: style, onPressed: onPressed, child: isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : label);
  }
}
