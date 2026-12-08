# UAT plan (User Acceptance Testing) - Study Together

Everything about the UAT in one place. Updated on 6 Dec 2026 after Phase 11 and 12 and the full test. Files of the UAT pack:

| File | What it is for |
|---|---|
| `docs/uat_plan.md` | This plan: people, dates, steps, evidence, how to use the results |
| `docs/uat_tester_sheet.md` | The 18 tasks each tester does (the UAT template of Chapter 5.2: Actual result and Status stay empty until the test is done) |
| `docs/uat_google_form.gs` | Script that builds the online form of the tester sheet (one response per tester) |
| `docs/uat_invitation_draft.md` | The invitation (email and WhatsApp), the reply template, a reminder and a thank-you |
| `docs/uat_results_template.md` | Empty tables to fill with the REAL results afterwards (Chapter 5.3 and 6) |
| `docs/uat_checklist.md` | The developer's full list of 130 checks (the tester sheet samples it; use it for your own tests) |

## 1. Purpose and what counts as accepted

The UAT shows that real students, the target users, can use the app to do what it is for: **find an anonymous partner, study one synchronized session beside them, see their status, end or report, keep a history**, and the extras added later (account, friends, weekly goal, study hall). It answers FR1-FR5 of the interim report (3.4.6) and the Phase 11-12 additions that the supervisor asked for on 4 Dec 2026.

Proposed acceptance rule (write it in the report before you see the results, and keep it if the results are worse):
- every task of the core flow (tasks 1, 2, 5, 8, 9, 14, 15) is Pass for every tester, or the cause is explained;
- at least 90% of all task answers are Pass;
- the average of the ratings is 4 or more out of 5.
Whatever happens, report the real numbers and what you did about every Fail.

## 2. Participants

- **3 testers who are university students** (target users), each in **their own one-to-one session** with you (call or in person). Nobody else needs to be online at the same time.
- Each tester needs an **Android phone** (the APK is Android only), internet, and an email address they can open on that phone.
- Do not use close family if you can avoid it; friends from the course are fine if they really are students.
- **The partner is you.** Every task that needs a second or third student uses your own devices: a **partner device** (Android emulator or a second phone, signed in as the account "Moderator" with a nickname) and, for the study hall, a **second partner device** (Chrome with `flutter run -d chrome`, or a second emulator, as a guest). The tester never needs to know the other seats are yours; say it at the start so nobody is surprised.
- Write down for the report (Appendix, as the supervisor says): pseudonym, student yes/no, university and course, age range, phone, date. No real names in the body of the report. Say in the report that the partner was the researcher's own device (a limit, see section 10).

## 3. Materials (ready one day before)

1. **The APK**: `build/app/outputs/flutter-apk/app-release.apk` (53 MB = 55,652,543 bytes, built on 8 Dec 2026 after the four fixes of section 16 of `docs/uat_checklist.md`: screen stays on in a session and a hall, an old match pointer is cleared before a search, the privacy notice is a link, "partner left" closes the session; SHA-256 `a96e61c880ef6ba093fe5d04a04bd3c79c14795d0a738568696f1ae21bf75d7e`; 351 tests pass and `flutter analyze` is clean; **not yet tried on a real phone**: do tasks 125-130 of the checklist on it before the first tester). The first build of 8 Dec (SHA-256 `d73dde5a943861a2d652036dffb4962c96fdd7bf6b922df07eb899ef4246bbcb`, without the fourth fix) and the earlier build of 6 Dec (55,560,226 bytes, SHA-256 `779361281daca1c471def8588295aa710509fc95cce09837c20e4c8777a5d0ff`) was checked on the real Firebase project and is replaced by this one. Upload it to Google Drive (share: "Anyone with the link"), or to a GitHub release of the public repository. Open the link in a private window to check that it downloads. **If you change any code after this, rebuild the APK, replace the link and write the new commit here.**
2. **The Google Form**: run `docs/uat_google_form.gs` once (steps are in the file), open the "Share with testers" link in a private window, and fill in a dry run. Paste the link into the invitation and into `docs/uat_tester_sheet.md`. (The old form with 24 tasks can be deleted.)
3. **The invitation** (`docs/uat_invitation_draft.md`) with the `[...]` fields filled in.
4. **Your partner devices** (build them from the same code as the APK, against the real Firebase project; do **not** pass `--dart-define=EMULATORS=true`):
   - Partner device 1: emulator or second phone, signed in with a verified email account **"Moderator"** (nickname set). It must be an account because tasks 10 and 12-14 are friends features.
   - Partner device 2 (hall only): Chrome or a second emulator, a guest.
   - Before each session: both devices on the Home screen, and no friends and no weekly goal left over from the previous tester (the tester's task 18 removes the tester's side; check Friends on Moderator and remove leftovers).
   - Plus this plan open in front of you.
5. The app talks to the **real Firebase project** (`study-together-fyp`): the rules for the friends, the pact and the study hall were deployed on 6 Dec 2026. Nothing to deploy before the UAT. In the Firebase console check that the database is online and shows no quota warning.
6. Optional: print the tester sheet for each tester, so the observer can write on paper.

## 4. Roles

- **You (moderator, observer and partner)**: you lead the call, read each task aloud, watch what happens, and write the **actual result** in the sheet or form, or ask the tester to. You also do the partner's side on your devices (tap "Light your lamp" a few seconds after the tester, accept the friend request, and so on) and tell the tester what you see on the partner's screen ("your lamp is flickering on my side"). You do not help with a task unless it is stuck for more than a minute; if you help, write it down.
- **Tester**: does the task on their own phone and says what they see ("think aloud").
- A call (Teams, Zoom or Meet) is useful; it does **not** need to be recorded (see section 8).

## 5. Dates (proposal; today is Monday 7 Dec 2026)

| Day | What |
|---|---|
| Mon 7 Dec | Send the invitations (WhatsApp or email). Each tester gets **their own time slot** (60-70 minutes). Ask for a reply by Tue 8 Dec evening. Screenshot the sent message and every reply |
| Tue 8 Dec | Feature freeze. Final APK and link, form ready, partner devices ready. **Dry run** of the whole sheet with one friend (or alone, with the tester phone and the two partner devices): this gives you the real timing and finds a broken link before the testers do |
| Wed 9 Dec | Sessions with testers 1 and 2 (two slots, **one after the other, never at the same time**) |
| Thu 10 Dec | Session with tester 3 (and a spare slot if someone cancels) |
| Fri 11 Dec | Look at every Fail. Fix only what is critical and safe; write down what you left for "future work" |
| Sat 12 - Sun 13 Dec | Fill `docs/uat_results_template.md` with the real answers; write Chapter 5.3 and 6 yourself |
| Mon 14 - Tue 15 Dec | Appendix (invitation and replies), final check, demo video |
| Wed 16 Dec | Submit (deadline 11:59 pm) |

**Why one after the other:** the app pairs any two students who wait on the same length. If two sessions run at the same time, a tester could be matched with another tester instead of your partner device. Leave 10 minutes between slots. If testers are late, the sessions can move to Fri 11 Dec, but not later: the report needs the results.

## 6. How one session runs (about 60 minutes, one tester at a time)

| Minutes | What | Tasks |
|---|---|---|
| 0-5 | Welcome. Explain: the app, not the tester, is being tested; they may stop at any time; no chat, no camera; they are named only by a pseudonym; **you will play the partner from your own devices**. Install the APK. Open the form | - |
| 5-10 | Alone, as a guest. Choose Custom 5 / 1 / 1 | 1, 2 |
| 10-18 | Create the account with a nickname; confirm the email (it can take a minute; look in spam; the resend button waits 60 s) | 3, 4 |
| 18-35 | **First session with your partner device** (6 minutes in the app). The tester taps "Light your lamp"; a few seconds later you tap it on the Moderator device with the same length. During focus: flicker test and quick messages. After the break the session ends. Summary: check-in, thank-you, share, "Add as a friend" (you accept on Moderator), then Journey and Profile | 5-11 |
| 35-45 | Friends: Everyone, weekly goal, invite and end early (you are the other side) | 12-14 |
| 45-49 | Report (a new session with Moderator; the tester reports at once) | 15 |
| 49-57 | **Study hall**: the tester taps Hall; you tap Hall on Moderator and on partner device 2 | 16 |
| 57-60 | Sign out and in, then delete my data. Remove any leftover friend or weekly goal on Moderator | 17, 18 |
| 60-65 | Feedback ratings and open questions in the form | - |

Tips: read the expected result only after the tester has finished the task, so you do not lead them. Keep a stopwatch for the report (time per part). Because you control the partner, you can repeat a step if the tester missed it, but write it down.

## 7. Things that can go wrong (and what to do)

| Problem | What to do |
|---|---|
| "App not installed" or blocked | Allow "Install unknown apps" for the browser or Drive app; or send the APK again |
| The tester and your partner device are not matched | Both must use exactly the same length (Custom 5 / 1 x 1) and be on the waiting screen (the app keeps a waiting place fresh, so a longer wait is fine); cancel on both and try again. Make sure no other session is running at the same time |
| The email does not arrive | Wait a minute, look in spam, tap "Resend" (60 s between sends). Use a different email if needed |
| "Waiting for 2 more..." for ever in the hall | The hall starts only when three students tap on the same length; check that the tester and both partner devices chose 5 / 1 x 1 |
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
- In the UAT the partner (and the other two hall seats) were the researcher's own devices, so the matching between two unknown students was tested by the developer, not by the testers.
- The "Everyone" list has no paging.
- Tested by the developer on an Android emulator and on the real Firebase; the UAT is the first test on real testers' phones.
