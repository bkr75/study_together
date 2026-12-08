# Final report outline: structure, points to cover and where the facts are

**This file is not report text.** It is a skeleton of the whole final report (the APU FYP guideline, V1-August 2023), with the **points each section must cover** and **where the real facts are** (a file, a function or a number). The student writes the sentences in his own words, then sends them for fact-checking against the code. Nothing here may be pasted into the report: the university fails AI-written text (Turnitin AI below 30%, similarity below 20%) and diagrams drawn by AI.

Facts marked **[verified]** were checked against the code, `docs/` or the IR on 8 Dec 2026. Facts marked **[ask]** need an answer from the student. Numbers must be re-run before submission (`flutter test`, `flutter analyze`, `tool/rules_check.mjs`).

Contents: 0 Front matter, 1 Chapter 1, 2 Chapter 2, 3 Chapter 3, 4 Chapter 4, 5 Chapter 5, 6 Chapter 6, 7 References, 8 Appendices, 9 Cross-reference tables, 10 Viva questions, 11 Open items, 12 Plan until 16 Dec.

---

## 0. Front matter (each part starts on a new page)

| Part | What the guideline asks | Points and sources |
|---|---|---|
| Cover page | The faculty template, APU logo on the right, no header or footer | File: `Cover Page with SDG.docx` in the FYP (Semester 2) folder. Title is locked at the IR stage: "Developing a Real Time Collaborative Pomodoro System to Enhance Academic Productivity" (11 words, no product name, no special characters) **[verified]**. TP078621, APD3F2605CS, supervisor Miss Sarimah Binti Samsudin, second marker Miss Thavamalini A/P Sivasamy **[verified in the IR]** |
| Declaration of thesis confidentiality, library form | Forms from the FYP managers | Fill and sign; both are in the FYP folder |
| Acknowledgement (1 page) | Thanks to people who helped | Start from the IR text: supervisor, survey respondents, family. Add: the 3 UAT testers (pseudonyms are not needed here, "the students who tested the app") |
| Abstract (max 200 words, max 6 keywords, one paragraph) | Purpose and area, problem, methods, conclusion, significance, **SDG mapping**, keywords | Points, in this order: (1) area: real-time collaborative study, body doubling, Pomodoro; (2) problem: procrastination and isolation; existing tools are solitary or distracting (IR 1.2); (3) method: Scrum, survey of 31 students, Flutter + Firebase app, unit tests, UAT; (4) result: real numbers from section 5 (tests passed, UAT averages); (5) significance; (6) SDG 4 Quality Education (IR 2.2.8). Keep the IR keywords where they still fit: Pomodoro Technique, Academic Procrastination, Body Doubling, Real-Time Collaboration, Mobile Application, Academic Productivity. Write it **last** |
| Table of contents, list of figures, list of tables | Figures include diagrams, screenshots, code snippets; tables listed with page numbers | Use Word styles for headings and captions so Word builds them. Every figure and table needs a caption and a number |

Formatting rules from the guideline: each chapter starts on a new page; APA references; figures and tables captioned. The guideline says "Chapter 6" headings as 4.1-4.3 by mistake in its own table: number them 6.1-6.3.

---

## 1. Chapter 1: Introduction (reuse the IR, then update)

Guideline outline: 1.1 Introduction, 1.2 Problem Background, 1.3 Project Aim, 1.4 Objectives, 1.5 Scope, 1.6 Potential Benefit, 1.7 Overview of the FYP Documentation, 1.8 Project Plan. The IR already has this structure **[verified]**; the task is to update it to what was really built. The marking scheme gives 10 marks for improvement after the IR feedback **[ask: send the IR feedback]**.

| Section | Keep from the IR | Update with (facts) |
|---|---|---|
| 1.1 | Context of self-directed study, Pomodoro, body doubling, SDG 4 | One new paragraph: the app now exists (Flutter + Firebase, Android release APK, 74 Dart files, about 13,700 lines in `lib/`) **[verified]**; what chapter 1 contains |
| 1.2 | Four problem lenses (procrastination, isolation, tool limits, distraction in collaborative platforms) | Keep. Check that every statistic still has a source. If an IR reference is older than 5 years, add a newer one next to it (see section 7) |
| 1.3 Aim | The IR aim (one sentence): a real-time collaborative Pomodoro mobile app that anonymously pairs students into synchronized, distraction-free sessions | Keep the sentence. Do not add features to the aim |
| 1.4 Objectives (3 to 4, measurable, start with "To") | IR has 4 objectives (review tools; pairing and sync algorithm; Flutter app with real-time backend; assess effectiveness through user feedback) | Objective 1 ("To review...") is a task, not a measurable result: ask the supervisor if it can be reworded **[ask]**. Add a measure for each (for example "all 351 unit tests pass", "at least 3 students complete the UAT") |
| 1.5 Scope | Tasks, constraints, what will and will not be done, assumptions, limitations | **Changed on 4 Dec 2026 with the supervisor's approval:** IR 1.5.2 said no web client and 1.5.4 said no public profile or social features and no groups beyond pairs. The app now has a Friends page (friend code, requests, opt-in Everyone list, invites), Study again, Weekly pact and a 3-student Study hall (Phases 11-12). The web build exists only for two-client testing. Write this as a documented change with the reason (supervisor: "too simple"). Keep "no free chat" true: quick messages are a fixed list of 5, opt-in by both |
| 1.6 Benefits | Tangible, intangible, target users | Link each benefit to a feature or to a UAT result (only real results) |
| 1.7 Overview | Chapter-by-chapter description | The IR version ends at "Chapter 4 Conclusion". Rewrite for the six chapters of this report |
| 1.8 Project Plan | Gantt for Part 1 | Add Part 2 timeline from the real dates: first commit 24 Nov 2026; Two Lamps identity 26 Nov; Phase 10 and required email confirmation 28 Nov; supervisor meeting and Friends 4 Dec; Study hall 6 Dec; feature freeze 8 Dec; UAT 9-10 Dec; submission 16 Dec. The full chart goes to Appendix E **[verified from `git log` and HANDOFF]** |

---

## 2. Chapter 2: Literature review (reuse the IR, improve the references)

Guideline outline: 2.1 Introduction, 2.2 Domain Research, 2.3 Similar Works, 2.4 Technical Research, 2.5 Summary.

### 2.2 Domain research (IR 2.2.1 to 2.2.10)
- Keep: procrastination (Steel 2007), isolation in distance learning, Pomodoro, body doubling, loneliness, digital distraction and attention residue, gamification and habits, SDG 4, conceptual framework.
- **Reference age rule:** the supervisor wants references within 5 years; older ones should be under about 2-5% of the list. In the IR list, about 14 of the dated references are from before 2021 (Zeigarnik 1927, Zajonc 1965, Ainslie 1975, Short 1976, Ryan and Deci 2000, Garrison 2000, Chu and Choi 2005, Steel 2007, Leroy 2009, Fogg 2009, Stothart 2015, UN 2015, Almalki 2020, Limone 2020). Keep a classic only when it is the original source of a theory, and add a 2021-2026 source for the same claim. Search topics (find real papers, never invent): Pomodoro in education 2021-2026, body doubling studies, procrastination after 2020, social presence in online study, anonymous peer co-working, streaks and gamification effects, SDG 4 reports **[ask: I can search real papers with you]**.
- New material worth a short subsection because the final app uses it: shared presence without chat (the lamp metaphor), micro-commitment (weekly pact), small-group study (hall of 3), privacy by design for students. Each needs a source before it goes in.

### 2.3 Similar works
- IR compares Forest, Focusmate, StudyStream, Pogether, Flow Club, with strengths, weaknesses, a comparison table and lessons learned (2.3.1-2.3.9) **[verified]**.
- Add one row for Study Together (final) in the comparison table, with only features that exist: anonymous 1:1 pairing, synchronized timer, status only, opt-in preset messages, streak, friends, hall of 3, no chat, no camera, free.
- Add a short "what this project adds" paragraph that does not claim more than was tested.

### 2.4 Technical research
Points, with the source of each fact:
- Framework: Flutter (stable) and Dart; one codebase for Android (primary), web (test only) and iOS (builds on Codemagic, not tested on a phone) **[verified: README]**.
- Backend: Firebase Authentication (anonymous, then email link by `linkWithCredential`) and Realtime Database, region Singapore, explicit `databaseURL` **[verified: CLAUDE.md section 2]**. Why Realtime Database and not Firestore: simple JSON tree, transactions on one node, `onDisconnect`, `.info/serverTimeOffset` **[verified: `report_notes.md`]**.
- Packages and the reason for each (`pubspec.yaml`): `firebase_core`, `firebase_auth`, `firebase_database`, `shared_preferences` (local switches: reduce motion, lamp colour), `phosphoricons_flutter` (icons), `liquid_glass_renderer` and `motor` (tab bar glass and springs), `share_plus` (Share your night). Dev tools: `flutter_lints`, launcher icons and native splash (build time only) **[verified]**.
- Tools: IDE **[ask]**, version control Git and GitHub (116 commits **[verified]**), Firebase CLI and Emulator Suite for rules tests, Codemagic for iOS.
- Operating systems and hardware **[ask]**: development PC (Windows 11 **[verified from this session]**), Android emulator Pixel 7, the real phones used.
- Testing strategy: pure logic in plain Dart so it is unit-testable; Firebase behind small functions; rules tested on the local emulator (IR 2.4.6 promised unit tests and UAT).
- Safety, privacy, accessibility, cost: report, block by leaving, no free text, minimum data, Spark plan; screen-reader labels, text contrast tests (`test/contrast_test.dart`), reduce motion switch **[verified: `docs/test_cases.md`]**.

### 2.5 Summary: two or three sentences that lead into the methodology.

---

## 3. Chapter 3: Methodology (reuse the IR, add what actually happened)

Guideline outline for CS: 3.1 Introduction, 3.2 System Development Methodology, 3.3 Data Gathering Design, 3.4 Analysis, 3.5 Summary.

| Section | Points | Sources |
|---|---|---|
| 3.2 | Waterfall, Spiral and Scrum compared; Scrum chosen and why (requirements evolved after the survey; real-time sync built in increments); adapted for one person (lightweight sprints, supervisor as stakeholder) | IR 3.2.1-3.2.5 **[verified]**. Add **how Scrum was really applied**: product backlog from the five requirements; the phases built in order: 1 skeleton, sign-in and home; 2 pairing queue; 3 session and timer; 4 history, streak, report; 5 custom durations and quick messages; 6 optional account; 7-9 "Two Lamps" identity and layout; 10 room light, shared flame, live streak, share; 11 Friends; 12 Study again, pact, hall. Dates and details: `docs/report_notes.md` (one section per phase) and `git log`. State honestly that sprint reviews with the supervisor happened at the meetings in the log sheets **[ask: dates of the 3 semester-2 meetings]** |
| 3.3 | Data gathering by survey: Google Forms, 19 questions, sections A to D, consent, ethics fast track | IR 3.3.1-3.3.7 **[verified]**. The guideline minimum is 30 survey respondents; the IR has 31 valid of 34 who opened the form **[verified]** |
| 3.4 | Analysis of the survey and the final requirement list (FR1-FR5) | IR 3.4.1-3.4.6 **[verified]**. Keep the honest limits the IR already states: sample skewed to ages 18-23 (83.9%) and undergraduates (67.7%), one question with broken branching (Figure 33 of the IR) |
| New in 3.4 | A short table "requirements added in Part 2" with the reason | Chat preference (67.7% prefer chat) led to FR5, a fixed list of messages, opt-in by both. Supervisor meeting 4 Dec led to the Friends page and later Study again, Weekly pact, Study hall. Survey comment "shared goal setting" led to "Working on" and the Weekly pact (`report_notes.md` Phase 10.6 and 12) **[verified]** |
| 3.5 | Summary | |

Also mention in 3.3 or 5.2 the second data gathering of Part 2: the **UAT** (not a survey): 3 student testers, one-to-one sessions, an 18-task sheet and a Google Form with 1-5 ratings (`docs/uat_plan.md`).

---

## 4. Chapter 4: Design and implementation

Guideline outline for CS: 4.1 Introduction, 4.2 Design, 4.3 Database Design, 4.4 Interface Design, 4.5 Implementation, 4.6 Sample codes, 4.7 Summary. Every diagram is **drawn by the student** and **explained in the text** (AI-drawn diagrams get 0).

### 4.1 Introduction
- What the chapter contains, and the development model: object-oriented design (use case, activity, sequence and class diagrams), which is what the lecturer expects with Scrum (the class diagram is the database design for Firebase).

### 4.2 Design
| Part | Diagram (file) | Points to explain (source) |
|---|---|---|
| System architecture | Draw a layered block diagram **[student draws]** | Screens (21 files) - services (30 files: pairing, session, friends, hall, history, settings, auth, lit) - pure logic files (`timer_logic`, `pairing_logic`, `streak_logic`, `friends_logic`, `pact_logic`, `hall_logic`, `insights_logic`, ...) - models (7) - widgets (11) - theme (3) - Firebase Auth and Realtime Database. Rule: logic without Firebase so it is testable. Counts **[verified]** |
| Use case diagram | UC0 (drawn, 8 Dec) | Actors: Student, Guest student, Account student, Partner, Firebase Authentication, Firebase Realtime Database. Package of 8 social use cases needs an account with a confirmed email and a nickname; Study hall is open to guests. `<<include>>` and `<<extend>>` conditions as drawn. `docs/uml_facts.md` sections 1-2 |
| Use case specifications | Table per use case | Written for UC2+3, UC12, UC14, UC20+22, UC21, UC23 (`docs/use_case_specifications.md`). Add specifications for: Add friend by code, Invite a friend to study, Join study hall, Study again, Set weekly pact (facts in `uml_facts.md` section 3). Each: trigger, preconditions, main flow, alternative flows, postconditions, data written |
| Activity diagrams | A1 Find a partner, A3 Create account and confirm email, A5 Join a study hall | A1: `decide` returns wait, match, alreadyWaiting or overwriteStale; stale after 120 s; widening after 30 s. A5: `decideHall` with 3 branches, stale seats, `refreshSeat` every 30 s, reconnect, cancel (`hall_logic.dart`, `hall_service.dart`) |
| Sequence diagrams | S1 Pairing, S3 End early and partner told, S5 Create account, S7 Invite a friend to study | S1: `runTransaction` on `queue/{p}/waiting`, one atomic `update` of the session and both `matches`. S7: invite node, 2-minute life, accept and cancel decided by one transaction (`friends_service.dart`: `sendInvite`, `acceptInvite`, `cancelInvite`) |
| Design decisions to explain (viva) | | Timer is derived, not stored: only `startedAt` is saved; each phone computes the phase from the server clock offset (`timer_logic.dart`). Pairing uses a transaction so nobody is matched twice. `onDisconnect` removes stale slots and marks leavers. Privacy: no free text, partner sees only status and nickname |

### 4.3 Database design
- Class diagram as database design (two pages drawn): page 1 core (users history, settings, queue, matches, sessions, members, reports, lit), page 2 social (profiles, codes, friend requests, friends, invites, pacts, hall seats) **[verified 8 Dec]**.
- Say that Realtime Database is a JSON tree: nodes are "classes", links are stored ids, no foreign keys.
- Data model table: `CLAUDE.md` section 5 (current).
- Security rules (`database.rules.json`): who reads and writes each node; validation of values; write-once fields; account-only social nodes (`auth.token.email`); rules checked by 88 cases on the local emulator (`tool/rules_check.mjs`, R01-R88) and deployed on 6 Dec 2026 **[verified: HANDOFF, `docs/test_cases.md`]**.
- Honest limit to state here: rules cannot fully stop a malicious client (see 6.2).

### 4.4 Interface design
- **Design identity and why:** "Two Lamps" (`DESIGN.md`): two lamps on a shared table at night; your light is amber, your partner's is seaglass; glow is status; nobody sees the other student, only their light. Decision of 26 Nov 2026 replaced the first design (Nunito, cream and coral): reasons are in `DESIGN.md` section 2 (contrast, generic palette). Write it as a documented design change.
- **Design rules with reasons:** one filled button per screen, touch targets 48 dp, contrast tables (`test/contrast_test.dart`), no progress ring (time as a pool of light), reduce motion switch, fixed lists instead of free text.
- **Wireframes:** `docs/figma/` (63 screens in 9 flows, design system sheets). Say how they were made and what differs from the app (see `docs/figma/README.md`). Do not claim hand-drawn if they were not.
- **Navigation:** screen map in `uml_facts.md` section 8 (Home, Journey, Friends, Profile tabs; session flow immersive without the tab bar).
- Accessibility (IR 2.4.9): labels on every control, colour never the only signal, 4.5:1 contrast, screen-reader text for the lamps.

### 4.5 Implementation (screenshot plus justification for each)
Use the 43 real screenshots in `docs/screenshots/` with the Figma screen beside each (table in `docs/figma/README.md`). Suggested subsections (each: the screenshot, what the user sees, why it is designed this way, which requirement it meets, 3 to 5 lines):

| Subsection | Screens | Requirement |
|---|---|---|
| 4.5.1 Welcome and guest start | 01 | FR1 |
| 4.5.2 Home and session length | 02, 03 | FR4 |
| 4.5.3 Finding a partner | 04 | FR1 |
| 4.5.4 Synchronized session and partner status | 05, 06, 06b, 08 | FR2 |
| 4.5.5 Quick messages | 06c, 07 | FR5 |
| 4.5.6 Shared flame (away from the app) | 08b | FR2 extension |
| 4.5.7 Ending, partner left, report | 15, 16, 17, 21 | FR2, report |
| 4.5.8 Summary, check-in, thanks, share | 09, 10, 20 | |
| 4.5.9 Journey, history and streak | 11, 12 | FR4 |
| 4.5.10 Account, confirm email, profile, settings, privacy | 13, 13b, 14, 18, 19 | optional account |
| 4.5.11 Friends, requests, Everyone, student profile | 22, 23, 23b, 23c, 23d, 24, 25 | Part 2 change |
| 4.5.12 Invite a friend, friend session | 26, 27, 28, 29 | Part 2 change |
| 4.5.13 Smart matching, Study again, Weekly pact | 30, 31, 32, 32b | Part 2 change |
| 4.5.14 Study hall | 33, 34, 35 | Part 2 change |

### 4.6 Sample codes (program name, code, 3 to 5 lines of description)
`docs/code_excerpts.md`, excerpts 1-12, each with "points to explain" **[verified]**: 1 pairing decision, 2 transaction, 3 timer, 4 status, 5 report, 6 rules, 7 friend accept, 8 invite race, 9 smart matching, 10 buddy streak, 11 study hall decision (`decideHall`), 12 weekly pact (`pactProgress`). Keep the longer ones for Appendix F.

### 4.7 Summary.

---

## 5. Chapter 5: Results and discussion

Guideline outline for CS: 5.1 Introduction, 5.2 Test Plan (5.2.1 Unit Testing, 5.2.2 User Acceptance Testing), 5.3 Testing Results and Discussion (5.3.1 Unit Testing, 5.3.2 UAT), 5.4 Summary. **The test plan tables in 5.2 have the Actual and Status columns empty; the same tables in 5.3 are filled.** Never fill a result that was not run.

### 5.2.1 Unit test plan (and 5.3.1 results)
- Source of every table: `docs/test_cases.md` (ID, feature, description, input, expected, actual, status). Latest real run: **351 tests, all passing; `flutter analyze` no issues** (8 Dec 2026) **[verified]**.
- Group the tables by program name as the guideline example does: `pairing_logic.dart` (P1-P5), `timer_logic.dart` (T1-T9), `streak_logic.dart`, `report_model.dart` validation, `history_logic.dart`, `badge_logic.dart`, `preset.dart`, `quick_logic.dart`, `validators.dart`, `friends_logic.dart`, `pact_logic.dart`, `hall_logic.dart`, `insights_logic.dart`, plus widget and layout tests.
- **Security rules tests:** R01-R88 on the local Database emulator (`tool/rules_check.mjs`).
- **Developer end-to-end test (6 Dec 2026):** 30 checks on an emulator, with "Problems the full test found, and what was done" (hall ghost seat, waiting screens after a network drop, Back during account deletion, hall summary overflow) **[verified]**. State clearly that this is a developer test, not the UAT.
- Discussion points for 5.3.1: what the tests cover and do not cover (UI feel, real network, three real phones); bugs found by tests or by the full test and fixed.

### 5.2.2 UAT template (and 5.3.2 results)
- Template: `docs/uat_tester_sheet.md` (18 tasks, Expected, Actual and Status empty) and the Google Form built from `docs/uat_google_form.gs`; the guideline layout has tester demographic profile, 1-5 rating table for interface criteria, Yes/No for functionality, tester comment.
- Plan, participants, dates, acceptance rule written **before** the results: `docs/uat_plan.md` (3 student testers, one-to-one sessions, the moderator plays the partner; accepted when core tasks pass for everyone, at least 90% of answers pass, average rating at least 4 of 5) **[verified]**.
- Results: only from the real sessions on 9-10 Dec: fill `docs/uat_results_template.md` and the form's response sheet. Report fails and what was done about each.
- Discussion points: where testers hesitated, what was fixed, limits (3 testers, partner was the researcher, hall seats were the researcher's devices, Android only).
- Evidence for the appendix: screenshots of each invitation sent and each reply (no recording, no photos, per the supervisor on 6 Dec) **[ask: which appendix letter]**.

### 5.4 Summary: how many tests, what passed, what the UAT showed.

---

## 6. Chapter 6: Conclusion

Guideline outline: Critical Evaluation, Limitation, Recommendation (number them 6.1-6.3).

### 6.1 Critical evaluation
- **Against the 4 objectives:** one row each with the evidence (objective, what was done, proof: file, test, UAT result). Be honest about objective 4 (effectiveness): the UAT measures usability and acceptance, not a change in procrastination.
- **Against the five requirements:** FR1 pairing (`pairing_service.dart`, tests P1-P5, UAT tasks), FR2 status sync (`session_service.dart`, shared flame), FR3 cross-platform (Android tested; web for testing; iOS builds, not tested on a phone, so say "partly"), FR4 durations and history, streak (custom presets 5-120 min focus, 1-30 break, 1-8 cycles), FR5 optional messages (5 fixed messages, both must opt in, off by default).
- **Contribution:** a working anonymous body-doubling app with a derive-the-timer design; privacy by design; SDG 4 link (IR 4.2).
- **Strengths (only those you can prove):** tested logic (351 tests, 88 rules checks), clear separation of pure logic, no free text, derive-not-store timer, accessibility checks, documented changes with the supervisor's approval.
- **Part 2 change log** (a table): original constraint, change, date, who approved: Friends page (4 Dec, supervisor), new identity (26 Nov), required email confirmation (28 Nov), quick messages (survey), Study hall and pact (6 Dec).

### 6.2 Limitations (each must have a matching recommendation in 6.3)
From `README.md` "Known limitations", HANDOFF "Known limits", `uat_plan.md` section 10 **[verified]**:
1. Rules cannot fully stop a malicious client (overwrite another waiting slot, write another's match pointer, no rate limit).
2. Email confirmation is checked in the app, not by the rules; an unconfirmed address exists until confirmed or deleted.
3. Custom durations match only identical settings; smart matching widens after 30 s.
4. No push notifications: an invite is seen only while the app is open; Everyone list has no paging.
5. iOS builds but was not tested on an iPhone; TalkBack and VoiceOver not tested on the newest screens.
6. The study hall was never run on three real phones before the UAT; UAT used the researcher's devices for partner seats.
7. Small UAT (3 testers), Android only, the survey sample skewed to ages 18-23.
8. Effectiveness against procrastination was not measured (needs a longer study).
9. Free tier scale (Spark plan) and no offline mode.

### 6.3 Recommendations
One recommendation per limitation: move matching to Cloud Functions; check email in the rules or with a function; paging; push notifications; iOS device testing; a longer study with a control group; and so on. Do not recommend things already built.

---

## 7. References (APA 7)
- Every citation in the text must be in the list and the reverse. Use only real, checked sources. Start from the IR list (about 22 entries), replace or supplement old ones (section 2), add technical sources for Flutter, Firebase and testing practice, and the UAT method (for example a usability scale if you use one in the discussion). Websites are discouraged by the guideline; keep them for product names only.
- Check every DOI opens. I can verify each reference against its source if you send the list.

---

## 8. Appendices (order and letters follow the guideline)

| Letter | Content | Status and source |
|---|---|---|
| A | PPF (title registration), all pages as screenshots | From the earlier submission **[ask]** |
| B | Ethics forms (fast track) | From the IR (the survey form). If the UAT needs a form too **[ask the supervisor]** |
| C | Six log sheets (3 from semester 1, 3 from semester 2) | Meeting of 4 Dec 2026 is the first of semester 2: record "Friends page approved" **[ask]**. Two more meetings needed before submission |
| D | A3 poster, full colour | Header: APU logo, title, name, student number, programme, supervisor and second marker with titles. Content: introduction, objectives, problem, methodology, screenshots, conclusion |
| E | Gantt chart | IR chart plus Part 2 chart (dates in section 1.8) |
| F | Sample code screenshots | From `docs/code_excerpts.md` (line numbers are given) |
| G | Respondent demographic profile | The 31 survey respondents (IR Appendix E) and the UAT testers (pseudonym, gender, age range, occupation or student status) from `docs/uat_results_template.md` |
| H | Turnitin report, first two pages | Similarity below 20% (and AI below 30%). Run it on the finished report |
| Extra | UAT evidence (invitations, replies) | Ask the supervisor which letter |

---

## 9. Cross-reference tables to build (the evaluator checks these)

### 9.1 Objective to evidence
| Objective (IR 1.4) | Evidence |
|---|---|
| 1 Review standalone tools | Chapter 2.3, comparison table |
| 2 Pairing and sync algorithm | `pairing_logic.dart`, `pairing_service.dart`, `timer_logic.dart`; tests P1-P5, T1-T9; sequence S1; activity A1 |
| 3 Flutter app with real-time backend | 74 Dart files; release APK 55,560,226 bytes (SHA-256 `779361281daca1c471def8588295aa710509fc95cce09837c20e4c8777a5d0ff`) **[verified in `uat_plan.md`]**; rules deployed |
| 4 Assess effectiveness with user feedback | UAT results (5.3.2) |

### 9.2 Requirement to feature to test to screen
| FR | Feature | Code | Tests | Screens |
|---|---|---|---|---|
| FR1 | Anonymous 1:1 pairing, guest start | `auth_service.dart`, `pairing_service.dart` | P1-P5, e2e | 01, 04 |
| FR2 | Real-time status, synchronized timer | `session_service.dart`, `timer_logic.dart`, `flame_logic.dart` | T1-T9, flame tests | 05, 06, 08, 08b |
| FR3 | Cross-platform | Flutter, `ios/`, `android/`, web build | build checks | partly verified |
| FR4 | Durations, history, streak | `preset.dart`, `history_service.dart`, `streak_logic.dart` | preset, streak tests | 03, 11, 12 |
| FR5 | Optional quick messages | `quick_logic.dart` | quick tests | 06c, 07 |
| Part 2 | Friends, invites, buddy streak, smart matching, insights, Study again, Weekly pact, Study hall | `friends_service.dart`, `friends_logic.dart`, `pact_logic.dart`, `hall_logic.dart`, `hall_service.dart`, `insights_logic.dart` | friends, buddy, pact, hall tests; rules R-series | 22-35 |

### 9.3 Survey finding to design decision
- 87.1% open to anonymous pairing (Yes or Maybe) -> FR1.
- 67.7% prefer chat, only 19.4% prefer no chat -> FR5 fixed opt-in messages instead of free chat.
- 67.7% chose real-time status sync as a top feature -> FR2.
- 45.2% each for custom durations and history or streak -> FR4.
- 58.1% agree that someone "with them" would help -> body doubling as the core idea.
(All from IR 3.4, Figures 35-38 **[verified]**.)

---

## 10. Viva questions to prepare (answer each in two minutes, aloud)

1. Why Realtime Database and not Firestore? Why a transaction for pairing? What happens if two students tap at the same moment?
2. How do two phones show the same time without storing the countdown? What is `serverTimeOffset`?
3. What does `onDisconnect` do, and what if the app is killed?
4. Walk through `decideHall`: why can the third student start the session for everyone?
5. How does an invite stay safe when A cancels while B accepts?
6. What do the security rules protect, and what can a malicious client still do?
7. Why a guest-first design, and how does `linkWithCredential` keep the history?
8. Why no free chat, and what did the survey say? Why quick messages anyway?
9. Why did the design change to Two Lamps? How do you know the contrast is enough?
10. What is tested by unit tests, what only by the UAT, and what was never tested?
11. Why did the scope grow after the IR (Friends page)? Who approved it?
12. What would you do first with more time (limitations and recommendations)?
13. Which diagram shows X, and why did you choose that notation?
14. How did you use AI tools, and what did you write and decide yourself? (Answer truthfully; know your university's rule.)

---

## 11. Open items that need the student

1. The IR feedback (for the 10 marks on improvement).
2. IDE, hardware and operating systems actually used (2.4).
3. Dates of the semester-2 supervisor meetings and the two missing log sheets.
4. Which appendix letter holds the UAT evidence, and whether a tester signature is needed (the guideline sample has one).
5. UAT results (9-10 Dec): fill only real data.
6. Whether the supervisor accepts the reworded objective 1.
7. Exported PNGs of the hand-drawn diagrams and the final A3 poster.

---

## 12. Plan until submission (16 Dec 2026, 11:59 pm)

| Day | Work |
|---|---|
| 8 Dec | Outline and fact check (this file); UAT replies |
| 9-10 Dec | UAT sessions; write Chapters 1-3 updates |
| 11 Dec | Write Chapter 4 (diagrams in place, screenshots, code); fix any UAT failure |
| 12 Dec | Write Chapter 5 with real results; Chapter 6 |
| 13 Dec | Abstract, acknowledgement, references; appendices A-C, E, G |
| 14 Dec | Poster (D), code screenshots (F); full read; send chapters for fact check |
| 15 Dec | Turnitin (H), fix, final APK check, repository and demo video link |
| 16 Dec | Submit three files (report, code link file, video link file); message the supervisor and second marker |
