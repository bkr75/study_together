import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../services/history_service.dart';
import '../services/streak_logic.dart';
import 'waiting_screen.dart';

/// Clears the navigation stack and shows the home screen.
void goHome(BuildContext context) => Navigator.pushAndRemoveUntil(
    context, MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Preset _selected = presets.first;
  late final Stream<List<HistoryEntry>> _history =
      watchHistory(FirebaseAuth.instance.currentUser!.uid);

  String _two(int n) => n.toString().padLeft(2, '0');

  Widget _historySection(List<HistoryEntry> history) {
    final streak = streakFromHistory(history, DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Streak: $streak day${streak == 1 ? '' : 's'}',
              style: const TextStyle(fontSize: 22)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Recent sessions'),
        ),
        if (history.isEmpty)
          const Padding(
              padding: EdgeInsets.all(16), child: Text('No sessions yet')),
        for (final h in history.take(5))
          ListTile(
            dense: true,
            title: Text('${h.startedAt.year}-${_two(h.startedAt.month)}-'
                '${_two(h.startedAt.day)} ${_two(h.startedAt.hour)}:'
                '${_two(h.startedAt.minute)}  ·  ${h.presetId}'),
            trailing: Text(h.completed ? 'Completed' : 'Ended early'),
          ),
        const Divider(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a session')),
      body: Column(
        children: [
          Expanded(
            child: RadioGroup<Preset>(
              groupValue: _selected,
              onChanged: (p) => setState(() => _selected = p!),
              child: ListView(
                children: [
                  StreamBuilder<List<HistoryEntry>>(
                    stream: _history,
                    builder: (context, snap) =>
                        _historySection(snap.data ?? const []),
                  ),
                  for (final p in presets)
                    RadioListTile<Preset>(
                      value: p,
                      title: Text(p.id),
                      subtitle: Text(p.label),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => WaitingScreen(preset: _selected)),
              ),
              child: const Text('Find a partner'),
            ),
          ),
        ],
      ),
    );
  }
}
