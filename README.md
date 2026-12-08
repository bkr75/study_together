# Study Together

A Flutter + Firebase mobile app that anonymously pairs two university students into a synchronized Pomodoro study session ("body doubling"). The two partners see each other's lamp and status (Studying / On Break / Away / Ended), never a chat. This is a Final Year Project (B.Sc. Computer Science).

## Features (what is built)
- **Guest first:** start straight away as an anonymous guest. An optional email account keeps history and streak across devices (same uid, nothing is copied). Creating one asks for the password twice and the email must be confirmed by a link before the account can be used. Sign in / out, password reset, nickname, delete my data.
- **Session lengths:** 25/5 x4, 50/10 x2, 15/3 x4 (plus a 1/1 x2 test preset in debug builds only), or a custom one (focus 5-120 min in steps of 5, break 1-30 min, 1-8 cycles).
- **Pairing queue:** two users who pick the same length are matched with a Realtime Database transaction, so nobody is matched twice. Cancel while waiting; stale or abandoned waiting slots are handled.
- **Synchronized timer:** both phones compute the same remaining time from the server start time; nothing counts down in the database.
- **The room:** each student is a desk lamp. The partner's lamp, status and streak are shown live; "Your partner's lamp went out" on leave or disconnect.
- **Shared flame:** leaving the app for more than 10 s during focus makes your lamp flicker on the partner's phone; a session where nobody left gives both a twin star.
- **During breaks:** Breathe together (a breathing guide in step on both phones). In the session room's window both partners see the same weather and the same shooting stars.
- **Quick messages (FR5):** five fixed messages, no free text; off by default and shown only when both partners switch them on.
- **Working on / check-in / thanks:** say what you will study, how it went, and thank your partner, all from fixed lists.
- **End session and Report partner** (reason from a fixed list; the report is saved and the session ends).
- **Journey and Profile:** history, Day / Week / Month focus statistics, live streak with rest nights, things that appear in your room as the streak grows, badges, night sky of stars.
- **Lamps lit now:** Home shows how many students are in a session right now (a number only).
- **Friends page (accounts with a nickname):** a 4th tab with **Friends** (your friend code, add a friend by code, requests, friends with their status and streak) and **Everyone** (only students who switch on "Show me in Everyone", off by default). Tap a student to see their public numbers and a 7-day chart, never their email or session list. **Invite a friend to study:** they get a banner in the app; accepting opens the same synchronized session on both phones.
- **Buddy streak:** "3 days together" with a friend, counted from your own history.
- **Smart matching:** choose what you are working on (e.g. Code) and you are first matched with someone doing the same; after 30 s the search widens to everyone on that session length.
- **Focus insights:** Journey tells you your best time of day, which session lengths you finish, your strongest day, this week against the last, and a tip.
- **Study again:** after a full session, the Summary offers a friend request to your partner (both need a nickname). It uses the normal friend request, so there is no extra rule.
- **Weekly pact:** on a friend's profile set a goal of 1-7 sessions together this week; each phone counts the progress from its own history.
- **Study hall:** three students study in one session (a "Hall" button next to "Light your lamp"); it starts when three students wait on the same length. Leaving does not end it for the others.
- **Share your night:** after a completed session, share a picture card (your numbers only, never the partner).
- **Accessibility:** Reduce motion switch (and the phone's own setting), screen-reader labels, contrast-tested colours.

## Try it online
A web version is hosted at **https://study-together-fyp.web.app** (Firebase Hosting). It may be older than this repository; build and deploy it again as shown below to update it.

## Tech stack
- Flutter 3.41.2 (stable), Dart 3.11.0. Targets: Android (main) and Web (Chrome); iOS builds unsigned on Codemagic.
- Firebase: Authentication (Anonymous + Email/Password) and Realtime Database (Singapore).
- State management: plain `StatefulWidget` + `StreamBuilder`.
- Packages: `firebase_core`, `firebase_auth`, `firebase_database`, `shared_preferences` (local settings), `phosphoricons_flutter` (icons), `liquid_glass_renderer` + `motor` (glass tab bar and its springs), `share_plus` (share card). Dev only: `flutter_launcher_icons`, `flutter_native_splash`.

## Folder structure
```
lib/
  main.dart               app start, Firebase init, first screen
  firebase_options.dart   generated Firebase config (committed)
  models/                 plain classes: presets, session, history entry, report, quick messages
  services/               Firebase access (auth, pairing, session, history, report, lit,
                          friends, hall)
                          and pure logic (*_logic.dart: timer, pairing decision, streak,
                          badges, breath, weather, friends, insights, ...) that the
                          tests cover
  screens/                intro, welcome, sign in / create account / check your email,
                          tabs (home, journey, friends, profile), student profile,
                          invite wait, waiting, session, summary,
                          settings, privacy, study hall (wait, session, summary)
  widgets/                lamp, desk scene, glass tab bar, share card and small parts
  theme/                  colours, text styles, icons
test/                     unit and widget tests
docs/                     report notes, test cases, UAT checklist, handoff
database.rules.json       Realtime Database security rules
```

## How to run
1. Install Flutter (version used: 3.41.2 stable) and run `flutter pub get`.
2. Run in Chrome: `flutter run -d chrome --web-port 5000`.
3. Or on an Android emulator / phone: `flutter run` (pick the device).

### Testing pairing with two clients
Pairing needs two different users, so run two clients:
- **Two Chrome sessions:** open `http://localhost:5000` in a normal window and in an Incognito window (Incognito is a separate guest).
- **Or Chrome + Android emulator:** run the web version and `flutter run -d <emulator-id>` at the same time.

On both, continue as a guest, choose the same length and tap "Light your lamp". For a quick check in a debug build use 1/1 (4 minutes); in a release build use 15/3.

## Tests
```
flutter test
```
Currently **348 tests, all passing** (`flutter analyze`: no issues). The test table for the report is in `docs/test_cases.md`.

### Security rules and two-account tests on the local emulators
The Friends features need confirmed email accounts, so they were tested on the Firebase emulators on this computer (Java and the Firebase CLI are needed); the real database is never touched.
- Rules check (88 allowed / refused cases): `firebase emulators:exec --only database --project demo-study "node tool/rules_check.mjs"`
- App on the emulators: start `firebase emulators:start --only auth,database --project study-together-fyp`, then run the app with `--dart-define=EMULATORS=true` (for example `flutter run -d chrome --dart-define=EMULATORS=true`). Accounts made in the Auth emulator can be confirmed from its REST API, so no real email is needed.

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
- Authentication: the **Anonymous** and **Email/Password** providers must be enabled.
- Realtime Database: created in **Singapore**, so the URL is not the default US one. It is set in `lib/services/database_provider.dart`.
- Security rules: `database.rules.json` (deployed with `firebase deploy --only database --project study-together-fyp`).
- `lib/firebase_options.dart` is committed on purpose, so the app runs straight after `flutter pub get`.
- **There is no `.env` file and no secret API key in this project.** The values in `firebase_options.dart` are public client identifiers; access is controlled by the security rules, not by hiding them.

## Known limitations
- The security rules cannot fully stop a malicious client: any signed-in user can overwrite or delete another user's waiting slot, or write another user's `matches` pointer; the creator of a session chooses its members and durations; the timer start (`startedAt`) is only checked to be a number; the reported uid is not checked against a real session; and there is no rate limiting. A production version would do the matching in a trusted backend (Cloud Functions). Details are in `docs/report_notes.md`.
- Email confirmation is checked in the app, not in the database rules. Firebase creates the account before it can email the link, so an unconfirmed address exists until it is confirmed or deleted ("Wrong email? Start again" deletes it).
- Custom durations only match a partner who chose exactly the same settings, so they can take longer to match.
- Quick messages: the rules cannot check that the partner has the feature on, and the 10-second limit is only in the app.
- No push notifications (a friend sees an invite only while the app is open on one of the tabs), no free chat (also not between friends), no leaderboards. The Everyone list loads every listed student at once: fine for a class, it would need paging at a larger scale.
- Smart matching: two students doing the same work who start more than 30 s apart meet only when the second one widens the search (at most 30 s later).
- iOS builds on Codemagic but has not been tested on an iPhone.

## Documentation
- `docs/report_notes.md`: how each feature works, files and APIs used (for the report).
- `docs/test_cases.md`: unit test table with real results.
- `docs/uat_checklist.md`: the developer's list of 124 checks.
- `docs/uat_plan.md`: the User Acceptance Testing plan (with `uat_tester_sheet.md`, `uat_google_form.gs`, `uat_invitation_draft.md`, `uat_results_template.md`).
- `docs/report_support.md`: where the evidence for each report chapter is (index only). Also `docs/uml_facts.md`, `docs/use_case_specifications.md`, `docs/code_excerpts.md`.
- `DESIGN.md`: the visual identity and every screen's design decisions.
