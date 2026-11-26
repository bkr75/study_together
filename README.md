# Study Together

A Flutter + Firebase mobile app that anonymously pairs two university students into a synchronized Pomodoro study session ("body doubling"). The two partners see only each other's status (Studying / On Break / Ended). There is no chat and no accounts. This is a Final Year Project (B.Sc. Computer Science).

## Features (what is built)
- Anonymous sign-in (no email or password).
- Choose a session length from presets: 25/5 x4, 50/10 x2, 15/3 x4 (and a 1/1 x2 test preset that appears in debug builds only), or a custom one (focus 5-120 min in steps of 5, break 1-30 min, 1-8 cycles).
- The partner's streak (a number of days, nothing else) is shown next to their status.
- Pairing queue: two users who pick the same preset are matched, using a Realtime Database transaction so nobody is matched twice. Cancel while waiting is supported, and stale or abandoned waiting slots are handled.
- Synchronized timer: both phones compute the same remaining time from the server start time.
- Real-time partner status, and a "Your partner left" message (also on disconnect).
- Optional quick messages (FR5): five fixed messages such as "Good luck!", no free text. Off by default; messages can be sent and shown only when both partners have switched "Quick messages" on. One message per 10 seconds.
- End session, and Report partner (reason from a fixed list; the report is saved and the session ends).
- Session history (completed / ended early) and a daily streak on the home screen.

## Try it online
The web version is live at **https://study-together-fyp.web.app** (Firebase Hosting). Open it on two devices (for example a phone and a laptop), choose the same preset (use 15/3 or longer) and pair. Keep the screen on and stay on the tab during a session.

## Tech stack
- Flutter 3.41.2 (stable), Dart 3.11.0. Targets: Android and Web (Chrome).
- Tested with Flutter 3.41.2 / Dart 3.11.0. Newer stable releases are allowed by `pubspec.yaml` (`sdk: <4.0.0`); the `compat-stable` workflow in `codemagic.yaml` builds on the latest stable to check this.
- Firebase: Authentication (Anonymous) and Realtime Database.
- State management: plain `StatefulWidget` + `StreamBuilder`.

## Folder structure
```
lib/
  main.dart               app start, Firebase init
  firebase_options.dart   generated Firebase config (committed)
  models/                 plain classes: presets, session, history entry, report, quick messages
  services/               Firebase access (auth, pairing, session, history, report)
                          and pure logic (timer, pairing decision, streak, history, quick messages)
  screens/                login, home, waiting, session, summary
test/                     unit tests for the pure logic
docs/                     report notes, test cases, UAT checklist
database.rules.json       Realtime Database security rules
```

## How to run
1. Install Flutter (version used: 3.41.2 stable) and run `flutter pub get`.
2. Run in Chrome: `flutter run -d chrome --web-port 5000`.
3. Or run on an Android emulator / phone: `flutter run` (pick the device).

### Testing pairing with two clients
Pairing needs two different anonymous users, so run two clients:
- **Two Chrome sessions:** open `http://localhost:5000` in a normal Chrome window and in an Incognito window (Incognito gives a separate anonymous user).
- **Or Chrome + Android emulator:** run the web version and `flutter run -d <emulator-id>` at the same time.

In both clients, sign in, choose the same preset and tap "Find a partner". For a quick check in a debug build use the 1/1 preset (4 minutes). In a release build use 15/3.

## Tests
```
flutter test
```
Currently **57 tests, all passing** (pairing 5, timer 10, streak 9, report validation 5, history decision 4, custom preset 9, quick messages 15). The test table for the report is in `docs/test_cases.md`.

## Build the Android APK
```
flutter build apk --release
```
The file is created at `build/app/outputs/flutter-apk/app-release.apk` (it is not committed to Git).

## Deploy the web version
```
flutter build web --release
firebase deploy --only hosting --project study-together-fyp
```

## Firebase setup notes
- Firebase project: `study-together-fyp`.
- Authentication: the **Anonymous** provider must be enabled.
- Realtime Database: created in **Singapore**, so the URL is not the default US one. It is set in `lib/services/database_provider.dart`.
- Security rules: `database.rules.json` (deployed with `firebase deploy --only database --project study-together-fyp`).
- `lib/firebase_options.dart` is committed on purpose, so the app runs straight after `flutter pub get`.
- **There is no `.env` file and no secret API key in this project.** The values in `firebase_options.dart` are public client identifiers; access is controlled by the security rules, not by hiding them.

## Known limitations
- The security rules cannot fully stop a malicious client: any signed-in user can overwrite or delete another user's waiting slot, or write another user's `matches` pointer; the creator of a session chooses its members and durations; the timer start (`startedAt`) is only checked to be a number; the reported uid is not checked against a real session; and there is no rate limiting. A production version would do the matching in a trusted backend (Cloud Functions). Details are in `docs/report_notes.md`.
- Custom durations only match a partner who chose exactly the same settings, so they can take longer to match than the standard presets.
- Quick messages (FR5): the rules cannot check that the partner has the feature on, and the 10-second limit is only in the app, so a modified client could send messages faster. Only the fixed list of codes is accepted by the database.
- No push notifications, accounts, profiles, free chat or leaderboards (out of scope).
- iOS has not been tested.

## Documentation
- `docs/report_notes.md`: how each feature works, files and APIs used (for the report).
- `docs/test_cases.md`: unit test table with real results.
- `docs/uat_checklist.md`: template for the User Acceptance Testing session.
