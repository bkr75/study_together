import 'package:firebase_auth/firebase_auth.dart';
import 'database_provider.dart';
import 'friends_service.dart';

FirebaseAuth get _auth => FirebaseAuth.instance;

/// Signs in anonymously and returns the uid.
Future<String> signInAnonymously() async {
  final cred = await _auth.signInAnonymously();
  return cred.user!.uid;
}

/// Upgrades the current guest to an email account. Linking keeps the same
/// uid, so the history and streak under users/{uid} stay without copying.
Future<void> createAccount(String email, String password,
    {String? displayName}) async {
  final user = _auth.currentUser!;
  await user.linkWithCredential(
      EmailAuthProvider.credential(email: email.trim(), password: password));
  if (displayName != null && displayName.trim().isNotEmpty) {
    await user.updateDisplayName(displayName.trim());
  }
  // Fresh token, so the database rules see the new email claim right away
  // (the names/{uid} rule only lets account users write a nickname).
  await user.getIdToken(true);
  // The confirmation email is sent by "Check your email" (DESIGN.md 27),
  // which shows the student if sending fails.
}

/// Our own wait between verification emails (Firebase also rate-limits).
const verificationCooldown = Duration(seconds: 60);
DateTime? _lastVerificationSent;

/// How long until another verification email may be sent (zero = now).
Duration get verificationWait {
  final last = _lastVerificationSent;
  if (last == null) return Duration.zero;
  final left = verificationCooldown - DateTime.now().difference(last);
  return left.isNegative ? Duration.zero : left;
}

Future<void> sendVerification() async {
  await _auth.currentUser!.sendEmailVerification();
  _lastVerificationSent = DateTime.now();
}

/// Fetches the latest account state (e.g. emailVerified after the student
/// clicked the link). userChanges() then fires, so Profile rebuilds.
Future<void> reloadUser() async {
  final user = _auth.currentUser;
  if (user == null || user.isAnonymous) return;
  try {
    await user.reload();
  } catch (_) {} // offline: keep the old value, the next reload fixes it
}

/// Signs in to an existing account. This replaces the current guest user.
Future<void> signIn(String email, String password) =>
    _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

Future<void> signOut() async {
  final uid = _auth.currentUser?.uid;
  // Friends see me as offline at once (after sign-out the rules refuse it).
  if (uid != null) await goOffline(uid).catchError((Object _) {});
  await _auth.signOut();
}

Future<void> sendReset(String email) =>
    _auth.sendPasswordResetEmail(email: email.trim());

/// Stored in Firebase Auth itself, so no extra database node is needed.
Future<void> updateDisplayName(String name) async {
  final user = _auth.currentUser!;
  await user.updateDisplayName(name.trim());
  await user.reload();
}

/// Deletes users/{uid} (history, settings) and then the account itself.
/// Past session records and reports are not deleted (the rules forbid it).
/// An email user must give the password: we re-authenticate FIRST, so
/// user.delete() cannot fail with requires-recent-login after the data is gone.
Future<void> deleteMyData({String? password}) async {
  final user = _auth.currentUser!;
  if (!user.isAnonymous) {
    if (password == null) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
    await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password));
    // Friends page data exists for accounts only (the rules need an email).
    await deleteSocialData(user.uid);
  }
  await database.ref('users/${user.uid}').remove();
  await user.delete();
}
