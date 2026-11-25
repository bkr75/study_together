import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'welcome_screen.dart';

/// Figma frames 41 "Privacy & data" and 43 "Confirm – Delete my data".
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _busy = false;

  Widget _card(List<String> lines) => Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDecoration(),
        child: Column(children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const PhosphorIcon(PhosphorIconsDuotone.check, size: 18, color: AppColors.successText),
                const SizedBox(width: 10),
                Expanded(child: Text(l, style: AppText.bodySmall)),
              ]),
            ),
        ]),
      );

  /// Account users type their password again (Firebase needs a recent
  /// sign-in to delete an account). Returns null if cancelled.
  Future<String?> _askPassword() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm it is you'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Enter your password to delete your account.',
              style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
          const SizedBox(height: 12),
          AppTextField(
              label: 'Password',
              icon: PhosphorIconsDuotone.lockSimple,
              password: true,
              controller: controller),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Delete')),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      icon: PhosphorIconsDuotone.trash,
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
      password = await _askPassword();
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
    return Scaffold(
      appBar: topBar(context, 'Privacy & data'),
      body: FillScroll(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.seaglassSoft, borderRadius: BorderRadius.circular(16)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const PhosphorIcon(PhosphorIconsDuotone.shieldCheck, color: AppColors.successText),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                  'Your partner never sees your email or full name. '
                  'Only a nickname.',
                  style: AppText.bodySmall),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        const SectionLabel('What we keep'),
        _card(const [
          'Account: email and nickname (only if you create one).',
          'Study history: sessions, streak and focused time.',
          'Reports you send about a partner.',
        ]),
        const SizedBox(height: 16),
        const SectionLabel('What your partner sees'),
        _card(const [
          'Your nickname, or "Anonymous student" if you are a guest.',
          'Your timer state and streak during the session.',
        ]),
        const SizedBox(height: 16),
        Text(
            'Deleting your data removes your account, history and settings. '
            'Anonymous session records (timer settings, status and the '
            'nickname shown in that session) and reports may remain, because '
            'they are shared with your partner and kept for safety.',
            style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight)),
        const Spacer(),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.alertSoft,
              foregroundColor: AppColors.alertText),
          onPressed: _busy ? null : _delete,
          child: Text(_busy ? 'Deleting...' : 'Delete my data'),
        ),
      ]),
    );
  }
}
