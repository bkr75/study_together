# Implementation screenshots (Chapter 4.5)

Taken on 3 Dec 2026 from the release APK on an Android emulator (Pixel 7, 1080x2400). The partner was a second client (local web build). The status bar was set to a fixed 9:30 (Android demo mode); the greeting ("Good morning") follows the emulator clock. Place each one next to its wireframe.

| File | Screen | Feature |
|---|---|---|
| 01_welcome.png | Welcome | Anonymous sign-in (guest-first) |
| 02_home.png | Home, guest (retaken 9 Dec: 4-tab bar and the Hall button next to "Light your lamp") | Duration presets, start matching, study hall entry |
| 03_custom_session.png | Custom session sheet | Custom durations (FR4) |
| 04_waiting.png | Waiting | Pairing queue, cancel |
| 05_session_focus_calm.png | Session (controls faded) | Synchronized timer, partner status |
| 06_session_focus_controls.png | Session (controls shown) | Quick messages switch, End session, Report |
| 06b_session_partner_streak.png | Session | Partner's streak shown (FR2) |
| 06c_quick_messages_all.png | Session (scrolled) | All five preset quick messages, waiting for the partner to opt in (FR5) |
| 07_quick_message_received.png | Session | Preset quick message received (FR5) |
| 08_session_break_breathe.png | Session, break | Both partners "On Break", breathe together |
| 08b_partner_away.png | Session, break | Partner shown "Away from the app" (the web client was in a background tab) |
| 09_summary.png | Summary | Session completed |
| 10_summary_checkin_thanks.png | Summary (scrolled) | Check-in, thank-you, streak |
| 11_home_after_session.png | Home with an account (retaken 9 Dec) | Streak (5 days), things in the room, last session, Hall button |
| 12_journey.png | Journey (retaken 4 Dec) | Streak card, **focus insights** (Phase 11.3), weekly statistics |
| 13_profile.png | Profile (retaken 10 Dec: emulator build, local Firebase emulators, 18 sample sessions from `tool/seed_profile_screenshot.py`) | Account, totals, best streak, night sky |
| 13b_profile_badges.png | Profile, scrolled (retaken 4 Dec) | Badges, display name, Settings link |
| 14_create_account.png | Create account (retaken 9 Dec: "privacy notice" is now an amber link) | Optional email account |
| 15_end_session_dialog.png | End session dialog | End session early |
| 16_report_sheet.png | Report a problem | Report partner (fixed reasons) |
| 17_report_sent.png | Report sent | Report recorded, session ended |
| 18_settings.png | Settings | Quick-message default, lamp colour, reduce motion, account |
| 19_privacy_data.png | Privacy & data, top (retaken 9 Dec) | What is stored and what the partner sees, incl. study hall |
| 19b_privacy_data_more.png | Privacy & data, scrolled (new 9 Dec) | "What friends and Everyone see", weekly goal, what Delete removes |
| 20_share_your_night.png | Share sheet | Share image (no partner name) |
| 21_partner_left.png | Partner-left dialog | Partner ended the session (FR: partner-left handling) |

Not captured: email verification ("Check your email"), because it needs a real email account; take it yourself with your own test email if you need it.

## Phase 11 screens (taken 4 Dec 2026)

Taken on the same Android emulator (Pixel 7, status bar fixed at 9:30, timezone Malaysia). The Friends screens need confirmed accounts, so this build talked to the **local Firebase emulators** (`--dart-define=EMULATORS=true`), never the real database. The students are test accounts with made-up names (Sara, Omar, Lina, Yousef, Noor). The second student (Omar) was a web client.

| File | Screen | Feature |
|---|---|---|
| 22_friends_guest.png | Friends tab, guest | Friends need an account ("Study with friends", Create account) |
| 23_friends.png | Friends tab (redesign 5 Dec) | People first: two requests folded into one row, friends with status ("Studying now", "Online · 5 days together", buddy streak), quick Invite button for the friend who is online, + button for adding a friend |
| 23b_add_friend.png | "Add a friend" sheet | My friend code with Copy and Share, the box for a friend's code, Send friend request |
| 23c_friends_empty.png | Friends tab, no friends yet | Empty state: two lamps, "Study with someone you know", Add a friend, Share my code |
| 23d_friend_requests.png | Friends tab, requests opened | The folded requests row opened in place: Accept / Decline for each |
| 24_everyone.png | Friends tab, Everyone (redesign 5 Dec) | "You are hidden · Show me" banner (opt-in, with a confirm dialog), listed students sorted by status and streak |
| 25_student_profile.png | Student profile, top (retaken 9 Dec) | Public numbers, "5 days together · 5 sessions", last 7 days chart |
| 25b_student_profile_scrolled.png | Student profile, bottom (new 9 Dec) | Weekly pact card before a goal is set ("Set a weekly goal"), Invite to study, Remove friend |
| 26_invite_length.png | Invite sheet | Choosing the session length for an invite |
| 27_invite_waiting.png | Waiting for a friend | "Waiting for Omar...", 2-minute countdown, Cancel invite |
| 28_invite_banner.png | Invite banner on Home | "Omar invites you to study" with Not now / Study together |
| 29_friend_session.png | Session with a friend | The normal synchronized session, opened from an invite |
| 30_smart_matching.png | Waiting with "Working on: Code" | Smart matching (Phase 11.2): "Looking for someone who is also coding..." and the countdown to the wider search |
| 31_study_again.png | Summary with "Study with Sara again?" | Phase 12.1: after a full session, one button sends a friend request to the partner (both have a nickname) |
| 32_weekly_pact.png | A friend's profile with a weekly pact | Phase 12.2: "You and Omar · 2 of 3 this week", two of three lamps lit, "1 more to go", Change goal / Remove |
| 32b_pact_goal.png | Weekly goal sheet | Choosing 1 to 7 sessions a week (3 is the current goal) |
| 33_hall_waiting.png | Waiting for a study hall | Phase 12.3: "Waiting for 1 more...", "2 of 3 here", one seated lamp, one empty seat |
| 34_hall_running.png | A running study hall | Three lamps (nicknames, mine in amber), the shared timer, "2 others studying with you", Leave the hall / Report a problem |
| 35_hall_summary.png | Study hall summary | "You and 2 others kept your lamps lit for 100 min." (this one: 25/5 x 4) |

Note: screenshots 05-10, 15-18 and 20-21 were taken on 3 Dec and still match the app (14 and 19 were retaken on 9 Dec). 13_profile shows the test email `sara@test.local`.

## Retaken and added on 9 Dec 2026

Taken on the same Android emulator (Pixel 7, status bar fixed at 9:30, timezone Malaysia), from a release build wired to the **local Firebase emulators** (never the real database). The accounts are test accounts with made-up names (Sara, Omar, Lina); Omar's profile and the session partner were written into the local emulator by a script, so the numbers on his profile are sample data, not a real student.

Why: after 3-6 Dec the code changed these screens, so the older images no longer matched the app (Hall button on Home, new Privacy text, amber "privacy notice" link, Weekly pact card on a friend's profile).

| File | Screen | Feature |
|---|---|---|
| 36_check_your_email.png | Check your email | Email confirmation required (resend after 60 s, "Wrong email? Start again") |
| 37_sign_in.png | Sign in | Sign in to an existing account, Forgot password |
| 38_summary_ended_early.png | Summary after "End session" | Ended-early summary, check-in and thank-you |

Still not captured as real screenshots (Figma only): Forgot password and reset-link-sent, Edit display name, Confirm sign out, Confirm delete my data, Save your progress sheet, empty Journey, Still looking, Someone sat down, 3-2-1, Error couldn't pair, first-launch Home. The report does not need every screen.
