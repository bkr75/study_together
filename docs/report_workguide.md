# Report work guide: what to do, in what order, step by step

**What this file is.** A to-do manual for finishing the final report in `C:\Users\user\Downloads\FYP\FYP_Final_Report_working.docx` (the IR copy with the new Chapters 4-6 skeleton and Appendices A-H). It says **what to change, where, how to insert each figure and table, which file each picture comes from, and which points to write under it**.

**What this file is not.** It is not report text. The university fails AI-written text (Turnitin AI below 30%, similarity below 20%) and AI-drawn diagrams. So under every figure you get **points to cover and where the facts are**; you write the sentences in your own words. Do not paste anything from this file or from the other `docs/` files into the report.

Related files (do not repeat them here, open them when a step points to them): `docs/report_outline.md` (the full skeleton and viva questions), `docs/report_support.md` (evidence index), `docs/uml_facts.md`, `docs/code_excerpts.md`, `docs/test_cases.md`, `docs/uat_plan.md`, `docs/uat_results_template.md`, `docs/figma/README.md`.

Facts marked **[verified]** were checked in the code or the docs on 8-9 Dec 2026. **[ask]** means only you (or your supervisor) can answer. **[re-check]** means a number that can change before submission.

---

## 0. The rules that protect your marks

1. **You write every sentence. I do not write report prose.** My part: structure, fact points, fact-checking, finding mistakes, answering questions.
2. **Never invent a result.** Test and UAT tables stay empty until the real session happened. A wrong number found by the examiner costs more than an empty cell.
3. **Draw every diagram yourself** (draw.io). Explain every diagram in the text: what it shows, who or what is in it, the main path, where it is in the code.
4. **Past tense for what was done.** The IR is in future tense ("will be developed"). The final report describes finished work: change "will" to "was/were" wherever it describes the app, the tests or the method (see section 3, step 9).
5. **Every claim has a source.** A number comes from a file in this repository, a test, the UAT, or a reference. If you cannot point to it, remove it.
6. **Cite properly.** APA 7. Every in-text citation is in the reference list and the reverse. References from the last 5 years; old ones only when they are the original source of a theory (about 2-5% of the list).
7. **Be honest about AI use.** Know your university's rule and be ready to say what you wrote and decided yourself (viva question 14 in `report_outline.md`).
8. **Counts change.** Re-run before submission (section 12) and update every place a number appears (351 tests, 88 rules checks, 74 Dart files, about 13,700 lines **[re-check]**).

---

## 1. Work plan until submission (Wed 9 Dec to Wed 16 Dec, 11:59 pm)

Aim to submit **on 16 Dec before noon**. The link closes at 1 am, there is no extension.

| Day | Do | Done when |
|---|---|---|
| **Wed 9 Dec (today)** | UAT sessions (if testers replied). In the evening: Chapter 1 edits (section 3). Send me Chapter 1 for fact-check | Chapter 1 is in past tense, scope updated |
| **Thu 10 Dec** | UAT sessions. Chapter 3 edits (section 5). Start Chapter 2: replace old references (section 4); we search real papers together | Chapters 1 and 3 sent to me |
| **Fri 11 Dec** | Chapter 4, part 1: 4.1-4.4. Export all diagrams, draw the architecture diagram, write 5 use case specifications | 4.1-4.4 complete with figures |
| **Sat 12 Dec** | Chapter 4, part 2: 4.5 (14 subsections), 4.6 (12 code samples), 4.7. Chapter 2 finished | Chapter 4 complete |
| **Sun 13 Dec** | Chapter 5 (plan tables, then real results from the UAT), Chapter 6 | Chapters 5 and 6 complete |
| **Mon 14 Dec** | Abstract (last), acknowledgement, references list, appendices A, B, C, E, G; poster (D); code screenshots (F). Send Chapters 2, 4, 5, 6 for fact-check | All parts exist |
| **Tue 15 Dec** | Apply my fact-check notes. Update table of contents and lists. Turnitin (H). Final APK check, GitHub link file, demo video link file. Print-preview the whole report | Turnitin below 20% / AI below 30% |
| **Wed 16 Dec** | Last read, convert to PDF if required, upload the three files, message the supervisor and the second marker | Submitted |

If the UAT sessions slip, only 5.3.2, the UAT sentence in 6.1 and the abstract wait for them. Everything else does not.

---

## 2. How to do the Word work (one time, then repeat)

Work in a **copy** of the working file for each big step (`..._working_v2.docx`). Save often.

**Delete the placeholders.** Every yellow `[TO DO, delete this line]` paragraph is an instruction. Read it, do it, delete it. Use Find (Ctrl+F) for `TO DO` at the end: zero hits left.

**Headings.** Use the Styles gallery: Heading 1 for chapters, Heading 2 for 4.1, Heading 3 for 4.2.1, Heading 4 for 4.2.1.1. The headings are already there. Never format a heading by hand (bold and big font): the table of contents is built from the styles.

**Insert a figure.**
1. Put the cursor on an empty paragraph, centre it.
2. Insert > Pictures > This Device. Layout: **In Line with Text**.
3. Width 14-15 cm (page text width). For a tall diagram set the height to at most 20 cm.
4. Click the picture. References > **Insert Caption**. Label: **Figure**. Position: **Below selected item**. Type the title after the number (`: Use case diagram of Study Together`). The IR already numbers figures 1-39 in one sequence; the new ones continue from Figure 40 automatically.
5. In the text, refer to it with References > **Cross-reference** > Figure > "Only label and number". Never type the number by hand.

**Insert a table.** Insert > Table. Caption **above** the table (Insert Caption > Label **Table** > Above selected item). Header row bold, and Table Layout > **Repeat Header Rows** so it repeats on every page. For the 7-column test tables use a landscape section (Layout > Breaks > Next Page, then Orientation > Landscape for that section only) or font size 9.

**Side-by-side images (wireframe left, real screenshot right).** Insert a table with 2 columns and 1 row, no borders, put one picture in each cell (width about 6.5 cm each), caption below the table as one figure: `Figure N: Home screen, wireframe (left) and implemented screen (right)`.

**Code samples.** Paste the code in a one-cell table or a paragraph with a light grey shading, font Consolas 9 pt, single spacing, no justified alignment. Above it: `Name of program: xxx.dart`. Below it: 3-5 lines of description. Keep it to about 10-25 lines; longer excerpts go to Appendix F as screenshots.

**Exporting a diagram from draw.io.** File > Export as > PNG. Zoom 200%, border width 10, **white background** (untick Transparent). Untick "Include a copy of my diagram" only if you do not want the editable XML inside the picture (leave it ticked, it is harmless). The class diagram has two pages: export each page on its own (Selection/Page: **Current page**), then repeat on the other page. Keep `UML-master.drawio` as your source file.
Ready PNGs already in the FYP folder: `A1-find-a-partner.png`, `A3-create-account-confirm-email.png`, `A5-join-a-study-hall.png`, `S1-pairing.png`, `S3-end-early-partner-told.png`, `S5-create-account-confirm-email.png`, `S7-invite-a-friend-to-study.png`. **Still to export:** UC0, class diagram page 1 (core) and page 2 (social). **Still to draw:** the architecture block diagram (section 6, 4.2.1).

**At the very end (15 Dec).** Click inside the table of contents > Update Field > **Update entire table**. Do the same for the List of Figures and the List of Tables (right-click each > Update Field). Then Ctrl+A, F9 to refresh cross-references. Check that "CHAPTER 4 CONCLUSION" (an old IR line) is gone from the contents.

---

## 3. Chapter 1: Introduction (edit the IR text)

Goal: the chapter must describe the project **as built**, and it must show the improvement after the IR feedback (10 marks). **[ask]** Send me the IR feedback so every comment gets a visible fix. Below, each row is a place in the file, what to change, and the fact that justifies it.

| Where (heading) | What to change | Facts and sources |
|---|---|---|
| 1.1 Introduction | Keep the four paragraphs. Add one short paragraph at the end: the app now exists, what it is, and what the report contains | Flutter + Firebase, Android release APK, 74 Dart files, about 13,700 lines in `lib/` **[verified, re-check]** |
| 1.2 Problem Background (1.2.1-1.2.4) | Keep. Check every statistic has a reference. If a reference is older than 5 years, add a newer one next to it (section 4) | IR reference list |
| 1.3 Project Aim | Keep the sentence as it is. Do not add features to the aim | The title and aim are locked by the PPF; changes are only written in the report |
| 1.4 Objectives | Keep 4 objectives. Add a **measure** to each (for example "all unit tests pass", "at least 3 students complete the UAT"). Objective 1 starts with "To review", which is a task, not a result: **[ask]** the supervisor whether to reword it | 351 unit tests, 88 rules checks, UAT with 3 testers |
| 1.5.1 Tasks to be Executed | Past tense. Add the tasks that really happened: UAT, security rules tests, Friends and Study hall work | `docs/report_notes.md` (one section per phase) |
| 1.5.2 Constraints | **Bullet 1 is no longer true** ("no desktop or web client"): a web build exists only for two-client testing; iOS builds but was never tested on an iPhone. **Bullet 2** (scheduling in advance) is still true: invites last 2 minutes and need the friend online. Bullets 3-5 stay true ("no chat" holds: only a fixed list of 5 messages, opt-in by both) | README, `CLAUDE.md` sections 1-3 |
| 1.5.3 What Will Be Done | Rename to "What Was Done". Add: optional email account (guest first), 5 preset quick messages (FR5), Friends page with friend code, requests and an opt-in Everyone list, invite a friend, buddy streak, smart matching ("Working on"), focus insights, Study again, weekly pact, study hall of 3 | `CLAUDE.md` section 3 table |
| 1.5.4 What Will Not Be Done | Two bullets changed, **on different dates and with different approval**. (1) "No public profile/social features": the Friends page was added on **4 Dec 2026** and the supervisor **approved** it at the meeting (`docs/HANDOFF.md`). (2) "No group sessions beyond pairs": the study hall (3 students) was added on **6 Dec 2026** at **your** request ("do all three") after the supervisor said the app needed stronger features; **no explicit approval of the hall is recorded** **[ask: did she approve it at a meeting or by message? If not, write it as your own decision that follows her request]**. Study again and the weekly pact came the same day (6 Dec). Write each as a documented change: what the IR said, what changed, the date, the reason. Keep true: no free chat, no offline mode, no push notifications. "No AI-based matching" is still true: smart matching is a simple rule on the same "Working on" value | `CLAUDE.md` section 3 (Phase 11, 11.1-11.3, 12), `docs/HANDOFF.md` |
| 1.5.5 Assumptions | Keep. Add an honest note under the "enough students online" bullet: for the UAT the moderator played the partner, so the real-world waiting time was not measured | `docs/uat_plan.md` |
| 1.5.6 Limitations | **The last bullet is false now** ("the system has not yet been implemented or tested"). Replace it with the real limits (see 6.2 list in section 9). Keep the survey-sample limit (31 respondents, mostly 18-23) | `docs/report_outline.md` section 6.2 |
| 1.6 Potential Benefits | Do not claim a measured increase you did not measure ("a measurable increase in completed sessions"). Reword to what the UAT and the app can show, and say what a longer study would be needed for | UAT results (real only) |
| 1.7 Overview of the IR | Rename to **"Overview of the FYP Documentation"** (the guideline title). Rewrite for **six** chapters (the IR ends at "Chapter 4 Conclusion"): Ch.1 introduction, Ch.2 literature review, Ch.3 methodology, Ch.4 design and implementation, Ch.5 results and discussion, Ch.6 conclusion | Section list of the working file |
| 1.8 Project Plan | Keep Table 1 (IR plan) but rename it "Part 1". Add a Part 2 table with real dates. Full Gantt goes to Appendix E | First commit 24 Nov; Two Lamps identity 26 Nov; Phase 10 and required email confirmation 28 Nov; supervisor meeting and Friends 4 Dec; Study hall 6 Dec; feature freeze 8 Dec; UAT 9-10 Dec; submission 16 Dec **[verified from `git log`, HANDOFF]** |

---

## 4. Chapter 2: Literature review (keep the IR, fix what became wrong)

### 4.1 References (the biggest task here)

1. Copy the IR reference list into a spreadsheet: author, year, used in which section.
2. Mark every reference from **before 2021**. About 14 are old: Zeigarnik 1927, Zajonc 1965, Ainslie 1975, Short 1976, Ryan and Deci 2000, Garrison 2000, Chu and Choi 2005, Steel 2007, Leroy 2009, Fogg 2009, Stothart 2015, UN 2015, Almalki 2020, Limone 2020 **[verified in the IR]**.
3. Keep an old one only if it is the **original source** of a theory (for example Zeigarnik, Zajonc, Steel). For each such claim add one recent source (2021-2026) next to it.
4. Topics to search (real papers only, never invent): Pomodoro in education, body doubling, procrastination after 2020, social presence in online study, anonymous peer co-working, streaks and gamification effects, SDG 4 progress report. **We do this together: tell me when you are ready and I search and check each DOI with you.**
5. Check every DOI opens. Check every in-text citation is in the list and the reverse.

### 4.2 Sections that are now wrong or incomplete

| Section | Problem | Fix |
|---|---|---|
| 2.2.x (domain research) | Fine as theory | Optional short additions only if you have a source: shared presence without chat, micro-commitment (weekly pact), small-group study (hall of 3), privacy by design. No source, no paragraph |
| 2.3.6 Comparison of Similar Systems (Table 3) | Study Together is not in the table | Add one row with **only features that exist**: anonymous 1:1 pairing, synchronized timer, status only, opt-in preset messages, streak, friends, study hall of 3, no chat, no camera, free |
| 2.3.7-2.3.9 | Lessons learned and market validation | Add 2-3 sentences "what this project adds", without claiming more than was tested |
| 2.4.1 Proposed System Architecture (Figure 9) | It is the **proposed** architecture from the IR | Keep it, but say it was the proposal and point forward to Section 4.2.1 for the final architecture |
| 2.4.2 Software Requirements | List is incomplete | Add what was really used: Git and GitHub (118 commits), Firebase CLI and Emulator Suite (rules tests), Codemagic (iOS build), draw.io (diagrams), Figma (wireframes, built on 8 Dec). IDE **[ask]** |
| 2.4.3 Hardware Requirements | Generic | Replace with the real development PC (Windows 11) and the real phones and emulator used **[ask]** |
| **2.4.4 State Management Approach** | **Contradicts the app.** The IR says Provider was selected. The app does **not** use `provider` or Riverpod or BLoC: it uses `StatefulWidget` + `StreamBuilder` and pure-logic files **[verified: `pubspec.yaml`, no `package:provider` in `lib/`]** | Rewrite to what was built. Explain honestly that the three options were considered and the built-in approach was enough because the shared state is small and comes from database streams. An examiner will check this against the code |
| 2.4.5 Data Privacy | Says partners are identified only by a temporary session id, never by Firebase account details | Be exact. The anonymous sign-in **uid is never shown on any screen**, but it **does reach your partner's phone** (the session's `members` map is readable by both members) and it is **saved in your own history** as `partner` (Phase 11.1, buddy streak; private like the rest). What the partner sees on screen: a nickname (account users) or "Anonymous student", plus status. Also: friends use a 6-character code; minimum data; delete my data; fixed lists instead of free text (`CLAUDE.md` section 5, `database.rules.json`, `lib/models/history_entry.dart`) |
| 2.4.6 Testing Strategy | Promises three automated levels and system testing on iOS | Update to what exists: unit and widget tests (351), security rules tests on the local emulator (88 checks), a developer end-to-end test on 6 Dec (30 checks), and the UAT. There is **no** `integration_test` folder **[verified]**; iOS was not tested on a phone |
| **2.4.7 Version Control** | Promises a feature-branch workflow | **All 118 commits are on `main`, one branch** **[verified]**. Rewrite to what happened (small commits on main, one phase at a time, pushed to GitHub) |
| **2.4.8 Notification and Engagement Design** | Promises push notifications at pairing and session end | **Not built, out of scope.** Rewrite: no push; invites appear only as an in-app banner while the app is open; push is a recommendation in 6.3 |
| 2.4.9 Accessibility | Says TalkBack and VoiceOver | True for labels and contrast tests (`test/contrast_test.dart`); say that TalkBack and VoiceOver were **not** tested on the newest screens |
| **2.4.10 Scalability and 2.4.11 Cost Analysis** | **The IR numbers are wrong.** It says 10,000 simultaneous connections and 20,000 data transfer a month. The Spark (free) plan of Realtime Database is **100 simultaneous connections, 1 GB stored and 10 GB downloaded per month** (Firebase pricing page, checked on 9 Dec 2026: https://firebase.google.com/pricing; the limits page https://firebase.google.com/docs/database/usage/limits also states 100 for Spark) | Replace the numbers and cite the page (APA, with the date you accessed it). Say what 100 connections means for a real launch: about 100 students online at once across Home, waiting, sessions and halls, which is enough for the UAT and a demo but not for a campus. This feeds limitation L9 |
| 2.4.12 Deployment, 2.4.13 Safety | Mostly still true | Check each sentence against the app. Deployment: release APK shared by link. Safety: report partner, no free text, leaving ends the session |
| 2.4.14.2 Backend | Realtime Database vs Firestore | Still true. Add the reasons that came from the build: transactions on one node, `onDisconnect`, `.info/serverTimeOffset` (`docs/report_notes.md`) |
| 2.5 Summary | | Two or three sentences leading into the methodology |

---

## 5. Chapter 3: Methodology (keep the IR, add what really happened)

| Where | What to do | Facts and sources |
|---|---|---|
| 3.2.1-3.2.3 | Keep (SDLC, Waterfall, Spiral, Scrum, Table 4) | |
| 3.2.4 Chosen Methodology | Keep. Past tense | |
| **3.2.5 Application of Scrum** | **Rewrite with the real sprints.** The IR lists "notification polish", which was not built: remove it. Add a table "Phase / what was built / date" built from `git log` and `docs/report_notes.md`: 1 skeleton, sign-in and home; 2 pairing queue; 3 session and timer; 4 history, streak, report; 5 custom durations and quick messages; 6 optional account; 7-9 "Two Lamps" identity and layout; 10 room light, shared flame, live streak, share; 11 Friends (and 11.1 buddy streak, 11.2 smart matching, 11.3 insights); 12 Study again, weekly pact, study hall. Say honestly that the supervisor was the stakeholder at the meetings in the log sheets **[ask: dates of the three semester-2 meetings]** | `docs/report_notes.md`, `git log`, `CLAUDE.md` section 3 |
| 3.3 Data Gathering | Keep (survey: Google Forms, 19 questions, sections A-D, ethics fast track; 31 valid of 34). Add one paragraph: Part 2 had a **second data gathering, the UAT** (3 student testers, one-to-one sessions, task sheet and a Google Form with 1-5 ratings). Describe it fully in 5.2.2 | `docs/uat_plan.md` |
| 3.4.1-3.4.5 | Keep, with the IR's honest limits (sample skew to 18-23 = 83.9%, undergraduates = 67.7%, one question with broken branching) | IR figures 21-39 |
| **3.4.6 Final List of User Requirements** | Keep FR1-FR5. Add a new table **"Requirements added in Part 2 and why"**: preset quick messages (FR5) because 67.7% prefer chat; Friends page because the supervisor approved it on 4 Dec; Study again, weekly pact and study hall (6 Dec) because she asked for stronger features; "Working on" and weekly pact because of the survey comment about shared goals | `docs/report_notes.md` phases 10.6 and 12; supervisor meeting 4 Dec |
| 3.5 Summary | Update to mention the UAT | |

---

## 6. Chapter 4: Design and implementation (the largest part)

Order of work inside the chapter: 4.2 diagrams first (they are ready), then 4.3, 4.4, 4.5, 4.6, then 4.1 and 4.7 last. For **every** figure use the same four-part pattern under it, as separate short paragraphs in your own words:
**(a)** what the figure shows and why it is needed, **(b)** the elements or steps in it, **(c)** the main path or the key rule, **(d)** where it is in the code or the data.

### 4.1 Introduction
Points: what the chapter contains (design, database design, interface design, implementation screens, sample code); the development model is object-oriented design with Scrum; the class diagram is the database design for Firebase (NoSQL has no tables); every diagram was drawn by you.

### 4.2 Design

| Section | Figure | Source file | Caption (label only) | Points to cover under it (facts from) |
|---|---|---|---|---|
| 4.2.1 System Architecture | **Draw it now** (layered block diagram) | draw.io, new page in `UML-master.drawio` | `Layered architecture of Study Together` | Layers top to bottom: screens (21 files), services (30 files: pairing, session, friends, hall, history, settings, auth, lit), pure logic files (`timer_logic`, `pairing_logic`, `streak_logic`, `friends_logic`, `pact_logic`, `hall_logic`, `insights_logic`...), models (7), widgets (11), theme (3), then Firebase Authentication and Realtime Database. Rule: logic without Firebase so it can be unit tested **[verified, re-count]** |
| 4.2.2 Use Case Diagram and Specifications | UC0 (export PNG) | `UML-master.drawio`, page UC0 | `Use case diagram of Study Together` | Actors: Student, Guest student, Account student, Partner, Firebase Authentication, Firebase Realtime Database. The 8 social use cases need an account with a confirmed email and a nickname; the study hall is open to guests. Explain each `<<include>>` and `<<extend>>` as drawn. Facts: `docs/uml_facts.md` sections 1-2 |
| 4.2.2 Specifications | Tables (one per use case) | `docs/use_case_specifications.md` | `Use case specification: <name>` | Already written for 6 use cases (UC2+3, UC12, UC14, UC20+22, UC21, UC23): rewrite the text in your words and keep the same columns. **Write 5 new ones** (facts in `uml_facts.md` section 3): Add friend by code, Invite a friend to study, Join study hall, Study again, Set weekly pact. Columns: ID, name, actor, trigger, preconditions, main flow, alternative flows, postconditions, data written |
| 4.2.3 Activity Diagrams | A1, A3, A5 | `A1-find-a-partner.png`, `A3-create-account-confirm-email.png`, `A5-join-a-study-hall.png` | `Activity diagram: find a partner` etc. | A1: `decide` returns wait, match, alreadyWaiting or overwriteStale; a slot older than 120 s is stale; the queue key is `{presetId}_{intent}` first and widens to `{presetId}` after 30 s. A3: guest to account, `linkWithCredential`, confirmation mail, resend with a 60 s wait. A5: `decideHall` with 3 branches, stale seats, `refreshSeat` every 30 s, reconnect, cancel (`hall_logic.dart`, `hall_service.dart`). **Check before you export:** `decideHall` and `decide` are functions that run **on the phone** inside the transaction; Firebase only stores the value and commits it. In A5 the box "Run transaction ... decideHall ignores seats older than 120 s" sits in the Firebase lane: keep "Run transaction on hall/{presetId}" there, and put "decideHall ignores seats older than 120 s" in the Student (app) lane. **A1 and S1:** add the step "remove `matches/{me}` (old pointer)" **before** "listen to `matches/{me}`" (`clearOldMatch`, added 8 Dec in `waiting_screen.dart`) |
| 4.2.4 Sequence Diagrams | S1, S3, S5, S7 | `S1-pairing.png`, `S3-end-early-partner-told.png`, `S5-create-account-confirm-email.png`, `S7-invite-a-friend-to-study.png` | `Sequence diagram: pairing` etc. | S1: `runTransaction` on `queue/{p}/waiting`, then one atomic `update` of the session and both `matches/{uid}`. S3: `endSession` writes `states/{uid}`, `status`, `endedBy`; the partner's phone sees it and shows "partner left". S7: invite node with 2-minute life; accept and cancel are decided by one transaction (`friends_service.dart`: `sendInvite`, `acceptInvite`, `cancelInvite`). **S3:** also show that when B taps either button of the "partner left" dialog, B's screen calls `endSession()` (since 8 Dec). **S1:** add `clearOldMatch(A)` / `remove matches/A` before `listen(matches/A)` (and the same for B). Real function names are in `docs/uml_facts.md` section 5 |
| 4.2 closing | Text only | | | "Design decisions" that the examiner asks about: the timer is **derived, not stored** (only `startedAt` is saved; each phone computes the phase from the server clock offset, `timer_logic.dart`); pairing uses a **transaction** so nobody is matched twice; `onDisconnect` removes stale slots and marks leavers; privacy: no free text, partner sees only status and nickname |

**Decision still open:** A3 and S5 both show "create account", a normal flow. This guide keeps **all 9 diagrams in 4.2** so no work is lost. If you prefer to move A3 and S5 to an extra appendix (Appendix I), delete their two sub-sections here and tell me; I will update this file. Either way is acceptable; the supervisor can confirm if you ask her one question.

### 4.3 Database design

| What | Figure or table | Points (facts from) |
|---|---|---|
| Class diagram page 1 (core) | `Class diagram of the core data model` (export from `UML-master.drawio`) | users/history, settings, queue, matches, sessions with members, reports, lit. `hall` flag on Session, `partner` on HistoryEntry, 2..3 members. Explain multiplicities and why each link is a stored id (Realtime Database is a JSON tree: no foreign keys). `docs/uml_facts.md` section 6 |
| Class diagram page 2 (social) | `Class diagram of the social data model` | PublicProfile, Code, FriendRequest, Invite, Pact, Friend, Hall, HallSeat. Types fixed: `lastDay` and `day` are String, `badges` is int |
| Data model | One table (path, content, who writes, who reads) | `CLAUDE.md` section 5. Do not paste: reduce it to your own table of the 12-15 most important paths |
| Security rules | Text + the excerpt in 4.6.6 | `database.rules.json`: who reads and writes each node; validation of values; write-once fields (outcomes, kudos); account-only social nodes (`auth.token.email`). Rules checked by **88 cases** on the local emulator (`tool/rules_check.mjs`, R01-R88) and deployed on 6 Dec 2026 **[verified: HANDOFF]** |
| Honest limit | One paragraph | Rules cannot fully stop a malicious client (it can overwrite another waiting slot, no rate limit). Point to 6.2 |

### 4.4 Interface design

**4.4.1 Design identity and reasoning.** Pictures: `docs/figma/design-system/` (colours, type, components): one or two figures. Points: the first design (Nunito, cream and coral) was replaced on 26 Nov 2026 by "Two Lamps" (`DESIGN.md` section 2: contrast, generic look). Idea: two lamps on one table at night; yours amber, your partner's seaglass; glow equals status; nobody sees the other student, only their light. Rules with reasons: one filled button per screen, 48 dp touch targets, contrast tables (`test/contrast_test.dart`), no progress ring (time as a pool of light), a reduce-motion switch, fixed lists instead of free text. Write the change as a documented design decision.

**4.4.2 Wireframes and navigation.** Pictures: `docs/figma/flows/` has 9 overview images. Use **4**: `flow-2-home-pairing.png`, `flow-3-study-session.png`, `flow-8-friends.png`, `flow-9-study-again-pact-hall.png` (big figures, one per page is fine). The other five stay in the repository; mention the repository path. **Be honest about how the wireframes were made:** built in Figma on 8 Dec 2026 from `DESIGN.md`, the app code and the real screenshots, with Claude's help (`docs/figma/README.md`). Do not say hand-drawn. Navigation: describe the screen map from `docs/uml_facts.md` section 8 (tabs Home, Journey, Friends, Profile; the session flow is immersive without the tab bar). Optional: one block figure of the navigation drawn by you. Accessibility: labels on every control, colour never the only signal, 4.5:1 contrast, screen-reader text for the lamps.

### 4.5 Implementation (screenshot beside wireframe)

Pattern for **each** subsection: one side-by-side figure (wireframe left, real screenshot right, one caption) and 3-5 lines in your words: what the user sees, why it is designed this way, which requirement it meets, which function or file makes it work. Real screenshots are in `docs/screenshots/`, the Figma screens are in `docs/figma/screens/` (pairs in the table in `docs/figma/README.md`).

| Sub-section | Real screenshots | Figma screens | Requirement | Points to build the text from |
|---|---|---|---|---|
| 4.5.1 Welcome and guest start | `01_welcome` | `02-welcome` | FR1 | guest-first: anonymous sign-in, no form |
| 4.5.2 Home and session length | `02_home` (shows the Hall button), `03_custom_session` | `05-home`, `06-custom-session-sheet` | FR4 | presets 25/5 and 50/10 plus custom (focus 5-120 step 5, break 1-30, cycles 1-8); the preset id holds all three values so only identical settings match; "Working on" row |
| 4.5.3 Finding a partner | `04_waiting` | `07-waiting`, `08-still-looking`, `09-someone-sat-down` | FR1 | `findPartner` transaction, `onDisconnect` removes the seat, stale after 120 s, refresh every 30 s |
| 4.5.4 Synchronized session and partner status | `05_session_focus_calm`, `06_session_focus_controls`, `06b_session_partner_streak`, `08_session_break_breathe` | `10-ignition-3-2-1`, `11-focus`, `12-break-breathe` | FR2 | derived timer (excerpt 3), 3-2-1 ignition (DESIGN.md 7), status chips Studying / On break / Away / Ended, calm session (DESIGN.md 19), breathe together (DESIGN.md 23), partner's streak shared as a number only |
| 4.5.5 Quick messages | `06c_quick_messages_all`, `07_quick_message_received` | `13`, `14`, `16` | FR5 | fixed list of 5, off by default, both must opt in, only the latest message is kept, 10 s send limit (`quick_logic.dart`) |
| 4.5.6 Shared flame (away) | `08b_partner_away` | `15-partner-away` | FR2 extension | leaving the app during focus writes "away" at once; the partner sees it only after a 10 s grace (`flame_logic.dart`); breaks are for leaving; twin star when nobody left |
| 4.5.7 Ending, partner left, report | `15_end_session_dialog`, `16_report_sheet`, `17_report_sent`, `21_partner_left` | `17`, `18`, `19`, `20` | FR2, report | `endSession`, `onDisconnect` sets "ended", report writes a record and ends the session; **both "partner left" buttons now close the session** (fix of 8 Dec, commit `4f5eecb`) |
| 4.5.8 Summary, check-in, thanks, share | `09_summary`, `10_summary_checkin_thanks`, `38_summary_ended_early`, `20_share_your_night` | `21`, `22`, `23`, `24-share-your-night` | | outcome check-in written once, kudos from a fixed list, the share card is drawn on the phone |
| 4.5.9 Journey, history and streak | `11_home_after_session`, `12_journey` | `25-journey` to `27` | FR4 | history per user, streak and day/week/month statistics, insights from my own history (`insights_logic.dart`) |
| 4.5.10 Account, profile, settings, privacy | `14_create_account`, `36_check_your_email`, `37_sign_in`, `13_profile`, `13b_profile_badges`, `18_settings`, `19_privacy_data`, `19b_privacy_data_more` | `30` to `46` | optional account | guest first, `linkWithCredential` keeps the history, email confirmation required, night sky and badges, delete my data. **Note on the night sky** (Profile): "lamps lit" = finished sessions; small dim stars = ended early; twin star = nobody left. Explain it in one sentence |
| 4.5.11 Friends, requests, Everyone | `22_friends_guest`, `23_friends`, `23b_add_friend`, `23c_friends_empty`, `23d_friend_requests`, `24_everyone`, `25_student_profile`, `25b_student_profile_scrolled` | `47` to `52` | Part 2 | account with a nickname only; friend code; request rules; opt-in Everyone; public summary computed on my phone. Write it as a supervisor-approved change |
| 4.5.12 Invite a friend to study | `26_invite_length`, `27_invite_waiting`, `28_invite_banner`, `29_friend_session` | `53` to `56` | Part 2 | invite lasts 2 min, in-app banner (no push), accept and cancel decided by one transaction (excerpt 8) |
| 4.5.13 Smart matching, Study again, weekly pact | `30_smart_matching`, `31_study_again`, `32_weekly_pact`, `32b_pact_goal` | `07-waiting`, `57` to `60` | Part 2 | same "Working on" first, everyone after 30 s; friend request offered after a full session; pact goal 1-7 sessions, progress counted from each phone's own history |
| 4.5.14 Study hall | `33_hall_waiting`, `34_hall_running`, `35_hall_summary` | `61` to `63` | Part 2 | three students, `hall/{presetId}` queue, the third student's transaction creates the session, leaving sets only my own state |

Screens that exist in Figma but have no real screenshot (launch, no-connection error, empty states) are optional; skip them unless you have a reason.

Screenshots were retaken or added on 9 Dec 2026 (see `docs/screenshots/README.md`). Home in Figma (`05-home`) has no Hall button, the real app has one: say so in the caption or add the button in Figma first.

### 4.6 Sample codes

For each of the 12 headings already in the file: `Name of program: <file> (<what it does>)`, then 10-25 lines of the code, then 3-5 lines of description. All excerpts, line numbers and "points to explain" are in `docs/code_excerpts.md`. **[re-check]** the line numbers against the current files before you copy (the code changed on 8 Dec; `session_service.dart`, `pairing_logic.dart`, `timer_logic.dart` did not change).

| Heading | Excerpt | What the 3-5 lines must say |
|---|---|---|
| 4.6.1 `pairing_logic.dart` | 1 | `decide`: four outcomes, pure, tested P1-P5 |
| 4.6.2 `pairing_service.dart` | 2 | transaction so two students never take one slot; the match is written for both |
| 4.6.3 `timer_logic.dart` | 3 | only `startedAt` is stored; the phase is computed from elapsed time and the server offset |
| 4.6.4 `session_service.dart` | 4 | status writes and `onDisconnect` marks "ended" |
| 4.6.5 `report_service.dart` | 5 | reason from a fixed list, validated, record created |
| 4.6.6 `database.rules.json` | 6 | members only, validated values, write-once |
| 4.6.7 `friends_service.dart` (accept request) | 7 | both friend entries in one update, only while a request exists |
| 4.6.8 `friends_service.dart` (invite) | 8 | the race between accept and cancel decided by one transaction |
| 4.6.9 `pairing_logic.dart` (smart matching) | 9 | same intent first, widening after 30 s |
| 4.6.10 `friends_logic.dart` (buddy streak) | 10 | counted from my own history, no extra data stored |
| 4.6.11 `hall_logic.dart` | 11 | `decideHall`: the third student starts the session for all three |
| 4.6.12 `pact_logic.dart` | 12 | progress counted on each phone from its own history |

Longer versions go to **Appendix F** as screenshots (the TO DO line there says the same).

### 4.7 Summary
Two or three sentences: what was designed, what was built, and that Chapter 5 tests it. Write it last.

---

## 7. Chapter 5: Results and discussion

Main rule from the guideline: the **test plan tables in 5.2 have empty Actual and Status columns**; the **same tables in 5.3 are filled** with the real results. Never fill something that was not run.

### 5.1 Introduction
What the chapter contains: unit tests, security rules tests, developer end-to-end test, UAT.

### 5.2.1 and 5.3.1 Unit testing
1. Open `docs/test_cases.md`. Every section already has `ID | Function/Feature | Test description | Input | Expected result | Actual result | Status`.
2. Group by **program name**, as the guideline example does: `pairing_logic.dart` (P1-P5), `timer_logic.dart` (T1-T9), `streak_logic.dart`, report validation, `history_logic.dart`, `badge_logic.dart`, `preset.dart`, `quick_logic.dart`, `validators.dart`, `friends_logic.dart`, `pact_logic.dart`, `hall_logic.dart`, `insights_logic.dart`, then widget and layout tests.
3. Put the tables in 5.2.1 **without** Actual and Status. Put the same tables in 5.3.1 **with** the real values.
4. Do not paste 351 rows if it becomes unreadable: you may put the full table in an appendix and keep one table per important program in the chapter (pairing, timer, hall, rules). Say so in the text.
5. Add three more parts: **security rules tests** (R01-R88 on the local emulator, `tool/rules_check.mjs`), the **developer end-to-end test of 6 Dec 2026** (30 checks, with "Problems the full test found and what was done"), and the **fixes of 8 Dec** (K1, L1, L2 passed; M1, X1 and W1 are device checks: write their real result after you try them on the phone). State clearly that the end-to-end test is a developer test, not the UAT.
6. Update the count: the TO DO line still says 348; the real run on 8 Dec is **351 passed, `flutter analyze` clean**. **[re-check on 15 Dec]**
7. Discussion points: what the tests cover and what they do not (UI feel, real network, three real phones, iOS, screen readers); bugs the tests or the full test found and how they were fixed (the 7-problem table in `test_cases.md`).

### 5.2.2 UAT plan (template) and 5.3.2 results
- **Plan (5.2.2), written before the results:** who (3 student testers), how (one-to-one sessions; you play the partner and the other two hall seats), when (9-10 Dec), tasks (the 18-task sheet `docs/uat_tester_sheet.md`), acceptance rule (core tasks pass for everyone; at least 90% of answers pass; average rating at least 4 of 5) **[verified: `docs/uat_plan.md`]**.
- **Template tables (empty):** tester profile (pseudonym, gender, age range, student status, phone), the 18 tasks (task, expected result; Actual and Status empty), 1-5 rating table for the interface criteria, Yes/No table for functionality, tester comment. Layout follows the guideline.
- **Results (5.3.2):** fill from the real sessions only: `docs/uat_results_template.md` and the Google Form response sheet. For each task: how many testers passed. Pass rate = passed answers divided by all answers. Average rating = sum of ratings divided by the number of ratings, per criterion. Report every failed task and what you did about it.
- **Discussion points:** where testers hesitated; what was fixed; limits (3 testers, Android only, the partner was the researcher, hall seats were your own devices, no measure of effectiveness against procrastination). Compare the result with the acceptance rule and say plainly if it was met or not.
- **Evidence:** screenshots of every invitation you sent and every reply (no recording and no photos needed, per the supervisor on 6 Dec) **[ask: which appendix letter holds it]**.

### 5.4 Summary
How many tests, what passed, what the UAT showed, one sentence on what was not tested.

---

## 8. Chapter 6: Conclusion (use the headings 6.1-6.3)

The guideline's own table numbers these 4.x by mistake: number them **6.1, 6.2, 6.3**.

### 6.1 Critical evaluation (build four small tables, then write)
1. **Objectives:** one row per IR objective: what was done, proof (file, test, UAT). Be honest about objective 4: the UAT measures usability and acceptance, not a change in procrastination.
2. **Requirements:** FR1 pairing (`pairing_service.dart`, tests P1-P5), FR2 status sync (`session_service.dart`, shared flame), FR3 cross-platform (Android tested, web for testing, iOS builds but is not tested on a phone: say "partly"), FR4 durations, history, streak, FR5 optional messages. Cross-reference table: `docs/report_outline.md` section 9.2.
3. **Part 2 change log:** original constraint, change, date, who approved: Friends page (4 Dec, approved by the supervisor), Two Lamps identity (26 Nov, your decision), required email confirmation (28 Nov, your decision), quick messages (survey), Study again, weekly pact and study hall (6 Dec, your decision after the supervisor asked for stronger features; approval not recorded **[ask]**).
4. **Contribution and strengths** (only what you can prove): a working anonymous body-doubling app with a derive-the-timer design; 351 tests and 88 rules checks; logic separated from Firebase; no free text; accessibility checks; documented changes with approval. Link to SDG 4 (IR 4.2).

### 6.2 Limitation and 6.3 Recommendation (write them as pairs)
Every limitation has a matching recommendation. Build the pair table first, then write each pair as two short paragraphs.

| # | Limitation (facts) | Recommendation for 6.3 |
|---|---|---|
| L1 | Rules cannot fully stop a malicious client (overwrite another waiting slot, write another's match pointer, no rate limit) | Move matching to Cloud Functions; add rate limiting |
| L2 | Email confirmation is checked in the app, not by the rules | Check it in the rules or in a function |
| L3 | Custom durations match only identical settings; smart matching widens after 30 s | A tolerance for close settings |
| L4 | No push notifications: an invite is seen only while the app is open; the Everyone list has no paging | Push notifications; paging |
| L5 | iOS builds but was not tested on an iPhone; TalkBack and VoiceOver not tested on the newest screens | Device testing on iOS; screen reader pass |
| L6 | The study hall never ran on three real phones before the UAT; the UAT used your own devices as partners | A test with real users in all three seats |
| L7 | Small UAT (3 testers), Android only, survey sample skewed to ages 18-23 | A larger, longer study |
| L8 | Effectiveness against procrastination not measured | A longer study with a comparison group |
| L9 | Spark plan: 100 simultaneous connections, 1 GB stored, 10 GB a month downloaded (see 2.4.11); no offline mode | Blaze plan with a budget alert; offline handling |
| L10 | **The pairing decision uses the phone's own clock** (a phone more than 2 minutes ahead treats a fresh waiting slot as stale); the timer uses the server clock offset. Known, rare, left open on purpose on 8 Dec **[verified: HANDOFF]** | Read `.info/serverTimeOffset` in `findPartner` |
| L11 | **A phone that loses its connection for long enough (for example the app left in the background) is marked "ended" by `onDisconnect`, and the other student sees "partner left"; there is no reconnect grace period.** Seen on a real phone and an emulator on 8 Dec **[confirm in the UAT before you write it]** | A short reconnect grace before the session is closed |

Do not recommend things that are already built. Do not add a limitation you did not observe or cannot show in the code.

---

## 9. Front matter (write after the chapters)

| Part | What to do |
|---|---|
| Cover page | Use the faculty template `Cover Page with SDG.docx` (APU logo on the right, no header or footer). The title is locked: "Developing a Real Time Collaborative Pomodoro System to Enhance Academic Productivity". Student TP078621, intake APD3F2605CS, supervisor Miss Sarimah Binti Samsudin, second marker Miss Thavamalini A/P Sivasamy. **The working file still shows the IR date "5th Aug 2026": replace it** |
| Declaration of thesis confidentiality, library form | Forms from the FYP managers; fill and sign. They come after the cover |
| Acknowledgement (1 page) | Start from the IR text; add the students who tested the app (no names needed) |
| Abstract (up to 200 words, one paragraph, up to 6 keywords) | Write **last**. Points in this order: area (real-time collaborative study, body doubling, Pomodoro), problem (procrastination and isolation; existing tools are solitary or distracting), method (Scrum, survey of 31 students, Flutter + Firebase app, unit tests, UAT), result (real numbers from Chapter 5), significance, **SDG 4 mapping**. Keywords: keep the IR ones where they fit |
| Table of contents, list of figures, list of tables | Update fields last (section 2). Order of the front matter: cover, confidentiality declaration, library form, acknowledgement, abstract, contents |

Formatting reminders: each chapter starts on a new page; APA references; every figure and table captioned and numbered.

---

## 10. References and appendices

**References (APA 7).** Merge the IR list with the new ones; remove any reference not cited; add technical sources (Flutter, Firebase documentation, testing practice, the UAT method). Websites only for product names. I can check each reference against its source if you send the list.

| Appendix | Content | What to do |
|---|---|---|
| A | PPF (title registration), all pages | Screenshots from your earlier submission **[ask]** |
| B | Ethics forms (fast track) | From the IR (the survey). **[ask]** whether the UAT needs a form |
| C | Six log sheets (3 from semester 1, 3 from semester 2) | The 4 Dec meeting is the first of semester 2 ("Friends page approved"). Two more meetings are needed before submission **[ask: dates]** |
| D | A3 poster, full colour | Header: APU logo, title, name, student number, programme, supervisor and second marker. Content: introduction, objectives, problem, methodology, screenshots, conclusion |
| E | Gantt chart | IR chart plus a Part 2 chart (dates in section 3, row 1.8) |
| F | Code screenshots | Longer excerpts from `docs/code_excerpts.md` with line numbers |
| G | Respondent demographic profile | The 31 survey respondents (IR) and the UAT testers (pseudonym, gender, age range, status) |
| H | Turnitin report, first two pages | Similarity below 20%, AI below 30%. Run it on the finished report |
| Extra | UAT evidence (invitations and replies) | **[ask]** which letter |
| Optional (I) | A3 and S5 diagrams | Only if you chose to move them (section 6, decision) |

---

## 11. How we work together on the text

1. You finish a chapter. Save it as its own file in the FYP folder (for example `Ch4_draft.docx`).
2. Tell me it is ready. I check **facts only**: names of functions and files, numbers, dates, claims against the code and the docs. I give you a list: "line or section, what is wrong, what the code says".
3. I do not rewrite your sentences and I do not add paragraphs. If a point is missing, I name the point and you write it.
4. For diagrams: send the PNG. I check names, multiplicities, flows against the code and tell you what is wrong. You redraw it.
5. For viva practice: after Chapter 4 I ask you three questions per diagram, aloud, and you answer from memory.

---

## 12. Final checklist (15 Dec)

Numbers to re-run and re-write everywhere they appear:

```powershell
flutter analyze
flutter test
(Get-ChildItem lib -Recurse -Filter *.dart | Measure-Object).Count
(git log --oneline | Measure-Object).Count
```

- [ ] `TO DO` appears nowhere in the file (Ctrl+F).
- [ ] Every figure and table has a caption and is cited in the text.
- [ ] Contents, list of figures, list of tables updated; no "CHAPTER 4 CONCLUSION" line left.
- [ ] Past tense in Chapters 1-3 where the work was done; no "will be implemented" about things that exist.
- [ ] Sections 2.4.4, 2.4.7, 2.4.8 rewritten (Provider, feature branches, push notifications).
- [ ] The same counts in the abstract, Chapter 4, Chapter 5 and Chapter 6.
- [ ] Every UAT number comes from the real response sheet.
- [ ] Every citation is in the list; every reference is cited; every DOI opens; old references 2-5% or less.
- [ ] Turnitin run: similarity below 20%, AI below 30%; first two pages in Appendix H.
- [ ] Appendices A-H complete with the right content and letters.
- [ ] GitHub repository is public, README has run instructions, `firebase_options.dart` is committed.
- [ ] Release APK link works in a private window; the last code change is built and written in `docs/uat_plan.md`.
- [ ] Three files ready for Moodle (no zip): the report; a Word file with the source-code link; a Word file with the demo video link (3-4 minutes, voice-over).
- [ ] After submitting: message the supervisor and the second marker.

---

## 13. Questions only you can answer (send me the answers)

1. The IR feedback (for the 10 improvement marks).
2. The IDE, the PC and the phones you actually used (2.4.2 and 2.4.3).
3. Dates of the semester-2 supervisor meetings; the two missing log sheets.
4. Which appendix letter holds the UAT evidence; whether a tester signature is needed.
5. Whether the supervisor accepts a reworded objective 1.
6. Whether to keep A3 and S5 in 4.2 or move them (section 6).
7. The UAT results after the sessions (real data only).
