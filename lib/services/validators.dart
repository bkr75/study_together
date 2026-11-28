// Pure checks for the account forms (no Firebase, so they are unit tested).
// Each validator returns an error message, or null when the value is fine,
// which is the shape TextFormField.validator expects.

// local@label.label...tld: no spaces, no empty domain labels (so no ".."),
// and the last label (TLD) is at least 2 letters.
final _emailPattern =
    RegExp(r'^[^@\s]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address';
  return null;
}

String? validatePassword(String? value) =>
    (value ?? '').length < 8 ? 'Use at least 8 characters' : null;

/// The second password box must repeat the first one exactly, so a typo in
/// a hidden password is caught before the account is made.
String? validatePasswordAgain(String? value, String password) {
  if ((value ?? '').isEmpty) return 'Type your password again';
  return value == password ? null : 'Passwords do not match';
}

/// Same limits as the database rule for sessions/{id}/names/{uid} (2..20).
String? validateDisplayName(String? value) {
  final name = value?.trim() ?? '';
  if (name.length < 2 || name.length > 20) return 'Use 2 to 20 characters';
  return null;
}

/// Turns a FirebaseAuthException code into a message a student understands.
String authErrorMessage(String code) {
  switch (code) {
    case 'email-already-in-use':
    case 'credential-already-in-use':
      return 'This email already has an account. Sign in instead.';
    case 'weak-password':
      return 'This password is too weak. Use at least 8 characters.';
    case 'requires-recent-login':
      return 'For your security, enter your password again.';
    // Newer Firebase projects report all three as invalid-credential.
    case 'wrong-password':
    case 'invalid-credential':
    case 'user-not-found':
      return 'Email or password is incorrect.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a few minutes and try again.';
    case 'network-request-failed':
      return 'No internet connection. Try again.';
    default:
      return 'Something went wrong. Please try again.';
  }
}
