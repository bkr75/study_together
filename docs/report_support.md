# Report support: where to find the evidence for each chapter

**Start with `docs/report_outline.md`:** the full structure of the final report (front matter, Chapters 1-6, references, appendices A-H), the points each section must cover, the sources of the facts, cross-reference tables, viva questions and the plan until 16 Dec. It is an outline, not report text.

This is an index only. It holds no report text: the chapters and the diagrams are written and drawn by the student. Updated 8 Dec 2026 (after Phase 12).

## Chapter 4: Design and implementation

| Report part | Where the material is | Notes |
|---|---|---|
| 4.2 Use case diagram, specifications | `docs/uml_facts.md` sections 1-2 (actors, UC list, relationships), `docs/use_case_specifications.md` | Specifications exist for UC2+3, 12, 14, 20+22, 21, 23. Choose the main ones and write the others from `uml_facts.md` section 3. UC45-48 are the Phase 12 additions. UC0 was redrawn on 8 Dec 2026 with the 8 social use cases (checked against the code) |
| 4.2 Activity diagrams | `docs/uml_facts.md` section 4 | Drawn by the student: A1, A3, and A5 Join a study hall (new, checked against `hall_service.dart` / `hall_logic.dart`) |
| 4.2 Sequence diagrams | `docs/uml_facts.md` section 5 | Drawn by the student: S1, S3, S5, and S7 Invite a friend to study (new, checked against `friends_service.dart`) |
| 4.2 Class diagram (= database design for Firebase) | `docs/uml_facts.md` section 6 and the notation checklist in section 9 | Drawn by the student in two pages: page 1 core (session, history, queue, report), page 2 social (friends, invites, pact, study hall); checked against `database.rules.json` on 8 Dec 2026 |
| 4.3 Database | `CLAUDE.md` section 5 (every node, current), `database.rules.json`, `docs/report_notes.md` "Realtime Database security rules" | Add `hall`, `pacts`, `profiles`, `friends` etc. |
| 4.4 Wireframes | `docs/figma/` (63 phone screens, 9 flow overviews, design-system sheets; index and the real screenshot to place beside each in `docs/figma/README.md`), the Figma file "Study Together – FYP App Design" (pages "Two Lamps — Design System" and "Two Lamps — Screens"), and `DESIGN.md` for the reasoning | All screens, including Friends, invites, Study again, Weekly pact and Study hall, are in the new "Two Lamps" identity (8 Dec 2026). The old Nunito / terracotta design was deleted from the file: write the change of identity (26 Nov 2026) as a documented design change. Built with Claude's help from the code and screenshots: the student must be able to explain every screen |
| 4.5 Implementation screenshots | `docs/screenshots/` (43 images) and its `README.md` table (file, screen, feature) | Place each one next to its wireframe; the pairing of Figma screen and real screenshot is the table in `docs/figma/README.md` |
| 4.6 Sample code of main features | `docs/code_excerpts.md` excerpts 1-12 (pairing, transaction, timer, status, report, rules, friend accept, invite race, smart matching, buddy streak, study hall decision, weekly pact) | Each has "points to explain" |
| Explaining each feature | `docs/report_notes.md` (one section per phase: how it works, files, APIs) | Plain-English notes for the student to rewrite in their own words |

## Chapter 5: Testing

| Report part | Where the material is | Notes |
|---|---|---|
| 5.1 / 5.2 Unit test plan (table) | `docs/test_cases.md`: 351 tests, all passing on 8 Dec 2026 (`flutter test`), `flutter analyze` clean | Every row has a real result |
| Rules tests | `tool/rules_check.mjs`, 88/88 on the local Database emulator (see `test_cases.md`, R01-R88) | Run with `firebase emulators:exec --only database --project demo-study "node tool/rules_check.mjs"` |
| End-to-end test | `docs/test_cases.md` "Full end-to-end test (6 Dec 2026)": 30 checks, plus "Problems the full test found, and what was done" | Developer test on an emulator, not the UAT |
| 5.2 UAT template (Actual result and Status empty) | `docs/uat_tester_sheet.md` (18 tasks) and the Google Form built from `docs/uat_google_form.gs` | Template stays empty in the report |
| UAT plan, participants, dates | `docs/uat_plan.md` | One-to-one sessions; the moderator plays the partner |
| 5.3 UAT results | `docs/uat_results_template.md` (empty until the sessions are done) and the form's response sheet | Only real answers go in |
| UAT evidence (appendix) | Screenshots of each invitation sent and each reply (no recording, per the supervisor); list in `docs/uat_invitation_draft.md` | Ask the supervisor which appendix letter |

## Chapter 6: Evaluation, limitations, recommendations

| Report part | Where the material is |
|---|---|
| Limitations | `README.md` "Known limitations", `docs/HANDOFF.md` "Known limits", `docs/uat_plan.md` section 10 (UAT limits), `docs/report_notes.md` (security limits of the rules) |
| Changes from the interim report | `CLAUDE.md` section 3 (Friends page: supervisor-approved change of IR 1.5.2 / 1.5.4; visual identity change of 26 Nov 2026; email verification made required on 28 Nov 2026) |
| Achievements | The feature list in `README.md`; the requirement each feature satisfies is in `docs/report_notes.md` |

## Other submission parts

| Part | Where / what |
|---|---|
| Appendix F code screenshots | Take them from `docs/code_excerpts.md` (the line numbers are given) |
| Source code file | Word file with the public GitHub link; `README.md` has the run instructions; `lib/firebase_options.dart` is committed on purpose; there is no `.env` |
| Demo video | 3-4 min with voice-over, recorded by the student from a real run (two devices or two windows) |

## Gaps I know about

- The Figma screens are simplified drawings (lamps, icons) and merge two app dialogs on the privacy screen; see "Known differences" in `docs/figma/README.md`.
- The study hall was never run on three real phones; the UAT task 16 is the first time (the moderator's devices fill two seats).
- iOS and TalkBack were not tested on the Phase 12 screens.
- Use case specifications are written for 6 use cases only.
