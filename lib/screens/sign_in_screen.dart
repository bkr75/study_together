import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../services/auth_service.dart';
import '../services/history_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'home_screen.dart';
import 'reset_password_screen.dart';
import 'verify_email_screen.dart';
import 'welcome_screen.dart';

/// Figma frames 31/32 "Sign in" (+ wrong password).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Signing in replaces the current guest, whose history then becomes
  /// unreachable, so ask first when that guest has any history.
  Future<bool> _guestMayBeReplaced() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !user.isAnonymous) return true;
    if (!await hasHistory(user.uid)) return true;
    if (!mounted) return false;
    return showConfirmDialog(
      context,
      icon: AppIcons.replaceGuest,
      title: 'Replace this guest?',
      body: 'This guest has study history. After you sign in, that history '
          'and streak will no longer be available. To keep it, go back and '
          'create an account instead.',
      confirmLabel: 'Sign in anyway',
      danger: true,
    );
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (!await _guestMayBeReplaced()) return;
      await signIn(_email.text, _password.text);
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        // An unconfirmed account opens on "Check your email" (DESIGN.md 27).
        goToVerifyEmail(context, user.email ?? _email.text.trim());
      } else {
        goHome(context);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = authErrorMessage(e.code));
    } catch (_) {
      setState(() => _error = authErrorMessage(''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: topBar(context, 'Sign in'),
      body: Form(
        key: _form,
        child: FillScroll(children: [
          const Text('Welcome back', style: AppText.h1),
          const SizedBox(height: 14),
          Text('Sign in to get your history and streak back.',
              style: AppText.body.copyWith(color: mutedOf(context))),
          if (_error != null) ...[
            const SizedBox(height: 14),
            ErrorBanner(_error!),
          ],
          const SizedBox(height: 14),
          AppTextField(
            label: 'Email',
            hint: 'you@university.edu',
            icon: AppIcons.email,
            keyboardType: TextInputType.emailAddress,
            controller: _email,
            validator: validateEmail,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Password',
            icon: AppIcons.password,
            password: true,
            controller: _password,
            // Only "not empty" here: old accounts may predate the 8-char rule.
            validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          ResetPasswordScreen(initialEmail: _email.text))),
              child: Text('Forgot password?',
                  style: AppText.bodySmall.copyWith(
                      fontWeight: FontWeight.w700)),
            ),
          ),
          const Spacer(),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Signing in...' : 'Sign in'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy ? null : () => continueAsGuest(context),
            child: const Text('Continue as guest'),
          ),
          LinkLine('New here?', 'Create account',
              onTap: () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const CreateAccountScreen()))),
        ]),
      ),
    );
  }
}
