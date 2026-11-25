import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import '../services/auth_service.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/streak_logic.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'settings_screen.dart';
import 'sign_in_screen.dart';

/// Figma frame 38 "Edit display name" sheet. Used by Profile and Settings.
Future<void> showEditNameSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true, // lets the sheet move above the keyboard
      showDragHandle: true,
      backgroundColor: AppColors.cream,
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
                  style: AppText.bodySmall.copyWith(color: AppColors.muted)),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Nickname',
                icon: Icons.person_outline,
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

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Widget _stats(List<HistoryEntry> history) => Row(children: [
        Expanded(
          child: StatTile(
              icon: Icons.check,
              iconColor: AppColors.primary,
              value: '${history.length}',
              label: 'Sessions'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
              icon: Icons.local_fire_department_outlined,
              iconColor: AppColors.primary,
              value: '${streakFromHistory(history, DateTime.now())}',
              label: 'Day streak'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
              icon: Icons.timer_outlined,
              iconColor: AppColors.text,
              value: formatMinutes(focusedMinutes(history)),
              label: 'Focused'),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    // userChanges() also fires after a nickname change or account upgrade.
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, userSnap) {
        final user = userSnap.data;
        final guest = user?.isAnonymous ?? true;
        final name = user?.displayName?.trim() ?? '';
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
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
                    style: AppText.bodySmall.copyWith(color: AppColors.muted)),
                if (!guest) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                          color: AppColors.sageSoft,
                          borderRadius: BorderRadius.circular(999)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.check, size: 16, color: AppColors.sage),
                        const SizedBox(width: 6),
                        Text('Account saved',
                            style: AppText.caption.copyWith(color: AppColors.sage)),
                      ]),
                    ),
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
                  builder: (context, snap) => _stats(snap.data ?? const []),
                ),
                const SizedBox(height: 14),
                if (!guest) ...[
                  SettingsRow(
                    icon: Icons.edit_outlined,
                    title: 'Display name',
                    value: name.isEmpty ? 'Add' : name,
                    onTap: () => showEditNameSheet(context),
                  ),
                  const SizedBox(height: 14),
                ],
                SettingsRow(
                  icon: Icons.tune,
                  title: 'Settings',
                  onTap: () => _open(const SettingsScreen()),
                ),
                if (guest) ...[
                  const SizedBox(height: 14),
                  SettingsRow(
                    icon: Icons.login,
                    title: 'I already have an account',
                    onTap: () => _open(const SignInScreen()),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
