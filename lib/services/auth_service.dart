import 'package:firebase_auth/firebase_auth.dart';

/// Signs in anonymously and returns the uid.
Future<String> signInAnonymously() async {
  final cred = await FirebaseAuth.instance.signInAnonymously();
  return cred.user!.uid;
}
