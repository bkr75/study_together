# UAT tester sheet (18 tasks, about 60 minutes)

One copy per tester. The tester performs each task; the observer (or the tester) writes what really happened in **Actual result** and marks **Status** (Pass if it matches the expected result, Fail if not, Not done if it could not be tried). **Leave Actual result and Status empty until the task is really done.** This is the UAT template for Chapter 5.2 of the report. The "Full list" column points to the detailed checks in `docs/uat_checklist.md` (the developer's list of 124 checks, which this sheet samples).

The whole plan (people, dates, steps, evidence) is in `docs/uat_plan.md`. Online version of this sheet (Google Form, one response per tester): https://docs.google.com/forms/d/e/1FAIpQLSc6iBr6nyilISO6mA1WvWXM6Ut8HTpKIssSST2EAAorQrGLtg/viewform.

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
| Is a university student (target user)? | |
| Course and year at APU | |
| Age range (18-20, 21-23, 24-26, 27+) | |
| Phone model and Android version | |
| Contact (email or phone), for verification by the examiners only | |
| Agreed to take part and to the verification of the details? | |
| Date | |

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

### C. First session with a partner (your partner is the moderator's device or another tester; same settings)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 5 | Keep Custom 5 / 1 / 1 and tap "Light your lamp" (your partner taps a few seconds later with the same settings). Watch the 3-2-1 and the timer | You see "Someone sat down beside you." when your partner arrives; both sessions open with the 3-2-1; your phone and your partner's show (almost) the same remaining time; you see your partner's lamp and nickname with a status | | | 3, 4, 37, 39, 42, 69 |
| 6 | During focus leave the app for 30 seconds, then return | After about 10 s your partner's screen shows your lamp flickering and "Away from the app" (the moderator tells you); on return it is lit again and you see "Your lamp flickered..." | | | 75, 76 |
| 7 | Turn on "Quick messages" (your partner turns it on too) and send one message | Your partner's screen shows the message for about 4 s (the moderator tells you); a second tap within 10 s is not possible | | | 10-12 |
| 8 | Wait for the break and then for the end of the session | Your phone shows "Breathe in 4" and changes at the same moment as your partner's; at the end the Summary opens on both: "You and ... kept your lamps lit for 5 min." | | | 6, 25, 89 |
| 9 | On Summary choose "How did it go?", send one thank-you, then tap "Share your night" | A star rises; your partner sees "... sent you" within a few seconds (the moderator tells you); each can be done only once; the share sheet opens with a picture that shows no partner name | | | 71, 72, 92 |
| 10 | On Summary tap "Add <name> as a friend". Your partner accepts (the card says "would like to study with you again" > Accept, or the request on the Friends tab) | The card says "Request sent"; after accepting, you see your partner under "Friends" with status and streak. (Another way to add a friend: the + button and the friend code) | | | 97, 98, 108, 109 |
| 11 | Go to Home, then open Journey and Profile | The session is listed as Completed; the streak, a star and "Together" show | | | 7, 73, 104 |

### D. Friends (you and the partner you added in task 10)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 12 | Open Friends > Everyone and tap "Show me" (confirm). Your partner opens Everyone and taps you | You are listed; your profile shows streak, totals and the last 7 days, never an email; you can tap "Hide me" and disappear from the list | | | 99, 100 |
| 13 | On your friend's profile tap "Set a weekly goal" and pick 3 | Your phone and your partner's show the same "Weekly pact": "1 of 3 this week" with one lamp lit (the session of task 8 counts) | | | 110, 111 |
| 14 | Tap "Invite to study" on your partner's profile and pick 15 / 3. Your partner (on any tab) taps "Study together" on the banner. Then tap "End session" and confirm | The same session opens on both phones; you see "Session ended early"; your partner sees "...'s lamp went out. Yours is still lit." with "Light your lamp again" and "Back to home" | | | 101, 6, 41 |

### E. Report (you and your partner)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 15 | Start a new pair session (Custom 5 / 1 / 1). Tap "Report a problem", pick a reason and send (it is only a test) | You see "Thanks for letting us know" and the session ends; your partner sees the partner-left dialog (the moderator tells you) | | | 8 |

### F. Study hall (you and two other students, who can be the moderator's devices)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 16 | Choose Custom 5 / 1 / 1 and tap "Hall"; the two other students tap "Hall" one after the other. Watch the waiting screen. When the session opens, tap "Leave the hall" and confirm | Your waiting screen shows "N of 3 here" and a lamp lights as a student sits down; when the third taps, all three open the same session with three lamps and the same timer; after you leave, your lamp goes out for the other two and they carry on | | | 113-117 |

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
