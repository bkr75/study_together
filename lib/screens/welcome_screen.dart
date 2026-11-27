import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/desk_scene.dart';
import '../widgets/lamp.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';
import 'sign_in_screen.dart';

/// Starts (or keeps) a guest and opens the tabs. A guest still signed in on
/// this device is reused, so its history is not lost by tapping again.
Future<void> continueAsGuest(BuildContext context) async {
  try {
    if (FirebaseAuth.instance.currentUser == null) await signInAnonymously();
    if (context.mounted) goHome(context);
  } catch (e) {
    if (context.mounted) showError(context, e, authErrorMessage);
  }
}

/// Clears the stack and shows Welcome (after sign out or deleting data).
void goWelcome(BuildContext context) => Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
  (_) => false,
);

/// Welcome (DESIGN.md 12): the first thing a student sees is the idea itself.
/// A night desk where another student's lamp is already glowing and yours is
/// out. "Continue as guest" pulls your chain and lights it.
/// Ink, immersive (no app bar), like the session flow.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Theme(data: inkTheme(), child: const _Welcome()),
  );
}

class _Welcome extends StatefulWidget {
  const _Welcome();

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> {
  final _scene = GlobalKey<DeskSceneState>();
  bool _busy = false;

  Future<void> _guest() async {
    setState(() => _busy = true);
    await _scene.currentState?.switchOn();
    if (!mounted) return;
    await continueAsGuest(context);
    if (mounted) {
      setState(() => _busy = false);
      _scene.currentState?.reset(); // sign-in failed: lamp back off
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = mutedOf(context);
    return Scaffold(
      body: SafeArea(
        child: FillScroll(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          children: [
            // The scene takes the spare height (at least 200 px).
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 200),
                child: Breathing(
                  builder: (context, breath) => DeskScene(
            hero: true,
                    key: _scene,
                    partnerState: 'studying',
                    breath: breath,
                    radius: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text('Study beside someone.', style: AppText.h1),
            const SizedBox(height: 12),
            Text(
              'You see their lamp, they see yours. Same timer, '
              'no chat, no camera.',
              style: AppText.body.copyWith(color: muted),
            ),
            const SizedBox(height: 8),
            Text(
              'Your streak and history are saved, even as a guest. '
              'Free, no ads.',
              style: AppText.bodySmall.copyWith(color: muted),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _busy ? null : _guest,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Text('Continue as guest'),
            ),
            const SizedBox(height: 12),
            // Sign in also links to "Create account" for new accounts.
            OutlinedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignInScreen()),
              ),
              child: const Text('I have an account'),
            ),
          ],
        ),
      ),
    );
  }
}
