# HANDOFF — read this first in a new chat

## 0. Update 4 Dec 2026 (read this part first; sections 1-9 below are the 28 Nov state)

- **Branch:** work is on `main` now (the `feat` branch was merged by PR #1 and #2). Check `git log` for the latest commit.
- **Supervisor meeting (4 Dec 2026), the first of semester 2:**
  - Miss Sarimah said the app was too simple and needed stronger, more unique features.
  - She approved the student's idea of a Friends page. This changes IR 1.5.2 / 1.5.4, so in the report it is a change approved by the supervisor.
  - The student must record her approval in the FYP Meeting Log; meeting logs are online on the FYP site, not paper.
  - The student's meeting prep file is `meeting_prep/supervisor_meeting_1.md`. It is local only and git-ignored through `.git/info/exclude`.
- **Built on 4 Dec (Phase 11; details in `docs/report_notes.md`, Phase 11 and 11.1-11.3):**
  - Friends page (4th tab): friend codes, requests, friends list, opt-in Everyone list, student profile with a 7-day chart, invite a friend to study (in-app banner, 2-minute expiry, an accept/cancel race decided by a transaction). Accounts with a nickname only.
  - Buddy streak ("N days together"); each history entry now stores `partner`.
  - Smart matching by "Working on": the queue key is `{presetId}_{intent}`, widening to everyone after 30 s.
  - Focus insights card on Journey.
  - New rules: `profiles`, `codes`, `directory`, `online`, `friendRequests`, `friends`, `invites`. They were checked with `tool/rules_check.mjs` (50/50) on the local emulator and **deployed on 4 Dec** (see `git log`).
- **Testing:**
  - 308/308 unit tests.
  - A full two-account test on the local emulators: the app runs against them with `--dart-define=EMULATORS=true`, and `firebase.json` has the emulator ports.
  - The Android release APK was tested on the emulator against the real Firebase.
  - A "Delete my data" bug (the profile was re-published after deletion) was found and fixed.
- **5 Dec 2026, Phase 11.4:** Friends page redesigned for progressive disclosure at the student's request (+ button opens an "Add a friend" sheet with the code; requests fold into one row; quick Invite on online friends; empty state; Everyone "You are hidden · Show me" banner). No data or rules change. Details in `docs/report_notes.md` Phase 11.4.
- **6 Dec 2026, Phase 12 (student said "do all three"):** (12.1) Study again: Summary card sends a friend request to the partner (no rules change). (12.2) Weekly pact: goal 1-7 on a friend's profile, `pacts/{uidA_uidB}`, progress counted from each phone's own history. (12.3) Study hall: three students in one session, own screens (`hall_wait_screen`, `hall_screen`, `hall_summary_screen`), queue `hall/{presetId}`, `sessions/{id}/hall`. New rules (hall, pacts, sessions/hall) are checked on the emulator (`tool/rules_check.mjs`, 88/88 after the 30 s refresh checks) and **deployed on 6 Dec 2026** (`firebase deploy --only database --project study-together-fyp`). Details in `docs/report_notes.md` Phase 12.
- **6 Dec 2026, full test after Phase 12:** 348/348 unit and widget tests, rules 82/82, release APK builds (`flutter build apk`), 30 end-to-end checks on the emulator (table in `docs/test_cases.md`). Fixed: hall ghost seat, waiting screens hanging after a network drop, Back during account deletion, hall summary overflow. Pushed up to `0b98d4a`. After that (pushed on 6 Dec, HEAD `84d275b`): the UAT pack (`docs/uat_plan.md` and the files it lists: 18-task sheet, Google Form script, invitation, empty results template, 124-check developer list) and a fix so a long wait (over 2 minutes) is not treated as stale (waiting screens refresh their slot or seat every 30 s). The rules did not change, so nothing to deploy. The final release APK is described in `docs/uat_plan.md`, section 3.
- **7-8 Dec 2026 (UAT preparation, docs only, not yet committed when written):**
  - The Google Form was created from `docs/uat_google_form.gs` (the form link and the APK Drive folder link are in `docs/uat_invitation_draft.md`). The consent question has one required choice because a SUBMIT navigation choice made Apps Script fail ("Invalid data updating form").
  - Participant questions were cut (no tester letter, partner pseudonym or times); the tasks and the plan were rewritten for **one-to-one sessions**: the moderator plays the partner (and the other two hall seats) from own devices. Invitation shortened.
  - The task list is generated from one source (not in the repo; the sheet and the `.gs` file are the outputs). Edit those two files together if you change a task.
- **8 Dec 2026 (bug fixes before the UAT, found by a code review; no new feature):** (1) `wakelock_plus` keeps the screen on in `SessionScreen` and `HallScreen` (`lib/services/keep_awake.dart`), because a locked phone counted as "away" and made the lamp flicker for the partner; (2) `clearOldMatch` clears `matches/{me}` before the waiting screen listens (an old pointer could open an old session); (3) "privacy notice" on Create account opens Privacy & data; (4) after "partner left" both buttons ("Light your lamp again", "Back to home") call `endSession`, because they only navigated and the partner, whose phone had merely lost its connection (`onDisconnect` set it to "ended"), came back to a session that still looked alive (found on a real phone + emulator). New dependency `wakelock_plus` 1.7.0. 351/351 tests, analyze clean, new APK 55,652,543 bytes, SHA-256 `a96e61c880ef6ba093fe5d04a04bd3c79c14795d0a738568696f1ae21bf75d7e` (the first build of the day, `d73dde5a...`, lacks fix 4) (`docs/uat_plan.md` section 3). Not tried on a phone yet: tasks 125-130 of `docs/uat_checklist.md`. Known and left open on purpose: a phone clock more than 2 minutes ahead makes `decide` treat a fresh slot as stale (it uses the phone's clock; the timer uses the server offset); rare, a fix would read `.info/serverTimeOffset` in `findPartner`.
- **Freeze:** feature freeze is **8 Dec 2026**. No new features.
- **Still to do:**
  - UAT with real students (3 testers, sessions planned 9-10 Dec; evidence = screenshots of the invitation and replies; no recording).
  - Report (Chapter 4: redraw the UML with the new nodes and use cases from `docs/uml_facts.md`; excerpts 7-10 in `docs/code_excerpts.md`).
  - Screenshots: done on 4 Dec (`docs/screenshots/` 22-30 new; 02, 11, 12, 13, 13b retaken).
  - Real-phone test (the UAT is the first one on testers' phones; the study hall was never run on three real phones).
  - Submission on 16 Dec.
- **Known limits:**
  - No push notifications: an invite is seen only on the tabs.
  - The Everyone list has no paging.
  - Two students doing the same work who start more than 30 s apart meet only after the second one widens.

---

Last updated (sections 1-9): 28 Nov 2026. Branch `feat`, last commit pushed `b19dfe1` (plus this file). Everything below is the state at that moment; check `git log` for anything newer.

## 1. Who and how
- Student: B.Sc. CS final year project (APU, Malaysia). Supervisor: Miss Sarimah Binti Samsudin; 2nd marker: Miss Thavamalini A/P Sivasamy.
- The student writes in **Gulf Arabic**; answer in Arabic, keep code, docs and commit messages in English.
- He often works over **Remote Control** (phone): end each turn with the one question you need answered.
- **Always ask before** pushing to GitHub or deploying Firebase rules (he approves each time; then do it).
- He wants **high-quality, distinctive design**, not generic UI. He asked to use the installed skills (mobile-app-ui-design, ios-hig-design, design-system-structure, flutter-animations, motion-and-haptics, flutter-build-responsive-layout, flutter-fix-layout-issues, frontend-design).
- The FYP manager fails students for AI-generated reports and diagrams: **never write report chapters or draw UML for him**; explain, review, and prepare data instead (see memory `fyp-lecturer-requirements`).

## 2. Key dates
- Feature freeze: **6 Dec 2026**. Submission: **16 Dec 2026, 11:59 pm** (link closes 1 am). Presentation weeks from **4 Jan 2027** (1 hour: 15 min slides, 20-25 min demo, Q&A).
- Submit 3 separate files on Moodle (no zip, <= 1 GB): report; Word file with the public GitHub link; Word file with the demo video link (3-4 min, voice-over).

## 3. Documents to know
- `CLAUDE.md`: project rules (data model in section 5 is current).
- `DESIGN.md`: the visual identity. Sections **12-19** describe everything built in Phase 10 ("Room light"); later sections override earlier ones.
- `docs/report_notes.md`: plain-English explanation of every feature, per phase (for the report). Phases 10.1-10.8 are the newest.
- `docs/test_cases.md`: every unit test with real results (**244/244 passing**).
- `docs/uat_checklist.md`: UAT tasks 1-82 (66-82 cover Phase 10).
- Student's interim report (Part 1, IR): `C:\Users\user\Downloads\Baker_Mohammad_Ahmad_Shabanah-TP078621-APD3F2605CS-IR.docx` (FR1-FR5 in section 3.4.6; scope limits in 1.5.2 / 1.5.4; accessibility in 2.4.9).
- Lecturer briefings (transcripts): `C:\Users\user\Downloads\Briefing 1 & 2.docx`, `Briefing 3.docx`, `Briefing 5.docx`; summary saved in memory `fyp-lecturer-requirements`.
- **Research report written in this chat** (Arabic, a Claude Doc): "تقرير تطوير Study Together: التحفيز والتصميم والميزات" — https://claude.ai/artifact/122tG3eHPxMHa9hDH5AL9T . It proposed: 1 shared flame, 2 live streak, 3a invite code, 3b break-room chat, 4 lock-screen timer, 5 lamp colours, plus design items.

## 4. What is built (Phase 10, all on `feat`, pushed)
| Phase | What | Where described |
|---|---|---|
| 10.1 | Real desk lamp, desk scene, switch-on moment, ink Welcome, haptics map | DESIGN 12 |
| 10.2 | Waiting / Session / Summary on the desk; partner "sat down" moment | DESIGN 12.7-12.10 |
| 10.3 | Home is the room; **pull the chain** to light the lamp; window with moon | DESIGN 13 |
| 10.4 | Journey + Profile dark; **night sky** (one star per session) | DESIGN 14 |
| 10.5 | Whole app dark (`main.dart` uses `inkTheme()`); `alertOnDark` | DESIGN 15 |
| 10.6 | "Working on" intent, "How did it go?" check-in, thank-you (kudos), **star birth** | DESIGN 16 |
| 10.7 | **Shared flame** (leave app in focus -> lamp flickers for partner after 10 s; twin star) + **live streak** (rest nights; room grows: tea, plant, shelf, brass lamp, city) | DESIGN 17-18 |
| 10.8 | **One continuous room** (Hero), **calm session** (extras fade after 5 s), **glass nav**, **lamp colours** (Settings) | DESIGN 19 |

Firebase rules (`database.rules.json`) for intents/outcomes/kudos and away/awaySince/awayCount are **deployed** (`firebase deploy --only database --project study-together-fyp`).

## 5. Not built (decided)
- 3a invite code and 3b break-room chat: conflict with IR 1.5.2 / 1.5.4 -> **only with the supervisor's approval**; otherwise write them as future work in Chapter 6.
- 4 lock-screen timer (Live Activity): needs native iOS code + Apple developer account -> future work.
- Free-text chat with strangers: **not recommended** (safety, IR 1.5.4).

## 6. Not verified yet (highest risk)
- **Nothing of Phase 10 has run on a real phone or in a real two-device session.** Visuals were checked by rendering widgets to PNG in temporary tests.
- Shared flame depends on `AppLifecycleListener.onHide/onShow` and the "away" write reaching the server before the OS suspends the app: test on Android, iOS and web.
- Hero flight and the glass blur performance on a mid-range Android phone.
- iOS build: Codemagic workflow `ios-unsigned` (unsigned IPA for Sideloadly); deployment target raised to iOS 15; last iOS build result unknown.

## 7. What is left (in order)
1. Build a release APK (`flutter build apk --release`) and run iOS on Codemagic; test on phones; fix bugs (before 6 Dec).
2. UAT with >= 3 target users (university students), ideally 4 (two pairs): formal invite + their replies (screenshots), recorded meeting per cycle, UAT template (Chapter 5.2, blank actual/status), results + discussion.
3. Report (written by the student): update Ch 1-3 from IR feedback (10 marks), refresh references (about 13 of 22 are older than 5 years), explain changes vs IR; Ch 4 hand-drawn UML in draw.io (use case + specs, activity, sequence, class diagram for the RTDB), wireframes, screenshots, sample code; Ch 5 tests + UAT; Ch 6 evaluation, limitations, recommendations.
4. Appendices: PPF, ethics form, 6 log sheets (3 supervisor meetings this semester), A1 poster, Gantt chart, code screenshots, demographics + UAT evidence, Turnitin (< 20% similarity, < 30% AI); confidentiality and library forms signed by the supervisor.
5. Submission prep: merge `feat` into `main`, public repo, README with run instructions, demo video.

## 8. Working conventions in this repo
- One feature per step: plan in a few lines, implement, `flutter analyze`, `flutter test`, then append to `docs/report_notes.md`, `docs/test_cases.md` (real results only) and `docs/uat_checklist.md`, then commit. Pure logic in `lib/services/*_logic.dart` with tests.
- Do **not** run `dart format` on whole existing screen files (it reflows them and makes huge diffs); format only new files.
- Appending text with Arabic or arrows through bash heredocs has broken before: write the text to a scratch file with the Write tool and `cat >>` it.
- Visual check without a phone: a temporary widget test that renders to PNG with the real fonts (`loadAppFonts` from `test/home_fit_test.dart`), then delete the test.
- Commit message ends with the Co-Authored-By line given by the harness.

## 9. Added on 28 Nov 2026 (afternoon), all committed on `feat`, NOT pushed
| Phase | What | Where described |
|---|---|---|
| 10.9 | Journey progress card (streak + next badge), tab fade | DESIGN 20 |
| 10.10 | **Liquid glass tab bar** (`liquid_glass_renderer` 0.2.0-dev.4 + `motor`, Impeller only, fake glass on web), **app icon**, **launch screen**, **opening moment** (`IntroScreen`), Android name "Study Together" | DESIGN 21-22 |
| 10.11 | **Breathe together**: shared breath during breaks from the server clock | DESIGN 23 |
| 10.12 | **Same window, same weather**: sky from the session id, shooting stars in the same second | DESIGN 24 |
| 10.13 | **Lamps lit now**: `lit/{uid}` + count on Home. **Rules for `lit` NOT deployed yet** (ask the student) | DESIGN 25, CLAUDE.md 5 |
| 10.14 | **Share your night**: 1080x1350 card + `share_plus` | DESIGN 26 |

Tests: 287/287. Checked on the Android emulator: glass bar, icon, launch screen and intro. Not yet on a real phone or in a two-phone session: breathe together, weather, lamps lit now (needs rules), share sheet. The icon and launch images are drawn by `tool/render_brand_test.dart`; re-run it and the two generators if the lamps change.
