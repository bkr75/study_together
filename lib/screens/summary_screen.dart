import 'package:flutter/material.dart';
import 'home_screen.dart';

/// Shown when all cycles are finished.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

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
