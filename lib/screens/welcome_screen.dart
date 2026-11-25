import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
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
void goWelcome(BuildContext context) => Navigator.pushAndRemoveUntil(context,
    MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false);

/// Figma frame "05 Welcome".
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _busy = false;

  Future<void> _guest() async {
    setState(() => _busy = true);
    await continueAsGuest(context);
    if (mounted) setState(() => _busy = false);
  }

  /// Benefit row (DESIGN.md 11.8): icon, short title, one line. No card.
  Widget _benefit(IconData icon, String title, String body) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(icon, size: 44, radius: 14),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.h3),
              Text(body,
                  style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FillScroll(
          padding: const EdgeInsets.all(28),
          children: [
            const Align(alignment: Alignment.centerLeft, child: AppLogo()),
            const SizedBox(height: 16),
            const Text('Ready to focus?', style: AppText.title),
            const SizedBox(height: 24),
            _benefit(PhosphorIconsDuotone.users, 'Study next to someone',
                'Another student keeps the same timer beside you.'),
            _benefit(PhosphorIconsDuotone.chatSlash,
                'No chat, no camera, no pressure',
                'You only see each other\'s lamp and a nickname.'),
            _benefit(PhosphorIconsDuotone.cloudCheck, 'Your progress is saved',
                'History and streak are kept, even as a guest.'),
            const Spacer(),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _guest,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: AppColors.star))
                  : const Text('Continue as guest'),
            ),
            const SizedBox(height: 12),
            // Sign in also links to "Create account" for new accounts.
            OutlinedButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SignInScreen())),
              child: const Text('I have an account'),
            ),
            const SizedBox(height: 16),
            Text('Free. No ads.',
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: AppColors.mutedOnLight)),
          ],
        ),
      ),
    );
  }
}
