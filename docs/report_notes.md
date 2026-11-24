# Report notes

## Project skeleton, sign-in and home screen (supports FR1 and FR2)
- **Files:** `lib/main.dart`, `lib/models/preset.dart`, `lib/services/auth_service.dart` (`signInAnonymously`), `lib/screens/login_screen.dart`, `lib/screens/home_screen.dart`.
- **How it works:** The app starts in `main.dart`, which sets up Firebase and shows the login screen. Tapping "Start Studying" calls `signInAnonymously()`, which gives the user a random anonymous uid with no account needed. On success the app moves to the home screen. The home screen lists the study presets (25/5, 50/10, 15/3) defined in `preset.dart`; the user picks one and taps "Find a partner". Each preset's id (e.g. "25-5") will later be the queue key that decides who is paired with whom.
- **APIs used:** Firebase Authentication anonymous sign-in; Flutter `Navigator.pushReplacement`.
- **Screenshots:** the login screen and the home screen with a preset selected.

## Pairing queue (supports FR2 / FR3: matching two users on the same preset)
- **Files:** `lib/services/database_provider.dart` (`database`), `lib/services/pairing_logic.dart` (`decide`, `PairingAction`), `lib/services/pairing_service.dart` (`findPartner`, `watchMatch`, `cancelWaiting`, `clearMatch`), `lib/screens/waiting_screen.dart`, `lib/screens/session_screen.dart` (placeholder).
- **How it works:** Each preset has exactly one waiting slot in the database (`queue/25-5/waiting`). When a user taps "Find a partner", `findPartner` runs a Firebase transaction on that slot. A transaction is a "read, decide, write" step that Firebase repeats if two users act at the same moment, so the slot can never be taken twice. The pure function `decide` looks at the slot: if it is empty the user writes their own uid into it and waits; if it holds someone else's fresh entry the user empties the slot and creates the session; if the entry is older than 2 minutes it is treated as abandoned and overwritten. After a successful match one database update writes the session and a `matches/{uid}` pointer for both users, and each phone, listening to its own pointer, opens the session screen.
- **APIs used:** Realtime Database `runTransaction`, `ServerValue.timestamp`, `onDisconnect().remove()` (frees the slot if the waiting user closes the app), and a multi-path `update` for the atomic session creation.
- **Screenshots:** the waiting screen, and the "Matched!" screen on both browser windows.
- **Tests:** see `docs/test_cases.md` (P1-P5). The transaction code itself is checked manually with two clients, not by unit tests.

## Session screen: synchronized timer, partner status, ending (supports FR3 timer, FR4 status, FR6 end/partner-left)
- **Files:** `lib/services/timer_logic.dart` (`currentPhase`, `remainingInPhase`, `currentCycle`), `lib/models/session_model.dart` (`SessionModel.fromMap`), `lib/services/session_service.dart` (`watchSession`, `serverOffset`, `markPresence`, `setMyState`, `endSession`), `lib/screens/session_screen.dart`, `lib/screens/summary_screen.dart`.
- **How it works:** The database stores only when the session started (`startedAt`, set by the server) and the durations. Each phone reads the difference between its own clock and the server clock (`.info/serverTimeOffset`), works out how long the session has been running, and passes that to the pure functions in `timer_logic.dart`, which say whether it is focus or break and how much time is left. Because both phones use the same start time and the corrected clock, they show the same countdown without any countdown ever being written to the database. A one-second `Timer.periodic` only redraws the screen. A phone writes its own state ("studying" or "break") only when the phase changes, and the partner's screen shows it as words. If a phone closes unexpectedly, `onDisconnect().set("ended")` marks that user as ended, and the other phone shows "Your partner left". When all cycles are over, both phones go to the "Session complete" screen. Nothing is written to the database at that point; saving history comes later.
- **APIs used:** `.info/serverTimeOffset`, `onDisconnect().set`, multi-path `update`, Dart `Timer.periodic`, `StreamSubscription`.
- **Screenshots:** session screen in focus and in break (both windows side by side), "Your partner left" dialog, "Session complete" screen.
- **Tests:** `docs/test_cases.md` (T1-T10). The screen and sync are tested manually with two clients.

## Finishing a session, history + streak, report partner (supports FR6 end session, FR7 history/streak, FR8 report)
- **Files:** `lib/services/history_service.dart` (`watchHistory`, `saveHistory`), `lib/models/history_entry.dart`, `lib/services/streak_logic.dart` (`currentStreak`, `streakFromHistory`), `lib/models/report_model.dart` (`validateReport`, `reportReasons`), `lib/services/report_service.dart` (`submitReport`), `lib/services/session_service.dart` (`markCompleted`), `lib/screens/session_screen.dart`, `lib/screens/home_screen.dart`.
- **How it works:** When the timer reaches "finished", each phone saves its own history entry (`completed: true`) and sets the session status to "completed". It never marks anyone as "ended", so the partner does not see "Your partner left". If a user taps End session or Report partner instead, the entry is saved with `completed: false`. The entry is saved with `set()` on a fixed path (`users/{uid}/history/{sessionId}`), so repeating the save, from a rebuild, a reload or the partner's phone, overwrites the same entry and never creates a duplicate. The home screen reads the history, lists the last five sessions, and counts the streak: the number of consecutive calendar days, ending today or yesterday, that each have at least one completed session. Reporting asks for a reason from a fixed list, checks it with `validateReport`, writes `reports/{id}`, and then ends the session exactly as End session does.
- **APIs used:** `set()` on a fixed path for idempotent writes, Realtime Database `onValue` stream, `ServerValue.timestamp`, Dart `Set` to count duplicate days once.
- **Data model changes (requested by the student):** history entries also store `breakMin` and `cycles`; session status can also be "completed".
- **Screenshots:** home screen with streak and recent sessions, the report-reason dialog, the Firebase console showing `users/{uid}/history` and `reports/`.
- **Tests:** `docs/test_cases.md` (S1-S9, R1-R5). The save-on-finish behaviour is tested manually with two clients.

### Addition: history for the user who stays when the partner leaves (FR6 / FR7)
- **Files:** `lib/services/history_logic.dart` (`shouldSaveEndedEarly`), `lib/screens/session_screen.dart` (`_check`), tests in `test/history_logic_test.dart` (H1-H4).
- **How it works:** Before, only the person who tapped End session got an "ended early" entry; the person who stayed just saw "Your partner left". Now, when the session status is "ended" or the partner's state is "ended", the remaining user's phone first saves `users/{myUid}/history/{sessionId}` with `completed: false` (using the same `saveHistory`), then shows the dialog. The pure function `shouldSaveEndedEarly` makes that decision and returns false for status "completed", so a normal finish is never overwritten and never shows the dialog. Because the save uses `set()` on a fixed path, a rebuild or reload just rewrites the same entry. No data model or security rule changed.
- **Screenshots:** the "Your partner left" dialog, then Recent sessions on the home screen showing "Ended early", and the Firebase console at `users/{uid}/history`.

## Realtime Database security rules (supports the security requirement, section 8)
- **Files:** `database.rules.json` (the rules), `firebase.json` (new `database` entry pointing at the rules file; the FlutterFire section was left unchanged). Deployed with `firebase deploy --only database --project study-together-fyp`.
- **How it works:** Anything not mentioned in the rules is denied, so every path the app uses has an explicit rule, and every rule requires a signed-in (anonymous) user. In plain English:
  - **users/{uid}:** only that user can read or write it. This is where history lives.
  - **queue/{preset}/waiting:** any signed-in user can read and write it (needed so the second user can take the slot). A value may only be written if it has `uid` and `joinedAt` and the `uid` is the writer's own. Emptying the slot is always allowed.
  - **matches/{uid}:** only that user can read their own pointer. Any signed-in user can write it, because the user who makes the match must write the other user's pointer too. The value must be a string.
  - **sessions/{id}:** only its two members can read it. It can be created only by someone who is listed as a member in the new data, and only if it does not exist yet. After that, the creation permission is gone, so changes go through the narrower rules: a member may change `status` (only to active, ended or completed) and `endedBy` (only to their own uid), and each user may change only their own `states/{uid}` (only studying, break or ended).
  - **reports/{id}:** can be created once and never changed; the report must carry the writer's own uid as `reporterUid` and a non-empty text reason. Nobody can read reports from the app (only the console).
- **Why the matching still works:** the pairing writes the session and both `matches` pointers in one multi-path update. Firebase checks each written path separately: the session path passes because the creator is a member, and both pointer paths pass because any signed-in user may write `matches`.
- **Known limitations (be honest in the report):**
  - Any signed-in user can delete or overwrite someone else's waiting slot (only the uid inside a new value is checked), so a malicious user could disturb pairing.
  - Anyone can write another user's `matches` pointer. They cannot read the session it points to unless they are a member, but they could confuse or spam that user.
  - Because the creator writes the whole new session, nothing stops a malicious client from adding a stranger as the second member, or from choosing the durations.
  - The reporter uid is checked, but the reported uid and session id are not checked against a real session.
  - `startedAt`, the timer start, is only checked to be a number: a client can write a fake one on creation. The rules cannot check that it is the true server time.
  - History entries are not format-checked, because only the owner can write them.
  - There is no rate limiting, so a user could create many reports.
  - These limits are acceptable for an anonymous, MVP-level study app; a production version would move matching into a trusted backend (Cloud Functions).
- **Screenshots:** the Rules tab in the Firebase console showing the published rules.

## Release build and UAT readiness (supports section 9 UAT and section 12 submission)
- **Files:** `android/app/src/main/AndroidManifest.xml`, `README.md`, `docs/uat_checklist.md`.
- **What was done:** Flutter adds the `INTERNET` permission only to the debug and profile manifests, so a release APK would not reach Firebase. `<uses-permission android:name="android.permission.INTERNET"/>` was missing from the main manifest and was added; the merged release manifest now contains it. `flutter build apk --release` succeeded and produced `build/app/outputs/flutter-apk/app-release.apk` (not committed). The README tells the supervisor how to run, test and build the app, and states that there is no `.env` or secret key. `docs/uat_checklist.md` is an empty template (details table, task list with Pass/Fail, feedback form incl. a question on the optional quick messages) to be filled in by real testers.
- **Note for the release build:** the 1/1 test preset is debug-only, so on the release APK use the 15/3 preset.
- **Screenshots:** the release APK installed on a phone/emulator, and a completed UAT sheet (after real testing).

## Web deployment (Firebase Hosting) (supports section 9 UAT: testers need an easy link)
- **Files:** `firebase.json` (new `hosting` section: public folder `build/web`, every path rewritten to `/index.html` because Flutter web is a single-page app, ignores `firebase.json`, dot files and `node_modules`).
- **How it works:** `flutter build web --release` compiles the app to static files in `build/web`; `firebase deploy --only hosting` uploads them. The page is then served at https://study-together-fyp.web.app. The app code, data model and security rules are unchanged, and the page talks to the same Realtime Database.
- **Limitations:** a mobile browser may pause a background tab or a locked screen, so the timer UI stops refreshing and the app may be seen by the partner as "left" (the `onDisconnect` handler fires when the connection drops). Testers are told to keep the screen on and stay on the tab. The 1/1 test preset is hidden in release builds. Safari and older browsers were not tested by me.
- **Screenshots:** the live site on a phone and a laptop side by side, and the Hosting page in the Firebase console.
