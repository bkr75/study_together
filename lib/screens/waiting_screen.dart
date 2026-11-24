import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/preset.dart';
import '../services/pairing_service.dart';
import 'session_screen.dart';

class WaitingScreen extends StatefulWidget {
  final Preset preset;
  const WaitingScreen({super.key, required this.preset});

  @override
  State<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends State<WaitingScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  StreamSubscription<String?>? _sub;
  String? _error;
  bool _opened = false; // guard against navigating twice

  @override
  void initState() {
    super.initState();
    // Listen first, so a very fast match is never missed.
    _sub = watchMatch(_uid).listen(_onMatch,
        onError: (Object e) => setState(() => _error = e.toString()));
    findPartner(widget.preset, _uid)
        .catchError((Object e) => setState(() => _error = e.toString()));
  }

  Future<void> _onMatch(String? sessionId) async {
    if (sessionId == null || _opened) return;
    _opened = true;
    await clearMatch(widget.preset, _uid);
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => SessionScreen(sessionId: sessionId)));
  }

  Future<void> _cancel() async {
    try {
      await cancelWaiting(widget.preset, _uid);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Back button = Cancel, so we never leave a slot behind.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _cancel(),
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('Looking for a partner...'),
              Text('Preset: ${widget.preset.id} (${widget.preset.label})'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _cancel, child: const Text('Cancel')),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
