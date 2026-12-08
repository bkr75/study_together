import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';
import 'privacy_screen.dart';
import 'sign_in_screen.dart';
import 'verify_email_screen.dart';

/// Figma frames 28/29 "Create account" (+ validation errors).
/// Upgrades the current guest; if nobody is signed in yet (opened from
/// Welcome), a guest is created first and then upgraded, same as linking.
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordAgain = TextEditingController();
  bool _agreed = false;
  bool _busy = false;
  String? _error; // Firebase error shown above the button
  // Tapping the words "privacy notice" opens the notice (not the checkbox).
  late final _privacyTap = TapGestureRecognizer()
    ..onTap = () => Navigator.push(
        context, MaterialPageRoute(builder: (_) => const PrivacyScreen()));

  @override
  void dispose() {
    _privacyTap.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _passwordAgain.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    if (!_agreed) {
      setState(() => _error = 'Please agree to the privacy notice first.');
      return;
    }
    setState(() => _busy = true);
    try {
      if (FirebaseAuth.instance.currentUser == null) await signInAnonymously();
      await createAccount(_email.text, _password.text,
          displayName: _name.text.trim().isEmpty ? null : _name.text);
      if (!mounted) return;
      // Not ready yet: the email must be confirmed first (DESIGN.md 27).
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  VerifyEmailScreen(email: _email.text.trim(), sendNow: true)));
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
      appBar: topBar(context, 'Create account'),
      body: Form(
        key: _form,
        child: FillScroll(children: [
          const Text('Keep your progress', style: AppText.h1),
          const SizedBox(height: 14),
          Text(
              'Optional. Create an account so your history and streak follow '
              'you to any device.',
              style: AppText.body.copyWith(color: mutedOf(context))),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Display name (optional)',
            hint: 'How should we call you?',
            helper: 'Partners only see this nickname.',
            icon: AppIcons.nickname,
            controller: _name,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? null : validateDisplayName(v),
          ),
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
            hint: 'At least 8 characters',
            icon: AppIcons.password,
            password: true,
            controller: _password,
            validator: validatePassword,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Confirm password',
            hint: 'Type it again',
            icon: AppIcons.password,
            password: true,
            controller: _passwordAgain,
            validator: (v) => validatePasswordAgain(v, _password.text),
          ),
          const SizedBox(height: 8),
          // Checkbox: 26 px rounded square; on = lit (lamp fill, ink tick).
          Semantics(
            checked: _agreed,
            child: InkWell(
              onTap: () => setState(() => _agreed = !_agreed),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: _agreed ? AppColors.lamp : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: _agreed ? AppColors.lamp : AppColors.mutedOnDark,
                          width: 1.5),
                    ),
                    child: _agreed
                        ? const PhosphorIcon(AppIcons.done,
                            size: 18, color: AppColors.ink)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    // "privacy notice" opens Privacy & data, so the student
                    // can read what they agree to before ticking the box.
                    child: Text.rich(
                        TextSpan(
                            text: 'I agree to the ',
                            children: [
                              TextSpan(
                                  text: 'privacy notice',
                                  style: TextStyle(
                                      color: AppColors.lamp,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.lamp),
                                  recognizer: _privacyTap),
                              const TextSpan(
                                  text: ' and to be kind during sessions.'),
                            ]),
                        style:
                            AppText.bodySmall.copyWith(color: mutedOf(context))),
                  ),
                ]),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            ErrorBanner(_error!),
          ],
          const Spacer(),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Creating account...' : 'Create account'),
          ),
          LinkLine('Already have an account?', 'Sign in',
              onTap: () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const SignInScreen()))),
        ]),
      ),
    );
  }
}

/// Figma frame 30 "Account created".
class AccountCreatedScreen extends StatelessWidget {
  final String email;
  const AccountCreatedScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const Spacer(),
          const Center(
            child: IconTile.circle(AppIcons.done,
                size: 96, background: AppColors.seaglassSoft, color: AppColors.success),
          ),
          const SizedBox(height: 24),
          const Text("You're all set!",
              style: AppText.h1, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text('Your account is ready. Your history and streak are now saved.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: cardDecoration(context),
            child: Row(children: [
              const PhosphorIcon(AppIcons.email),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Signed in as $email',
                    overflow: TextOverflow.ellipsis, style: AppText.bodySmall),
              ),
            ]),
          ),
          const Spacer(),
          FilledButton(
              onPressed: () => goHome(context),
              child: const Text('Start studying')),
        ]),
      ),
    );
  }
}
