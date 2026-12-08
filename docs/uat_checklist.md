# User Acceptance Testing (UAT) checklist (the developer's full list, 130 checks)

This is the **full list** of everything worth checking, written phase by phase. The testers do **not** do all of it: the short sheet `docs/uat_tester_sheet.md` (18 tasks, about 60 minutes) samples it, and its "Full list" column says which checks each task covers. Use this list for your own tests, the dry run, and anything a tester could not try. The plan, dates and evidence are in `docs/uat_plan.md`.

Fill it in during or right after a test. Leave a field empty if it does not apply, and never fill Actual result or Status before the check is really done.

## Notes for testers

- The main platform is **Android**: install `app-release.apk` (link in the invitation; allow "Install unknown apps"). The phone needs internet.
- The web version (https://study-together-fyp.web.app) is only for quick two-window tests by the developer; it may be older than the APK. Do not use it for the UAT.
- Keep the screen on and stay in the app. If the app is hidden for more than about 10 seconds during focus, your partner sees your lamp flicker (that is a feature, task 76).
- Pair tasks: both testers choose exactly the same length (Custom 5 / 1 x 1, or 15/3). The 1/1 preset exists only in debug builds.
- Account tasks need an email you can open on the phone.

## 1. Session details

| Field | Value |
|---|---|
| Tester pseudonym | |
| Date | |
| Start time | |
| End time | |
| Device and OS | |
| Who was the partner (pseudonym) | |
| Evidence filed (invitation and reply screenshots)? | |

## 2. Tasks

Tester performs each task. Observer marks Pass or Fail and writes any comment.

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 1 | Sign in | The tester signs in anonymously and reaches the home screen | | |
| 2 | Choose a session length | The tester picks one of the presets | | |
| 3 | Find a partner ("Light your lamp") | The waiting screen ("Looking for someone to study beside you...") appears and the tester is paired with the partner who chose the same preset | | |
| 4 | See the synchronized timer on both devices | Both devices show (almost) the same remaining time | | |
| 5 | See the partner's status change | When the focus phase changes to a break (or the partner leaves), the status updates on the other device | | |
| 6 | Finish or end a session | The session finishes at the end of the timer, or the tester ends it with "End session" and returns home | | |
| 7 | See the session in history | The session appears as "Last session" on Home and under Journey (Completed or Ended early), and the streak is shown | | |
| 8 | Report a partner ("Report a problem", use a test account) | The tester picks a reason, the report is sent, and the session ends | | |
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
| 13 | Guest save-progress prompt | As a guest, finish one full session. On the summary, below the stats, a "Save your progress" banner appears (no pop-up sheet). Journey shows the "History stays on this device" banner | | |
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
| 25 | Session polish | During a session the progress line under the timer moves smoothly. When focus turns into break (and back) the phone vibrates. The summary says "You kept your lamp lit for X min" (or "You and <nickname> kept your lamps lit...") | | |
| 26 | Week chart | After a completed session, Journey (W) shows this week Monday to Sunday with today's bar darker, showing the minutes | | |
| 27 | Badges | Profile shows "Badges" with locked ones in grey. After the first completed session "First session" is coloured. Tapping a locked badge says how to unlock it | | |

## 6. Visual identity "Two Lamps" (Phase 6, use a real Android phone)

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 28 | Paper screens | Welcome, Home, Journey, Profile, Settings, Privacy, Create account and Sign in have a cool light-grey background with dark navy text. Each screen has at most one filled (dark navy) button | | |
| 29 | Ink screens | After "Light your lamp", the Waiting, Session and Summary screens are dark navy, full screen, with no tab bar. The phone's status-bar icons are light and readable. The End-session dialog and the Report sheet are dark too | | |
| 30 | Still looking | Wait 45 seconds without a partner. The text changes to "Still looking..." with "Keep waiting" and "Change session" | | |
| 31 | Partner left | Partner ends the session. The dialog says "<nickname or Anonymous student>'s lamp went out. Yours is still lit." | | |
| 32 | Timer | The countdown is large and the digits do not shift sideways as they change. A thin line under it fills up during each phase | | |
| 33 | Reduce motion | Settings → Reduce motion on. In a session the progress line jumps once a second instead of gliding. Close and reopen the app: the switch is still on | | |
| 34 | Phone setting | Switch Reduce motion off, then turn on the phone's "Remove animations" (Android Settings → Accessibility). The progress line again jumps instead of gliding | | |
| 35 | Readability | Testers can read every text, including small grey text, in normal room light and outside | | |

## 7. Two Lamps (Phase 7, two real phones)

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 36 | Waiting lamps | After "Light your lamp", your amber lamp is lit and slowly breathes; the second lamp ("Not here yet") is dark | | |
| 37 | Ignition | When paired, both phones show 3, 2, 1 between the lamps, then both lamps light up together. The timer keeps counting during the 3-2-1 | | |
| 38 | Late join | Leave the app during the 3-2-1 and come back (or reload): no countdown, lamps already lit | | |
| 39 | Partner's lamp follows status | Your lamp is amber, your partner's is sea-green. On a break both lamps dim and look cooler; back to focus they brighten | | |
| 40 | Pool of light | The light pool between the lamps shrinks during each phase and is wide again at the start of the next phase | | |
| 41 | Lamp goes out | Partner ends the session or closes the app. Their lamp fades out, then the dialog "<name>'s lamp went out. Yours is still lit." appears | | |
| 42 | Names | Partner with an account: their nickname is under their lamp. Guest partner: "Anonymous student". Never an email | | |
| 43 | Reduce motion | With Reduce motion on, the lamps do not breathe and fades are instant; everything else works | | |
| 44 | Screen reader (TalkBack) | On the progress line TalkBack reads e.g. "18 minutes 42 seconds remaining, partner studying"; on a lamp "Your lamp, studying" | | |
| 45 | Performance (low-end phone) | Settings → Developer options → "Profile HWUI rendering" (bars on screen). During a session the bars stay under the green line while both lamps breathe; the phone does not get warm or laggy over 10 minutes | | |

## 8. Layout language (Phase 8, real phone)

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 46 | Pill navigation | The bottom bar is a floating rounded pill with three icons. The active one has a soft amber pill. Long-press shows "Home", "Journey", "Profile"; TalkBack reads "Home tab" etc. Nothing is hidden behind it at the bottom of each tab | | |
| 47 | Timer and cycle dots | The countdown is very large and thin. Under it, one dot per cycle: finished cycles are light, the current one is amber and slowly pulses, later ones are faint | | |
| 48 | Home | One dark lamp panel, duration pills (the chosen one dark), a pencil "Custom" pill, one "Last session" row (tap opens Journey) and one dark "Light your lamp" button. (The "This week" bars moved to Journey in step 9.0) | | |
| 49 | Custom pill | Tap "Custom", choose 40 / 8 / 3. The pill shows "40/8 ×3" and the lamp panel shows the same settings | | |
| 50 | Journey D / W / M | Switch D, W, M: the big numbers change (sessions, focused); W shows Monday to Sunday bars with letters; M shows one thin bar per day. A range with no sessions shows "No sessions yet" between two thin lines | | |
| 51 | Profile | Order: name, three tiles (Total focus, Together, Best streak), badges, then a list ending with Settings | | |
| 52 | Settings and Privacy | Settings shows the groups Session, General, Account and privacy, About as soft grey rounded lists. Switches on are a dark track with an amber knob. Check that the grey lists stand out enough from the background | | |
| 53 | Welcome | Three rows (Study next to someone; No chat, no camera, no pressure; Your progress is saved), one dark "Continue as guest", "I have an account" opens Sign in, and "Free. No ads." | | |

## 9. Visual fixes (Phase 8.5, real phone; also try Settings → Display → Font size larger)

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 54 | Home header | The greeting never runs into the streak chip (a long greeting ends with "..."). With no streak there is no chip at all | | |
| 55 | Nothing behind the nav | On Home, Journey and Profile scroll to the bottom: "Light your lamp" and the last Profile row (Settings) are fully visible above the floating pill, with a small gap | | |
| 56 | Arrows | Settings and Privacy rows end with a thin grey ">" arrow, not a triangle | | |
| 57 | Journey title and banner | A new guest with no sessions sees the title "Journey" and no "History stays on this device" banner. After one completed session the banner appears. Profile always shows its own banner for guests | | |
| 58 | Session sides | Under your lamp and your partner's lamp there is the same kind of status chip, at the same height. The Quick messages header is small grey text; the switch and buttons still work | | |
| 59 | Home hero | Two dark lamps (yours, and a fainter "Partner" one) and a few very faint dots like stars. Nothing moves | | |
| 60 | Avatar | Profile shows a small lamp on a sea-green circle (guest or no nickname), or the nickname's first letter | | |

## 10. Step 9.0 (real phone; also try Settings → Display → Font size larger)

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 61 | Home on one screen | On a ~360 x 640 phone at normal font size, Home does not scroll. The lamp panel gets smaller rather than pushing things off. There is no "This week" chart. With a larger font size Home scrolls, and the last row is never cut off by the "Light your lamp" button (it fades out above it) | | |
| 62 | One chip row | The session-length pills are on one line; swipe sideways to reach "Custom" (last). There is an empty row under them (kept for a later feature) | | |
| 63 | Summary banner | New install as a guest: end a session early. No banner. Then complete a full session: a "Save your progress" banner appears below the stats, with an outlined "Create account" button (no pop-up). Complete another session: the banner does not appear again | | |
| 64 | Partner's streak | With a partner who has no streak, nothing is shown under the lamps. With a partner who has a streak, "Partner's streak: N days" appears | | |
| 65 | Nav fade | On Journey or Profile scroll so cards pass under the floating pill: they fade into the page and do not show at the pill's sides | | |

## 11. Phase 10 "Room light" (real phones, two testers; try with the phone's "Remove animations" off, then on)

| # | Task | What should happen | Pass/Fail | Comments |
|---|---|---|---|---|
| 66 | Welcome | First start shows a dark room: another student's lamp glowing, yours dark. "Continue as guest" lights your lamp, then Home opens | | |
| 67 | Pull the chain | On Home, drag your lamp's chain down and let go: the lamp lights and the waiting screen opens. A short pull springs back and does nothing. Tapping the lamp or "Light your lamp" also works | | |
| 68 | Working on | On Home pick "Working on: Code" (tap again to clear it). In the session your partner sees "Code" under your name, and you see theirs | | |
| 69 | Someone sat down | Tester A waits; tester B starts the same session length. On A's phone the empty seat's lamp lights dimly with "Someone sat down beside you." and a short vibration, then the session opens | | |
| 70 | Session room | Both lamps light together after 3-2-1. On a break your lamp dims and cools. If one tester ends the session, their lamp goes out on the other phone | | |
| 71 | Check-in and star | On Summary choose "How did it go?": a star rises from the desk into the window (with animations off it simply appears). The choice cannot be changed | | |
| 72 | Thank-you | Each tester taps one "Thank ..." phrase. Within a few seconds the other phone shows "<name> sent you" with that phrase. It can be sent only once | | |
| 73 | Night sky | Profile shows "N lamps lit" and one star per session: bright for finished, small and dim for ended early | | |
| 74 | Whole app dark | Settings, Privacy, Sign in and Create account are dark too; all text is readable | | |
| 75 | Shared flame: quick look | During focus, tester A opens another app for about 5 seconds and comes back. On B's phone A's lamp never flickers | | |
| 76 | Shared flame: away | During focus, A leaves the app for 30 seconds. After about 10 seconds B sees A's lamp dim and flicker, with "Away from the app". When A returns, the lamp is lit again on both phones and A sees "Your lamp flickered while you were away" | | |
| 77 | Twin star | Complete a short session (1/1) where nobody leaves the app: Summary says "Neither of you left the app: a twin star", and Profile's night sky shows two stars joined by a line. After a session with an absence: a single star | | |
| 78 | Live streak | A tester with a streak of 1 sees a cup of tea next to their lamp; Summary says "Next on your desk: a small plant in 2 days." (Longer streaks: plant at 3, shelf at 7.) | | |
| 79 | One room | Light your lamp on Home: the room glides into the waiting screen instead of jumping; the same when the session opens and when it ends | | |
| 80 | Calm session | During focus, do not touch the phone for 5 seconds: the quick messages and the End / Report buttons fade away. Touch anywhere: they come back (that first touch does not press anything). During a break they stay | | |
| 81 | Glass nav | On Journey or Profile scroll so content passes under the bottom bar: it shows blurred through the bar | | |
| 82 | Lamp colour | Settings, Your lamp: choose Violet. Back on Home the lamp, the button and the selected pill are violet. Restart the app: still violet | | |
| 83 | Glass nav, scrub | On an iPhone and an Android phone: touch the bottom bar and slide a finger from Home to Profile. The light lens follows the finger, the page changes as it crosses each tab (one small tick per change), and it settles on the chosen tab when you let go | | |
| 84 | Journey progress | On Journey, the top card shows your streak (or "No streak yet") and the next badge with a bar. After finishing a session the bar moves. Nobody else's data appears | | |
| 85 | Tab fade | Switching tabs fades the new page in quickly (under 0.2 s). With "Reduce motion" on, the page changes without a fade | | |
| 86 | Glass tab bar | On Journey, scroll so the list passes under the bottom bar: it is bent and lit through the glass. Press and hold a tab: a clear glass lens swells over it and magnifies the icon. Slide the finger along the bar: the lens follows and wobbles, a tick plays at each tab, and on release it settles on the nearest tab | | |
| 87 | App icon and name | In the phone's app list the app shows two small desk lamps (one amber, one green) on dark blue, named "Study Together" | | |
| 88 | Opening moment | Close the app fully and open it: the launch screen shows the two lamps (green lit, amber out), then the amber lamp's chain is pulled and it lights, "Study Together" appears, and after about 2 seconds the app starts. Tapping the screen skips it. With "Reduce motion" on: no animation, the app starts after about 1 second | | |
| 89 | Breathe together | Two testers in a 1/1 session, phones side by side. When the break starts, both phones show the two lights and "Breathe in 4". The words and the lights change at the same moment on both phones for the whole break | | |
| 90 | Same window | Two testers in a session: both read the same "Outside your shared window: ..." line and see the same weather in the window. With a meteor shower or clear night, both say "now" when they see a shooting star: it is the same moment | | |
| 91 | Lamps lit now | Tester C stays on Home while A and B start a session: C's Home shows "2 lamps are lit right now" and two small lights in the window within a few seconds. When A and B end the session (or A closes the app), the number goes down | | |
| 92 | Share your night | After a completed session tap "Share your night": the phone's share sheet opens with a picture of the night (minutes, the two lamps, the date). Send it to yourself on WhatsApp: the picture arrives, and it shows no name of the partner | | |
| 93 | Password twice | Create account with two different passwords: "Passwords do not match" shows and no account is made. With the same password twice the account is created | | |
| 94 | Confirm your email | After Create account, "Check your email" shows your address. Tap "I've opened the link" before opening it: "Not confirmed yet". Open the link from your inbox, come back to the app: "You're all set!" shows by itself | | |
| 95 | Unconfirmed account is held | Create an account and do NOT open the link. Close the app fully and open it: it opens on "Check your email", not Home. Signing in to that account opens "Check your email" again. "Wrong email? Start again" asks to confirm and for the password, then goes back to Welcome; in the Firebase console (Authentication) that email is gone and can be used again | | |

## 12. Phase 11 Friends page (two testers, both with a confirmed account and a nickname)

| # | Task | Expected result | Actual result | Status |
|---|---|---|---|---|
| 96 | Guest gate | As a guest open the Friends tab: "Study with friends" and "Create account". With an account but no nickname: "Add a nickname first" | | |
| 97 | Friend code and request | Tester A taps the + button (or "Add a friend") and reads the code in the sheet (e.g. 4K7 QXP); Copy turns into "Copied". Tester B opens the same sheet, types A's code (spaces and lower case are fine) and taps "Send friend request": the sheet closes and "Request sent to A" appears. Sending again: "You already sent A a request". Typing B's own code: "That is your own code" | | |
| 98 | Accept | A sees "B wants to be friends" at the top of Friends (two or more requests show as one row "N friend requests" that opens on tap) and taps Accept: both see each other in "Friends · 1" with status Online and their streak; the friend who is online has a small Invite button | | |
| 99 | Everyone (opt-in) | A opens Everyone, sees "You are hidden" and taps "Show me", then confirms. Tester C (or B) opens Everyone: A appears with status and streak. A taps "Hide me" under the list: A disappears from Everyone | | |
| 100 | Student profile | Tap a friend: streak, best streak, completed, total focus, finished %, badges and the last 7 days chart. No email and no session list anywhere | | |
| 101 | Invite to study | A opens B's profile, "Invite to study", picks 15 / 3: A sees "Waiting for B..." with a 2-minute countdown. B (on any tab) sees "A invites you to study" and taps "Study together": the same session opens on both phones with the timer in sync. Repeat with "Not now": A sees "B can't study right now". Repeat and let it run 2 minutes: A sees "No answer from B" and B's banner disappears | | |
| 102 | Studying now | While A and B are in a session, tester C (A's friend) sees A as "Studying now" and the Invite button says "A is studying now" (disabled) | | |
| 103 | Remove and delete | B removes A (confirm): both friends lists are empty. Settings > Privacy & data > Delete my data on a test account: it disappears from Everyone and from friends | | |

## 13. Phase 11.1-11.3 (two testers who are friends)

| # | Task | Expected result | Actual result | Status |
|---|---|---|---|---|
| 104 | Buddy streak | After finishing a session together (invite or matched), each tester's Friends list shows the other with "Studied together once"; after sessions on 2 days in a row: "2 days together". The profile shows the same with the number of sessions | | |
| 105 | Same work first | Both testers choose "Working on: Code" and the same length: they are matched and both see "Code" under the lamps. The waiting screen said "Looking for someone who is also coding..." | | |
| 106 | Widen after 30 s | One tester alone chooses "Working on: Read": after about 30 s the text changes to "Looking for someone to study beside you...". The other tester (no "Working on", same length) is then matched with them | | |
| 107 | Focus insights | With fewer than 3 finished sessions Journey says how many more are needed. After 3 or more it shows lines such as the best time of day and the finish rate per length, matching the tester's own history | | |

Note (4 Dec 2026): a friend's invite appears only while the friend is on one of the four tabs (Home, Journey, Friends, Profile); during a session or on the summary it is not shown. In UAT task 101 the invited tester must be on a tab.

## 14. Phase 12 (6 Dec 2026: study again, weekly pact, study hall)

| # | Task | Expected result | Actual result | Status |
|---|---|---|---|---|
| 108 | Study again | Two testers with accounts and nicknames finish a session matched by chance (not friends). On Summary a card "Study with <name> again?" appears. Tester A taps "Add <name> as a friend": the card changes to "Request sent". Tester B (on the Summary or later on the Friends tab) sees the request and accepts | | |
| 109 | Study again is offered only when it makes sense | After a session that ended early, or with a guest, the card does not appear. When B asked first, A's card says so and the button reads "Accept <name>" | | |
| 110 | Set a weekly pact | Two friends: open the other's profile > "Set a weekly goal" > pick 3. Both phones show "Weekly pact" with 3 lamps and "0 of 3 this week" | | |
| 111 | Pact progress | The two friends finish one session together (invite or matched): both phones show the same "1 of 3 this week" with one lamp lit. Finishing the goal shows "Pact kept" | | |
| 112 | Change and remove a pact | Either friend taps "Change goal" (the other sees the new number) or "Remove" (the card goes back to "Set a weekly goal" on both). Removing the friend also removes the pact | | |
| 113 | Study hall: waiting | Three testers pick the same length on Home and tap "Hall". Each waiting screen shows "N of 3 here" and a lamp lights as a student sits down | | |
| 114 | Study hall: running | When the third taps, all three open the same session with three lamps, the 3-2-1 and the same timer. "2 others studying with you" is shown | | |
| 115 | Study hall: one leaves | One tester taps "Leave the hall" (confirm): their lamp goes out on the other two phones and the session carries on. When the other two also leave, the last one is told the other lamps went out | | |
| 116 | Study hall: finish | Three testers finish a full hall: all three see "You and 2 others kept your lamps lit for N min." and the session is in History | | |
| 117 | Study hall: report | In a hall, "Report a problem" asks who and why; after sending, the reporter leaves the hall and "Thanks for letting us know" opens | | |

Note: tasks 113-117 need three testers on three phones at the same time (the hall starts with three students on the same length).

## 15. Found by the full test of 6 Dec 2026 (developer checks; use two phones, or one phone and the emulator)

| # | Task | Expected result | Actual result | Status |
|---|---|---|---|---|
| 118 | Network loss while waiting | Tap "Light your lamp" (and, on another run, "Hall"). Switch on airplane mode for about 15 seconds, then off. The waiting screen sits down again by itself within about 15 seconds: another phone that now starts the same session is matched with you (or sees your seat in the hall) | | |
| 119 | Closing the app while waiting in a hall | Tap "Hall" on phone A (the other phones see "1 of 3 here"). Close the app on A (swipe it away). Within a few seconds the others see the count drop back; A's seat is gone | | |
| 120 | Back during "Deleting..." | Settings > Privacy & data > Delete my data, confirm and enter the password. While the button says "Deleting...", press the phone's Back: nothing happens. After a moment Welcome opens | | |
| 121 | Hall leaves no ghost seat | Two phones wait in the hall, a third taps "Hall" and the session opens. Start another hall at once with the same three: it again waits for three (no phone is counted twice, nobody is pulled in without tapping) | | |
| 122 | Long wait is not stale | Phone A taps "Hall" (or "Light your lamp") and waits 3 minutes. Then phones B and C (or B alone, for the normal queue) tap the same length: A is matched and the session opens on all phones. (A seat or slot older than 2 minutes is ignored, so the waiting screen refreshes it every 30 seconds.) | | |
| 123 | Large text | Settings > Display > Font size larger (and Display size larger). The study hall waiting screen, the hall, the hall summary and the weekly goal sheet show every text without cut-off or overlap (the three lamp names may wrap onto two lines) | | |
| 124 | Privacy page | Settings > Privacy & data lists the study hall (the other two students see your nickname or "Student 1, 2, 3" and whether your lamp is lit) and the weekly goal (only the two friends see it) | | |


## 16. Fixes of 8 Dec 2026 (before the UAT; developer checks on a real Android phone)

Found by a review of the code before the UAT. Changes: the screen stays on during a session and a study hall (`wakelock_plus`), an old match pointer is cleared before a new search, "privacy notice" on Create account is a link, and after "partner left" the session is closed for good.

| # | Task | Expected result | Actual result | Status |
|---|---|---|---|---|
| 125 | Screen stays on in a session | Set the phone's screen timeout to 30 seconds (Settings > Display). Start a session with a partner and do not touch the phone for 2 minutes. The screen stays on and the partner never sees "Away from the app" on your lamp | | |
| 126 | Screen stays on in a study hall | Same as 125 in a study hall: the screen stays on for 2 minutes without touching it, and the other two never see your lamp flicker | | |
| 127 | Screen can lock again afterwards | Finish or leave the session, go Home and wait: the screen turns off after the 30 seconds as usual (the lock is only held while the session or the hall is open) | | |
| 128 | Old match pointer is cleared | In the Firebase console write a fake session id into `matches/{my uid}` (an old, ended session). Tap "Light your lamp": the waiting screen keeps waiting (the old session does not open) and the pointer is gone from the console | | |
| 129 | Privacy notice link | Create account: tap the words "privacy notice": Privacy & data opens. Back returns to the form with the typed fields unchanged and the box still not ticked. Tapping the rest of the sentence ticks the box | | |
| 130 | Session closed after "partner left" | Phone and a second device in a session. Leave the app on the phone for about 1 minute until the other device shows "partner left", then tap "Back to home" there. Return to the phone | The phone shows "partner left" too (the session does not carry on as if the partner were still there) | | |
