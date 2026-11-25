import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

/// Figma frames 33 "Forgot password" and 34 "Reset link sent" (one screen,
/// two states).
class ResetPasswordScreen extends StatefulWidget {
  final String initialEmail;
  const ResetPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail.trim());
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_sent && !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await sendReset(_email.text);
      if (!mounted) return;
      if (_sent) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Email sent again.')));
      }
      setState(() => _sent = true);
    } catch (e) {
      if (mounted) showError(context, e, authErrorMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return Scaffold(
        body: SafeArea(
          child: FillScroll(children: [
            const Spacer(),
            const Center(
              child: IconTile.circle(PhosphorIconsDuotone.envelopeSimple,
                  size: 96,
                  background: AppColors.lampSoft,
                  color: AppColors.ink),
            ),
            const SizedBox(height: 24),
            const Text('Check your email',
                style: AppText.h1, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
                'We sent a reset link to ${_email.text.trim()}. '
                'It can take a minute to arrive.',
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.mutedOnLight)),
            const Spacer(),
            FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to sign in')),
            const SizedBox(height: 8),
            TextButton(
                onPressed: _busy ? null : _send,
                child: const Text('Resend email')),
          ]),
        ),
      );
    }
    return Scaffold(
      appBar: topBar(context, 'Reset password'),
      body: Form(
        key: _form,
        child: FillScroll(children: [
          const Text('Forgot your password?', style: AppText.h1),
          const SizedBox(height: 14),
          Text("Enter your email and we'll send you a link to reset it.",
              style: AppText.body.copyWith(color: AppColors.mutedOnLight)),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Email',
            hint: 'you@university.edu',
            icon: PhosphorIconsDuotone.envelopeSimple,
            keyboardType: TextInputType.emailAddress,
            controller: _email,
            validator: validateEmail,
          ),
          const Spacer(),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _send,
            child: Text(_busy ? 'Sending...' : 'Send reset link'),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to sign in')),
        ]),
      ),
    );
  }
}
