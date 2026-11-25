# User Acceptance Testing (UAT) checklist

One copy of this sheet per tester. Fill it in during or right after the session. Leave a field empty if it does not apply.

## Notes for testers

- Open the app at https://study-together-fyp.web.app
- Keep the screen on and stay on the app tab for the whole session. Mobile browsers can put a background tab to sleep, which your partner would see as "Your partner left".
- Choose the 15/3 preset or a longer one. The 1/1 test preset is hidden in the online version.
- Use an up-to-date browser (Chrome or Safari).

## 1. Session details

| Field | Value |
|---|---|
| Tester pseudonym | |
| Date | |
| Start time | |
| End time | |
| Device and OS | |
| Who was the partner (pseudonym) | |
| Session recording link | |

## 2. Tasks

Tester performs each task. Observer marks Pass or Fail and writes any comment.

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 1 | Sign in | The tester signs in anonymously and reaches the home screen | | |
| 2 | Choose a session length | The tester picks one of the presets | | |
| 3 | Find a partner | The waiting screen appears and the tester is paired with the partner who chose the same preset | | |
| 4 | See the synchronized timer on both devices | Both devices show (almost) the same remaining time | | |
| 5 | See the partner's status change | When the focus phase changes to a break (or the partner leaves), the status updates on the other device | | |
| 6 | Finish or end a session | The session finishes at the end of the timer, or the tester ends it with "End session" and returns home | | |
| 7 | See the session in history | The session appears in "Recent sessions" (Completed or Ended early) and the streak is shown | | |
| 8 | Report a partner (use a test account) | The tester picks a reason, the report is sent, and the session ends | | |
| 9 | Cancel while waiting | The tester taps cancel on the waiting screen and returns home without being matched | | |
| 10 | Turn quick messages on | The "Quick messages" switch is off at the start. After the tester turns it on, the message buttons appear only once the partner has turned it on too | | |
| 11 | Send a quick message | The tester taps one message. A second tap within 10 seconds is not possible (buttons are disabled) | | |
| 12 | Receive a quick message | With the switch on, "Partner: ..." appears for about 4 seconds. With the switch off, nothing appears | | |

## 3. Feedback form

Rate from 1 (very poor) to 5 (very good). Circle or write the number.

| Question | Rating (1-5) |
|---|---|
| Ease of use | |
| Clarity of the partner status | |
| The timer (clear and in sync) | |

Open questions:

1. What did you like?

   

2. What was confusing?

   

3. What would you add?

   

4. The app has no chat. An optional set of preset quick messages (for example "Good luck!") could be added. Would you want this?

   

## 4. Account tasks (optional account, added in the redesign)

Use a test email address you can open. The Email/Password sign-in method must be enabled in the Firebase console.

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 13 | Guest save-progress prompt | As a guest, finish one full session. A "Keep your streak safe" sheet appears; "Not now" closes it. The History tab shows the "History stays on this device" banner | | |
| 14 | Create an account (upgrade the guest) | Profile → Create account: enter nickname, email, password (8+ characters), tick the box. "You're all set!" appears. History and streak from the guest are still there | | |
| 15 | Edit nickname | Profile → Display name → change it → Save. The new name shows on Profile. In the next session the partner sees this nickname (never the email) | | |
| 16 | Sign out and sign in | Settings → Sign out → confirm. The Welcome screen appears. Sign in with the same email and password (on the same or another device): the same history and streak appear | | |
| 17 | Wrong password | Sign in with a wrong password. A red message appears and the tester stays on the Sign in screen | | |
| 18 | Reset password | Sign in → Forgot password? → enter the email → Send reset link. "Check your email" appears and the email arrives | | |
| 19 | Sign in over a guest with history | As a new guest, finish a session, then Profile → I already have an account → sign in. A warning dialog appears before the guest is replaced | | |
| 20 | Delete my data | Settings → Privacy & data → Delete my data → confirm. An account user must enter the password; a guest does not. The Welcome screen appears and signing in with the old account no longer works | | |

## 5. Fixes and polish after Phase 4/5 testing (use a real Android phone)

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 21 | Verification email | Create an account with an email you can open. A verification email arrives (check spam). Profile shows "Not verified" and a "Resend verification email" row. Everything else (find a partner, history) still works | | |
| 22 | Verify and refresh | Open the link in the email, return to the app. Profile shows "Verified" (switch to another tab and back if needed) and the resend row disappears | | |
| 23 | Resend cooldown | Tap "Resend verification email" twice quickly. The first shows "Verification email sent"; the second asks you to wait some seconds | | |
| 24 | No stretch when scrolling | On Profile, History, Home and the Session screen, pull past the top and bottom. The content never stretches; it simply stops | | |
| 25 | Session polish | During a session the ring moves smoothly. When focus turns into break (and back) the phone vibrates. "Session complete" says "You studied together for X min" | | |
| 26 | 7-day chart | After a completed session, History shows "Last 7 days" with today's bar (the rightmost, darker) showing the minutes | | |
| 27 | Badges | Profile shows "Badges" with locked ones in grey. After the first completed session "First session" is coloured. Tapping a locked badge says how to unlock it | | |
