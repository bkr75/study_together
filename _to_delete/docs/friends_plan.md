# Plan: Friends page (Phase 11) — BUILT on 4 Dec 2026 (see docs/report_notes.md, Phase 11)

Requested by the student on 4 Dec 2026 after the supervisor meeting. The supervisor said the app is too simple and approved this idea. Built as planned. Who can use it was not answered by the student; it was built as "accounts only" (the recommended option) and can be changed if he prefers.

Why it needs approval: IR 1.5.2 (anonymous pairing only, no chosen partner) and 1.5.4 (no social features, no public profiles) excluded it. The supervisor's approval makes it a documented change in the report. **Write her approval in the Meeting Log** (Action List: "Add a Friends page: friends, everyone list, profiles, invite a friend to study").

## 1. What the student sees

A 4th tab in the glass tab bar: **Home / Journey / Friends / Profile**.

The Friends page has two segments at the top:

| Friends | Everyone |
|---|---|
| My friend code card (e.g. `LAMP-4K7Q`) with Copy and Share. | A switch at the top: "Show me in Everyone" (**off by default**). |
| "Add by code" field: type a code, then Send request. | A list of every student who turned the switch on, sorted: studying now first, then by streak. |
| Friend requests: Accept / Decline. | Each row shows the same things as a friend row. Tap to open the profile. |
| Friend rows: lamp (studying now / online / offline), nickname, streak. Tap to open the profile. | |

**Student profile page** (when you tap a friend or someone in Everyone):
- Nickname, status (studying now / online / last seen), member since.
- Current streak, best streak, completed sessions, total focus hours, finish rate.
- **Performance:** a bar chart of focus minutes for the last 7 days, and badges earned.
- Buttons: Add friend, or (for a friend) **Invite to study** and Remove friend.

**Invite a friend to study** (friends only, for safety):
1. I tap Invite and choose a length (the same presets plus Custom).
2. I wait on a "Waiting for Sara..." screen with Cancel. The invite expires after 2 minutes.
3. Sara sees a banner on any tab: "Sara invites you to study 25/5" with Accept and Decline. No push notification; the app must be open.
4. On Accept, her phone creates the session and writes `matches/{both}`. Both phones open the normal Session screen. This reuses the existing pairing end and session code, so the timer, status, report and history work unchanged.

**Who can use it:** account users only. A guest sees "Create an account to add friends" with a button. Guests have no nickname and would lose their friends if they deleted the app. (Student to confirm.)

## 2. Data model changes (CLAUDE.md section 5, needs approval)

```
profiles/{uid}       -> { name, code, public: bool, since,
                          streak, bestStreak, sessions, focusMin, finishPct,
                          last7: [7 ints, minutes per day, oldest first], badges: int,
                          updatedAt }
                        // public summary only, never the history itself. Owner writes.
                        // Read: the owner, friends, or anyone signed in if public == true.
codes/{CODE}         -> uid        // friend code lookup; write-once by the owner
directory/{uid}      -> true       // exists only while "Show me in Everyone" is on
friendRequests/{toUid}/{fromUid} -> { at }   // sender writes; receiver reads; either deletes
friends/{uid}/{friendUid}        -> true     // written on Accept, for both sides; either removes
online/{uid}         -> server ms  // app is open; removed by onDisconnect
invites/{toUid}/{fromUid}        -> { focusMin, breakMin, cycles, at }
                                   // only if friends/{fromUid}/{toUid} exists; expires 2 min
```

"Studying now" reuses the existing `lit/{uid}`. The profile numbers are computed with the logic that already exists (`liveStreak`, `longestStreak`, `focusedMinutes`, `minutesPerDay`, `earnedBadges`) and republished after every session and when the app opens.

## 3. Security rules (new; deploy only with the student's OK)

- Everything needs sign-in, and the social nodes need an account (`auth.token.email != null`).
- `profiles/{uid}`: only the owner writes; numbers are validated (integers, ranges, `last7` has 7 items, name 2-20 characters). Read is allowed for the owner, a friend, or anyone if `public == true`.
- `codes/{code}`: create only, value must be my uid, never overwritten.
- `friendRequests/{to}/{from}`: only `from` may create it; `to` and `from` may delete it.
- `friends/{a}/{b}`: `a` may write it if a request from `b` to `a` exists (accept), or `b` may write it if a request from `a` to `b` exists. Either `a` or `b` may delete it.
- `invites/{to}/{from}`: only `from`, and only if they are friends. `to` and `from` may delete it.
- "Delete my data" also removes my profile, code, directory entry, friends (both sides), requests and invites.

## 4. Files

New:
- `lib/services/friends_logic.dart` (pure, tested): friend code make, check and normalise; profile stats from history; `last7` shift; status (studying, online, offline); Everyone sort order; invite expiry.
- `lib/services/friends_service.dart`: profile publish, code lookup, requests, friends, directory, online presence, invites.
- `lib/models/public_profile.dart`.
- `lib/screens/friends_screen.dart` (Friends / Everyone), `lib/screens/student_profile_screen.dart`, `lib/screens/invite_wait_screen.dart`.
- `lib/widgets/invite_banner.dart`.
- `test/friends_logic_test.dart`.

Changed:
- `main_tabs.dart` (4th tab, invite banner).
- `auth_service.dart` (delete my data).
- `privacy_screen.dart` (what friends and Everyone see).
- `summary_screen.dart` / `home_screen.dart` (republish the profile).
- `database.rules.json`, `CLAUDE.md` section 5, `docs/report_notes.md`, `docs/test_cases.md`, `docs/uat_checklist.md`, `docs/uat_tester_sheet.md` and the Google Form (new tasks).

## 5. Timeline (feature freeze moves from 6 to 8 Dec)

| Day | Work |
|---|---|
| 5 Dec | Data model, rules, services, `friends_logic` with tests. |
| 6 Dec | Friends tab (both segments), profile page. |
| 7 Dec | Invites, delete my data, privacy text, two-client test. Deploy the rules (your OK). |
| 8 Dec | Release APK, UAT tasks and the form updated, docs. Freeze. |
| 9-10 Dec | UAT. |
| 9-15 Dec | Report (the Friends page goes into Chapter 4 as a change approved by the supervisor). |

## 6. Not included (say so in the report as future work)

- **Push notifications for invites:** they need Cloud Functions, which need the paid Blaze plan. The friend must have the app open.
- **Chat between friends:** still none, as in the IR (safety and focus).
- **Blocking users from Everyone:** you can only hide yourself (switch off). A friend can be removed.
- **Searching Everyone by name:** codes are the way to add someone you know.
- **Scale:** Everyone downloads the whole `directory` list. This is fine for a class-size test, but needs paging at real scale.
