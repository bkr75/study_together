import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../services/auth_service.dart';
import '../services/lamp_color.dart';
import '../services/motion_settings.dart';
import '../theme/app_theme.dart';
import '../services/settings_service.dart';
import '../services/validators.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'privacy_screen.dart';
import 'profile_screen.dart';
import 'sign_in_screen.dart';
import 'welcome_screen.dart';

/// Figma frames 39 "Settings – signed in" and 40 "Settings – guest".
/// Only rows with real behaviour are built (no "Default session" or
/// "Sound & vibration").
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  bool? _quick; // null while loading

  @override
  void initState() {
    super.initState();
    quickDefault(_uid)
        .then((v) => mounted ? setState(() => _quick = v) : null)
        .catchError((Object e) => mounted ? setState(() => _quick = false) : null);
  }

  Future<void> _setQuick(bool on) async {
    final before = _quick;
    setState(() => _quick = on);
    try {
      await setQuickDefault(_uid, on);
    } catch (e) {
      if (!mounted) return;
      setState(() => _quick = before); // undo the switch if not saved
      showError(context, e, authErrorMessage);
    }
  }

  Future<void> _signOut() async {
    final ok = await showConfirmDialog(
      context,
      icon: AppIcons.signOut,
      title: 'Sign out?',
      body: 'You can sign back in anytime to get your history and streak back.',
      confirmLabel: 'Sign out',
    );
    if (!ok) return;
    await signOut();
    if (mounted) goWelcome(context);
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snap) {
        final user = snap.data;
        final guest = user?.isAnonymous ?? true;
        final name = user?.displayName?.trim() ?? '';
        const gap = SizedBox(height: 24);
        // Grouped lists with the DESIGN.md 11.5 titles.
        return Scaffold(
          appBar: topBar(context, 'Settings'),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              GroupedList(title: 'Session', children: [
                SettingsRow(
                  icon: AppIcons.quickMessages,
                  title: 'Allow quick messages',
                  trailing: Switch(
                    value: _quick ?? false,
                    onChanged: _quick == null ? null : _setQuick,
                  ),
                ),
              ]),
              gap,
              GroupedList(title: 'General', children: [
                // DESIGN.md 19: the colour of MY lamp (local only).
                const LampHuePicker(),
                // Local only. The phone's own "remove animations" setting is
                // honoured as well, even when this is off.
                ValueListenableBuilder<bool>(
                  valueListenable: reduceMotion,
                  builder: (context, on, _) => SettingsRow(
                    icon: AppIcons.reduceMotion,
                    title: 'Reduce motion',
                    trailing: Switch(value: on, onChanged: setReduceMotion),
                  ),
                ),
              ]),
              gap,
              GroupedList(title: 'Account and privacy', children: [
                if (guest) ...[
                  SettingsRow(
                      icon: AppIcons.nickname,
                      title: 'Create account',
                      onTap: () => _open(const CreateAccountScreen())),
                  SettingsRow(
                      icon: AppIcons.signIn,
                      title: 'Sign in',
                      onTap: () => _open(const SignInScreen())),
                ] else ...[
                  SettingsRow(
                      icon: AppIcons.edit,
                      title: 'Display name',
                      value: name.isEmpty ? 'Add' : name,
                      onTap: () => showEditNameSheet(context)),
                  // Read-only: changing the email needs email verification (out of scope).
                  SettingsRow(
                      icon: AppIcons.email,
                      title: 'Email',
                      value: user?.email ?? ''),
                ],
                SettingsRow(
                    icon: AppIcons.privacy,
                    title: 'Privacy & data',
                    onTap: () => _open(const PrivacyScreen())),
                if (!guest)
                  SettingsRow(
                      icon: AppIcons.signOut,
                      title: 'Sign out',
                      onTap: _signOut),
              ]),
              gap,
              const GroupedList(title: 'About', children: [
                SettingsRow(
                    icon: AppIcons.about,
                    title: 'Study Together',
                    value: 'v1.0'),
                SettingsRow(
                    icon: AppIcons.lamp,
                    title: 'Final Year Project prototype'),
                SettingsRow(
                    icon: AppIcons.sdg,
                    title: 'Supports UN SDG 4: Quality Education'),
              ]),
            ],
          ),
        );
      },
    );
  }
}

/// "Your lamp": four round swatches in a row (DESIGN.md 19). Each is a
/// labelled radio button for screen readers; the chosen one has a ring AND
/// a tick, so it is not shown by colour alone. 48 dp targets.
class LampHuePicker extends StatelessWidget {
  const LampHuePicker({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<LampHue>(
        valueListenable: lampHue,
        builder: (context, chosen, _) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            const Row(children: [
              PhosphorIcon(AppIcons.lamp, size: 22),
              SizedBox(width: 16),
              Expanded(child: Text('Your lamp', style: AppText.body)),
            ]),
            // On their own line, under the title: fits a 320 px phone.
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Row(children: [
            for (final h in LampHue.values)
              Semantics(
                button: true,
                inMutuallyExclusiveGroup: true,
                selected: h == chosen,
                label: '${lampHueNames[h]} lamp',
                excludeSemantics: true,
                child: InkResponse(
                  onTap: () => setLampHue(h),
                  radius: 24,
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: lampHues[h],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: h == chosen
                                ? AppColors.star
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: h == chosen
                            ? const PhosphorIcon(AppIcons.done,
                                size: 16, color: AppColors.ink)
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              ]),
            ),
          ]),
        ),
      );
}
