# UAT tester sheet (short version, about 45 minutes)

One copy per tester. The tester performs each task; the observer writes what really happened in **Actual result** and marks **Status** (Pass if it matches the expected result, Fail if not). **Leave Actual result and Status empty until the test is really done.** The "Full list" column points to the detailed task in `docs/uat_checklist.md` (95 tasks, used by the developer).

Online version of this sheet (Google Form, one response per tester): https://docs.google.com/forms/d/e/1FAIpQLSd9igYShqyk_stdmxYgmbYi2JdxFSuRqzDCDs-FXZN-ftJKjA/viewform

## Before you start

- Android only: install `app-release.apk` (allow "Install unknown apps" for the app you opened it from).
- Two testers sit in the same recorded meeting (or the same room) and run the pair tasks at the same moment.
- Use **Custom 5 / 1 x 1** (5 minutes focus + 1 minute break = 6 minutes) for the pair tasks. Both testers must choose exactly the same settings, or they will not be matched.
- Keep the screen on. Do not close the app unless a task says so.

## 1. Participant details

| Field | Value |
|---|---|
| Pseudonym used in the report (for example Tester 1) | |
| Is a university student (target user)? | |
| University / course / year | |
| Contact (email or phone), for verification by the examiners only | |
| Agreed to the recording (or a photo only)? | |
| Phone model and Android version | |
| Partner pseudonym | |
| Date | |
| Start time / end time | |
| Recording link | |

## 2. Tasks

### A. Alone (each tester)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 1 | Open the app and tap "Continue as guest" | Your lamp lights and Home opens | | | 1, 66 |
| 2 | Pick a length; then tap "Custom" and choose 5 / 1 / 1 | The pill shows your choice and the lamp panel shows the same | | | 2, 49 |
| 3 | Tap "Light your lamp", then Cancel on the waiting screen | You return home and are not matched | | | 9 |

### B. First session together (both testers, same settings)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 4 | Both tap "Light your lamp" (one first, the other a few seconds later) | The first tester sees "Someone sat down beside you." and both sessions open | | | 3, 69 |
| 5 | Watch the 3-2-1 and the timer | Both phones show (almost) the same remaining time | | | 4, 37 |
| 6 | Look at your partner's lamp and name | Status is shown under each lamp; a guest partner is "Anonymous student" | | | 39, 42 |
| 7 | One tester leaves the app for 30 seconds during focus, then returns | After about 10 s the other phone shows that lamp flickering and "Away from the app"; on return it is lit again and the tester sees "Your lamp flickered..." | | | 76 |
| 8 | Both turn on "Quick messages", one sends a message | The other phone shows the message for about 4 s; a second tap within 10 s is not possible | | | 10-12 |
| 9 | Wait for the break | Both phones show "Breathe in 4" and the lights change at the same moment | | | 89 |
| 10 | Let the session finish | Summary opens on both phones: "You and ... kept your lamps lit for ..." | | | 6, 25 |
| 11 | On Summary: choose "How did it go?" and send one thank-you | A star rises; the partner sees "... sent you" within a few seconds; each can be done only once | | | 71, 72 |
| 12 | Tap "Share your night" | The share sheet opens with a picture; no partner name on it | | | 92 |
| 13 | Go home and open Journey and Profile | The session is listed as completed; the streak and a star show | | | 7, 73 |

### C. Second session: ending early (both testers)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 14 | Start a new pair session. Tester A taps "End session" and confirms | A sees "Session ended early". B's partner lamp fades, then "...'s lamp went out. Yours is still lit." with "Light your lamp again" and "Back to home" | | | 6, 41 |

### D. Third session: report (both testers; use a test account as the reported partner)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 15 | Start a pair session. Tester A taps "Report a problem", picks a reason and sends | A sees "Thanks for letting us know" and the session ends for A; B sees the partner-left dialog | | | 8 |

### E. Account (one tester at a time, with an email you can open)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 16 | Profile > Create account. First type two different passwords | "Passwords do not match" and no account is made | | | 93 |
| 17 | Type the same password twice and create the account | "Check your email" opens and shows your address | | | 14, 94 |
| 18 | Tap "I've opened the link" BEFORE opening the email | "Not confirmed yet" | | | 94 |
| 19 | Open the link in the email, return to the app | "You're all set!" and Home; your history and streak are still there | | | 94 |
| 20 | Settings > Sign out, then sign in with the same email | The same history and streak appear | | | 16 |
| 21 | Settings > Privacy & data > Delete my data (enter the password) | Welcome opens; signing in with that email no longer works | | | 20 |

### F. Friends (both testers, each with a confirmed account and a nickname; do this BEFORE task 21, which deletes the account)

| # | Task | Expected result | Actual result | Status | Full list |
|---|---|---|---|---|---|
| 22 | Tester B taps + on the Friends tab, types Tester A's friend code and sends a request; A accepts | Both see each other under "Friends" with status and streak | | | 97, 98 |
| 23 | A opens Everyone and taps "Show me"; B opens Everyone and taps A | A is listed; A's profile shows streak, totals and the last 7 days, but no email | | | 99, 100 |
| 24 | A invites B to study (15 / 3); B taps "Study together" on the banner | The same session opens on both phones with the timer in sync | | | 101 |
| 25 | After a session you were matched into (not friends), tap "Add <name> as a friend" on the summary; the other accepts | Both see each other under "Friends" | | | 108, 109 |
| 26 | On a friend's profile tap "Set a weekly goal" and pick 3; finish one session together | Both phones show the same "1 of 3 this week" | | | 110-112 |
| 27 | Three testers: same length on Home, all tap "Hall"; one leaves during the session | All three sit in one session with three lamps; the leaver's lamp goes out for the others and they carry on | | | 113-117 |

## 3. Feedback form

Rate from 1 (very poor) to 5 (very good).

| Question | Rating (1-5) |
|---|---|
| Ease of use | |
| Clarity of the partner status | |
| The timer (clear and in sync) | |
| Studying beside someone helped me focus | |
| I would use this app again | |

Open questions (write a few words):

1. What did you like?

2. What was confusing or needs improvement?

3. What would you add?

4. The app has no chat; only an optional set of preset quick messages. Is that enough?

## 4. After the test (for the developer, not the tester)

For the report (Chapter 5.3 and Chapter 6), sort every comment into one of three groups:

| Comment | Group (similar positive feedback / improvement I fixed / improvement kept for future work) | What I did |
|---|---|---|
| | | |
