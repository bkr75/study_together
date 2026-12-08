# Test cases

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| P1 | `decide` (pairing) | Empty slot means I should wait | slot = null, and slot = {} | `PairingAction.wait` | `wait` for both | Pass |
| P2 | `decide` (pairing) | My own uid is already in the slot | slot = {uid: me, joinedAt: now-1s} | `alreadyWaiting` | `alreadyWaiting` | Pass |
| P3 | `decide` (pairing) | Another user's slot older than 2 min is stale | slot = {uid: other, joinedAt: now-120001ms} | `overwriteStale` | `overwriteStale` | Pass |
| P4 | `decide` (pairing) | Fresh slot from another user is matched | slot = {uid: other, joinedAt: now-5s} | `match` | `match` | Pass |
| P5 | `decide` (pairing) | Exactly 120000 ms old is not yet stale | slot = {uid: other, joinedAt: now-120000ms} | `match` | `match` | Pass |

Source: `flutter test` run, 5/5 passed (`test/pairing_logic_test.dart`).

## Timer logic (`test/timer_logic_test.dart`, preset 25/5 x 4 unless stated)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| T1 | `currentPhase`, `remainingInPhase`, `currentCycle` | Start of session | elapsed = 0 | focus, 25 min left, cycle 1 | focus, 25 min, cycle 1 | Pass |
| T2 | `currentPhase`, `remainingInPhase` | Middle of focus | elapsed = 10 min | focus, 15 min left | focus, 15 min | Pass |
| T3 | `currentPhase`, `remainingInPhase` | Boundary focus -> break | elapsed = 25 min (and 25 min - 1 ms) | rest, 5 min left (focus 1 ms earlier) | rest, 5 min; focus 1 ms earlier | Pass |
| T4 | `currentPhase`, `remainingInPhase`, `currentCycle` | Middle of break | elapsed = 27 min | rest, 3 min left, cycle 1 | rest, 3 min, cycle 1 | Pass |
| T5 | `currentPhase`, `remainingInPhase`, `currentCycle` | Boundary break -> next focus | elapsed = 30 min | focus, 25 min left, cycle 2 | focus, 25 min, cycle 2 | Pass |
| T6 | all three | Last cycle focus and break | elapsed = 100 min and 117 min | focus c4 15 min left; rest 3 min left | focus c4 15 min; rest 3 min | Pass |
| T7 | all three | Exactly finished | elapsed = 120 min | finished, 0 left, cycle 4 | finished, 0, cycle 4 | Pass |
| T8 | all three | Long after finished | elapsed = 500 min | finished, 0 left, cycle 4 | finished, 0, cycle 4 | Pass |
| T9 | all three | Negative elapsed treated as zero | elapsed = -5 min | focus, 25 min left, cycle 1 | focus, 25 min, cycle 1 | Pass |
| T10 | `currentPhase`, `currentCycle` | Only one cycle | 25/5 x 1 at 0, 25, 30, 40 min | focus, rest, finished, cycle 1 | as expected | Pass |

Source: `flutter test` run, 15/15 passed in total (5 pairing + 10 timer).

## Streak logic (`test/streak_logic_test.dart`; today = 2026-11-24 unless stated)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| S1 | `liveStreak(...).days` | Empty list | [] | 0 | 0 | Pass |
| S2 | `liveStreak(...).days` | Only today | [today] | 1 | 1 | Pass |
| S3 | `liveStreak(...).days` | Today and yesterday | [today, yesterday] | 2 | 2 | Pass |
| S4 | `liveStreak(...).days` | A gap breaks the streak | [today, yesterday, 3 days ago] | 2 | 2 | Pass |
| S5 | `liveStreak(...).days` | Only yesterday still counts | [yesterday, 2 days ago] | 2 | 2 | Pass |
| S6 | `liveStreak(...).days` | Duplicates in one day count once | 3 sessions today | 1 | 1 | Pass |
| S7 | `streakFromHistory` | Days with only incomplete sessions are ignored | today completed, yesterday ended early, 2 days ago completed | 1 | 1 | Pass |
| S8 | `liveStreak(...).days` | Last session two days ago | [2 days ago] | 0 | 0 | Pass |
| S9 | `liveStreak(...).days` | Streak across a month boundary | today = 1 Dec, [1 Dec, 30 Nov] | 2 | 2 | Pass |

## Report validation (`test/report_validation_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| R1 | `validateReport` | Valid report | reason "Spam", uids a and b | null (valid) | null | Pass |
| R2 | `validateReport` | Empty reason | reason "" | error message | error message | Pass |
| R3 | `validateReport` | Unknown reason | reason "Boring" | error message | error message | Pass |
| R4 | `validateReport` | Reporting yourself | reporter = reported = "a" | error message | error message | Pass |
| R5 | `validateReport` | Missing partner uid | reportedUid null and "" | error message | error message | Pass |

## Ended-early history decision (`test/history_logic_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| H1 | `shouldSaveEndedEarly` | Partner state is ended | status "active", partner "ended" | true | true | Pass |
| H2 | `shouldSaveEndedEarly` | Session status is ended | status "ended", partner "studying" | true | true | Pass |
| H3 | `shouldSaveEndedEarly` | Completed session is never saved as ended early | status "completed", partner "ended" / "studying" | false | false | Pass |
| H4 | `shouldSaveEndedEarly` | Partner still present | status "active", partner "studying" / "break" / null | false | false | Pass |
| H5 | `focusedMinutes` | Only completed sessions count | [] ; 25x4 done, 50x2 done, 25x4 ended early | 0 ; 200 | 0 ; 200 | Pass |
| H6 | `formatMinutes` | Format used on History/Profile tiles | 0, 59, 60, 400 | "0m", "59m", "1h 0m", "6h 40m" | as expected | Pass |
| H7 | `dayLabel` | History group heading | now = 1 Dec 09:00; 1 Dec 23:59, 30 Nov 00:01, 29 Nov | "Today", "Yesterday", "29 Nov" | as expected | Pass |
| H12 | `WeekChart` (widget, `test/week_chart_test.dart`) | Fits a 320 px phone; weekday letters end on today | minutes [0,25,100,0,200,50,400], today Wed 2 Dec | no overflow; T F S S M T W | no overflow; T F S S M T W | Pass |

## Badges (`test/badge_logic_test.dart`; day(n) = n Nov 2026 10:00, sessions 25/5 x 4 unless stated)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| B1 | `longestStreak` | Empty list; two sessions on the same day | [] ; 3 Nov 10:00 + 22:00 | 0 ; 1 | 0 ; 1 | Pass |
| B2 | `longestStreak` | Best run kept after a gap, unsorted input | 10, 1, 3, 2, 11 Nov | 3 | 3 | Pass |
| B3 | `longestStreak` | Run across a month end | 30 Nov, 1 Dec, 2 Dec | 3 | 3 | Pass |
| B4 | `earnedBadges` | Nothing completed | [] ; one ended-early session | no badges | no badges | Pass |
| B5 | `earnedBadges` | One completed 25/5 | day(1) | {first} | {first} | Pass |
| B6 | `earnedBadges` | 3-day streak boundary | day 1-2 ; day 1-3 | no streak3 ; streak3 | as expected | Pass |
| B7 | `earnedBadges` | 10 sessions boundary, ended early not counted | 9 done ; 9 done + 1 ended early ; 10 done | no ; no ; ten | as expected | Pass |
| B8 | `earnedBadges` | Deep focus needs a COMPLETED 50/10 | 50/10 x2 done ; 50/10 x2 ended early | deep ; no deep | as expected | Pass |
| B9 | `earnedBadges` | 5 hours boundary | 300 min ; 295 min | hours5 ; no hours5 | as expected | Pass |

## Custom presets (`test/preset_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| C1 | `validateCustomPreset` | Valid settings | 40, 8, 3 | null | null | Pass |
| C2 | `validateCustomPreset` | Boundaries | 5/1/1 and 120/30/8 | null | null | Pass |
| C3 | `validateCustomPreset` | Below minimum | focus 0, break 0, cycles 0 | error message | error message | Pass |
| C4 | `validateCustomPreset` | Above maximum | focus 125, break 31, cycles 9 | error message | error message | Pass |
| C5 | `validateCustomPreset` | Focus not a multiple of 5 | 22 and 6 | error message | error message | Pass |
| C6 | `Preset.custom` | Id format | 40, 8, 3 | "c40-8-3" | "c40-8-3" | Pass |
| C7 | `Preset.custom` | Id has no . $ # [ ] / | all focus choices, break 1/30, cycles 1/8 | no forbidden character | none found | Pass |
| C8 | `Preset.custom` | Different settings give different ids | 40/8/3 vs 40/8/4 | different; same input gives same id | as expected | Pass |
| C9 | `Preset.custom`, `presetIdFor` | Equal to a built-in preset | 25/5/4 and 25/5/2 | "25-5" and "c25-5-2" | as expected | Pass |

## Quick messages, FR5 (`test/quick_logic_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| Q1 | `canSendQuick` | Both enabled, nothing sent yet | my on, partner on, lastSent null | true | true | Pass |
| Q2 | `canSendQuick` | I am disabled | my off, partner on | false | false | Pass |
| Q3 | `canSendQuick` | Partner is disabled | my on, partner off | false | false | Pass |
| Q4 | `canSendQuick` | Both disabled | off, off | false | false | Pass |
| Q5 | `canSendQuick` | Just under the rate limit | last sent 0, now 9999 ms | false | false | Pass |
| Q6 | `canSendQuick` | Exactly at the rate limit | last sent 0, now 10000 ms | true | true | Pass |
| Q7 | `canSendQuick` | Long after the last send | last sent 0, now 60000 ms | true | true | Pass |
| Q8 | `canSendQuick` | Cooldown never overrides a disabled toggle | my on, partner off, 60 s later | false | false | Pass |
| Q11 | `shouldShowMessage` | Enabled and a newer message | on, ts 2000, last null / 1000 | true | true | Pass |
| Q12 | `shouldShowMessage` | I am disabled | off, ts 2000, last null | false | false | Pass |
| Q13 | `shouldShowMessage` | Same ts again (rebuild) | on, ts 2000, last 2000 | false | false | Pass |
| Q14 | `shouldShowMessage` | Older ts than the last shown | on, ts 1000, last 2000 | false | false | Pass |
| Q15 | `shouldShowMessage` | No message | on, ts null | false | false | Pass |

The banner itself, the toggle and the database rules are tested manually (see `docs/uat_checklist.md` tasks 10-12).

## Optional account: form validation and error messages (`test/validators_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| V1 | `validateEmail` | Valid email, spaces trimmed | "student@uni.ac.uk", "  student@uni.ac.uk  " | null | null | Pass |
| V2 | `validateEmail` | Empty or missing | "", null | error message | error message | Pass |
| V3 | `validateEmail` | Malformed addresses | "student", "student@", "@uni.ac.uk", "a@b", "a b@c.d" | error message | error message | Pass |
| V12 | `validateEmail` | Top-level domain too short or not letters | "a@b.c", "a@uni.c1", "a@uni.123" | error message | error message | Pass |
| V13 | `validateEmail` | Empty domain label or a space in the domain | "a@.com", "a@uni..com", "a@uni.com.", "a@un i.com" | error message | error message | Pass |
| V14 | `validateEmail` | Subdomains, dots and + in the local part are accepted | "first.last@mail.uni.edu.my", "a+fyp@gmail.com", "x@b.co" | null | null | Pass |
| V4 | `validatePassword` | Minimum length boundary | 7 and 8 characters | error; null | error; null | Pass |
| V5 | `validatePassword` | Empty or missing | "", null | error message | error message | Pass |
| V6 | `validateDisplayName` | Length boundaries | 2 and 20 characters | null | null | Pass |
| V7 | `validateDisplayName` | Just outside the boundaries | 1 and 21 characters | error message | error message | Pass |
| V8 | `validateDisplayName` | Length counted after trimming | "  A  ", "  Sam  ", null | error; null; error | error; null; error | Pass |
| V9 | `authErrorMessage` | Every listed Firebase code has a specific message | email-already-in-use, credential-already-in-use, weak-password, requires-recent-login, wrong-password, invalid-credential, user-not-found, network-request-failed, too-many-requests | not the generic message | specific message for each | Pass |
| V10 | `authErrorMessage` | Wrong password and unknown user look the same (no account enumeration) | user-not-found, invalid-credential vs wrong-password | identical text | identical | Pass |
| V11 | `authErrorMessage` | Unknown code | "something-new" | generic message | generic message | Pass |
| V15 | `validatePasswordAgain` | Same password typed twice | "studyhard1" twice | null | null | Pass |
| V16 | `validatePasswordAgain` | One character or the case is different | "studyhard2" / "StudyHard1" vs "studyhard1" | "Passwords do not match" | same | Pass |
| V17 | `validatePasswordAgain` | Confirm box left empty | "" and null | "Type your password again" | same | Pass |

The Firebase calls themselves (link, sign in, reset, delete) and the `names/{uid}` rule are tested manually (see `docs/uat_checklist.md` and the Rules Playground list in `docs/report_notes.md`).

## Reduce motion (`test/motion_settings_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| M1 | `motionAllowed` | Phone allows animations, switch off | systemDisabled=false, userReduced=false | true | true | Pass |
| M2 | `motionAllowed` | "Reduce motion" switch on | systemDisabled=false, userReduced=true | false | false | Pass |
| M3 | `motionAllowed` | Phone "remove animations" on, switch off | systemDisabled=true, userReduced=false | false | false | Pass |
| M4 | `motionAllowed` | Both off | systemDisabled=true, userReduced=true | false | false | Pass |

## Colour contrast (`test/contrast_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| C1 | Colour tokens | Text on session screens | star on ink | >= 4.5 | 13.2 | Pass |
| C2 | Colour tokens | Text on cards on ink | star on inkRaised | >= 4.5 | 10.9 | Pass |
| C3 | Colour tokens | Secondary text on ink | mutedOnDark on ink | >= 4.5 | 6.9 | Pass |
| C4 | Colour tokens | Secondary text on ink cards | mutedOnDark on inkRaised | >= 4.5 | 5.7 | Pass |
| C5 | Colour tokens | Filled button on ink | ink on lamp | >= 4.5 | 8.5 | Pass |
| C6 | Colour tokens | Text on paper | ink on paper | >= 4.5 | 13.3 | Pass |
| C7 | Colour tokens | Filled button on paper | star on ink | >= 4.5 | 13.2 | Pass |
| C8 | Colour tokens | Secondary text on paper | mutedOnLight on paper | >= 4.5 | 5.3 | Pass |
| C9 | Colour tokens | Success text on paper | successText on paper | >= 4.5 | 4.6 | Pass |
| C10 | Colour tokens | Error text on paper | alertText on paper | >= 4.5 | 4.8 | Pass |
| C11 | Colour tokens | Destructive button | white on alertText | >= 4.5 | 5.4 | Pass |
| C12 | Colour tokens | Banned pairs really fail | success, alert, lamp on paper | < 4.5 | 2.2, 3.4, 1.6 | Pass |

The ratios in "Actual result" come from the same WCAG formula, run on the token values during Phase 6; the test asserts the threshold.

## Two Lamps: glow and screen-reader text (`test/glow_logic_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| G1 | `glowFor` | Studying = full warm glow | "studying" | level 1.0, warm | level 1.0, warm | Pass |
| G2 | `glowFor` | Break = 35% cool glow | "break" | level 0.35, cool | level 0.35, cool | Pass |
| G3 | `glowFor` | Ended = lamp out | "ended" | level 0.0, none | level 0.0, none | Pass |
| G4 | `glowFor` | Unknown / empty / wrong case / null = lamp out | "sleeping", "", "STUDYING", null | level 0.0, none | level 0.0, none | Pass |
| G5 | `progressLabel` | Minutes, seconds, partner studying | 18:42, "studying" | "18 minutes 42 seconds remaining, partner studying" | same | Pass |
| G6 | `progressLabel` | Singular units, partner on a break | 1:01, "break" | "1 minute 1 second remaining, partner on a break" | same | Pass |
| G7 | `progressLabel` | Seconds round up like the countdown | 200 ms, "ended" | "0 minutes 1 second remaining, partner left" | same | Pass |
| G8 | `progressLabel` | Zero / negative, unknown partner state | 0 s, null; -5 s, "x" | "0 minutes 0 seconds remaining, partner joining" | same | Pass |

## Lamp ignition 3-2-1 (`test/ignition_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| I1 | `ignitionPhase` | Negative elapsed (clock skew) counts as 0 | -1.5 s | 3 | 3 | Pass |
| I2 | `ignitionPhase` | Zero | 0 s | 3 | 3 | Pass |
| I3 | `ignitionPhase` | Just before 1 s | 0.999 s | 3 | 3 | Pass |
| I4 | `ignitionPhase` | Exactly 1 s | 1 s | 2 | 2 | Pass |
| I5 | `ignitionPhase` | Just before 3 s | 2.999 s | 1 | 1 | Pass |
| I6 | `ignitionPhase` | Exactly 3 s: lamps lit | 3 s | null | null | Pass |
| I7 | `ignitionPhase` | Very large (screen opened late): skipped | 3 days | null | null | Pass |
| I8 | Timer unchanged | Timer during ignition is the same as without it | 2 s, 25/5 x 4 | focus, 24:58 left | focus, 24:58 left | Pass |

## Lamp widgets (`test/lamp_widget_test.dart`, widget tests)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| L1-studying | `LampWidget`, `PoolOfLight`, `Breathing` | Lamp row on a 320 px screen, Reduce motion on | partner "studying" | no overflow; settles (static glow); labels "Your lamp, studying" and "Anonymous student's lamp, studying" | as expected | Pass |
| L1-break | same | same | partner "break" | same, "...lamp, on a break" | as expected | Pass |
| L1-ended | same | same | partner "ended" | same, "...lamp, out" | as expected | Pass |
| L2 | `Breathing` | Breathing runs with motion on, stops when the app is paused, restarts on resume | lifecycle paused / resumed | animating, not animating, animating | as expected | Pass |
| L3 | `Breathing` | Phone "remove animations" stops breathing | `MediaQuery.disableAnimations` = true | nothing animating, no overflow | as expected | Pass |

## Phase 8: layout language

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| N1 | `PillNav` | 3 labelled tabs, fits 320 px, tap selects, tooltip | tap "Journey tab" | labels "Home/Journey/Profile tab", no overflow, index 1, tooltip "Journey" | as expected (first run found a 4 px overflow; fixed) | Pass |
| D1 | `cycleDots` | Start of session | 0 min, 25/5 x 4 | current, upcoming x3 | same | Pass |
| D2 | `cycleDots` | Break belongs to its cycle | 27 min | current, upcoming x3 | same | Pass |
| D3 | `cycleDots` | Boundary into cycle 2 | 30 min | done, current, upcoming x2 | same | Pass |
| D4 | `cycleDots` | Last cycle | 100 min | done x3, current | same | Pass |
| D5 | `cycleDots` | Finished | 120 min; 9 h | done x4 | same | Pass |
| D6 | `cycleDots` | Negative elapsed; cycles = 1 | -4 s; 10 min 25/5 x 1 | current, upcoming x3; [current] | same | Pass |
| L4 | `CycleDots` | Screen-reader label, settles with Reduce motion | done, current, upcoming | "Cycle 2 of 3" | same | Pass |
| C13 | Colour tokens | Text on grouped lists | ink on surfaceMuted | >= 4.5 | 13.8 | Pass |
| C14 | Colour tokens | Secondary text on grouped lists | mutedOnLight on surfaceMuted | >= 4.5 | 5.5 | Pass |
| C15 | Colour tokens | Success text on grouped lists | successText on surfaceMuted | >= 4.5 | 4.8 | Pass |
| C16 | Colour tokens | Toggle on (lamp thumb on ink track) | lamp on ink | >= 4.5 | 8.5 | Pass |
| J1 | Journey aggregation | Empty history | no entries; Thu 26 Nov 2026 | 0 sessions; 7 week bars, 30 month bars, all 0 | same | Pass |
| J2 | `entriesIn`, `minutesPerDay` | Midnight boundary (Day) | 25 Nov 23:59:59 and 26 Nov 00:00; now 26 Nov 00:00:30 | 1 entry, [50] | same | Pass |
| J3 | `rangeStart`, `minutesPerDay` | Week starts Monday | Sun 22 Nov 23:59, Mon 23 Nov 00:00, Sun 29 Nov 22:00 | start 23 Nov; [50,0,0,0,0,0,50]; a Monday starts its own week | same | Pass |
| J4 | `rangeDays`, `minutesPerDay` | Month edges, leap year, year change | Feb 2028, Feb 2027, Jan 2027; 31 Dec 2026, 1 Jan, 31 Jan 2027 | 29, 28, 31 days; first 50, last 50, total 100 | same | Pass |
| J5 | `rangeKeys` | Week across month and year end | Thu 31 Dec 2026 | 2026-12-28 .. 2027-01-03, 7 keys | same | Pass |
| J6 | `dateKey`, `rangeKeys` | Zero padding; UTC converted to local; March keys unique | 5 Mar 2027; a UTC instant; March 2027 | "2027-03-05"; same as local; 31 unique, 28 then 29 Mar | same | Pass |
| J7 | `entriesIn`, `minutesPerDay` | Counts include ended-early, minutes completed only | 1 completed + 1 ended early today | 2 entries, [50] | same | Pass |
| J8 | `BarChart` | 31-day month fits 320 px | 31 bars | no overflow, "29" label shown | same | Pass |

J6 runs in the computer's own time zone, so it checks that day keys are built by calendar date; it does not simulate a real daylight-saving change.

### Phase 8.5 layout fixes (`test/layout_fixes_test.dart`)

P1, P2 and P5 each run 6 times: widths 320, 360 and 412 px, text scale 1.0 and 1.3. The test font is wider than Fraunces and DM Sans, so these are stricter than a real phone.

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| P1 | `HomeHeader` | Greeting never overlaps the streak chip; chip only from 1 day | "Good afternoon", streak 12, then streak 0 | No overflow; greeting ends left of the chip; with 0 no chip and no "streak" text | same (6/6) | Pass |
| P2 | `TabsFrame`, `tabBottomInset` | Last item of a tab ends at least 16 px above the floating nav | Long list, 24 px gesture bar, scrolled to the end | Last button bottom + 16 <= nav pill top; pill above the gesture bar | same (6/6) | Pass |
| P5 | `LampSide` | "You" and the partner both get a status chip, aligned | "You" vs "Anonymous student" (2 lines), both studying | 2 "Studying" chips with the same top and height; no overflow | same (6/6) | Pass |
| P7 | `Avatar` | Initial with a nickname, lamp glyph without | "sam", then "  " | "S"; then no text and the duotone lamp icon | same | Pass |

Source: `flutter test` run, 164/164 passed in total (the 145 above + 19 Phase 8.5 runs: P1 ×6, P2 ×6, P5 ×6, P7 ×1).

### Step 9.0 (`test/home_fit_test.dart`, `test/save_prompt_test.dart`, `test/layout_fixes_test.dart`, `test/pill_nav_test.dart`)

H1 runs the real Home tab inside the real tab frame, with the app's bundled Fraunces and DM Sans fonts loaded (so line heights are real) and a fake history stream instead of Firebase. Phone: width × 640, 24 px status bar, no gesture bar. H1 and P8 run at 320, 360 and 412 px, text scale 1.0 and 1.3.

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| H1 | Home layout | No overflow; no "This week"; intent slot and last session present; CTA above the pill; chips in one sideways-scrolling row with Custom last; hero >= 112 px; no vertical scroll at 1.0; at 1.3 the end scrolls into view above the CTA | 1 completed session today (streak chip + last-session row) | as described | same (6/6). Measured: at 1.0 scroll extent 0 and hero 124 px at all widths; at 1.3 scroll extent 24 px (360, 412) and 54 px (320), hero 112 px | Pass |
| S1 | `shouldShowSaveBanner` | Guest, completed, never shown | true, true, false | true | true | Pass |
| S2 | `shouldShowSaveBanner` | Ended early | guest, not completed | false | false | Pass |
| S3 | `shouldShowSaveBanner` | Account user | not guest, completed | false | false | Pass |
| S4 | `shouldShowSaveBanner` | Already shown on this install | flag true | false | false | Pass |
| S5 | `takeSaveBanner` | Once per install, flag stored | two calls, empty prefs | true, then false; `saveBannerShown` = true | same | Pass |
| S6 | `takeSaveBanner` | Ended early does not use up the showing | ended early, then completed | false, then true | same | Pass |
| P8 | `PartnerStreak` | Shown only from 1 day; long text fits | null, 0, 1, 365 | nothing for null/0; "1 day"; "365 days" inside the 24 px margins, no overflow | same (6/6) | Pass |
| N2 | `PillNav` | Paper fade behind the pill | 360 px | gradient ends in `paper`, full 360 px wide, covers the pill vertically | same | Pass |

Source: `flutter test` run, 183/183 passed in total (164 above + H1 ×6 + S1-S6 + P8 ×6 + N2).

### Phase 9.1 icon package swap (`test/app_icons_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| A1 | `AppIcons` (duotone) | Every icon keeps the glyphs it had with the old package | All 41 duotone entries (43 until two unused icons were removed on 29 Nov 2026); expected codepoints generated from the phosphor_flutter 2.1.0 source | Same fill and outline codepoints, font `PhosphorDuotone` | same (41/41) | Pass |
| A2 | `AppIcons.chevron` | Still the regular caret-right | — | codepoint 0xe13a, font `PhosphorRegular` | same | Pass |

Source: `flutter test` run, 185/185 passed in total (183 above + A1 + A2).

### Phase 10.1 Room light (`test/desk_scene_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| R1 | `switchPull` | Chain goes down and back up in the first 30% | t = 0, 0.15, 0.3, 1 | 0, 1, 0, 0 | 0, 1, 0, 0 | Pass |
| R2 | `switchLevel` | Dark while the chain is pulled, full at the end | t = 0, 0.25, 1, 2 | 0, 0, 1, 1 | 0, 0, 1, 1 | Pass |
| R3 | `switchLevel` | One short flicker, then brighter | t = 0.33, 0.38, 0.45 | 0.38 dimmer than 0.33; 0.45 brighter than 0.33 | as expected | Pass |
| R4 | `DeskGeometry.of` | Lamps fit inside the scene | 272 x 112, 312 x 300, 364 x 520 (with caption) | size 0-180; lamp below the caption; bases on the desk; both lamps inside sideways; partner smaller | as expected for all 3 sizes | Pass |
| R5 | `DeskSceneState.switchOn` / `reset` | Reduce motion: lamp lights at once, nothing keeps animating; reset turns it off | 300 x 240, Reduce motion on | "Your lamp, out" -> "Your lamp, lit" -> "Your lamp, out"; no running animation | same | Pass |
| R6 | `DeskSceneState.switchOn` | Motion on: the switch finishes and settles, no overflow at the 112 px minimum | 300 x 112 | lamp lit, `pumpAndSettle` ends, no exception | same | Pass |

Source: `flutter test` run, 193/193 passed in total (185 above + R1-R3 + R4 ×3 + R5 + R6).

### Phase 10.2 Room light, part 2 (`test/desk_scene_test.dart`; L1 and P5 updated)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| R7 | `DeskScene` with `myState` | Both lamps follow their status | studying/studying, then break/ended; partner "Sam" | "Your lamp, studying" + "Sam's lamp, studying", then "Your lamp, on a break" + "Sam's lamp, out"; no exception | same | Pass |
| R8 | `DeskLabels` | Each name is centred under its own lamp | 272 px and 364 px wide | "You" centre at 0.36 x width, partner at 0.68 x width (±0.5 px) | same at both widths | Pass |
| L1 (updated) | `DeskScene` (Session desk) | Renders at 320 px, 170 px tall, with reduce motion; Semantics labels present | partner studying / break / ended | no overflow; "Your lamp, studying" and the partner's label | same (3/3) | Pass |
| P5 (updated) | `DeskLabels` + `DeskLabel` | "You" and partner chips have the same top and height | 320 / 360 / 412 px, text x1.0 and x1.3 | equal top and height, two "Studying" chips | same (6/6) | Pass |

Source: `flutter test` run, 196/196 passed in total (193 above + R7 + R8 ×2).

### Phase 10.3 Home is the room + pull the chain (`test/desk_scene_test.dart`, `test/pill_nav_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| R9 | `DeskSceneState._dragEnd` | A short pull springs back and does not light the lamp | drag 40% of 56 px on my lamp | `onLight` not called; "Your lamp, out" | same | Pass |
| R10 | `DeskSceneState._dragUpdate` / `_dragEnd` | A full pull lights the lamp once; a second pull does nothing | drag 76 px, twice | `onLight` called once; "Your lamp, lit" | same | Pass |
| R11 | `DeskScene` Semantics (IR 2.4.9, WCAG 2.5.7) | One-tap alternative: the lamp is a labelled button and a tap lights it | tap on "Your lamp, out" | button flag, hint "Lights your lamp"; `onLight` called once | same | Pass |
| N2 (updated) | `PillNav` | Page-coloured fade spans the full width behind the pill | tab 0 and tab 1 at 360 px | fade ends in `inkRaised` on Home, `paper` on Journey; 360 px wide; covers the pill | same for both | Pass |

Source: `flutter test` run, 200/200 passed in total (196 above + R9 + R10 + R11 + N2 for the second tab).

### Phase 10.4 Night pages + Profile night sky (`test/sky_logic_test.dart`; N2 updated)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| K1 | `starSpot` | Same session id, same spot | "-Nabc123" twice | equal positions | equal | Pass |
| K2 | `starSpot` | Every spot inside the 6% margin | 500 ids | x and y in 0.06..0.94 | all inside | Pass |
| K3 | `starSpot` | Sessions spread out | 200 ids | 200 different spots | 200 | Pass |
| K4 | `skyStars`, `lampsLit` | Completed = lit, ended early = dim; lamps lit counts completed only | 3 entries (done, early, done); empty list | lit = [true, false, true]; lampsLit 2; empty -> 0 and no stars | same | Pass |
| K5 | `skyStars` | At most 120 stars, newest kept | 150 entries, newest first | 120 stars, first = newest entry's spot | same | Pass |
| N2 (updated) | `PillNav` | Fade behind the pill matches the page | tab 0, tab 1 at 360 px | inkRaised on Home, ink on Journey; full width; covers the pill | same | Pass |

Source: `flutter test` run, 205/205 passed in total (200 above + K1-K5).

### Phase 10.5 The whole app is night (`test/contrast_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| C17 | Colour tokens | success as text/icon on inkRaised | success on inkRaised | >= 4.5 | passes | Pass |
| C18 | Colour tokens | Destructive text in a dark dialog | alertOnDark on inkRaised | >= 4.5 | passes | Pass |
| C19 | Colour tokens | Destructive text on ink | alertOnDark on ink | >= 4.5 | passes | Pass |
| C20 | Colour tokens | Selected pill / checkbox tick | ink on lamp | >= 4.5 | passes | Pass |

Source: `flutter test` run, 209/209 passed in total (205 above + C17-C20).

### Phase 10.6 Intent, check-in, thank-you, star (`test/session_extras_test.dart`, `test/desk_scene_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| I1 | `isIntent`, `isOutcome`, `isKudos` | Only ids from the fixed lists are valid | every id; "Revise" (a label), "hack", null, 3; ids from another list | ids true, everything else false | same | Pass |
| I2 | `SessionModel.fromMap` | Reads intents, outcomes, kudos; drops bad values | intents {a: code, b: "free text!"}, outcomes {a: progress}, kudos {b: great, a: 42} | {a: code}, {a: progress}, {b: great} | same | Pass |
| I3 | `SessionModel.fromMap` | Older sessions without the new fields still load | session without them | three empty maps | same | Pass |
| I4 | `HistoryEntry.fromMap` | Keeps a valid intent/outcome; ignores bad or missing | read/finished; x/7; none | read/finished; null/null; null/null | same | Pass |
| R12 | `starPath` | The star rises from the pool between the lamps into the window; it only goes up; without a window it ends inside the scene | 327 x 260 scene; 300 x 112 scene | starts on the desk between the lamps, ends at the window centre, y never increases; small scene ends inside 300 x 112 | same | Pass |
| R13 | `DeskLabel` intent line | Intent shown; both chips level when only one side has an intent | You (Code) / Anonymous student (none), 320 px | "Code" shown; both "Studying" chips at the same top | same | Pass |

Source: `flutter test` run, 215/215 passed in total (209 above + I1-I4 + R12 + R13).

### Phase 10.7 Shared flame (`test/flame_logic_test.dart`) and live streak (`test/live_streak_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| F1 | `shouldMarkAway` | Leaving counts only during focus, after the 3-2-1 | focus/igniting, focus, rest, finished | true only for focus, not igniting | same | Pass |
| F2 | `isFlickering` | Flicker only after the 10 s grace | away at +9.999 s, +10 s; no time; studying | false, true, false, false | same | Pass |
| F3 | `shownState` | Inside the grace "away" shows as studying | away +3 s, +15 s; break; ended; null | studying, away, break, ended, null | same | Pass |
| F4 | `countsAsAway` | An absence counts from 10 s | 9 s, 10 s, 5 min | false, true, true | same | Pass |
| F5 | `steadyFlame` | Twin star only if every member stayed | {}, {a:0,b:0}, {b:1}, no members | true, true, false, false | same | Pass |
| F6 | `steadyMinutes` | Whole minutes, never negative | 18 min 59 s; since in the future | 18; 0 | same | Pass |
| F7 | `flickerAt` | Wavers between 35% and 100%, unevenly | 1001 points of one loop | all in 0.35-1.0; > 20 changes of direction | same | Pass |
| F8 | `glowFor`, `progressLabel` | "away" = dim flicker glow and its own spoken text | "away" | level 0.3, `GlowTint.flicker`; "... partner away from the app" | same | Pass |
| F9 | `SessionModel.fromMap` | Reads awaySince / awayCount, skips bad values | awaySince {a: 5000, b: "x"}, awayCount {a: 2} | {a: 5000}, {a: 2}; not a steady flame | same | Pass |
| F10 | `skyStars` | A steady full session is a twin star; ended early never is | done+steady, done, early+steady | twin = true, false, false | same | Pass |
| L1 | `liveStreak` | A plain streak while no rest night is earned | 6 short histories ([], today, today+yesterday, gap, only yesterday, 2 days ago) | 0, 1, 2, 2, 2, 0 | same | Pass |
| L2 | `liveStreak` | 7 days in a row earn one rest night | 7 days; 6 days | 7 days, 1 rest; 0 rests | same | Pass |
| L3 | `liveStreak` | A missed day spends the rest night; the streak survives | 7 days, 1 missed, 7 days | 14 days, 1 rest left | same | Pass |
| L4 | `liveStreak` | A missed day without a rest night breaks it | 3 days, gap, 2 days | 2 days, 0 rests | same | Pass |
| L5 | `liveStreak` | At most 2 rest nights | 30 days | 2 rests | same | Pass |
| L6 | `liveStreak` | No session yet today is not a missed day | 7 days up to yesterday | 7 days, 1 rest | same | Pass |
| L7 | `roomItems` | Items appear at 1, 3, 7, 14, 30 days | 0, 1, 3, 13, 30 | {}, {tea}, {tea, plant}, {tea, plant, shelf}, all | same | Pass |
| L8 | `newRoomItem`, `nextRoomItem` | The item of the day and the next one | 7, 8; 5, 30 | shelf, none; (shelf, 2 days), none | same | Pass |

Source: `flutter test` run, 233/233 passed in total (215 above + F1-F10 + L1-L8).

### Phase 10.8 One room, calm session, glass, lamp colours

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| R14 | `DeskScene(hero: true)` | The room flies between screens and back without error; with motion off the screens simply change | push and pop between two scenes, motion on and off | no exception; "Your lamp, studying" after push, "Your lamp, out" after pop | same (both) | Pass |
| F11 | `controlsShown` | Extras hidden only during quiet focus | focus untouched; touched; break; 3-2-1; screen reader | false; true; true; true; true; `calmAfter` = 5 s | same | Pass |
| C21 | Lamp hues | Ink text on each lamp colour (filled button) | amber, rose, violet, sky | >= 7 | all >= 7 | Pass |
| C22 | Lamp hues | Each lamp colour as text on ink | amber, rose, violet, sky | >= 4.5 | all >= 4.5 | Pass |
| C23 | `AppColors.lamp`, `hueFromName` | Lamp colour follows the choice; unknown names = amber | violet; "rose", "neon", null | violet and its 22% tint; rose, amber, amber | same | Pass |
| N2 (updated) | `PillNav` | Fade behind the glass pill | tab 0, tab 1 | ends at 70% of the page colour; full width; covers the pill | same | Pass |

Source: `flutter test` run, 244/244 passed in total (233 above + R14 + F11 + C21 x4 + C22 x4 + C23).

| N3 | `PillNav` | Dragging a finger across the glass pill switches tabs; tapping the tab that is already selected still calls onSelect | drag from the left cell to the right edge; tap Profile again | selected = 2, last call = 2; second tap calls onSelect(2); no exception | same | Pass |
| B20 | `nextMilestone` | No history: the first badge is next, 0 of 1 | empty list | badge "first", progress 0, goal 1 | same | Pass |
| B21 | `nextMilestone` | Skips earned badges and reports progress | 4 finished sessions on 4 days | badge "ten", progress 4, fraction 0.4 | same | Pass |
| B22 | `nextMilestone` | Ended-early sessions give no progress | 1 ended-early session | badge "first", progress 0 | same | Pass |
| B23 | `nextMilestone` | Everything earned gives null | 10 finished 50/10 sessions on 10 days | null | same | Pass |
| H20 | `finishedPercent` | Empty history gives 0 (no division by zero) | empty list | 0 | same | Pass |
| H21 | `finishedPercent` | Share of finished sessions, rounded | 2 of 3; 1 of 1; 0 of 2 | 67; 100; 0 | same | Pass |

Source: `flutter test` run, 251/251 passed in total (244 above + N3 + B20-B23 + H20-H21).

| I1 | `IntroScreen` | The opening moment plays, then is replaced by the next screen | open the app; wait half the length, then the full length | intro still shown at half; next screen after; intro removed from the stack; no exception | same | Pass |
| I2 | `IntroScreen` | A tap skips the intro | tap after 0.1 s | next screen shown at once | same | Pass |
| I3 | `IntroScreen` | Reduced motion: no animation, short pause | motion off; wait 0.8 s, then 1.0 s | still the intro at 0.8 s; next screen after 1.0 s | same | Pass |
| N1-N3 (re-run) | `PillNav` (liquid glass) | Same three tests on the new glass bar: labels, 320 px fit, tap, drag to the last tab, re-tap, page fade | as above | as above | same | Pass |

Source: `flutter test` run, 254/254 passed in total (251 above + I1-I3).

| BR1 | `breathAt` | The break starts with an empty breath in | 0 s | inhale, fullness 0, 4 s left | same | Pass |
| BR2 | `breathAt` | Halfway through breathing in | 2 s | inhale, fullness 0.5, 2 s left | same | Pass |
| BR3 | `breathAt` | Hold starts after 4 s | 4 s | hold, fullness 1, 4 s left | same | Pass |
| BR4 | `breathAt` | Breathing out | 8 s; 11 s; 13.5 s | exhale from 1; 0.5; 1 s left | same | Pass |
| BR5 | `breathAt` | The breath repeats every 14 s; before the start = start | 14 s; 30 s; -5 s | inhale 0; 0.5; 0 | same | Pass |
| BR6 | `breathAt` | Two phones with the same break time agree | every 137 ms over 60 s | identical step, fullness, seconds left | same | Pass |
| BR7 | `timeIntoBreak` | Not in a break | 1 min (focus); 120 min (finished), 25/5 x 4 | null; null | same | Pass |
| BR8 | `timeIntoBreak` | Measured from the start of the current break | 25:00; 26:30; 55:10 | 0 s; 90 s; 10 s | same | Pass |
| BT1 | `BreatheTogether` | The cue matches the breath, fits 320 px | 2 s; 6 s; 10 s into the break | "Breathe in"; "Hold"; "Breathe out"; no overflow | same | Pass |
| BT2 | `BreatheTogether` | One description for screen readers | any | label "Breathe together with your partner..." | same | Pass |
| BT3 | `BreatheTogether` | Animates every frame with motion on, stops cleanly | pump frames, then remove | no exception | same | Pass |

Source: `flutter test` run, 267/267 passed in total (254 above + BR1-BR8 + BT1 x3 + BT2 + BT3).

| W1 | `stableHash` | FNV-1a 32-bit matches published values | ""; "a"; "foobar" | 0x811c9dc5; 0xe40c292c; 0xbf9cf968 | same | Pass |
| W2 | `skyFor` | Same session, same sky | one id twice | equal | same | Pass |
| W3 | `skyFor` | Every sky appears across sessions | 200 ids | all 4 skies | same | Pass |
| W4 | `shootingStar` | None behind rain or snow | every 250 ms over 2 min | null | same | Pass |
| W5 | `shootingStar` | Timing of shooting stars | meteors at 9.0 s, 9.6 s, 10.2 s; clear at 40 s, 20 s | 0; 0.5; null; 0; null | same | Pass |
| W6 | `particleAt` | Drops and flakes stay in the window and repeat | rain/snow, 16 particles, 20 s | x, y in 0..1; rain repeats every 0.9 s, snow every 7 s | same | Pass |
| W7 | `DeskScene(sky:)` | Session room draws each sky | clear, rain, snow, meteors | `WindowWeather` present, no exception | same | Pass |
| W8 | `DeskScene` | Other screens keep the plain window | no sky | no `WindowWeather` | same | Pass |
| W9 | `WindowWeather` | Still picture with motion off | snow, motion off | settles (nothing ticks) | same | Pass |

Source: `flutter test` run, 279/279 passed in total (267 above + W1-W6 + W7 x4 + W8 + W9).

| LT1 | `litCount` | Nothing lit | null; {} | 0; 0 | same | Pass |
| LT2 | `litCount` | Counts fresh lamps, skips mine when asked | 3 fresh, one is mine | 3; 2 without mine | same | Pass |
| LT3 | `litCount` | Ignores leftovers and bad values | 21 h old; 20 h old; "yes"; null | only the 20 h one (1) | same | Pass |
| LT4 | `litCount` | Clock difference | +30 s; +5 min | 1; 0 | same | Pass |
| LT5 | `litNote` | Wall note wording | 0; 1; 7 | "No lamps lit yet..."; "1 lamp is lit..."; "7 lamps are lit..." | same | Pass |
| H1 (updated) | `HomeScreen` | Home still fits with the two-line wall note (15 lamps) | 320/360/412 x 640, text x1.0 and x1.3 | no overflow, no scroll needed | same | Pass |

Source: `flutter test` run, 284/284 passed in total (279 above + LT1-LT5).

| SC1 | `shareCardText` | Words for a normal session, no partner data | 100 min, streak 0, no twin, 28 Nov 2026 | "100", "minutes", "of focus beside a stranger.", no streak line, "28 Nov 2026" | same | Pass |
| SC2 | `shareCardText` | Twin star and streak lines | 1 min, streak 4, twin | "minute"; line mentions "twin star"; "4 nights in a row" | same | Pass |
| SC3 | `renderShareCard` | The card is a PNG of the right size | 50 min, streak 3, twin | PNG signature; 1080 x 1350 | same | Pass |

Source: `flutter test` run, 287/287 passed in total (284 above + SC1-SC3).

## Clean-up (29 Nov 2026)

Unused code was removed: `focusMinutesByDay` (the old 7-day chart, replaced by `minutesPerDay`), `isAllowedCode` (the database rules check the codes), `currentStreak` (replaced by `liveStreak`), `isGuest` and two unused icons. Tests H8-H11 and Q9-Q10 went with them; S1-S9 and L1 now test `liveStreak`, the function the app uses. Source: `flutter test` run, 284/284 passed.

## Phase 11: Friends page (`test/friends_logic_test.dart`, `test/pill_nav_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| FD1 | `makeFriendCode`, `normalizeFriendCode` | New codes use only the safe alphabet | 200 codes from `Random(7)` | 6 characters each, valid, never 0 1 O I L | same | Pass |
| FD2 | `normalizeFriendCode`, `formatFriendCode` | Typed codes are cleaned; bad ones refused | "4k7-qxp", " 4K7 QXP ", 5 or 7 characters, "4K7QX0", "4K7.QX" | "4K7QXP" twice; null for the rest; shown as "4K7 QXP" | same | Pass |
| FD3 | `publicStats` | Public summary from history; empty history is all 0 | 4 completed sessions (3 days in a row) + 1 ended early, 5 Dec 2026 | streak 3, best 3, lastDay 2026-12-05, 5 sessions, 4 completed, 400 min, 80%, last 7 days [0,0,0,0,100,100,100] | same | Pass |
| FD4 | `lastDays` | Last 7 days across a month and year end | Session 30 Nov; today 1 Jan 2027 / 2 Dec 2026 | all 0 / 100 on the 5th bar | same | Pass |
| FD5 | `streakAsOf` | Streak seen by someone else, no rest night | streak 4 published 5 Dec; viewed 5, 6, 7 Dec | 4, 4, 0 | same | Pass |
| FD6 | `streakAsOf` | A rest night covers one missed day | streak 9, 1 rest; viewed 7 and 8 Dec | 9, then 0 | same | Pass |
| FD7 | `streakAsOf` | Published on a day without a session; bad keys | lastDay 4 Dec, published 5 Dec; streak 0; key "bad" | 2 on 5 Dec, 0 on 6 Dec; 0; 0 | same | Pass |
| FD8 | `last7AsOf`, `daysSince` | The 7 bars move forward to today | [1..7] published 5 Dec; viewed 5, 7, 20 Dec; days across DST | unchanged; [3,4,5,6,7,0,0]; all 0; 2 days | same | Pass |
| FD9 | `presenceOf` | Studying beats online; leftovers ignored | lit and online maps with fresh and 22-hour-old times | studying / online / online / offline / offline | same | Pass |
| FD10 | `compareStudents` | Everyone order | 5 students with different status, streak, name | Bo (studying), Cy (online, 5), amy, Ann (online, 1), Zed (offline) | same | Pass |
| FD11 | `inviteLive` | An invite lasts 2 minutes | age 0, 119 s, 120 s, -30 s, -120 s | true, true, false, true, false | same | Pass |
| FD12 | `PublicProfile.fromMap` | Another student's data never crashes the app | sparse last7 map, wrong type, empty map, short list | [10,0,0,0,0,0,50]; best 0; name ""; padded with 0 | same | Pass |
| N1 | `PillNav` (updated) | 4 labelled tabs fit 320 px; tap selects | 320 x 640 | Home, Journey, Friends, Profile tabs; Journey selected | same | Pass |
| N3 | `PillNav` (updated) | Dragging across the bar selects the last tab | drag left to right, re-tap Profile | selected 3; onSelect [3] | same | Pass |

Source: `flutter test` run on 4 Dec 2026, 296/296 passed in total (284 above + FD1-FD12; N1 and N3 updated).

### Security rules checks R01-R50 (`tool/rules_check.mjs`, local Database emulator)
Each check writes or reads as a fake student (A, B, C with an email, G a guest) and expects "allowed" or "refused". Run on 4 Dec 2026: 50/50 passed. Examples: R02 a guest cannot write a profile (expected refused, got refused); R10 B cannot take A's code (expected refused, got refused); R15 B cannot read A's private profile (expected refused, got refused); R29 C cannot make itself A's friend (expected refused, got refused); R31 A accepts B in one update (expected allowed, got allowed); R38 a non-friend cannot invite (expected refused, got refused); R50 the old queue rule still works (expected allowed, got allowed). The full list with expected results is in the script itself.

## Phase 11.1-11.3: buddy streak, smart matching, focus insights (`test/buddy_insights_match_test.dart`)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| BS1 | `buddyStreak` | Days in a row with the same friend; today without a session is not missed | Sara on 2, 3, 4 Dec; Omar on 5 Dec; today 5 Dec | Sara 3, Omar 1, nobody 0 | same | Pass |
| BS2 | `buddyStreak` | A gap or an ended-early session breaks it | Sara 5 Dec, 4 Dec ended early, 3 Dec | 1; a single session 2 days ago gives 0 | same | Pass |
| BS3 | `togetherLabel`, `HistoryEntry.fromMap` | Label text; entries without a partner; wrong partner type | Sara 2 days in a row; Omar 2 sessions; one old entry; partner = 42 | "2 days together", "Studied together 2 times", "Studied together once", null; partner null | same | Pass |
| SM1 | `queueIdFor` | Queue key per kind of work | 25-5 + code, c40-8-3 + read, no intent, "other" | 25-5_code, c40-8-3_read, 25-5, 25-5; all valid Firebase keys | same | Pass |
| SM2 | `shouldWiden` | Move to everyone after 30 s, never from the plain queue | 29 s, 30 s, 90 s in 25-5_code; 90 s in 25-5 | false, true, true, false | same | Pass |
| SM3 | `intentDoing` | Every same-work queue has a waiting text | all intents | each intent either uses the plain queue or has a text | same | Pass |
| IN1 | `focusInsights` | No insights before 3 completed sessions | empty; 2 completed + 1 ended early | empty lists | same | Pass |
| IN2 | `focusInsights`, `hourLabel` | Best 3-hour block | sessions at 21:30, 22:00, 09:00 | "You focus most between 9 pm and midnight."; 0 = midnight, 12 = noon, 6 = 6 am | same | Pass |
| IN3 | `focusInsights` | Finish rate per length and the tip | 25/5: 2 of 2; 50/10: 1 of 3 | "You finish 100% of your 25 / 5 sessions, but only 33% of 50 / 10."; tip names 25 / 5 | same | Pass |
| IN4 | `focusInsights`, `lengthLabel` | Close rates: no tip; custom length label | 25/5 2 of 2, 40/8 x3 2 of 2 | "...whatever the length (100-100%)."; no tip; "40 / 8 x3" | same | Pass |
| IN5 | `focusInsights` | Strongest day and week trend | Tue 24 Nov; Tue 1 Dec x2; Thu 3 Dec (today Sat 5 Dec) | "Your strongest day is Tuesday."; "200% more focus than the week before." | same | Pass |
| IN6 | `focusInsights` | Less focus; no trend without the week before | 200 min the week before, 100 this week; only this week | "50% less focus than the week before."; no trend line | same | Pass |

Source: `flutter test` run on 4 Dec 2026, 308/308 passed in total (296 above + BS1-BS3, SM1-SM3, IN1-IN6).

## Phase 12: Study again, weekly pact, study hall (6 Dec 2026)

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| SA1 | `studyAgainState` | The card shows only after a full session between two nicknames | completed or not; partner nickname or none; my nickname or none | canAsk; hidden after an early end; hidden when the partner or I am a guest | same | Pass |
| SA2 | `studyAgainState` | Priority of the states | friends + they asked + sent; they asked + sent; sent only | friends; theyAsked; sent | same | Pass |
| PA1 | `pactId` | Same id for both friends | ("bbb","aaa"), ("aaa","bbb") | "aaa_bbb" both times | same | Pass |
| PA2 | `weekStart` | A week starts Monday 00:00 | Sat 5 Dec 2026; Sun 6 Dec 23:59; Mon 7 Dec 00:00 | Mon 30 Nov; Mon 30 Nov; Mon 7 Dec | same | Pass |
| PA3 | `pactProgress` | Counts only completed sessions with that friend since Monday | 7 entries: 3 for Sara this week, one last Sunday, one ended early, one with Omar, one without partner | Sara 3, Omar 1, nobody 0 | same | Pass |
| PA4 | `validPactGoal`, `pactLine`, `pactToGo` | Goal range 1-7 whole numbers; the words | 0, 1, 7, 8, "3", 2.5; (1,3), (3,3), (4,3) | false, true, true, false, false, false; "1 of 3 this week", "Pact kept: 3 of 3", "Pact kept: 4 of 3"; "2 more to go", null | same | Pass |
| HL1 | `decideHall` | First and second student wait | empty queue; one waiting | wait; wait with the first one kept | same | Pass |
| HL2 | `decideHall` | The third student starts the hall | two fresh seats + me | start, members a, b, me (last) | same | Pass |
| HL3 | `decideHall` | A second tap changes nothing | my own uid already in the list | alreadyWaiting | same | Pass |
| HL4 | `decideHall` | Stale seats (older than 2 min) are ignored | seats 121 s and 1 s old; seats 120 s and 1 s old | wait with one other; start (120 s is still fresh) | same | Pass |
| HL5 | `decideHall` | My own stale seat does not block me | my seat 200 s old | wait | same | Pass |
| HL6 | `decideHall` | A pending server timestamp counts as fresh; junk is skipped | {'.sv': 'timestamp'}, "junk"; members = 5 | wait with one other; wait | same | Pass |
| HL7 | `hallWaitingCount` | The waiting count ignores stale seats | seats 1 s, 500 s, 0 s old | 2 | same | Pass |
| HL8 | `hallEmptyForMe`, `hallOthersHere` | Empty only when every other lamp is out, never when alone | states of three students | true; false; false (alone); 1 other here | same | Pass |
| HL9 | `hallLabel` | Nickname, else "Student N" the same on every phone | members in two different orders | Sara; Student 1/2/3 by alphabetical id; same number on both phones | same | Pass |
| HL10 | `SessionModel.fromMap` | A hall session is read with its flag and all members | hall: true with 3 members; a normal session | hall true, 3 members; hall false | same | Pass |

Rules (`tool/rules_check.mjs` on the local database emulator, run on 6 Dec 2026): R51-R52 study again, R53-R66 weekly pact, R67-R75 hall queue, R76-R82 hall session. Total **82/82 passed** (R01-R50 from Phase 11 unchanged).

Source: `flutter test` run on 6 Dec 2026, 324/324 passed in total (308 above + SA1-SA2, PA1-PA4, HL1-HL10). `flutter analyze`: no issues.

### Layout tests added in the full test (6 Dec 2026)
| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| HL11 | `HallSummaryScreen` | No overflow and the right texts at phone widths and text sizes | widths 320, 360, 412 px; text x1.0, x1.3 (finished) and x1.0, x1.3, x2.0 (left early); a nickname and a "Student 3" | no exception; "You", "Sara", "Student 3", the buttons; "left the hall early" only when left early | same (15 tests; the lamp row was made flexible after this test found an overflow at 320 px) | Pass |
| PA5 | `showPactGoalSheet` | The weekly goal sheet fits and returns the tapped number | widths 320, 360, 412 px; text x1.0, x1.3, x2.0 | buttons 1 to 7 all shown, no exception, tapping 5 closes the sheet | same (9 tests) | Pass |

Source: `flutter test` run on 6 Dec 2026 after the full test, **348/348 passed** in total (324 above + 15 HL11 + 9 PA5). `flutter analyze`: no issues. `tool/rules_check.mjs`: 88/88 (R83-R88 added for the refresh).

## Full end-to-end test (6 Dec 2026)
Run by hand on an Android emulator (Pixel 7) against the LOCAL Firebase emulators, with the final profile build, except E36-E38 (release APK, real project). The other students were simulated by a script that writes into the local database (admin writes): the app under test was real, the "other phones" were not. The screen was read as text through the accessibility tree and checked against the database. Every row below was observed; nothing is assumed.

| ID | Area | What was done | Result |
|---|---|---|---|
| E1 | Start | Cold start, Welcome, "Continue as guest" | Home with "Light your lamp" and the Hall button: Pass |
| E2 | Pairing | Wait in the queue, then Cancel | Slot written, then removed; `matches` empty: Pass |
| E3 | Smart matching | "Working on: Revise", wait 33 s | Same-work queue first, then moved to the plain queue after 30 s; "Still looking..." at 45 s; "Change session" frees the slot: Pass |
| E4 | Pairing | A student waits in the plain queue; I match after the widening | Session with both members, my intent, queue empty: Pass |
| E5 | Quick messages | Turn on, send "Good luck!", receive "Nice work!" | Message in the database; "Partner: Nice work!" shown: Pass |
| E6 | Partner left | Partner's state set to ended | Dialog "lamp went out"; history saved as ended early with the partner id: Pass |
| E7 | Finish | Finished session, check-in, thank-you, partner's thank-you | Outcome, both kudos, status completed; history with outcome, steady and partner: Pass |
| E8 | End early | End session, confirm dialog | status ended, endedBy me, history incomplete: Pass |
| E9 | Report | Report a problem, reason, send | One report with the right ids; session ended; "Thanks for letting us know": Pass |
| E10 | Network loss | Airplane mode while waiting in a hall and in the queue | The server removed the seat/slot; after the network came back the screen sat down again (6-12 s): Pass (after the fix, see below) |
| E11 | Sign in | Sign in with email and password; sign out; sign in again | History, friends, streak intact: Pass |
| E12 | Friends | Add a friend: short code, own code, an existing friend, a real code in lower case with a dash | "A code has 6 letters and numbers", "That is your own code", "already your friend", request sent: Pass |
| E13 | Friends | A friend accepts; another student asks me; I accept | Lists update live; both friend entries written; request removed: Pass |
| E14 | Invite | Invite an online friend, cancel; invite again, friend accepts | Invite written and removed on cancel; accepted invite opened the session: Pass |
| E15 | Invite | A friend invites me; banner; "Study together" | Session created by my phone, the friend's match pointer written, invite removed: Pass |
| E16 | Everyone | Show me (confirm), Hide me, open a student's profile | `directory` and `public` change together; profile shows numbers and pact card: Pass |
| E17 | Tabs | Journey, Profile, Settings | Content loads; quick-message default writes to the database; lamp colour and reduce motion toggle without errors: Pass |
| E18 | Study again | Four states after a full session | "are friends", "Study with Sara again?", "would like to study with you again" with Accept (writes both friend entries): Pass |
| E19 | Weekly pact | Set 3, see "2 of 3 this week", change to 2, remove | Lamps and words right; `pacts` written and removed: Pass |
| E20 | Hall | I am the third student (two seats waiting), repeated 4 times | Hall opens, three members, my seat never left behind (after the fix), `lit` set: Pass |
| E21 | Hall | I am waiting; a seat appears; a student starts the hall | "1 of 3 here" then "2 of 3 here"; the hall opens: Pass |
| E22 | Hall | Stale seats (3 minutes old) in the queue | Ignored; only my seat written: Pass |
| E23 | Hall | Cancel while waiting; kill the app while waiting | Seat removed (cancel at once; app kill after about 3 s): Pass |
| E24 | Hall | Leave the hall (confirm); report (who and why) | My state ended, session stays active, others studying; report with the chosen student: Pass |
| E25 | Hall | Others leave one by one | Lamp goes out, "1 other studying"; last one: dialog "The other lamps went out": Pass |
| E26 | Hall | Break phase, then finish | Break screen with breathe together; summary "You and 2 others kept your lamps lit for 100 min"; history completed, no partner, steady false; `lit` removed: Pass |
| E27 | Delete my data | Account with friends and a pact | Profile, code, directory entry, friends on both sides, pact, history, presence and the auth account all removed: Pass |
| E28 | Real project | Release APK, guest, Home | "No lamps lit yet" read from the real database: Pass |
| E29 | Real project | Hall: join and cancel | Seat visible in the real database, then removed: Pass |
| E30 | Real project | Normal queue: join and cancel; guest "Delete my data" | Slot written and removed; Welcome opens; `hall` and `queue` empty afterwards: Pass |
| E31 | Long wait | Wait 4 minutes in the normal queue and 3 minutes in a hall; then a hall starts while the app waits | The slot's and the seat's time were refreshed about every 30 s (always under 30 s old); after the hall started no seat was left, also not 45 s later: Pass (after the fix, problem 7) |

### Problems the full test found, and what was done
| # | Problem | Cause | Fix | Checked again |
|---|---|---|---|---|
| 1 | After the app started a hall, a seat of mine stayed in the queue (a "ghost" that could pull me into the next hall) | The "N of 3 here" listener on the same node while the join transaction ran | The listener starts after the join; a stray own seat is also removed after starting | E20, 4 of 4 clean |
| 2 | A waiting screen said "waiting" for ever after a network drop | The server removes the seat/slot when the connection drops (onDisconnect) and nothing put it back | Both waiting screens queue again when the connection returns (`watchConnected`) | E10 |
| 3 | Pressing Back during "Deleting..." left a deleted account on screen | The screen closed before it could open Welcome | Back is blocked while deleting (`PopScope`) | by analysis and E30 (not pressed in the test) |
| 4 | The hall summary could overflow at 320 px | Three lamps in a plain row | Equal flexible slots (also in the hall and waiting screens) | HL11 (15 tests) |
| 5 | A student who cancels in the very moment the hall starts would stay a lit lamp for the others | Cancel only removed the seat | Cancel also puts my lamp out if a match pointer exists | code only, not reproduced |
| 6 | Privacy page did not mention the hall and the pact | Written before Phase 12 | Two lines added | seen on the release build |
| 7 | A student who waited more than 2 minutes was treated as stale: the next student to arrive overwrote the slot (or ignored the seat in the hall), so the first one waited for ever while the other waited too | A slot or seat older than 2 minutes counts as stale (`decide`, `decideHall`) and nothing refreshed it | Both waiting screens refresh their slot or seat every 30 s (`refreshWaiting`, `refreshSeat`); the rules already allow it (rules check R83-R88); a seat is also removed once the hall has started | E31 |

Not bugs, seen while testing: the 30 s wait in the same-work queue is the design; after installing a new build over an old one the old guest login stays and the fresh emulator does not know it (clear the app data); a friend code that is missing from `codes` while the profile has it appeared only because the test wiped the database under the running app.

Not tested: three real phones at once, iOS, TalkBack on the Phase 12 screens, two students tapping "Hall" at the same millisecond, the race in problem 5, a phone call or a locked screen during a hall.

## Fixes of 8 Dec 2026, before the UAT (`test/small_fixes_test.dart`)

Found by a review of the code: a locked phone counts as "away", an old match pointer could open an old session, and "privacy notice" was not a link.

| ID | Function/Feature | Test description | Input | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| K1 | `keepScreenOn` | The wake-lock call ends and never throws without a phone behind the plugin | `keepScreenOn(true)` then `(false)` in a unit test | Both return; the plugin error is only logged | Both returned; the log shows the plugin's `channel-error` | Pass |
| L1 | Create account, privacy link | Tapping the words "privacy notice" opens Privacy & data and does not tick the box | tap on the text range "privacy notice" | `PrivacyScreen` opens; back on the form the box is still off | As expected | Pass |
| L2 | Create account, checkbox | Tapping the rest of the sentence still ticks the box | tap on the text range "be kind" | The tick appears | As expected | Pass |
| M1 | `clearOldMatch` before a search | An old `matches/{uid}` is removed before the waiting screen listens | One Firebase call (`remove`), same rule as `cancelWaiting` | Not unit-tested (needs the database): device and console check, task 128 of `docs/uat_checklist.md` | Not run yet | Not run |
| X1 | "partner left" closes the session | After the dialog, "Back to home" and "Light your lamp again" call `endSession` (status `ended`), so a partner who comes back sees "partner left" | One Firebase call (`update`), same call and rules as "End session" | Not unit-tested (needs the database): device check, task 130 of `docs/uat_checklist.md`. Found on a real phone: the phone came back from a dropped connection into a session the other device had already left | Not run yet | Not run |
| W1 | Screen stays on in a session and a hall | A phone with a 30 s screen timeout stays on for 2 minutes in a session and in a hall | Tasks 125-127 of `docs/uat_checklist.md` | Screen on, the partner never sees "away"; the screen can lock again afterwards | Not run yet (needs a real phone) | Not run |

Source: `flutter test` on 8 Dec 2026, **351/351 passed** (348 + K1, L1, L2); `flutter analyze`: no issues; release APK builds (`flutter build apk --release`, 55,652,543 bytes, SHA-256 `a96e61c8...`). M1, X1 and W1 are device checks and are still open.
