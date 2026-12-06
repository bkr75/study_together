# Study Together — FYP Project Guide (read this first)

> **New chat? Read `docs/HANDOFF.md` first.** It has the current state, what was built in Phase 10 ("Room light", DESIGN.md 12-19), what is not built and why, what is still unverified, the remaining tasks before 16 Dec 2026, and how the student likes to work (Arabic replies, ask before push/deploy).

## 1. What this project is
A Flutter + Firebase mobile app that **anonymously pairs two university students into a synchronized Pomodoro study session** (body doubling). Partners see only each other's **status** (Studying / On Break / Ended). There is **no free-text chat**. An optional, user-controlled **preset quick-message** feature (FR5) exists as a low-priority extra.

This is a **Final Year Project (Part 2: implementation)** for a B.Sc. Computer Science degree. It will be marked on the product AND on a report/viva, so:
- Code must be simple, readable, commented, and **fully explainable by the student** (he will be questioned on it).
- Every main feature must be **testable** and **documented for the report** (see sections 9 and 10).

**Hard deadline: submission 16 December 2026.** Feature freeze: 8 December 2026 (moved from 6 Dec for the Friends page, Phase 11). Do not add scope.

## 2. Stack
- Flutter (stable, Dart) — targets: **Android (primary), Web/Chrome (for quick two-client testing)**, iOS only if it works for free.
- Firebase: **Authentication (Anonymous)** and **Realtime Database**.
- State management: keep it simple — `StatefulWidget` + `StreamBuilder` (or `provider` if truly needed). No heavy architecture.
- Firebase is already configured: `lib/firebase_options.dart` exists (project `study-together-fyp`). **Never delete or regenerate it, and keep it committed.**
- Realtime Database region is **Singapore**, so the database URL is NOT the default US one. Always create the instance with the explicit `databaseURL` from the Firebase console (ask the student for it if it is missing):
  `FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: '<URL>')`

## 3. MVP scope (the only things we build)
| Priority | Feature | Notes |
|---|---|---|
| P1 | Anonymous sign-in | Already working on the login screen |
| P1 | Duration presets + start matching | e.g. 25/5, 50/10, plus one custom option |
| P1 | Pairing queue | Two users with the same preset get matched. No user is ever matched twice |
| P1 | Real-time partner status | Studying / Break / Ended |
| P1 | Synchronized timer | Both phones show the same remaining time |
| P1 | End session + partner-left handling | Also handles disconnects |
| P1 | Report partner | Writes a report record; ends the session |
| P2 | Session history + streak | Stored per user |
| P3 | Preset quick messages (FR5) | Built. Fixed list, no free text, opt-in by BOTH users (off by default) |
| P3 | Optional email account (guest-first) | Guest by default; upgrade = `linkWithCredential` (same uid, history kept); sign in/out, password reset, nickname, delete my data. Partner sees only nickname or "Anonymous student" |
| P3 | Email verification (required) | Changed by the student on 28 Nov 2026 (was non-blocking). Link mail sent after `createAccount`; an email account is usable only once confirmed: "Check your email" (`verify_email_screen.dart`) after Create account, after Sign in and on start-up, with resend (60 s cooldown) and sign out. Create account asks for the password twice. Guests are not affected; rules unchanged |

| P2 | Friends page (Phase 11) | Added on 4 Dec 2026 at the supervisor's request ("the app is too simple"); she approved the student's idea. 4th tab: Friends (friend code, requests, friends list) and Everyone (opt-in list); student profile with public numbers and last 7 days; invite a friend to study (in-app banner, no push). Accounts with a nickname only. Feature freeze moved to 8 Dec 2026. Changes IR 1.5.2 / 1.5.4: write it in the report as a supervisor-approved change |
| P2 | Buddy streak, smart matching, focus insights (Phase 11.1-11.3) | Asked by the student on 4 Dec 2026 (supervisor: "more unique features, higher mark"). 11.1 days in a row with the same friend (history stores the partner uid). 11.2 same "Working on" matched first, everyone after 30 s (queue key `{presetId}_{intent}`). 11.3 Journey card of insights from my own history (best time, finish rate per length, best day, week trend, tip). Pure logic in friends_logic / pairing_logic / insights_logic |
| P2 | Study again, weekly pact, study hall (Phase 12) | Asked by the student on 6 Dec 2026 ("do all three") after the supervisor wanted stronger features. 12.1 after a full session the Summary offers a friend request to a partner with a nickname (existing rules). 12.2 weekly goal of 1-7 sessions together with a friend, progress counted from each phone's own history (`pacts/{uidA_uidB}`). 12.3 study hall: three students in one session (`hall/{presetId}` queue, `sessions/{id}/hall: true`), own screens, the two-person session is unchanged. Pure logic in friends_logic / pact_logic / hall_logic |

**Visual identity:** changed on 26 Nov 2026 (approved by the student) from the Figma Design System (Nunito, cream/coral) to the "Two Lamps" identity in `DESIGN.md` (ink/paper colours, Fraunces + DM Sans, Phosphor duotone icons). `DESIGN.md` overrides the Figma colours/fonts; read it before touching any screen.

**Out of scope (do not build):** Google/social sign-in, public profiles beyond the opt-in Friends page summary, free chat (also between friends), push notifications, leaderboards, payments, admin panel.

## 4. Folder structure
```
lib/
  main.dart                 # init Firebase, run app
  firebase_options.dart     # generated, do not touch
  models/                   # plain Dart classes (SessionModel, Preset, ReportModel)
  services/
    auth_service.dart       # anonymous sign-in
    pairing_service.dart    # queue + transaction matching
    session_service.dart    # session stream, status updates, end/report
    timer_logic.dart        # PURE functions, no Firebase (easy to unit test)
  screens/
    login_screen.dart
    home_screen.dart        # choose preset, "Find a partner"
    waiting_screen.dart     # searching, cancel button
    session_screen.dart     # timer + partner status + end/report
    summary_screen.dart     # session finished, history
  theme/app_theme.dart      # colours + Nunito text styles from the Figma Design System
  widgets/                  # small reusable widgets
test/                       # unit tests (mirror lib/ names)
docs/
  report_notes.md           # running log for the report (see section 10)
```

## 5. Firebase data model (Realtime Database)
```
queue/{presetId}/waiting            -> { uid, joinedAt }      // ONE waiting slot per preset, or null
queue/{presetId}_{intent}/waiting   -> same, smart matching (Phase 11.2): students with the same "Working on" wait
                                    //   here first; after 30 s they move to queue/{presetId}. No rules change
matches/{uid}                       -> sessionId              // written when a match is made; waiting user listens here
sessions/{sessionId}
    members/{uidA}: true
    members/{uidB}: true
    focusMin: 25
    breakMin: 5
    cycles: 4
    startedAt: <server timestamp>   // set once, when the session is created
    status: "active" | "ended" | "completed"
    endedBy: uid | null
    states/{uid}: "studying" | "break" | "away" | "ended"   // away = left the app during focus (DESIGN.md 17)
    awaySince/{uid}: <server ms>    // shared flame: when I left the app; owner writes; never in the future
    awayCount/{uid}: 0..1000        // shared flame: absences > 10 s; owner writes; all 0 = twin star
    streaks/{uid}: 0..3650          // integer; each member writes only their own (FR2: partner's streak)
    names/{uid}: string 2..20       // nickname; written only by the owner, account users only (guests: none)
    quickEnabled/{uid}: bool        // FR5: opt-in toggle, OFF by default; written only by the owner
    quick/{uid}: { code, ts }       // FR5: ONLY the latest message of that user (overwritten, no history).
                                    //   code: good_luck | nice_work | stay_focused | break_time | thanks
                                    //   ts: server timestamp. Written only by the owner; session members read.
    intents/{uid}:  revise | practice | write | read | code | other     // owner writes once
    outcomes/{uid}: finished | progress | not_today                     // owner writes once, at the end
    kudos/{uid}:    steady | thanks | great                             // kudos I send; owner writes once; session members read
                                    //   (approved 26 Nov 2026, DESIGN.md section 9) writable only by that uid AND a
                                    //   session member, validated against the fixed list, write-once (!data.exists())
users/{uid}/history/{sessionId}     -> { startedAt, focusMin, breakMin, cycles, completed: bool, intent?, outcome?, steady?, partner? }
                                    //   steady = completed and nobody left the app (twin star)
                                    //   partner = the other member's uid (Phase 11.1, buddy streak; private like the rest)
users/{uid}/settings/quickDefault   -> bool   // starting value of the per-session FR5 switch (off unless set)
reports/{reportId}                  -> { sessionId, reporterUid, reportedUid, reason, createdAt }
lit/{uid}                           -> <server ms>   // "lamps lit now" (DESIGN.md 25, approved 28 Nov 2026): set when
                                    //   I open a session, removed when I leave or disconnect (onDisconnect).
                                    //   Owner writes only; any signed-in user reads; Home shows only the COUNT.
// ---- Friends page (Phase 11, approved by the supervisor on 4 Dec 2026). ACCOUNT users only:
// every social write needs auth.token.email. Rules checked on the local emulator (tool/rules_check.mjs).
profiles/{uid}                      -> { name, code, public, since, streak, rests, lastDay, day, best, sessions,
                                    //   completed, focusMin, finishPct, last7[7], badges }
                                    //   public summary computed from MY history on my phone (never the history).
                                    //   Owner writes. Read: owner, friends, someone I sent a request to, or anyone if public.
codes/{CODE}                        -> { uid, name }   // friend code (6 chars, no 0/O/1/I/L); create-once by the owner;
                                    //   one code readable at a time, no listing
directory/{uid}                     -> true    // "Show me in Everyone" is on (off by default); any signed-in user lists it
online/{uid}                        -> <server ms>    // app open; onDisconnect remove; re-set on .info/connected
friendRequests/{toUid}/{fromUid}    -> { name, at }   // sender creates (not to self, not to a friend, not twice);
                                    //   receiver reads; either deletes
friends/{a}/{b}                     -> true    // written on Accept for both sides in one update, only while a request
                                    //   between the two exists; either friend removes
invites/{toUid}/{fromUid}           -> { name, focusMin, breakMin, cycles, at }   // friends only; lasts 2 min;
                                    //   receiver reads all, sender reads own; accept/cancel race decided by a
                                    //   transaction on this node; accepter creates the session + matches/{sender}
// ---- Phase 12 (6 Dec 2026) ----
pacts/{uidA_uidB}                   -> { goal 1..7, by, at }   // weekly pact; key = the two uids sorted, joined by "_";
                                    //   only the two read it, only while friends (account users) set it, either removes it.
                                    //   Progress is NOT stored: each phone counts it from its own history (partner uid)
hall/{presetId}/members/{uid}       -> joinedAt  // study hall queue: at most 2 waiting (hallSize - 1); the third student's
                                    //   transaction clears it and writes the session + matches/{uid} for all three
sessions/{id}/hall                  -> true      // a hall session has 3 members; leaving sets only states/{uid} = ended
```
`presetId` example: `"25-5"`, `"50-10"` (built-in), `"c40-8-3"` (custom, FR4: focus 5-120 step 5, break 1-30, cycles 1-8; the id contains all three values, so only identical settings are matched).

## 6. Pairing algorithm (core feature — implement exactly like this)
Use a **Realtime Database transaction** on `queue/{presetId}/waiting` so two users can never take the same slot:
1. User taps "Find a partner" → run a transaction on `queue/{presetId}/waiting`.
2. **If the slot is empty (null):** write `{uid: me, joinedAt: serverTimestamp}`. I am now waiting → go to `WaitingScreen` and listen to `matches/{myUid}`.
3. **If the slot holds another user's uid** (and it is not me): set the slot back to `null` (I took it). After the transaction commits successfully, create `sessions/{newId}` with both members, then write `matches/{otherUid} = newId` and `matches/{myUid} = newId`.
4. Both clients listen on `matches/{myUid}` and open `SessionScreen` when it appears.
5. **Cancel:** if the user cancels while waiting, remove their slot (only if the slot still holds their uid) and clear `matches/{myUid}`.
6. **Stale slots:** if a waiting entry is older than ~2 minutes, treat it as stale and overwrite it.
7. Edge cases to handle and test: same user taps twice, user closes the app while waiting (use `onDisconnect().remove()` on the slot), two users tap at the same moment.

## 7. Timer synchronization (derive, don't store)
Do **not** write the countdown to the database. Store only `startedAt` (server timestamp), `focusMin`, `breakMin`, `cycles`, and compute everything on each client:
- Read `.info/serverTimeOffset` once and compute `serverNow = DateTime.now() + offset`.
- `elapsed = serverNow - startedAt`.
- Put the logic in **pure functions** in `timer_logic.dart`, for example:
  - `Phase currentPhase(Duration elapsed, int focusMin, int breakMin, int cycles)` → `focus | break | finished`
  - `Duration remainingInPhase(Duration elapsed, int focusMin, int breakMin, int cycles)`
- A `Timer.periodic` of 1 second only refreshes the UI; it never writes to Firebase.
- This guarantees both phones agree and makes the logic easy to unit test.

## 8. Status, presence, report
- Each user's `states/{uid}` is updated when the phase changes (studying/break) and set to `"ended"` on leaving.
- Use `onDisconnect().set("ended")` so a crashed/closed app shows as ended for the partner.
- If the partner becomes `"ended"`, show "Your partner left" and offer to finish or find a new partner.
- **Report:** a button on `SessionScreen`; writes to `reports/`, ends the session for the reporter. Keep it simple (reason from a short fixed list).

### Security rules (write to `database.rules.json` and give the student the text to paste in the console)
- Must be authenticated (anonymous auth counts) for everything.
- `users/{uid}`: read/write only by that uid.
- `sessions/{id}`: read only by its members; `names/{uid}` (string 2-20, only users whose token has an email), `states/{uid}`, `quickEnabled/{uid}` (bool) and `quick/{uid}` (code from the fixed list + numeric ts) writable only by that uid.
- `reports`: create-only, no read for normal users.
- `queue` and `matches`: authenticated read/write, with validation that `queue/.../waiting/uid` equals the writer's own uid.
- The student is currently in **test mode**; replacing test-mode rules before the demo is a requirement.

## 9. Testing requirements (40% of the effort — mandatory)
The module requires a **unit test plan** where **every test passes**, plus User Acceptance Testing (UAT).
- Put testable logic in pure Dart (`timer_logic.dart`, preset parsing, streak calculation, stale-slot check) and put Firebase behind small interfaces so they can be faked in tests.
- Write tests with `flutter_test` in `test/`. Minimum targets:
  - `timer_logic`: phase at start, mid-focus, boundary focus→break, mid-break, last cycle, finished, negative/zero elapsed.
  - Pairing decision logic (pure function: given slot value + my uid → "wait" / "match" / "stale-overwrite").
  - Streak calculation.
  - Report validation.
- After writing each test group, run `flutter test` and show the output.
- Maintain `docs/test_cases.md` as a table the student can paste into the report:
  `ID | Function/Feature | Test description | Input | Expected result | Actual result | Status`
  (leave Actual/Status empty until the tests are run, then fill from real results — never invent results).
- UAT readiness: the app must work on a real Android phone (or release APK) so 3+ real student testers can use a session together. Keep a `docs/uat_checklist.md` with the tasks a tester performs (sign in, find partner, complete a focus phase, see partner status, end session, report).

## 10. Report support (do this as you go)
The student must write about every main feature in the report (design, screenshots, sample code). After finishing each feature, append to `docs/report_notes.md`:
- Feature name and which requirement it satisfies (FR1…FR5)
- Files involved and the key function names
- A **plain-English explanation of how it works** (3–6 sentences) that the student can understand and defend
- Any algorithm/API used (e.g. Firebase transaction, `serverTimeOffset`, `onDisconnect`)
- Which screen to screenshot for the report
Do **not** generate UML diagrams — the student draws those himself (AI-generated diagrams are penalized).

## 11. Working rules for Claude Code
1. Work on **one feature per task**. Show the plan in a few lines first, then implement.
2. Keep code simple and **comment the non-obvious parts** (why, not what).
3. After each feature: run `flutter analyze`, run the tests, and tell the student **exactly how to manually test it** (the pairing and sync features need two clients, e.g. Chrome + phone, or two Chrome windows using different profiles).
4. Explain each new file briefly at the end of the task so the student can learn it.
5. Do not add dependencies without saying why. Prefer what is already in `pubspec.yaml` (`firebase_core`, `firebase_auth`, `firebase_database`).
6. Do not refactor working code, do not add features outside section 3, and do not change the data model in section 5 without asking.
7. Commit-friendly: small logical changes, suggest a commit message after each feature.
8. If something is unclear or the database URL / a Firebase setting is needed, **ask instead of guessing**.
9. Never fabricate test results, screenshots, or data.

## 12. Submission checklist (final week)
- Code in a **GitHub repo, public**, complete and runnable; include `firebase_options.dart` and a `.env`/config the supervisors need to run it. A clean `README.md` with run instructions.
- Release APK builds successfully (`flutter build apk`).
- All unit tests pass.
- Demo video (3–4 min) can be recorded from a real run of the app (two devices or two windows).

## 13. Definition of done for the MVP
Two people on two devices can: sign in anonymously → choose the same preset → be paired → see the same synchronized timer → see each other's status change → end the session or report → return to the home screen, with history saved. All unit tests pass and `docs/report_notes.md` covers every built feature.
