import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'home_screen.dart';

/// Shown when all cycles are finished.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !user.isAnonymous) return;
    // Guests only, after their FIRST completed session. The new history entry
    // may not be written yet, so "at most one completed" counts as first.
    // shortcut: a guest whose 2nd session is saved late may also see it once;
    // store a "sheet shown" flag if that ever matters.
    watchHistory(user.uid).first.then((h) {
      if (mounted && h.where((e) => e.completed).length <= 1) _showSaveSheet();
    }, onError: (Object e) => debugPrint('history not read: $e'));
  }

  /// Figma frame 35 "Save your progress" sheet. "Not now" just closes it.
  void _showSaveSheet() => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        backgroundColor: AppColors.cream,
        builder: (sheet) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: IconTile.circle(Icons.cloud_outlined,
                    background: AppColors.honeySoft, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              const Text('Keep your streak safe',
                  textAlign: TextAlign.center, style: AppText.h2),
              const SizedBox(height: 8),
              Text(
                  'Create a free account so your history and streak stay with '
                  'you, even if you switch phones.',
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall.copyWith(color: AppColors.muted)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheet);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CreateAccountScreen()));
                },
                child: const Text('Create account'),
              ),
              TextButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: const Text('Not now')),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Session complete', style: TextStyle(fontSize: 28)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => goHome(context),
              child: const Text('Back to home'),
            ),
          ],
        ),
      ),
    );
  }
}
