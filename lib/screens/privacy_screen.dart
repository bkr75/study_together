import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'welcome_screen.dart';

/// Account users type their password again (Firebase needs a recent
/// sign-in to delete an account). Returns null if cancelled. Also used by
/// "Wrong email? Start again" on Check your email.
Future<String?> askPasswordToDelete(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confirm it is you'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Enter your password to delete your account.',
            style: AppText.bodySmall.copyWith(color: mutedOf(context))),
        const SizedBox(height: 12),
        AppTextField(
            label: 'Password',
            icon: AppIcons.password,
            password: true,
            controller: controller),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.alertOnDark),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Delete')),
      ],
    ),
  ).whenComplete(controller.dispose);
}

/// Figma frames 41 "Privacy & data" and 43 "Confirm – Delete my data".
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _busy = false;

  /// A grouped list of plain statements (one hairline-separated row each).
  Widget _group(String title, List<String> lines,
          {AppIcon icon = AppIcons.done}) =>
      GroupedList(title: title, children: [
        for (final l in lines)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                PhosphorIcon(icon, size: 20, color: AppColors.success),
                const SizedBox(width: 18),
                Expanded(child: Text(l, style: AppText.bodySmall)),
              ]),
            ),
          ),
      ]);

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      icon: AppIcons.deleteData,
      title: 'Delete your data?',
      body: "This permanently removes your account, history and streak. "
          "This can't be undone.",
      confirmLabel: 'Delete my data',
      danger: true,
    );
    if (!ok || !mounted) return;
    // Guests have no password: they delete without re-authentication.
    String? password;
    if (!(FirebaseAuth.instance.currentUser?.isAnonymous ?? true)) {
      password = await askPasswordToDelete(context);
      if (password == null || password.isEmpty || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      await deleteMyData(password: password);
      if (mounted) goWelcome(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showError(context, e, authErrorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    // While "Deleting..." runs, Back does nothing: leaving the screen now
    // would skip the move to Welcome and leave a deleted account on screen.
    return PopScope(
        canPop: !_busy,
        child: Scaffold(
      appBar: topBar(context, 'Privacy & data'),
      body: FillScroll(children: [
        _group('In short', const [
          'Your partner never sees your email or full name. Only a nickname.',
        ], icon: AppIcons.privacy),
        const SizedBox(height: 24),
        _group('What we keep', const [
          'Account: email and nickname (only if you create one).',
          'Study history: sessions, streak and focused time, and the '
              'anonymous id of each partner (only to count days together with '
              'a friend). Only you can read it.',
          'Reports you send about a partner.',
        ]),
        const SizedBox(height: 24),
        _group('What your partner sees', const [
          'Your nickname, or "Anonymous student" if you are a guest.',
          'Your timer state and streak during the session.',
          'If you leave the app for more than 10 seconds during focus, your '
              'lamp flickers for your partner. They never see which app you '
              'opened.',
          'In a study hall, the other two students see your nickname (or '
              '"Student 1, 2, 3" if you are a guest) and whether your lamp is '
              'lit. Nothing else.',
        ]),
        const SizedBox(height: 24),
        _group('What friends and Everyone see (accounts only)', const [
          'Your friends: your nickname, whether you are online or studying, '
              'your streak and your study numbers (totals and the last 7 '
              'days). Never your email or your session list.',
          'Everyone: the same, but only if you turn on "Show me in '
              'Everyone" on the Friends page. It is off until you do.',
          'Only friends can invite you to study. There is no chat.',
          'A weekly goal you set with a friend: only the two of you see it.',
        ]),
        const SizedBox(height: 16),
        Text(
            'Deleting your data removes your account, history, settings, '
            'friends, friend code and public profile. '
            'Anonymous session records (timer settings, status and the '
            'nickname shown in that session) and reports may remain, because '
            'they are shared with your partner and kept for safety.',
            style: AppText.bodySmall.copyWith(color: mutedOf(context))),
        const Spacer(),
        const SizedBox(height: 24),
        FilledButton(
          style: dangerStyle,
          onPressed: _busy ? null : _delete,
          child: Text(_busy ? 'Deleting...' : 'Delete my data'),
        ),
      ]),
    ));
  }
}
