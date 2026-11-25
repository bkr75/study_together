import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';
import 'sign_in_screen.dart';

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
  bool _agreed = false;
  bool _busy = false;
  String? _error; // Firebase error shown above the button

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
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
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => AccountCreatedScreen(email: _email.text.trim())));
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
              style: AppText.body.copyWith(color: AppColors.mutedOnLight)),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Display name (optional)',
            hint: 'How should we call you?',
            helper: 'Partners only see this nickname.',
            icon: PhosphorIconsDuotone.user,
            controller: _name,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? null : validateDisplayName(v),
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Email',
            hint: 'you@university.edu',
            icon: PhosphorIconsDuotone.envelopeSimple,
            keyboardType: TextInputType.emailAddress,
            controller: _email,
            validator: validateEmail,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Password',
            hint: 'At least 8 characters',
            icon: PhosphorIconsDuotone.lockSimple,
            password: true,
            controller: _password,
            validator: validatePassword,
          ),
          const SizedBox(height: 8),
          // Checkbox: 26 px rounded square, filled ink when on.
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
                      color: _agreed ? AppColors.ink : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: _agreed ? AppColors.ink : AppColors.mutedOnLight,
                          width: 1.5),
                    ),
                    child: _agreed
                        ? const PhosphorIcon(PhosphorIconsDuotone.check,
                            size: 18, color: AppColors.star)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        'I agree to the privacy notice and to be kind during '
                        'sessions.',
                        style:
                            AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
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
            child: IconTile.circle(PhosphorIconsDuotone.check,
                size: 96, background: AppColors.seaglassSoft, color: AppColors.successText),
          ),
          const SizedBox(height: 24),
          const Text("You're all set!",
              style: AppText.h1, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text('Your account is ready. Your history and streak are now saved.',
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.mutedOnLight)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: cardDecoration(context),
            child: Row(children: [
              const PhosphorIcon(PhosphorIconsDuotone.envelopeSimple, color: AppColors.ink),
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
