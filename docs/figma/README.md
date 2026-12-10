# Figma design exports (8 Dec 2026)

PNG exports of the Figma file "Study Together – FYP App Design", for report section 4.4 (wireframes) and for placing next to the real screenshots in `docs/screenshots/` (section 4.5).

- **Identity:** "Two Lamps" (`DESIGN.md`): ink and amber, night-only, Fraunces + DM Sans. It replaces the earlier Nunito / terracotta design, which was deleted from the Figma file on 8 Dec 2026 (the change of identity was approved on 26 Nov 2026; write it in the report as a documented design change).
- **How it was made:** built in Figma on 8 Dec 2026 with Claude's help, from `DESIGN.md`, the app code and the screenshots in `docs/screenshots/`. Texts follow the app (for example `privacy_screen.dart`, `hall_summary_screen.dart`). The student must be able to explain every screen and every design decision.
- **Format:** 1x PNG. Phone screens are 390 x 844 px (a few scrolling pages are taller). For a sharper image, export again from Figma at 2x.
- **Folders:** `screens/` (63 phone screens), `flows/` (9 overview images, one per flow), `design-system/` (colours, type, components).

## Screens and the real screenshot to place beside each

| Figma screen | Real screenshot (`docs/screenshots/`) | Feature |
|---|---|---|
| `screens/01-launch` | | Launch |
| `screens/02-welcome` | `01_welcome.png` | Guest start (FR1) |
| `screens/03-lighting-your-lamp`, `04-error-no-connection` | | Sign-in loading, no connection |
| `screens/05-home` | `02_home.png` | Home, session length (FR4), "Working on" |
| `screens/06-custom-session-sheet` | `03_custom_session.png` | Custom length (FR4) |
| `screens/07-waiting` | `04_waiting.png`, `30_smart_matching.png` | Pairing queue (FR1), smart matching |
| `screens/08-still-looking`, `09-someone-sat-down` | | Waiting, partner found |
| `screens/10-ignition-3-2-1`, `11-focus` | `05_session_focus_calm.png`, `06_session_focus_controls.png` | Synchronized timer, partner status (FR2) |
| `screens/12-break-breathe` | `08_session_break_breathe.png` | Break, breathe together |
| `screens/13-quick-messages-on`, `14-message-received`, `16-partner-messages-off` | `06c_quick_messages_all.png`, `07_quick_message_received.png` | Quick messages (FR5) |
| `screens/15-partner-away` | `08b_partner_away.png` | Shared flame (away from the app) |
| `screens/17-end-session-dialog`, `18-partner-left-dialog` | `15_end_session_dialog.png`, `21_partner_left.png` | End session, partner left |
| `screens/19-report-sheet`, `20-report-sent` | `16_report_sheet.png`, `17_report_sent.png` | Report partner |
| `screens/21-summary-top`, `22-summary-scrolled-guest`, `23-ended-early` | `09_summary.png`, `10_summary_checkin_thanks.png`, `38_summary_ended_early.png` | Summary, check-in, thanks, ended early |
| `screens/24-share-your-night` | `20_share_your_night.png` | Share your night |
| `screens/25-journey` to `27-journey-guest-save-banner` | `12_journey.png` | Journey, history and streak (FR4) |
| `screens/28-home-first-launch`, `29-error-couldnt-pair` | | First launch, pairing error |
| `screens/30-create-account` to `38-save-your-progress-sheet` | `14_create_account.png`, `36_check_your_email.png`, `37_sign_in.png` | Optional account, confirm email, sign in |
| `screens/39-profile-guest`, `40-profile-signed-in`, `41-edit-display-name-sheet` | `13_profile.png`, `13b_profile_badges.png` | Profile, night sky, badges |
| `screens/42-settings-signed-in`, `43-settings-guest` | `18_settings.png` | Settings |
| `screens/44-privacy-and-data` to `46-confirm-delete-my-data` | `19_privacy_data.png`, `19b_privacy_data_more.png` | Privacy and data |
| `screens/47-friends-guest` to `51-everyone` | `22_friends_guest.png`, `23_friends.png`, `23b_add_friend.png`, `23d_friend_requests.png`, `24_everyone.png` | Friends page (Phase 11, supervisor-approved change) |
| `screens/52-student-profile-friend` | `25_student_profile.png`, `25b_student_profile_scrolled.png` | Student profile |
| `screens/53-invite-choose-length-sheet` to `56-session-with-a-friend` | `26_invite_length.png`, `27_invite_waiting.png`, `28_invite_banner.png`, `29_friend_session.png` | Invite a friend to study |
| `screens/57-summary-study-again-offer`, `58-summary-request-sent` | `31_study_again.png` | Study again (Phase 12) |
| `screens/59-student-profile-weekly-pact`, `60-weekly-pact-goal-sheet` | `32_weekly_pact.png`, `32b_pact_goal.png` | Weekly pact (Phase 12) |
| `screens/61-hall-waiting`, `62-hall-running`, `63-hall-summary` | `33_hall_waiting.png`, `34_hall_running.png`, `35_hall_summary.png` | Study hall (Phase 12) |

## Known differences from the app

- `screens/05-home` (and `28-home-first-launch`) do not show the **Hall** button that sits beside "Light your lamp" in the real app (added with Phase 12). The real screenshots `02_home.png` and `11_home_after_session.png` (retaken 9 Dec) do. If you place them side by side, say in the caption that the wireframe predates the Hall button, or add the button in Figma and export again.
- `screens/52-student-profile-friend` is cut before the Weekly pact card; `25b_student_profile_scrolled.png` shows it.
- The lamps, window and night sky are simplified vector drawings, not pixel copies of the Flutter painters.
- Icons are simple line icons, not the Phosphor duotone set used in the app.
- "Privacy and data" and the delete confirmation merge two app dialogs ("Confirm it is you" and "Delete your data?") into one screen.
- Long pages (Journey, Profile) are cut at the bottom, like the real screenshots, because they scroll in the app.
