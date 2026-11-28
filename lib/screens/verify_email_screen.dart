import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'privacy_screen.dart';
import 'welcome_screen.dart';

/// Opens "Check your email" as the only screen (like goHome).
void goToVerifyEmail(BuildContext context, String email) =>
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => VerifyEmailScreen(email: email, sendNow: true),
      ),
      (_) => false,
    );

/// "Check your email" (DESIGN.md 27). An email account is usable only after
/// its owner opens the link Firebase emailed them, which proves the address
/// is real and theirs. Shown after Create account, after signing in to an
/// unconfirmed account, and on start-up while the account is unconfirmed.
class VerifyEmailScreen extends StatefulWidget {
  final String email;

  /// Send the email as the screen opens (after Create account and Sign in,
  /// which the student just did). Not on start-up: one email per app launch
  /// would be spam, so there the student taps "Send the email".
  final bool sendNow;
  const VerifyEmailScreen({
    super.key,
    required this.email,
    this.sendNow = false,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  // Coming back from the mail app after opening the link -> check at once.
  late final AppLifecycleListener _lifecycle;
  Timer? _tick; // redraws the "Send again in N s" countdown
  bool _busy = false;
  String? _error;
  String? _note; // "Email sent" confirmation
  // An email went out from this app run (the countdown shows it was recent).
  bool _sent = verificationWait > Duration.zero;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => _check(quiet: true));
    _startCountdown();
    // After the first frame: _send calls setState, not allowed in initState.
    if (widget.sendNow && !_sent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _send();
      });
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _tick?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (verificationWait == Duration.zero) t.cancel();
      if (mounted) setState(() {});
    });
  }

  /// Reloads the account from Firebase; if the link was opened, the account
  /// is ready. [quiet]: an automatic check shows no "not yet" message.
  Future<void> _check({bool quiet = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    await reloadUser();
    if (!mounted) return;
    if (FirebaseAuth.instance.currentUser?.emailVerified ?? false) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AccountCreatedScreen(email: widget.email),
        ),
      );
      return;
    }
    setState(() {
      _busy = false;
      if (!quiet) {
        _error =
            'Not confirmed yet. Open the link in the email (while '
            'online), then try again.';
      }
    });
  }

  /// Sends the link. A failure is shown (it used to be hidden, so a student
  /// could wait for an email that was never sent).
  Future<void> _send() async {
    setState(() {
      _error = null;
      _note = null;
    });
    try {
      await sendVerification();
      _startCountdown();
      if (mounted) {
        setState(() {
          _sent = true;
          _note = 'Email sent to ${widget.email}.';
        });
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(e.code));
    } catch (_) {
      if (mounted) setState(() => _error = authErrorMessage(''));
    }
  }

  /// Deletes this unconfirmed account (and anything saved under it), so the
  /// address is free again in Firebase, e.g. if it belongs to someone else.
  Future<void> _startAgain() async {
    final ok = await showConfirmDialog(
      context,
      icon: AppIcons.deleteData,
      title: 'Start again?',
      body:
          'This deletes the account for ${widget.email} and anything saved '
          'in it, so you can create it again with the right email.',
      confirmLabel: 'Delete and start again',
      danger: true,
    );
    if (!ok || !mounted) return;
    final password = await askPasswordToDelete(context);
    if (password == null || password.isEmpty || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await deleteMyData(password: password);
      if (mounted) goWelcome(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = authErrorMessage(e.code);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = authErrorMessage('');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = mutedOf(context);
    final wait = verificationWait;
    return PopScope(
      canPop: false, // no way back into the app before the email is confirmed
      child: Scaffold(
        body: SafeArea(
          child: FillScroll(
            children: [
              const Spacer(),
              const Center(
                child: IconTile.circle(
                  AppIcons.verifyEmail,
                  size: 96,
                  background: AppColors.seaglassSoft,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Check your email',
                style: AppText.h1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                _sent
                    ? 'Open the link we sent to'
                    : 'To use your account, confirm',
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: muted),
              ),
              Text(
                widget.email,
                textAlign: TextAlign.center,
                style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                _sent
                    ? 'It shows this email is really yours. Then come back '
                          'here. Not there? Look in your spam folder.'
                    : 'Tap "Send the email", then open the link in it. It '
                          'shows this email is really yours.',
                textAlign: TextAlign.center,
                style: AppText.bodySmall.copyWith(color: muted),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                ErrorBanner(_error!),
              ],
              if (_note != null) ...[
                const SizedBox(height: 12),
                Text(
                  _note!,
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall.copyWith(color: muted),
                ),
              ],
              const Spacer(),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _check,
                child: Text(_busy ? 'Checking...' : "I've opened the link"),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: wait > Duration.zero ? null : _send,
                child: Text(
                  wait > Duration.zero
                      ? 'Send again in ${wait.inSeconds + 1} s'
                      : _sent
                      ? 'Send the email again'
                      : 'Send the email',
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _startAgain,
                child: const Text('Wrong email? Start again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
