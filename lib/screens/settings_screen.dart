import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../services/auth_service.dart';
import '../services/motion_settings.dart';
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
      icon: PhosphorIconsDuotone.signOut,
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
                  icon: PhosphorIconsDuotone.chatCircle,
                  title: 'Allow quick messages',
                  trailing: Switch(
                    value: _quick ?? false,
                    onChanged: _quick == null ? null : _setQuick,
                  ),
                ),
              ]),
              gap,
              GroupedList(title: 'General', children: [
                // Local only. The phone's own "remove animations" setting is
                // honoured as well, even when this is off.
                ValueListenableBuilder<bool>(
                  valueListenable: reduceMotion,
                  builder: (context, on, _) => SettingsRow(
                    icon: PhosphorIconsDuotone.sparkle,
                    title: 'Reduce motion',
                    trailing: Switch(value: on, onChanged: setReduceMotion),
                  ),
                ),
              ]),
              gap,
              GroupedList(title: 'Account and privacy', children: [
                if (guest) ...[
                  SettingsRow(
                      icon: PhosphorIconsDuotone.user,
                      title: 'Create account',
                      onTap: () => _open(const CreateAccountScreen())),
                  SettingsRow(
                      icon: PhosphorIconsDuotone.signIn,
                      title: 'Sign in',
                      onTap: () => _open(const SignInScreen())),
                ] else ...[
                  SettingsRow(
                      icon: PhosphorIconsDuotone.pencilSimple,
                      title: 'Display name',
                      value: name.isEmpty ? 'Add' : name,
                      onTap: () => showEditNameSheet(context)),
                  // Read-only: changing the email needs email verification (out of scope).
                  SettingsRow(
                      icon: PhosphorIconsDuotone.envelopeSimple,
                      title: 'Email',
                      value: user?.email ?? ''),
                ],
                SettingsRow(
                    icon: PhosphorIconsDuotone.shieldCheck,
                    title: 'Privacy & data',
                    onTap: () => _open(const PrivacyScreen())),
                if (!guest)
                  SettingsRow(
                      icon: PhosphorIconsDuotone.signOut,
                      title: 'Sign out',
                      onTap: _signOut),
              ]),
              gap,
              const GroupedList(title: 'About', children: [
                SettingsRow(
                    icon: PhosphorIconsDuotone.info,
                    title: 'Study Together',
                    value: 'v1.0'),
                SettingsRow(
                    icon: PhosphorIconsDuotone.lamp,
                    title: 'Final Year Project prototype'),
                SettingsRow(
                    icon: PhosphorIconsDuotone.handHeart,
                    title: 'Supports UN SDG 4: Quality Education'),
              ]),
            ],
          ),
        );
      },
    );
  }
}
