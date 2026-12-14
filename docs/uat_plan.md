# UAT plan (User Acceptance Testing) - Study Together

Everything about the UAT in one place. Files of the UAT pack:

| File | What it is for |
|---|---|
| `docs/uat_plan.md` | This plan: people, dates, steps, evidence, how to use the results |
| `docs/uat_tester_sheet.md` | The 18 tasks each tester does (the UAT template of Chapter 5.2: Actual result and Status stay empty until the test is done) |

## 1. Purpose and what counts as accepted

The UAT shows that real students, the target users, can use the app to do what it is for: **find an anonymous partner, study one synchronized session beside them, see their status, end or report, keep a history**, and the extras added later (account, friends, weekly goal, study hall). It answers FR1-FR5 of the interim report (3.4.6) and the features added after 4 Dec 2026.

Acceptance rule, set before the sessions:
- every task of the core flow (tasks 1, 2, 5, 8, 9, 14, 15) is Pass for every tester, or the cause is explained;
- at least 90% of all task answers are Pass;
- the average of the ratings is 4 or more out of 5.
The real numbers are reported, with what was done about every Fail.

## 2. Participants

- **3 testers who are university students** (target users), each in **their own one-to-one session** with you (call or in person). Nobody else needs to be online at the same time.
- Each tester needs an **Android phone** (the APK is Android only), internet, and an email address they can open on that phone.
- Testers are university students; close family is avoided.
- **The partner is you.** Every task that needs a second or third student uses your own devices: a **partner device** (Android emulator or a second phone, signed in as the account "Moderator" with a nickname) and, for the study hall, a **second partner device** (Chrome with `flutter run -d chrome`, or a second emulator, as a guest). The tester never needs to know the other seats are yours; say it at the start so nobody is surprised.
- Recorded for the report: pseudonym, student yes/no, university and course, age range, phone and date. No real names. The partner being the researcher's own device is a limit (section 10).

## 3. Materials (ready one day before)

1. **The APK**: `build/app/outputs/flutter-apk/app-release.apk`, the release build, shared by a download link. Open the link in a private window to check that it downloads.
2. **The Google Form**: build the online form of `docs/uat_tester_sheet.md`, open its share link in a private window, and fill in a dry run. Paste the link into the invitation.
3. **The invitation** with the time slot, the APK link and the form link.
4. **Your partner devices** (build them from the same code as the APK, against the real Firebase project; do **not** pass `--dart-define=EMULATORS=true`):
   - Partner device 1: emulator or second phone, signed in with a verified email account **"Moderator"** (nickname set). It must be an account because tasks 10 and 12-14 are friends features.
   - Partner device 2 (hall only): Chrome or a second emulator, a guest.
   - Before each session: both devices on the Home screen, and no friends and no weekly goal left over from the previous tester (the tester's task 18 removes the tester's side; check Friends on Moderator and remove leftovers).
   - Plus this plan open in front of you.
5. The app talks to the **real Firebase project** (`study-together-fyp`). Check in the console that the database is online and shows no quota warning.
6. Optional: print the tester sheet for each tester, so the observer can write on paper.

## 4. Roles

- **You (moderator, observer and partner)**: you lead the call, read each task aloud, watch what happens, and write the **actual result** in the sheet or form, or ask the tester to. You also do the partner's side on your devices (tap "Light your lamp" a few seconds after the tester, accept the friend request, and so on) and tell the tester what you see on the partner's screen ("your lamp is flickering on my side"). You do not help with a task unless it is stuck for more than a minute; if you help, write it down.
- **Tester**: does the task on their own phone and says what they see ("think aloud").
- A call (Teams, Zoom or Meet) is useful; it does **not** need to be recorded (see section 8).

## 5. Dates

The sessions were held on 8 and 9 December 2026, one tester at a time.

**Why one after the other:** the app pairs any two students who wait on the same length. If two sessions run at the same time, a tester could be matched with another tester instead of the partner device.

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

## 8. Evidence

No recording and no photos are needed. The evidence is a screenshot of the invitation sent and of each tester's reply, with the date and time visible, and the form responses. Real names and phone numbers are blacked out.

## 9. After the sessions

1. Export the responses (Form > Responses > Sheets). Do not change any answer.
2. Summarise the results: participants, the answers per task, the ratings, and every comment sorted into three groups: similar positive feedback, improvement fixed, improvement kept for future work.
3. For every Fail: the cause, the fix (or why not), and the new result if you tested again.
4. The results go in Chapter 5.3 and are discussed in Chapter 6, with the real numbers.
5. Clean up the real database: ask every tester to run task 18 (Delete my data); the `reports` of the test stay (they are anonymous). You can delete test data in the Firebase console (Realtime Database) if you want.

## 10. Known limits to tell the testers (and write in the report)

- Android only; no iOS build for testers.
- No push notifications: a friend's invite shows only when the friend has the app open on a tab.
- The study hall is for exactly three students and starts only when three are waiting on the same length.
- In the UAT the partner (and the other two hall seats) were the researcher's own devices, so the matching between two unknown students was tested by the developer, not by the testers.
- The "Everyone" list has no paging.
- Tested by the developer on an Android emulator and on the real Firebase; the UAT is the first test on real testers' phones.
