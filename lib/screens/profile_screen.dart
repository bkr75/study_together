import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../theme/app_icons.dart';
import '../models/history_entry.dart';
import '../services/auth_service.dart';
import '../services/badge_logic.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/streak_logic.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/night_sky.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'settings_screen.dart';
import 'sign_in_screen.dart';

/// Figma frame 38 "Edit display name" sheet. Used by Profile and Settings.
Future<void> showEditNameSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true, // lets the sheet move above the keyboard
      showDragHandle: true,
      builder: (_) => const _EditNameSheet(),
    );

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet();
  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
      text: FirebaseAuth.instance.currentUser?.displayName ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await updateDisplayName(_name.text);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showError(context, e, authErrorMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Display name', style: AppText.h2),
              const SizedBox(height: 8),
              Text(
                  'Partners only see this nickname. You can change it anytime.',
                  style: AppText.bodySmall.copyWith(color: mutedOf(context))),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Nickname',
                icon: AppIcons.nickname,
                helper: '2-20 characters.',
                controller: _name,
                validator: validateDisplayName,
              ),
              const SizedBox(height: 20),
              FilledButton(
                  onPressed: _busy ? null : _save, child: const Text('Save')),
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel')),
            ],
          ),
        ),
      );
}

/// Figma frames 36 "Profile – guest" and 37 "Profile – signed in".
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final Stream<List<HistoryEntry>> _history =
      watchHistory(FirebaseAuth.instance.currentUser!.uid);
  // Coming back from the mail app after clicking the link -> refresh.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: reloadUser);
    reloadUser();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _resendVerification(String email) async {
    final messenger = ScaffoldMessenger.of(context);
    final wait = verificationWait;
    if (wait > Duration.zero) {
      messenger.showSnackBar(SnackBar(
          content: Text('Please wait ${wait.inSeconds + 1} s before resending.')));
      return;
    }
    try {
      await sendVerification();
      messenger.showSnackBar(
          SnackBar(content: Text('Verification email sent to $email.')));
    } catch (e) {
      if (mounted) showError(context, e, authErrorMessage);
    }
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  /// success is a dark-only colour; on paper the darker successText.
  static Color _good(BuildContext context) =>
      isInk(context) ? AppColors.success : AppColors.successText;

  /// DESIGN.md 11.10: total focus, together, best streak. Every session is
  /// with a partner, so "together" is shown as the number of sessions (a
  /// separate "together minutes" would only repeat total focus).
  Widget _stats(List<HistoryEntry> history) {
    final best = longestStreak(
        history.where((h) => h.completed).map((h) => h.startedAt).toList());
    return Row(children: [
      Expanded(
        child: StatTile(
            icon: AppIcons.timer,
            value: formatMinutes(focusedMinutes(history)),
            label: 'Total focus'),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: StatTile(
            icon: AppIcons.partners,
            value: '${history.length}',
            label: 'Together'),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: StatTile(
            icon: AppIcons.lamp,
            value: '$best day${best == 1 ? '' : 's'}',
            label: 'Best streak'),
      ),
    ]);
  }

  static const _badgeIcons = {
    'first': AppIcons.finish,
    'streak3': AppIcons.lamp,
    'ten': AppIcons.badgeTen,
    'deep': AppIcons.badgeDeepFocus,
    'hours5': AppIcons.timer,
  };

  Widget _badges(List<HistoryEntry> history) {
    final earned = earnedBadges(history);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionLabel('Badges · ${earned.length} of ${badges.length}'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final b in badges)
          _BadgePill(
            title: b.title,
            icon: earned.contains(b.id) ? _badgeIcons[b.id]! : AppIcons.badgeLocked,
            earned: earned.contains(b.id),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(earned.contains(b.id)
                    ? 'Earned: ${b.title}'
                    : 'To unlock: ${b.hint}'))),
          ),
      ]),
    ]);
  }

  // Night page (DESIGN.md 14): the ink Theme sits ABOVE the page, so the
  // page's contexts, its sheets and its snackbars are ink too.
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Theme(data: inkTheme(), child: Builder(builder: _page)),
      );

  Widget _page(BuildContext context) {
    // userChanges() also fires after a nickname change or account upgrade.
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, userSnap) {
        final user = userSnap.data;
        final guest = user?.isAnonymous ?? true;
        final name = user?.displayName?.trim() ?? '';
        final verified = user?.emailVerified ?? false;
        final muted = mutedOf(context);
        return Scaffold(
          body: SafeArea(
            bottom: false, // tabBottomInset keeps the last row above the nav
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, 8, 24, tabBottomInset(context)),
              children: [
                const Text('Profile', style: AppText.h1),
                const SizedBox(height: 14),
                Center(child: Avatar(name: guest ? null : name)),
                const SizedBox(height: 6),
                Text(guest ? 'Guest' : (name.isEmpty ? 'No nickname yet' : name),
                    textAlign: TextAlign.center, style: AppText.h2),
                Text(
                    guest
                        ? 'Your data is saved on this device only.'
                        : user?.email ?? '',
                    textAlign: TextAlign.center,
                    style: AppText.bodySmall.copyWith(color: muted)),
                if (!guest) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        // A card, not a seaglass tint, so the green text
                        // keeps 4.5:1 (success on inkRaised, the dark-only
                        // green; successText on paper).
                        decoration: cardDecoration(context).copyWith(
                            borderRadius: BorderRadius.circular(12)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          PhosphorIcon(AppIcons.done,
                              size: 16, color: _good(context)),
                          const SizedBox(width: 6),
                          Text('Account saved',
                              style: AppText.caption
                                  .copyWith(color: _good(context))),
                        ]),
                      ),
                      // Information only: unverified users can use everything.
                      verified
                          ? const StatusChip('Verified', tone: ChipTone.success)
                          : const StatusChip('Not verified',
                              tone: ChipTone.lamp),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                if (guest) ...[
                  SaveBanner(
                    title: 'Save your progress',
                    body: 'Create a free account so your history and streak '
                        'stay with you.',
                    onCreate: () => _open(const CreateAccountScreen()),
                  ),
                  const SizedBox(height: 14),
                ],
                StreamBuilder<List<HistoryEntry>>(
                  stream: _history,
                  builder: (context, snap) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _stats(snap.data ?? const []),
                      const SizedBox(height: 24),
                      NightSky(snap.data ?? const []),
                      const SizedBox(height: 24),
                      _badges(snap.data ?? const []),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GroupedList(children: [
                  if (!guest) ...[
                    SettingsRow(
                      icon: AppIcons.edit,
                      title: 'Display name',
                      value: name.isEmpty ? 'Add' : name,
                      onTap: () => showEditNameSheet(context),
                    ),
                    if (!verified)
                      SettingsRow(
                        icon: AppIcons.verifyEmail,
                        title: 'Resend verification email',
                        onTap: () => _resendVerification(user?.email ?? ''),
                      ),
                  ],
                  if (guest)
                    SettingsRow(
                      icon: AppIcons.signIn,
                      title: 'I already have an account',
                      onTap: () => _open(const SignInScreen()),
                    ),
                  SettingsRow(
                    icon: AppIcons.settings,
                    title: 'Settings',
                    onTap: () => _open(const SettingsScreen()),
                  ),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One badge: coloured when earned, greyed with a lock while locked.
class _BadgePill extends StatelessWidget {
  final String title;
  final AppIcon icon;
  final bool earned;
  final VoidCallback onTap;
  const _BadgePill(
      {required this.title,
      required this.icon,
      required this.earned,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$title, ${earned ? 'earned' : 'locked'}',
        button: true,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            constraints: const BoxConstraints(minHeight: 48), // touch target
            // Earned = lit (lamp tint, lamp-coloured icon, text in the text
            // colour); locked = plain card, muted, with a lock icon. The
            // icon shape differs too, so colour is not the only signal.
            decoration: earned
                ? BoxDecoration(
                    color: AppColors.lampSoft,
                    borderRadius: BorderRadius.circular(12))
                : cardDecoration(context)
                    .copyWith(borderRadius: BorderRadius.circular(12)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              earned
                  ? PhosphorIcon(icon,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurface,
                      duotoneSecondaryColor: AppColors.lamp,
                      duotoneSecondaryOpacity: 1)
                  : PhosphorIcon(icon, size: 18, color: mutedOf(context)),
              const SizedBox(width: 6),
              Text(title,
                  style: AppText.caption.copyWith(
                      color: earned
                          ? Theme.of(context).colorScheme.onSurface
                          : mutedOf(context))),
            ]),
          ),
        ),
      );
}
