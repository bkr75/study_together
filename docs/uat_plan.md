# UAT plan (User Acceptance Testing) - Study Together

Everything about the UAT in one place. Updated on 6 Dec 2026 after Phase 11 and 12 and the full test. Files of the UAT pack:

| File | What it is for |
|---|---|
| `docs/uat_plan.md` | This plan: people, dates, steps, evidence, how to use the results |
| `docs/uat_tester_sheet.md` | The 18 tasks each tester does (the UAT template of Chapter 5.2: Actual result and Status stay empty until the test is done) |
| `docs/uat_google_form.gs` | Script that builds the online form of the tester sheet (one response per tester) |
| `docs/uat_invitation_draft.md` | The invitation (email and WhatsApp), the reply template, a reminder and a thank-you |
| `docs/uat_results_template.md` | Empty tables to fill with the REAL results afterwards (Chapter 5.3 and 6) |
| `docs/uat_checklist.md` | The developer's full list of 124 checks (the tester sheet samples it; use it for your own tests) |

## 1. Purpose and what counts as accepted

The UAT shows that real students, the target users, can use the app to do what it is for: **find an anonymous partner, study one synchronized session beside them, see their status, end or report, keep a history**, and the extras added later (account, friends, weekly goal, study hall). It answers FR1-FR5 of the interim report (3.4.6) and the Phase 11-12 additions that the supervisor asked for on 4 Dec 2026.

Proposed acceptance rule (write it in the report before you see the results, and keep it if the results are worse):
- every task of the core flow (tasks 1, 2, 5, 8, 9, 14, 15) is Pass for every tester, or the cause is explained;
- at least 90% of all task answers are Pass;
- the average of the ratings is 4 or more out of 5.
Whatever happens, report the real numbers and what you did about every Fail.

## 2. Participants

- **At least 3 testers who are university students** (target users). Four is better (two pairs). Task 16 (study hall) needs exactly three testers at the same moment; a fourth tester just watches or tries the hall afterwards.
- Each tester needs an **Android phone** (the APK is Android only), internet, and an email address they can open on that phone.
- Do not use close family if you can avoid it; friends from the course are fine if they really are students.
- Pair them: A with B. With three testers, the third (C) is paired with **your own phone** (a second phone or the emulator, signed in as a test account such as "Moderator"). With four testers: A-B and C-D, and you only watch.
- Write down for the report (Appendix, as the supervisor says): pseudonym, student yes/no, university and course, age range, phone, date. No real names in the body of the report.

## 3. Materials (ready one day before)

1. **The APK**: `build/app/outputs/flutter-apk/app-release.apk` (53 MB = 55,560,226 bytes, built on 6 Dec 2026 from the code of commit `e79d74a`, SHA-256 `779361281daca1c471def8588295aa710509fc95cce09837c20e4c8777a5d0ff`; checked on the real Firebase project: guest, hall wait with the seat refreshed every 30 s, cancel, delete my data). Upload it to Google Drive (share: "Anyone with the link"), or to a GitHub release of the public repository. Open the link in a private window to check that it downloads. **If you change any code after this, rebuild the APK, replace the link and write the new commit here.**
2. **The Google Form**: run `docs/uat_google_form.gs` once (steps are in the file), open the "Share with testers" link in a private window, and fill in a dry run. Paste the link into the invitation and into `docs/uat_tester_sheet.md`. (The old form with 24 tasks can be deleted.)
3. **The invitation** (`docs/uat_invitation_draft.md`) with the `[...]` fields filled in.
4. **Your test accounts**: one signed-in phone for the third tester's partner (account with a nickname), plus this plan open in front of you.
5. The app talks to the **real Firebase project** (`study-together-fyp`): the rules for the friends, the pact and the study hall were deployed on 6 Dec 2026. Nothing to deploy before the UAT. In the Firebase console check that the database is online and shows no quota warning.
6. Optional: print the tester sheet for each tester, so the observer can write on paper.

## 4. Roles

- **You (moderator and observer)**: you lead the call, read each task aloud, watch what happens, and write the **actual result** in the sheet or form, or ask the tester to. You do not help with a task unless it is stuck for more than a minute; if you help, write it down.
- **Tester**: does the task on their own phone and says what they see ("think aloud").
- A call (Teams, Zoom or Meet) is useful so the testers act at the same moment; it does **not** need to be recorded (see section 8).

## 5. Dates (proposal; today is Sunday 6 Dec 2026)

| Day | What |
|---|---|
| Mon 7 Dec | Send the invitations (WhatsApp or email). Ask for a reply by Tue 8 Dec evening. Screenshot the sent message and every reply |
| Tue 8 Dec | Feature freeze. Final APK and link, form ready. **Dry run** of the whole sheet with one friend or with two phones of your own (this gives you the real timing and finds a broken link before the testers do) |
| Wed 9 and Thu 10 Dec | The UAT sessions (one group of 3 or 4 per evening, about 60 minutes each) |
| Fri 11 Dec | Look at every Fail. Fix only what is critical and safe; write down what you left for "future work" |
| Sat 12 - Sun 13 Dec | Fill `docs/uat_results_template.md` with the real answers; write Chapter 5.3 and 6 yourself |
| Mon 14 - Tue 15 Dec | Appendix (invitation and replies), final check, demo video |
| Wed 16 Dec | Submit (deadline 11:59 pm) |

If the testers are late, the sessions can move to Fri 11 Dec, but not later: the report needs the results.

## 6. How the session runs (about 60 minutes)

| Minutes | What | Tasks |
|---|---|---|
| 0-5 | Welcome. Explain: the app, not the tester, is being tested; they may stop at any time; no chat, no camera; they are named only by a pseudonym. Install the APK. Open the form | - |
| 5-10 | Alone, as a guest. Choose Custom 5 / 1 / 1 | 1, 2 |
| 10-18 | Create the account with a nickname; confirm the email (it can take a minute; look in spam; the resend button waits 60 s) | 3, 4 |
| 18-35 | **First session together** (6 minutes in the app). The pair taps "Light your lamp" at about the same time. During focus: flicker test and quick messages. After the break the session ends. Summary: check-in, thank-you, share, "Add as a friend", then Journey and Profile | 5-11 |
| 35-45 | Friends: Everyone, weekly goal, invite and end early | 12-14 |
| 45-49 | Report (a new pair session; the reporter ends it at once) | 15 |
| 49-57 | **Study hall** with all three testers | 16 |
| 57-60 | Sign out and in, then delete my data | 17, 18 |
| 60-65 | Feedback ratings and open questions in the form | - |

Tips: let the pair choose who is A and who is B before starting. Read the expected result only after the tester has finished the task, so you do not lead them. Keep a stopwatch for the report (time per part).

## 7. Things that can go wrong (and what to do)

| Problem | What to do |
|---|---|
| "App not installed" or blocked | Allow "Install unknown apps" for the browser or Drive app; or send the APK again |
| The two testers are not matched | They must have exactly the same length (Custom 5 / 1 x 1) and both be on the waiting screen at the same time (the app keeps a waiting place fresh, so a longer wait is fine); cancel and try again |
| The email does not arrive | Wait a minute, look in spam, tap "Resend" (60 s between sends). Use a different email if needed |
| "Waiting for 2 more..." for ever in the hall | The hall starts only when three students tap on the same length; check that all three chose 5 / 1 x 1 |
| The waiting screen seems stuck | Check the internet; the app sits down again by itself when the connection returns (up to about 15 s) |
| A friend's invite does not appear | It shows only on the Home, Journey, Friends and Profile tabs, not inside a session or on the summary |
| A tester's phone is iPhone | Not possible (Android APK only). Ask another student; note it in the report as a limit |
| A real crash | Write the exact steps and the time; do not retry five times; continue with the next task |

Write every problem in the form under "What really happened". Do not fix the app during a session.

## 8. Evidence (what the supervisor asked for)

The supervisor told the student (the student passed this on on 6 Dec 2026) that **no recording and no photos of the meeting or of the testers are needed**. What counts is the **contact evidence**:
- a screenshot of the **invitation you sent** (the email or the WhatsApp message), with the date and time visible;
- a screenshot of **each tester's reply** (their "I agree" and the time they can join), with the date and time visible.
Put them in the appendix (ask the supervisor which appendix letter; Appendix G is the demographic profile from the IR). Add the participant table (pseudonym, student yes/no, device, date) and the filled tester sheets or the form responses. Black out phone numbers and real names in the screenshots that go into the report, or ask each tester if the real name may stay; the examiners may check them for verification only. If you are not sure the rule applies to you, ask the supervisor in a message and keep her reply with the other evidence.

## 9. After the sessions

1. Export the responses (Form > Responses > Sheets). Do not change any answer.
2. Fill `docs/uat_results_template.md`: participants, the answers per task, the ratings, and every comment sorted into three groups: similar positive feedback, improvement fixed, improvement kept for future work.
3. For every Fail: the cause, the fix (or why not), and the new result if you tested again.
4. Chapter 5.3 (UAT results and discussion) and Chapter 6 (evaluation, limitations, recommendations) are written by you. The numbers must be the real ones.
5. Clean up the real database: ask every tester to run task 18 (Delete my data); the `reports` of the test stay (they are anonymous). You can delete test data in the Firebase console (Realtime Database) if you want.

## 10. Known limits to tell the testers (and write in the report)

- Android only; no iOS build for testers.
- No push notifications: a friend's invite shows only when the friend has the app open on a tab.
- The study hall is for exactly three students and starts only when three are waiting on the same length.
- The "Everyone" list has no paging.
- Tested by the developer on an Android emulator and on the real Firebase; the UAT is the first test on several real phones at the same time.
