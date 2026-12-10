# Report work guide: what to change in `FYP_Final_Report_working_v11.docx`

Written on 10 Dec 2026 after reading all 151 pages of v11 and checking the claims against the code. Page numbers are the printed "Page N of 151". They move as you edit, so work **from the last page of a table to the first**, or search for the words.

**This file is not report text.** It says where, what is wrong, and what is true. You write the sentences. Do not paste from this file or from other `docs/` files into the report.

Marks: **[code]** checked in the code or rules, **[docs]** checked against another project file, **[survey]** checked on the report's own survey figures, **[ask]** only you or your supervisor know.

The earlier version of this guide (for the empty skeleton) is in git: `git show 764d52e:docs/report_workguide.md`.

---

## 0. First, before any editing

**Section 6.4 (p135), declaration of AI use.** It says Claude Code wrote the code and the report text was drafted with Claude. The FYP manager's briefings say AI-generated systems and reports are failed, and the Turnitin AI score must be below 30%. The written guideline (Oct 2024) says nothing about AI.

- Do not delete or soften the declaration to hide the use. It must stay true.
- Ask your supervisor in writing what is allowed, **today**.
- Whatever the answer: be able to explain every part of the code, and write the report text yourself.
- "The UML diagrams were drawn by the author" (6.4 and p65) must be literally true.
- 6.4 is typed as one body paragraph, so it is not in the table of contents. If it stays, ask where it belongs and give it a heading style.

---

## A. Statements that are wrong or contradict each other (fix these first)

An examiner can disprove each of these.

| # | Page, section | The report says | What is true | What to do |
|---|---|---|---|---|
| A1 | p34 2.3.8, p64 3.4.6, p65 4.1 | Study again, weekly pact and study hall came at the supervisor's request | Table 48 (p133) says **Author**. Project record: you asked for them on 6 Dec after the supervisor wanted stronger features [docs `CLAUDE.md` section 3] | Make all four places say the same thing as Table 48. Only if she really requested these three, change Table 48 instead [ask] |
| A2 | p34 2.3.8 | Friends, weekly goal and **study hall** are features for students with an account | The study hall is open to guests [code: rules need only sign-in; your own use case text p68 says guests can join] | Take the hall out of the "account" list |
| A3 | p36-37 2.4.5 | A student can **read** and write only their own history, settings and **profile** | A profile is also read by friends, by someone you sent a request to, and by anyone if it is public [code: `database.rules.json`, `profiles/$uid`] | Separate "write" (own only) from "read" (the profile has the four cases) |
| A4 | p38-39 2.4.13 | "Report partner" is listed as a candidate requirement in the survey | The survey has no report option: Figure 37 lists 4 statuses, Figure 38 lists 7 features [survey] | Remove that claim; say it is a safety decision. The paragraph is also still in "will" style |
| A5 | p59 3.4.3 (Figure 30) | 45.2% Often + 35.5% Sometimes = 80.7% procrastinate **at least sometimes**, the rest are Always, Rarely, Never | "Always" is part of "at least sometimes". The small slices look like 2 answers each, which gives **87.1%** [survey] | Read the Always count in the Google Form and recalculate |
| A6 | p63 3.4.5 and p64 3.4.6 | **Two** independent comments asked for optional communication | Figure 39 shows one (screen share and voice chat). "Shared goal setting" is not communication. "9 respondents" includes the answer "No" [survey] | Check all 9 answers in the form and write the real count |
| A7 | p50 3.3.4 | The third statement is "hard to stay focused when studying alone" | It is "I feel isolated or unmotivated when studying alone" (Figure 28, and your own 3.4.3) [survey] | Correct it. The whole paragraph is garbled, so rewrite it |
| A8 | p47 3.2.4 | The review at the end of **each** sprint was held with the supervisor | There were far more increments than supervisor meetings | Say what happened: increments were reviewed at the meetings that took place (3.2.5 already words it better) |
| A9 | p14 1.5.4, p37 2.4.8 | Invitations **and requests** appear as banners | Only invitations have a banner. Friend requests show on the Friends tab, and a "study again" request also on the Summary [code: `invite_banner.dart`, `watchRequests` is used only by those two screens] | Correct both places |
| A10 | p39 2.4.14.2 | Realtime Database vs Firestore, cited "(Google, n.d.)" | That reference is the **Flutter** documentation | Add and cite the Firebase page that compares the two databases (https://firebase.google.com/docs/database/rtdb-vs-firestore, check it opens) |
| A11 | p34 2.3.8 | Focusmate and Flow Club offer **anonymous** pairing | They pair strangers on live camera; your Table 3 says "matched stranger" and Flow Club members introduce themselves | Say "pair strangers", not "anonymous". Your gap argument depends on this word |
| A12 | p117 5.3.1 | "The run is to be repeated on the final version before submission" | A to-do sentence left inside the report | Run `flutter test` on 15 Dec, then replace with the real date and number |
| A13 | p127 5.3.2 vs p131 6.1 | 6.1 says Tester 2 corrected the answers **after the researcher asked**; 5.3.2 does not say anyone asked | Both must tell the same story | Add to 5.3.2 who asked and why |
| A14 | p60 3.4.4, p61 3.4.5, p64 3.4.6 | The survey branching problem and the chat-preference conflict are "discussed in Chapter 6" | Chapter 6 discusses **neither** | Add both to 6.1 or 6.2. Facts: 17 answers to a follow-up meant for about 9; 95 choices where "top 3" allows 93; 67.7% preferred chat and you built fixed messages; in the UAT all 3 said that is enough |
| A15 | p134-135 L7 and R7 | "With few students on the free plan the waiting time may be long"; R7 adds a lock screen timer | The plan does not affect waiting time, and a lock screen timer does not answer L7 | Remove "on the free plan"; move or drop the lock screen idea |
| A16 | p133 Table 48, last row | Before = "6 Dec 2026", Date = "Moved to 8 Dec 2026" | The columns are mixed up | Before: freeze on 6 Dec. Date: the day you moved it [ask] |
| A17 | p70 Table 6, step 3 | The app reads `.info/serverTimeOffset` **once** | It is a stream that keeps listening [code: `serverOffset()`, shown in your 4.6.3] | Remove "once" |

---

## B. Important things that are missing

| # | Where | Missing | Facts |
|---|---|---|---|
| B1 | 1.5.3, 4.5.10 | **Password reset** is not mentioned anywhere in the report, although it is built and is in your use case diagram | `reset_password_screen.dart`, `auth_service.dart` (`sendPasswordResetEmail`); screenshot of Sign in: `docs/screenshots/37_sign_in*` |
| B2 | p13-14 1.5.3 "What Was Done" | Core features: ending a session and partner-left handling, **reporting a partner**, session history | FR list and 4.5.7, 4.5.9 |
| B3 | p69 Table 5, p72 Figure 42, p75 Figure 45 | **Smart matching** (wait in `{presetId}_{intent}`, move to `{presetId}` after 30 s) and the **30 s refresh** of the waiting slot | [code: `waiting_screen.dart`, `pairing_logic.dart`]. Add to the use case as an alternative flow and to A1 as a step in the waiting loop |
| B4 | p35-36 2.4.2 | Tools and packages really used: `wakelock_plus`, `shared_preferences`, `share_plus`, `phosphoricons_flutter`, `liquid_glass_renderer` (pre-release), `motor`; Firebase Emulator Suite, Node.js (rules script), draw.io | [code: `pubspec.yaml`, `tool/rules_check.mjs`]. Say which IDE you used instead of "and/or" [ask] |
| B5 | p36 2.4.3 | Your real PC and the real phones, not a generic "at least 8GB" | [ask]. Testers' phones are in 5.3.2 |
| B6 | Chapter 6 | **No long break.** 2.2.3 describes a longer break after four rounds; the app has none | [code: `timer_logic.dart` has focus, rest, finished only]. Add it as a limitation with a matching recommendation, or explain the choice |
| B7 | References | **No source for the Pomodoro Technique itself (Cirillo)**, none for Waterfall, Spiral or Scrum in 3.2 | Look up and check: Cirillo, *The Pomodoro Technique*; Royce (1970); Boehm (1988); Schwaber and Sutherland, *The Scrum Guide* (2020) |
| B8 | 2.2.1, 2.2.2, 2.2.3, 2.2.4 | Claims with no citation: self-discipline and the Five-Factor model; the COVID-19 paragraph; Flowtime and 52/17; the Hawthorne effect and reward pathways | Cite a source you have read, or delete the sentence |
| B9 | Figures 3-7 and 10 | Screenshots of other apps and the Scrum picture have no source in the caption | The guideline: every figure taken from another source is cited |
| B10 | p66 | **Figure 40** is still the placeholder | `UML-master.drawio` already has a page "Figure 40 Architecture": check it, export PNG, insert |
| B11 | 5.3.2, Tables 37-45 | **Tester signatures**. The guideline's UAT form ends with "Tester's signature"; only your empty template (Table 23) has the line | Each tester signs their own. Never sign for anyone |
| B12 | Appendices | Screenshots of the UAT invitations and replies (names covered) | Choose the appendix letter [ask] |
| B13 | 5.2.1 (optional) | No tables for `flame_logic`, `pact_logic`, `insights_logic`, although they are features you describe | `docs/test_cases.md` |

---

## C. Writing and layout

**Language (you rewrite):**
- About 30 paragraphs have a **double space where a dash was lost**, mostly Chapters 2 and 3 ("technology stack  the Flutter framework"). Ctrl+F for two spaces and fix the punctuation.
- Sentences that do not make sense: p20 2.2.1 (hyperbolic discounting, "divided attention to immediate reward"; Kooren, "not the opposite of procrastination"), p21 2.2.2 ("There's nothing outside to fill that internal void when it is filled up"), p47-48 3.3.1 (document analysis), p50 3.3.4, p52 3.3.5.
- p16 1.7 summarises the chapters twice. Keep one.
- p84 4.4: two sentences joined by a comma ("...during study, the four tabs...").
- p97 4.5.8: ",." after "share sheet".
- p123 5.3.1: "Phase 12 screens" means nothing to a reader. Name the screens.

**Layout:**
- Diagram text is too small to read: use case (p67), A3 (p73), S3 (p76), S5 (p77). One per page, landscape if needed.
- Wireframes p87-89 are very small. p78 is almost empty.
- p64: the last paragraph of 3.4.6 is partly in italics.
- p100: yellow TO DO (retake the Profile screenshot). p133: TO DO (check the sentences). p143: TO DO (poster). Ctrl+F `TO DO` must find nothing.

**Use case diagram (p67), before you export it again:**
- The `<<extend>>` label between "View a student's profile" and "Browse friends and Everyone" floats away from its line.
- Be ready to defend "Invite a friend to study" `<<extend>>` "Study in a synchronized session": inviting happens before a session. A plain association may be clearer.

**Activity diagram A1 (p72):** the decision is drawn after Firebase returns the value, which looks like read first, write later. In the code `decide` runs **inside** the transaction handler on the phone. Label it so, and be ready to explain it.

---

## D. Cover, front matter, appendices

| Part | State | To do |
|---|---|---|
| Cover | Content correct | The template puts the SDG icon left of the title; yours is between the logos |
| Confidentiality form | Missing | Filled copy: `Downloads\FYP Forms-20261210\Confidentiality Form - filled.docx`. Add passport number, sign, **supervisor signs**. Insert after the cover |
| Library form | Missing | `Library Cataloguing Form - filled.docx` in the same folder. If the abstract changes, change it there too |
| Abstract (p3) | 195 words, 6 keywords | Add the line from the template under the keywords: `SDG Goal 4: Ensure inclusive and equitable quality education and promote lifelong learning opportunities for all` |
| Contents | The file asks Word to update fields on opening | Accept, then update the List of Figures (stops at 39) and List of Tables (stops at 4), then **Save** |
| A PPF, B Ethics | Present | Check every page is there |
| C Log sheets | 3 of 6 | Meetings 4, 5, 6. Record only what happened. The 4 Dec log must show the approval of the Friends page (the report relies on it) |
| D Poster | Missing | A3, full colour: APU logo, title, name, TP, programme, supervisor, second marker; introduction, problem, objectives, methodology, screenshots, conclusion |
| E Gantt | Part 1 chart | Correct as the guideline asks |
| F Code | Matches the source | Nothing |
| G Respondents and testers | Matches the survey percentages | Nothing |
| H Turnitin | **It is the IR's report** | Replace with the first two pages for the final report: similarity at most 20% |

---

## E. Checked and correct (do not spend time here)

- Counts: 75 Dart files (21 screens, 31 services, 7 models, 11 widgets, 3 theme, 2 top level), 39 test files, 121 commits, 3 merge commits.
- Rules checks: 88, and 88/88 on 6 Dec. End-to-end: 31 checks, E28-E30 on the release build.
- Code in 4.6.1-4.6.6 and in Appendix F matches the source files (comments removed).
- Presets 25/5 x4, 50/10 x2, 15/3 x4; five quick messages; 45 s "Still looking"; 5 s calm; 10 s away grace.
- Appendix G gives exactly the percentages of 3.4.2.
- UAT arithmetic: 54/54, 52/54 = 96.3%, averages and 4.05.
- The Spark limits in 2.4.11 and the limitations L1-L8 paired with R1-R8.

---

## F. Plan to 16 December (the link closes at 1 am, no extension)

| Day | Do |
|---|---|
| Thu 10 | Message the supervisor (AI declaration, confidentiality signature, meetings). Ask the three testers to sign. Meeting logs |
| Fri 11 | Section A (wrong statements), A1 to A17 |
| Sat 12 | Section B: missing content, references, Figure 40, diagrams |
| Sun 13 | Section C, and your own writing of the chapters |
| Mon 14 | Poster, appendices, forms inserted |
| Tue 15 | `flutter analyze`, `flutter test`, update numbers, update fields, Turnitin, demo video |
| Wed 16 | Submit before noon: the report, the source-code link file, the video link file. Then message the supervisor and second marker |

## G. Final checks

```powershell
flutter analyze
flutter test
git rev-list --count HEAD
```

- [ ] `TO DO` and "to be repeated" appear nowhere.
- [ ] The same numbers in the abstract and Chapters 4, 5, 6 (tests, rules, commits, UAT).
- [ ] Every citation is in the list and every reference is cited; every DOI opens.
- [ ] Contents and both lists updated and the file saved; print-preview every page.
- [ ] Repository public with a working README; APK link works in a private window.

## H. What was not checked

- That each cited paper really says what the sentence claims. Read the ones you cite.
- Every statement on every screen description in 4.5 against a running phone.
- The AI and similarity scores (only Turnitin gives them).
