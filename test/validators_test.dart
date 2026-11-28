import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/validators.dart';

void main() {
  group('validateEmail', () {
    test('V1: valid email (spaces trimmed) -> null', () {
      expect(validateEmail('student@uni.ac.uk'), isNull);
      expect(validateEmail('  student@uni.ac.uk  '), isNull);
    });
    test('V2: empty or null -> error', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail(null), isNotNull);
    });
    test('V3: missing @, domain or dot -> error', () {
      for (final bad in ['student', 'student@', '@uni.ac.uk', 'a@b', 'a b@c.d']) {
        expect(validateEmail(bad), isNotNull, reason: bad);
      }
    });
    test('V12: TLD shorter than 2 letters or not letters -> error', () {
      for (final bad in ['a@b.c', 'a@uni.c1', 'a@uni.123']) {
        expect(validateEmail(bad), isNotNull, reason: bad);
      }
    });
    test('V13: empty domain label or space inside -> error', () {
      for (final bad in ['a@.com', 'a@uni..com', 'a@uni.com.', 'a@un i.com']) {
        expect(validateEmail(bad), isNotNull, reason: bad);
      }
    });
    test('V14: subdomains, dots and + in the local part -> null', () {
      for (final ok in ['first.last@mail.uni.edu.my', 'a+fyp@gmail.com', 'x@b.co']) {
        expect(validateEmail(ok), isNull, reason: ok);
      }
    });
  });

  group('validatePassword', () {
    test('V4: 7 characters -> error, 8 -> null', () {
      expect(validatePassword('1234567'), isNotNull);
      expect(validatePassword('12345678'), isNull);
    });
    test('V5: empty or null -> error', () {
      expect(validatePassword(''), isNotNull);
      expect(validatePassword(null), isNotNull);
    });
  });

  group('validatePasswordAgain', () {
    test('V15: same password typed twice -> null', () {
      expect(validatePasswordAgain('studyhard1', 'studyhard1'), isNull);
    });
    test('V16: one character different (or different case) -> mismatch', () {
      expect(validatePasswordAgain('studyhard2', 'studyhard1'),
          'Passwords do not match');
      expect(validatePasswordAgain('StudyHard1', 'studyhard1'),
          'Passwords do not match');
    });
    test('V17: empty or null -> asks to type it again', () {
      expect(validatePasswordAgain('', 'studyhard1'), 'Type your password again');
      expect(validatePasswordAgain(null, 'studyhard1'), 'Type your password again');
    });
  });

  group('validateDisplayName', () {
    test('V6: 2 and 20 characters -> null (boundaries)', () {
      expect(validateDisplayName('Al'), isNull);
      expect(validateDisplayName('a' * 20), isNull);
    });
    test('V7: 1 and 21 characters -> error', () {
      expect(validateDisplayName('A'), isNotNull);
      expect(validateDisplayName('a' * 21), isNotNull);
    });
    test('V8: length is counted after trimming spaces', () {
      expect(validateDisplayName('  A  '), isNotNull);
      expect(validateDisplayName('  Sam  '), isNull);
      expect(validateDisplayName(null), isNotNull);
    });
  });

  group('authErrorMessage', () {
    const generic = 'Something went wrong. Please try again.';
    test('V9: every listed code has its own (non-generic) message', () {
      for (final code in [
        'email-already-in-use',
        'credential-already-in-use',
        'weak-password',
        'requires-recent-login',
        'wrong-password',
        'invalid-credential',
        'user-not-found',
        'network-request-failed',
        'too-many-requests',
      ]) {
        expect(authErrorMessage(code), isNot(generic), reason: code);
      }
    });
    test('V10: wrong password and unknown user give the same message', () {
      // Same text on purpose: it must not reveal whether an email has an account.
      expect(authErrorMessage('user-not-found'),
          authErrorMessage('wrong-password'));
      expect(authErrorMessage('invalid-credential'),
          authErrorMessage('wrong-password'));
    });
    test('V11: unknown code -> generic message', () {
      expect(authErrorMessage('something-new'), generic);
    });
  });
}
