# UAT tester sheet (18 tasks, about 60 minutes)

One copy per tester. The tester performs each task; the observer (or the tester) writes what really happened in **Actual result** and marks **Status** (Pass if it matches the expected result, Fail if not, Not done if it could not be tried). **Leave Actual result and Status empty until the task is really done.** This is the UAT template for Chapter 5.2 of the report. The "Full list" column points to the detailed checks in `docs/uat_checklist.md` (the developer's list of 124 checks, which this sheet samples).

The whole plan (people, dates, steps, evidence) is in `docs/uat_plan.md`. Online version of this sheet (Google Form, one response per tester): [Form link: create it with `docs/uat_google_form.gs`, then paste the link here and in the invitation].

## Before you start

- Android phone only: install `app-release.apk` from the link you were sent (allow "Install unknown apps" for the app you opened it from). The app needs internet.
- Two testers do the pair tasks at the same moment (an online call without recording is enough, or the same room). With three testers, the third one is paired with the developer's phone.
- Use **Custom 5 / 1 x 1** (5 minutes focus + 1 minute break = 6 minutes) for the pair tasks. Both testers must choose exactly the same settings, or they will not be matched.
- Keep the screen on. Do not close the app unless a task says so. Task 16 needs all three testers.
- Use an email you can open on the phone (the app sends a confirmation link; look in spam if it does not arrive).

## 1. Participant details

| Field | Value |
|---|---|
| Pseudonym used in the report (for example Tester 1) | |
| Tester letter (A, B or C) | |
| Is a university student (target user)? | |
| University / course / year | |
| Age range (18-20, 21-23, 24-26, 27+) | |
| Phone model and Android version | |
| Partner pseudonym(s) | |
| Contact (email or phone), for verification by the examiners only | |
| Agreed to take part and to the verification of the details? | |
| Date | |
| Start time / end time | |

## 2. Tasks


### A. Alone (each tester, as a guest)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 1 | Open the app and tap "Continue as guest". On Home tap "Custom" and choose 5 / 1 / 1 | Your lamp lights and Home opens; the pill shows 5/1 x1 and the lamp panel shows the same settings | | | 1, 49, 66 |
| 2 | Tap "Light your lamp", then tap Cancel on the waiting screen | You return to Home and are not matched | | | 9 |

### B. Account (each tester, with an email you can open)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 3 | Profile > Create account. Type a nickname and your email. Type one password and a DIFFERENT one in "Confirm password", then fix it and create the account | First "Passwords do not match" and no account is made; then "Check your email" opens and shows your address | | | 14, 93 |
| 4 | Tap "I've opened the link" BEFORE opening the email. Then open the link in the email (look in spam too) and return to the app | First "Not confirmed yet"; after the link "You're all set!" and Home; your nickname shows on Profile | | | 94 |

### C. First session together (two testers, same settings)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 5 | Both testers keep Custom 5 / 1 / 1 and tap "Light your lamp" (one first, the other a few seconds later). Watch the 3-2-1 and the timer | The first tester sees "Someone sat down beside you."; both sessions open with the 3-2-1; both phones show (almost) the same remaining time; each sees the other's lamp and nickname with a status | | | 3, 4, 37, 39, 42, 69 |
| 6 | During focus one tester leaves the app for 30 seconds, then returns | After about 10 s the other phone shows that lamp flickering and "Away from the app"; on return it is lit again and the tester sees "Your lamp flickered..." | | | 75, 76 |
| 7 | Both turn on "Quick messages"; one sends a message | The other phone shows the message for about 4 s; a second tap within 10 s is not possible | | | 10-12 |
| 8 | Wait for the break and then for the end of the session | Both phones show "Breathe in 4" and change at the same moment; at the end the Summary opens on both: "You and ... kept your lamps lit for 5 min." | | | 6, 25, 89 |
| 9 | On Summary choose "How did it go?", send one thank-you, then tap "Share your night" | A star rises; the other tester sees "... sent you" within a few seconds; each can be done only once; the share sheet opens with a picture that shows no partner name | | | 71, 72, 92 |
| 10 | On Summary tap "Add <name> as a friend". The other tester accepts (the card says "would like to study with you again" > Accept, or the request on the Friends tab) | The card says "Request sent"; after accepting, both see each other under "Friends" with status and streak. (Another way to add a friend: the + button and the friend code) | | | 97, 98, 108, 109 |
| 11 | Go to Home, then open Journey and Profile | The session is listed as Completed; the streak, a star and "Together" show | | | 7, 73, 104 |

### D. Friends (the two testers who became friends in task 10)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 12 | Tester A opens Friends > Everyone and taps "Show me" (confirm). Tester B opens Everyone and taps A | A is listed; A's profile shows streak, totals and the last 7 days, never an email; A can tap "Hide me" and disappears from the list | | | 99, 100 |
| 13 | On your friend's profile tap "Set a weekly goal" and pick 3 | Both phones show the same "Weekly pact": "1 of 3 this week" with one lamp lit (the session of task 8 counts) | | | 110, 111 |
| 14 | A taps "Invite to study" on B's profile and picks 15 / 3. B (on any tab) taps "Study together" on the banner. Then A taps "End session" and confirms | The same session opens on both phones; A sees "Session ended early"; B sees "...'s lamp went out. Yours is still lit." with "Light your lamp again" and "Back to home" | | | 101, 6, 41 |

### E. Report (the same pair)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 15 | Start a new pair session (Custom 5 / 1 / 1). One tester of the pair taps "Report a problem", picks a reason and sends (agree first that it is only a test) | The reporter sees "Thanks for letting us know" and the session ends; the other tester sees the partner-left dialog | | | 8 |

### F. Study hall (all three testers at the same time)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 16 | All three testers choose Custom 5 / 1 / 1 and tap "Hall" one after the other. Watch the waiting screen. When the session opens, one tester taps "Leave the hall" and confirms | Each waiting screen shows "N of 3 here" and a lamp lights as a student sits down; when the third taps, all three open the same session with three lamps and the same timer; the leaver's lamp goes out on the other two phones and they carry on | | | 113-117 |

### G. Finish (each tester)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 17 | Settings > Sign out, then sign in again with the same email and password | Welcome opens; after signing in the same history, friends and streak appear | | | 16 |
| 18 | Settings > Privacy & data > Delete my data (enter the password) | Welcome opens; signing in with that email no longer works | | | 20 |

## 3. Feedback form

Rate from 1 (very poor) to 5 (very good).

| Question | Rating (1-5) |
|---|---|
| Ease of use | |
| Clarity of the partner status | |
| The timer (clear and in sync) | |
| Studying beside someone helped me focus | |
| Friends, invites and the weekly goal were easy to use | |
| The study hall (three students) was clear and easy to use | |
| I would use this app again | |

Which new feature did you like most? (Study again / Weekly goal / Study hall / Friends and invites / None)

Open questions (write a few words):

1. What did you like?

2. What was confusing or needs improvement?

3. What would you add?

4. The app has no chat; only an optional set of preset quick messages. Is that enough?

## 4. After the test (for the developer, not the tester)

For the report (Chapter 5.3 and Chapter 6), sort every comment into one of three groups, using `docs/uat_results_template.md`:

| Comment | Group (similar positive feedback / improvement I fixed / improvement kept for future work) | What I did |
|---|---|---|
| | | |
