import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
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

  Widget _feature(IconData icon, Color bg, String title, String body) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(children: [
          IconTile(icon,
              size: 44, radius: 14, background: bg, color: AppColors.ink),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.h3),
              Text(body, style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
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
            const SizedBox(height: 16),
            Text(
                'Jump in as a guest, or create a free account to keep your '
                'history and streak. Your partner only ever sees a nickname.',
                style: AppText.bodyLarge.copyWith(color: AppColors.mutedOnLight)),
            const SizedBox(height: 16),
            _feature(PhosphorIconsDuotone.shieldCheck, AppColors.seaglassSoft,
                'Private by default', 'Partners only see a nickname.'),
            const SizedBox(height: 12),
            _feature(PhosphorIconsDuotone.users, AppColors.lampSoft, 'Paired 1:1',
                'One partner, same timer.'),
            const SizedBox(height: 12),
            _feature(PhosphorIconsDuotone.lightning, AppColors.lampSoft, 'Instant',
                'No scheduling. Start in seconds.'),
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
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateAccountScreen())),
              child: const Text('Create account'),
            ),
            const SizedBox(height: 8),
            LinkLine('Already have an account?', 'Sign in',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SignInScreen()))),
          ],
        ),
      ),
    );
  }
}
