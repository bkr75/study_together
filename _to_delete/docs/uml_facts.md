# UML facts: what the code does, for drawing the diagrams

This file is **not a diagram and not report text**. It lists facts taken from the code (file and function names are given so every fact can be checked), so the diagrams can be drawn by hand in draw.io without searching the code. The lecturer's rule: diagrams are drawn by the student; an AI-generated diagram gets 0 marks, and every diagram must be explained in the viva. Read each section, decide what to show, draw it yourself, and write the descriptions in your own words.

What the lecturer asks for (object-oriented design, Chapter 4): a **use case diagram with use case specifications**, **activity diagrams**, **sequence diagrams**, and a **class diagram** (for Firebase / NoSQL the class diagram is the database design).

Contents:
1. System boundary and actors
2. Use cases and their relationships
3. Facts for the use case specifications (main use cases)
4. Facts for activity diagrams
5. Facts for sequence diagrams
6. Facts for the class diagram: (A) database design, (B) app classes
7. Fixed value lists (enumerations)
8. Screen map (navigation)
9. Notation checklist before submitting

---

## 1. System boundary and actors

**System:** Study Together (the Flutter app on Android / Web / iOS).

| Actor | Kind | Who or what | Notes |
|---|---|---|---|
| Student | Primary, human | A university student using the app | Generalise it into the two below |
| Guest student | Primary (specialises Student) | Signed in anonymously (Firebase anonymous auth); data kept under an anonymous uid | Can do every study use case |
| Account student | Primary (specialises Student) | Guest who linked an email + password (same uid); must have confirmed the email | Inherits everything a guest can do, plus account use cases |
| Partner | Secondary, human | The other student in the same session | Same kind of user; appears as a secondary actor in the session use cases (sees status, receives quick messages and thanks, is notified when you leave) |
| Firebase Authentication | External system | Google service: anonymous sign-in, email/password, sends confirmation and password-reset emails | |
| Firebase Realtime Database | External system | Google service in Singapore: queue, matches, sessions, history, reports, lit | Some students put the two Firebase services as one actor "Firebase"; both are correct if explained |
| Email inbox | External | The student's email provider receiving the confirmation / reset link | Optional; can be left out and shown as part of Firebase Authentication |
| Phone share sheet | External (operating system) | Android / iOS share menu used by "Share your night" | Optional |

There is **no admin actor** (no admin panel is built; reports are only stored).

---

## 2. Use cases and their relationships

Names below are the wording used in the app's buttons where one exists. The last column is for you to fill with your IR's FR numbers (the report notes use two different numberings, so check against the IR).

### 2.1 Access and account

| ID | Use case | Actor(s) | Screen / code | What it does | IR FR |
|---|---|---|---|---|---|
| UC1 | Continue as guest | Student, Firebase Auth | Welcome, `continueAsGuest` → `signInAnonymously` | Creates an anonymous user (only if nobody is signed in) and opens Home | |
| UC2 | Create account | Guest student, Firebase Auth | Create account, `createAccount` | Links email + password to the current guest (same uid, history kept); optional nickname; password typed twice; privacy box must be ticked | |
| UC3 | Confirm email | Account student, Firebase Auth, Email inbox | Check your email, `VerifyEmailScreen` | Sends a link; the account can be used only after the link is opened | |
| UC4 | Sign in | Student, Firebase Auth | Sign in, `signIn` | Email + password; an unconfirmed account goes to UC3 | |
| UC5 | Reset password | Student, Firebase Auth, Email inbox | Forgot password, `sendReset` | Emails a reset link | |
| UC6 | Sign out | Account student | Settings, `signOut` | Shown to account users only; after a confirm dialog "Sign out?"; returns to Welcome | |
| UC7 | Edit nickname | Account student, Firebase Auth | Profile / Settings → Display name, `updateDisplayName` | 2-20 characters; stored in Firebase Auth; partners see only this | |
| UC8 | Delete my data | Student, Firebase Auth, Database | Settings → Privacy & data, `deleteMyData` | Account students re-enter the password; deletes `users/{uid}` and the auth user | |

Relationships:
- UC2 **includes** UC3 (after creating, the app always opens "Check your email" and sends the link).
- UC4 **includes** UC3 *only when* the account is unconfirmed. Better drawn as UC3 **extends** UC4 with condition `[email not confirmed]`.
- "Send the email again" **extends** UC3 (button, 60 s cooldown, `verificationWait`).
- "Start again (wrong email)" **extends** UC3: confirm, password, then the unconfirmed account and its data are deleted (reuses UC8's `deleteMyData`).
- "Replace this guest?" warning **extends** UC4 when the current guest already has history (`hasHistory`).
- Account student **generalises** from Student; UC6 and UC7 belong to Account student only.

### 2.2 Study session

| ID | Use case | Actor(s) | Screen / code | What it does | IR FR |
|---|---|---|---|---|---|
| UC9 | Choose session length | Student | Home chips 25/5, 50/10, 15/3, Custom | Picks a preset; default 25/5 x4 | |
| UC10 | Create custom session | Student | Custom sheet, `showCustomPresetDialog`, `validateCustomPreset` | Focus 5-120 (step 5), break 1-30, cycles 1-8 | |
| UC11 | Say what I am working on | Student | Home "Working on" chips | Optional: Revise / Practice / Write / Read / Code / Other; written once into the session | |
| UC12 | Find a partner ("Light your lamp") | Student, Database | Home → Waiting, `findPartner` | Joins the queue for that exact preset or is matched with the student already waiting | |
| UC13 | Cancel waiting / Change session | Student, Database | Waiting, `cancelWaiting` | Removes my waiting slot (only if it is still mine); after 45 s the buttons become "Keep waiting" / "Change session" | |
| UC14 | Study in a synchronized session | Student, Partner, Database | Session | Both see the same timer (derived from the server start time), both lamps and statuses, focus / break / cycles | |
| UC15 | See partner status | Student, Partner | Session lamps + status chip | Studying / On Break / Away from the app / Left; partner's nickname or "Anonymous student" and streak | |
| UC16 | Leave the app during focus (shared flame) | Student, Partner, Database | `setAway`, `setAwayCount`, `isFlickering` | After 10 s away my lamp flickers on the partner's phone; coming back shows "Your lamp flickered..." | |
| UC17 | Breathe together | Student, Partner | Break, `BreatheTogether`, `breathAt` | Breathing guide in step on both phones during every break (shown automatically) | |
| UC18 | Turn quick messages on/off | Student | Session switch, `setQuickEnabled` | Off by default (starts from the Settings default) | |
| UC19 | Send a quick message | Student, Partner | `sendQuick`, `canSendQuick` | Only when both have it on; 5 fixed messages; one per 10 s | |
| UC20 | End session early | Student, Partner, Database | "End session" → dialog "End session early?", `endSession` | Saves history as ended early; partner is told | |
| UC21 | Report partner ("Report a problem") | Student, Database | Reason sheet, `submitReport` | Reason from a fixed list; writes a report; the session ends for the reporter | |
| UC22 | Handle "partner left" | Student (system-initiated) | Dialog "...'s lamp went out. Yours is still lit." | When the partner ends, reports or disconnects: history saved, then "Light your lamp again" or "Back to home" | |
| UC23 | Finish the session | Student (system-initiated by the timer) | `currentPhase == finished` → Summary | Saves history as completed (with twin star if nobody left), marks the session completed | |

Relationships:
- UC12 **includes** UC9 (a length is always selected; 25/5 by default).
- UC10 **extends** UC9 `[Custom chosen]`; UC11 **extends** UC12 `[a chip chosen]`.
- UC13 **extends** UC12 (only while waiting).
- UC14 **includes** UC15 (status is always shown).
- UC16, UC18, UC20, UC21 **extend** UC14 (optional, user-triggered). UC19 **extends** UC18 `[both switched on]` (or extends UC14 with that condition).
- UC17 is part of UC14 during breaks; you may show it as **extends** UC14 `[break phase]` or leave it inside UC14 (it needs no user action).
- UC21 **includes** "Choose a reason" and leads to the end of the session (it reuses the same ending as UC20 in the code: `_endEarly(reported: true)`).
- UC22 and UC23 are triggered by the system, not by a button: draw them connected to Student with a note, or describe them in UC14's specification as alternative flows. Both are acceptable if explained.

### 2.3 After the session

| ID | Use case | Actor(s) | Screen / code | What it does | IR FR |
|---|---|---|---|---|---|
| UC24 | Check in ("How did it go?") | Student | Summary, `setMyOutcome` | Finished it / Made progress / Not today; once; stored in the session and my history; a star rises into the window | |
| UC25 | Thank partner | Student, Partner | Summary, `sendKudos` | Steady company / Thanks for studying with me / Great focus; once; the partner sees it live | |
| UC26 | Share your night | Student, Phone share sheet | Summary (completed only), `shareSessionCard` | Draws a 1080x1350 PNG card (my numbers only) and opens the share sheet; on the web it downloads | |
| UC27 | Light your lamp again | Student | Summary / partner-left dialog, `findNewPartner` | Goes straight to Waiting with the same length (reuses UC12) | |

Relationships: UC24, UC25, UC26 **extend** "View summary" (or UC23). UC26 only `[session completed]`. UC27 **includes** UC12.

### 2.4 Progress and settings

| ID | Use case | Actor(s) | Screen / code | What it does | IR FR |
|---|---|---|---|---|---|
| UC28 | View Home | Student, Database | Home, `watchHistory`, `watchLit` | Greeting, room (grows with the streak), "N lamps are lit right now", last session | |
| UC29 | View Journey (history and statistics) | Student | Journey tab | Day / Week / Month focus minutes, finished %, history list, live streak with rest nights, next badge progress | |
| UC30 | View Profile | Student | Profile tab | Stats (total focus, together, best streak), night sky of stars (twin stars), badges | |
| UC31 | Set "Allow quick messages" | Student, Database | Settings, `setQuickDefault` | Starting value of the session switch (`users/{uid}/settings/quickDefault`) | |
| UC32 | Reduce motion | Student | Settings, `setReduceMotion` | Saved on the phone only (shared_preferences) | |
| UC33 | Choose lamp colour | Student | Settings, `setLampHue` | Amber / Rose / Violet / Sky; saved on the phone only | |

Relationships: "Create account" can be reached from Profile, Journey and Summary banners for guests (all go to UC2).

### 2.5 Friends (Phase 11, added 4 Dec 2026, approved by the supervisor)

Only **Account student** (confirmed email + nickname) can use these; a guest sees "Create an account to add friends" (that leads to UC2).

| ID | Use case | Actor(s) | Screen / code | What it does | IR FR |
|---|---|---|---|---|---|
| UC34 | Share my friend code | Account student | Friends tab, + button → "Add a friend" sheet (Copy / Share); also "Share my code" on the empty Friends page | My 6-character code (created once by `publishProfile` → `_createCode`) | |
| UC35 | Send a friend request | Account student, Database | "Add a friend" sheet: "Friend's code" + Send, `lookupCode`, `sendRequest`; or "Add friend" on a profile | Code → owner; refused if it is my own code, already a friend, or already sent | |
| UC36 | Answer a friend request | Account student, Database | Friends tab, top: one request shown with Accept / Decline; two or more folded into "N friend requests" that opens in place; `acceptRequest`, `declineRequest` | Accept writes both friend entries and deletes the request in one update | |
| UC37 | View friends | Account student, Database | Friends segment, `watchFriendIds`, `watchProfiles` | Each friend: status (Studying now / Online / Offline), streak, "N days together" | |
| UC38 | Show me in Everyone | Account student, Database | Everyone segment: "Show me" on the "You are hidden" banner (confirm dialog) / "Hide me" under the list, `setPublic` | Off by default; adds/removes `directory/{uid}` and `profiles/{uid}/public` together | |
| UC39 | Browse Everyone | Account student, Database | Everyone segment, `watchDirectory` | Students who switched it on, studying first, then by streak | |
| UC40 | View a student's profile | Account student, Database | Student page, `watchProfile` | Streak, best, completed, total focus, finish %, badges, last 7 days chart, "days together" | |
| UC41 | Invite a friend to study | Account student, Friend (secondary), Database | Student page, or the Invite button on an online friend's row in Friends → length sheet → "Waiting for ...", `sendInvite`, `cancelInvite` | Friends only; disabled while the friend is studying (the row button shows only while the friend is online); expires after 2 minutes | |
| UC42 | Answer an invite | Account student, Database | Banner on any tab: "Study together" / "Not now", `acceptInvite`, `declineInvite` | Accept creates the session (same as pairing) and opens it on both phones | |
| UC43 | Remove a friend | Account student, Database | Student page → "Remove friend" (confirm), `removeFriend` | Deletes both friend entries | |
| UC45 | Study again | Account student, Partner (secondary), Database | Summary card after a full session, `studyAgainState`, `sendRequest` / `acceptRequest` | Offered only if both have a nickname; same friend request as UC35 | |
| UC46 | Set a weekly pact | Account student, Friend (secondary), Database | Friend's profile, `showPactGoalSheet`, `setPact`, `clearPact`, `pactProgress` | Goal 1-7 stored in `pacts/{uidA_uidB}`; progress counted from each phone's own history | |
| UC47 | Join a study hall | Student, Database | Home "Hall" button, `HallWaitScreen`, `joinHall`, `decideHall` | Transaction on `hall/{presetId}`; the third student creates a 3-member session (`hall: true`); includes UC9 (choose a length) | |
| UC48 | Study in a hall | Student, Other students (secondary), Database | `HallScreen`: same timer as UC14, three lamps, `leaveHall`, report with "who" | Carries on when someone leaves; ends for me only when I leave or all others have left; extends UC14 | |

Relationships:
- UC35 **includes** "Look up code". "Add friend" on a profile **extends** UC35 (no code needed).
- UC41 **includes** UC9 (choose a length) and leads to UC14 (the same synchronized session).
- UC42 **extends** UC28/UC29/UC37 (it appears on any tab) and also **includes** "start the session" like UC12.
- UC8 (Delete my data) now also removes all Friends data (see 6A).
- Secondary actor: the friend (same kind of user as Partner).

Other Phase 11 additions to existing use cases:
- **UC12 Find a partner (smart matching):** with "Working on" chosen, the student first waits in the queue for the same work (`queue/{presetId}_{intent}`); after 30 s the phone leaves it (`leaveQueue`) and joins the normal queue. Draw it as an alternative flow in UC12, or as "Widen the search" **extends** UC12 `[nobody doing the same work after 30 s]`.
- **UC29 View Journey:** now also shows "Your focus insights" (UC44, `focusInsights`), computed from my own history after 3 completed sessions.
- **UC37/UC40:** "days together" = buddy streak (`buddyStreak`), from my own history (each history entry now stores `partner`).

**Advice for the diagram:** 33 ovals on one page is too many to read. A clean professional option is one system boundary with **four packages** (Access & account, Study session, After the session, Progress & settings), or two diagrams (one for account, one for studying). Keep only user goals as ovals (e.g. "View Profile" rather than every tile on it).

---

## 3. Facts for the use case specifications

For each main use case: trigger, preconditions, main flow (numbered, actor ↔ system), alternative / exception flows, postconditions, data written. Write the specification text yourself from these facts.

### UC12 Find a partner
- **Trigger:** Student taps "Light your lamp" (or pulls the lamp chain / taps the lamp) on Home.
- **Preconditions:** signed in (guest or confirmed account); a session length is selected; online.
- **Main flow:**
  1. Student chooses a length (and optionally "Working on"), taps "Light your lamp".
  2. App opens Waiting and **first** starts listening to `matches/{myUid}` (so a very fast match is not missed).
  3. App runs a **transaction** on `queue/{presetId}/waiting` (`findPartner`).
  4. Slot empty → app writes `{uid: me, joinedAt: server time}`; registers `onDisconnect().remove()` on the slot; screen shows "Looking for someone to study beside you..." with a waiting clock.
  5. Later another student with the same preset runs the same transaction, finds my uid, sets the slot to null (takes it).
  6. That student's app writes, in **one atomic multi-path update**: the new `sessions/{id}` (members, durations, `startedAt` = server time, status `active`, both states `studying`), `matches/{me}` and `matches/{them}`.
  7. My listener receives the session id; screen shows "Someone sat down beside you." with a haptic; app cancels the onDisconnect and removes `matches/{me}` (`clearMatch`); after 0.6 s opens the Session.
- **Alternative flows:**
  - A1 Slot holds another uid that is **older than 2 minutes** (`joinedAt` stale, 120 000 ms): treated as abandoned and overwritten with my entry (I wait).
  - A2 Slot already holds **my** uid (double tap): transaction aborts, nothing changes.
  - A3 Slot holds another fresh uid: I am the matcher (steps 5-6 done by me) and I go straight to the session.
  - A4 Two students tap at the same moment: the transaction guarantees only one of them takes the slot; the other's transaction retries and sees the new value.
  - A5 After 45 s without a match: text "Still looking..." and buttons "Keep waiting" / "Change session".
  - A6 Cancel / Change session / Android back: `cancelWaiting` removes the slot only if it still holds my uid, clears my match pointer, returns to Home.
  - E1 App closed while waiting: the server removes my slot (`onDisconnect`).
  - E2 Database error: an error banner is shown on Waiting.
- **Postconditions:** success: both students are members of the same new session and both apps show it; cancel: no slot of mine remains.
- **Data written:** `queue/{presetId}/waiting`, `sessions/{id}`, `matches/{uidA}`, `matches/{uidB}`.

### UC14 Study in a synchronized session
- **Trigger:** the Session screen opens after a match.
- **Preconditions:** a session exists with both students as members.
- **Main flow (when the screen opens):**
  1. Registers `onDisconnect().set("ended")` on `sessions/{id}/states/{me}` (`markPresence`).
  2. Marks my lamp lit: `lit/{me}` = server time with `onDisconnect().remove()` (`markLit`).
  3. Reads my "Allow quick messages" default and publishes my switch (`setQuickEnabled`).
  4. Account students with a valid nickname write `names/{me}` (`setMyName`); guests write nothing.
  5. Writes my "Working on" once, if chosen (`setMyIntent`).
  6. Reads my own history once, computes my streak, writes only the number (`setMyStreak`).
  7. Listens to `sessions/{id}` and to `.info/serverTimeOffset`.
  8. Every 1 s (a `Timer`, which never writes by itself): `elapsed = (phone time + offset) - startedAt`; `currentPhase` and `remainingInPhase` give the phase and countdown; first 3 s show the 3-2-1 lighting.
  9. When the phase changes, writes my state once: `studying` (focus) or `break` (rest); a haptic on real phase changes.
- **Alternative flows:** UC16 leave the app (state `away`), UC18 / UC19 quick messages, UC20 end early, UC21 report, UC22 partner left, UC23 timer finished. During a break UC17 is shown.
- **Postconditions:** on leaving the screen, `lit/{me}` is removed.
- **Data written:** `states/{me}`, `streaks/{me}`, `names/{me}`, `intents/{me}`, `quickEnabled/{me}`, `lit/{me}`.

### UC16 Leave the app during focus (shared flame)
- **Trigger:** the app is hidden (home button, another app, phone locked, browser tab hidden): `AppLifecycleListener.onHide`.
- **Preconditions:** phase is focus and the 3-2-1 is over (`shouldMarkAway`); I am not already away.
- **Main flow:** 1. App writes atomically `states/{me} = "away"` and `awaySince/{me} = server time` (`setAway`). 2. Partner's phone shows nothing for the first 10 s (`shownState` still says studying). 3. After 10 s on the server clock, partner's lamp flickers and the chip says "Away from the app" (`isFlickering`). 4. I come back (`onShow`): if I was away 10 s or more (`countsAsAway`), `awayCount/{me}` goes up and I see "Your lamp flickered while you were away. Welcome back."; my real state is written again.
- **Alternative:** away less than 10 s: not counted, partner never saw it. During a break: nothing is written.
- **Postcondition:** any counted absence means no twin star for this session (`steadyFlame`).

### UC20 End session early (and the partner's side, UC22)
- **Trigger:** "End session".
- **Main flow:** 1. Dialog "End session early?" with "Keep studying" (main button) and "End session". 2. Student confirms. 3. App saves my history entry with `completed: false` (`saveHistory`). 4. App updates the session: `states/{me} = "ended"`, `status = "ended"`, `endedBy = me` (`endSession`). 5. Summary opens as "Session ended early".
- **Partner's side:** their listener sees `status == "ended"` or my state `ended` (`shouldSaveEndedEarly`), saves their own history as ended early, my lamp fades out (0.6 s), then the dialog "...'s lamp went out. Yours is still lit." with "Light your lamp again" / "Back to home".
- **Alternative:** "Keep studying" → nothing changes. Disconnect / crash: the server sets my state to `ended` (from step 1 of UC14), which triggers the partner's side the same way.
- **Rule:** if the timer has already finished, "finished" wins over "partner left" (both phones finish at the same moment).

### UC21 Report partner
- **Main flow:** 1. "Report a problem" opens a sheet: "Reports are anonymous. The session ends for you right away." 2. Student picks one reason (Inappropriate behaviour / Not studying / Spam / Other; shown with friendlier labels). 3. "Send report". 4. App validates (`validateReport`: reason in the list, both uids present, not myself). 5. Writes `reports/{newId}` = `{sessionId, reporterUid, reportedUid, reason, createdAt}`. 6. Ends the session exactly like UC20 (history ended early, status ended). 7. Opens the report-sent screen: "Thanks for letting us know" with "Back to home".
- **Exception:** writing fails or validation fails → a message is shown and the student **stays** in the session.
- **Security:** reports can be created but never read by normal users (rules `.read: false`).

### UC23 Finish the session
- **Trigger:** the 1 s check finds `currentPhase == finished` (elapsed ≥ (focus + break) × cycles).
- **Main flow:** 1. History saved with `completed: true` and `steady` = nobody's `awayCount` above 0. 2. If the status is still `active`, `status = "completed"` (both phones may write it; same value). 3. Summary opens with "You and {nickname} kept your lamps lit for N min." (or "You kept your lamp lit for N min." when the partner has no nickname), the streak chip, a new room item, rest nights, the next item; twin star if steady; check-in, thanks, "Share your night".
- **Note:** the state is deliberately not set to `ended` here, so the partner never sees a normal finish as "left".

### UC2 + UC3 Create account and confirm email
- **Preconditions:** a guest (if nobody is signed in, a guest is created first).
- **Main flow:** 1. Student enters optional nickname, email, password, password again, ticks "I agree to the privacy notice and to be kind during sessions". 2. App validates: email pattern, password ≥ 8, both passwords equal (`validatePasswordAgain`), nickname 2-20 if given. 3. `linkWithCredential(email, password)` on the current user (same uid: history and streak stay). 4. Nickname saved in Firebase Auth; ID token refreshed. 5. "Check your email" opens and sends the confirmation link (`sendEmailVerification`). 6. Student opens the link in the inbox (Firebase marks the email verified). 7. Back in the app (resume) or "I've opened the link": app reloads the user; `emailVerified` true → "You're all set!" → Home.
- **Alternative:** not confirmed yet → "Not confirmed yet..." message; "Send the email again" (60 s cooldown); "Wrong email? Start again" → confirm → password → account and its data deleted → Welcome.
- **Exceptions:** email already used, weak password, network: a readable message from `authErrorMessage`.
- **Gate:** an unconfirmed account always opens on "Check your email": after Sign in and on app start (`main.dart` reloads the user first). Guests are never asked.

---

## 4. Facts for activity diagrams

Suggested activity diagrams (pick 3-4): A1 Find a partner, A2 One tick of the session, A3 Create account and confirm email, A4 Leave the app during focus. Use swimlanes (e.g. Student | App | Firebase).

### A1 Find a partner (`findPartner`, `decide`)
- Start → Student selects length (+ optional "Working on") → taps "Light your lamp" → App opens Waiting → App listens to `matches/{me}` → App starts transaction on the waiting slot.
- Decision "slot?":
  - `[empty]` → write my entry → register onDisconnect remove → **wait** (loop: show clock; decision `[45 s passed]` → show "Still looking" with Keep waiting / Change session).
  - `[my own uid]` → abort (already waiting) → keep waiting.
  - `[other uid, joinedAt older than 120 s]` → overwrite with my entry → wait.
  - `[other uid, fresh]` → set slot null → create session + both matches in one update.
- Merge → match id received (event) → clear match → open Session → End.
- Interrupting edge from the waiting state: `[Cancel / Change session / back]` → remove slot if still mine → clear match → Home → End (flow final).
- Note the transaction may run several times (Firebase retries on conflict); the last run is the one committed.

### A2 One tick of the session (`_check`, every 1 s and on every database change)
- Start → `[leaving the screen already]` → stop.
- Compute elapsed from server time → phase.
- Decision `[phase = finished]` → save history completed (+ steady) → `[status active]` mark completed → open Summary → End.
- Else decision `[status ended or partner state ended]` → save history ended early → fade partner's lamp → show "partner left" dialog → End.
- Else: update "steady flame" counter if the partner started/stopped flickering → decision `[I am away]` → stop this tick.
- Else wanted = `studying` if focus, `break` if rest → decision `[wanted ≠ last written]` → write my state (+ haptic if it is a real change) → End of tick.

### A3 Create account and confirm email
- Start → fill form → validate (fork of checks or a decision `[all valid]`; else show field errors and loop back) → `[privacy box ticked]` else error → (if nobody signed in: sign in anonymously) → link credential → `[error]` show message, loop back → save nickname → open "Check your email" → send link → `[send failed]` show error.
- Loop: wait for the student → decision on the action: `[I've opened the link / app resumed]` reload → `[verified]` → "You're all set!" → Home → End; `[not verified]` → "Not confirmed yet" → loop. `[Send again and cooldown over]` → send → loop. `[Start again]` → confirm → password → delete data + account → Welcome → End.

### A4 Leave the app during focus
- Start (onHide) → decision `[phase focus and 3-2-1 over and not already away]` else End → write away + awaySince → (partner side, parallel lane: wait 10 s on server clock → `[still away]` flicker lamp).
- onShow → absence ≥ 10 s? → `[yes]` awayCount + 1, message "Your lamp flickered..." → write real state again → End. `[no]` → write real state again → End.

---

## 5. Facts for sequence diagrams

Participants to use: `:Student`, `:HomeScreen`, `:WaitingScreen`, `:SessionScreen`, `:SummaryScreen`, `:PairingService`, `:SessionService`, `:HistoryService`, `:ReportService`, `:AuthService`, `:FirebaseRTDB`, `:FirebaseAuth`, and a second `:PartnerApp` where needed. Services are files of top-level functions in the code; show them as lifelines named after the file (e.g. `pairing_service`) and explain that in the report.

### S1 Pairing (two students; the most important one)
1. Student A → HomeScreen: tap "Light your lamp"
2. HomeScreen → WaitingScreen (A): open(preset, intent)
3. WaitingScreen (A) → FirebaseRTDB: listen `matches/A`
4. WaitingScreen (A) → PairingService: `findPartner(preset, A)`
5. PairingService → FirebaseRTDB: `runTransaction(queue/{p}/waiting)`; returns null (empty)
6. PairingService → FirebaseRTDB: commit `{uid: A, joinedAt: server}`; then `onDisconnect().remove()`
7. *(later)* Student B → WaitingScreen (B) → FirebaseRTDB: listen `matches/B`
8. WaitingScreen (B) → PairingService → FirebaseRTDB: `runTransaction` returns `{uid: A, ...}` → `decide` = match → commit `null`
9. PairingService (B) → FirebaseRTDB: `update({sessions/{id}: {...}, matches/A: id, matches/B: id})` (one atomic write)
10. FirebaseRTDB → WaitingScreen (A): event `matches/A = id`; FirebaseRTDB → WaitingScreen (B): event `matches/B = id`
11. Each WaitingScreen → PairingService: `clearMatch` → FirebaseRTDB: cancel onDisconnect, remove `matches/{me}`
12. Each WaitingScreen → SessionScreen: open(sessionId, intent)

Fragments: `alt` on the transaction result (empty / mine / stale / other); `opt` "Cancel" while waiting (`cancelWaiting`).

### S2 Session start and synchronized timer
1. SessionScreen → SessionService: `markPresence` → FirebaseRTDB: `onDisconnect().set("ended")` on `states/{me}`
2. SessionScreen → lit_service: `markLit` → FirebaseRTDB: `onDisconnect().remove()` then set `lit/{me}`
3. SessionScreen → settings_service: `quickDefault` (read) → SessionService: `setQuickEnabled`
4. `opt [account with nickname]` SessionScreen → SessionService: `setMyName`
5. `opt [intent chosen]` SessionScreen → SessionService: `setMyIntent`
6. SessionScreen → HistoryService: `myStreak` (read my history) → SessionService: `setMyStreak`
7. SessionScreen → SessionService: `watchSession` (listen) and `serverOffset` (listen)
8. `loop [every 1 s]` SessionScreen → timer_logic: `currentPhase`, `remainingInPhase` (self/local calls, no network) → `opt [phase changed]` SessionService: `setMyState(studying | break)` → FirebaseRTDB → event to PartnerApp
9. On leaving: SessionScreen → lit_service: `clearLit`

### S3 End early and the partner is told
1. Student → SessionScreen: "End session" → dialog → "End session"
2. SessionScreen → HistoryService: `saveHistory(completed: false)` → FirebaseRTDB: set `users/A/history/{id}`
3. SessionScreen → SessionService: `endSession` → FirebaseRTDB: update `states/A = ended, status = ended, endedBy = A`
4. SessionScreen → SummaryScreen: open (ended early)
5. FirebaseRTDB → PartnerApp (SessionScreen B): session event
6. PartnerApp: `shouldSaveEndedEarly` true → HistoryService: `saveHistory(B, completed: false)` → dialog "A's lamp went out..."
Variant: disconnect instead of step 1-3: FirebaseRTDB runs the onDisconnect (`states/A = ended`) → same steps 5-6.

### S4 Report partner
1. Student → SessionScreen: "Report a problem" → sheet → reason → "Send report"
2. SessionScreen → ReportService: `submitReport(ReportModel)` → report_model: `validateReport`
3. `alt [invalid]` → error shown, stay in session; `[valid]` ReportService → FirebaseRTDB: `push` + set `reports/{newId}`
4. SessionScreen: same as S3 steps 2-3 → ReportSentScreen

### S5 Create account and confirm email
1. Student → CreateAccountScreen: fill form, "Create account"
2. CreateAccountScreen → validators: email, password, password again, nickname
3. `opt [nobody signed in]` AuthService → FirebaseAuth: `signInAnonymously`
4. CreateAccountScreen → AuthService: `createAccount` → FirebaseAuth: `linkWithCredential`, `updateDisplayName`, `getIdToken(true)`
5. CreateAccountScreen → VerifyEmailScreen: open(email, sendNow)
6. VerifyEmailScreen → AuthService: `sendVerification` → FirebaseAuth: `sendEmailVerification` → Email inbox
7. Student → Email inbox: opens the link → FirebaseAuth: marks verified
8. Student returns → VerifyEmailScreen (onResume) → AuthService: `reloadUser` → FirebaseAuth: `reload`
9. `alt [emailVerified]` → AccountCreatedScreen → Home; `[not yet]` → "Not confirmed yet"

### S6 Finish, check in and thank (optional)
1. SessionScreen (tick) → timer_logic: `currentPhase` = finished
2. SessionScreen → HistoryService: `saveHistory(completed: true, steady)`; `opt [status active]` SessionService: `markCompleted`
3. SessionScreen → SummaryScreen: open (completed)
4. Student → SummaryScreen: "Made progress" → SessionService: `setMyOutcome` → FirebaseRTDB: update `sessions/{id}/outcomes/{me}` and `users/{me}/history/{id}/outcome` together
5. Student → SummaryScreen: "Steady company" → SessionService: `sendKudos` → FirebaseRTDB → PartnerApp (SummaryScreen B) sees it live
6. `opt` "Share your night" → share_card: `renderShareCard` → OS share sheet

### S7 Invite a friend to study (Phase 11; a good second "important" sequence)
Lifelines: Student A, InviteWaitScreen (A), FriendsService, FirebaseRTDB, InviteBanner (B), Student B, SessionScreen (A and B).
1. Student A → StudentProfileScreen: "Invite to study", picks 15 / 3 → InviteWaitScreen opens
2. InviteWaitScreen → FriendsService: `sendInvite(me, name, B, preset)` → FirebaseRTDB: remove `matches/A`; `onDisconnect().remove()` on `invites/B/A`; set `invites/B/A = {name, focusMin, breakMin, cycles, at}` (rules: only if `friends/A/B` exists)
3. InviteWaitScreen → FirebaseRTDB: listen `matches/A` and `invites/B/A`; `loop` every 1 s: countdown
4. FirebaseRTDB → InviteBanner (B): `invites/B` changed → banner "A invites you to study"
5. `alt [B taps "Study together"]`:
   - InviteBanner → FriendsService: `acceptInvite(B, invite)` → FirebaseRTDB: **transaction** on `invites/B/A` (sets it to null; returns whether it was still there)
   - `alt [it was still there]` → FirebaseRTDB: one `update`: `sessions/{newId}` (members A, B; startedAt = server time) + `matches/A = newId` → InviteBanner → SessionScreen (B) opens
   - FirebaseRTDB → InviteWaitScreen (A): `matches/A = newId` → `clearInviteMatch` → SessionScreen (A) opens (then the normal S2 flow)
   - `[it was gone]` → B sees "This invite is no longer available."
6. `[B taps "Not now"]` → `declineInvite` removes `invites/B/A` → A sees it disappear, waits 3 s for a match, then "B can't study right now."
7. `[2 minutes pass, or A taps Cancel]` → InviteWaitScreen → FriendsService: `cancelInvite` = the same transaction on `invites/B/A`. Whoever runs second finds it gone, so an invite is never both cancelled and accepted.

### S8 Smart matching with widening (Phase 11.2)
1. Student → Home: "Working on: Code", 15 / 3, "Light your lamp" → WaitingScreen
2. WaitingScreen → PairingService: `findPartner(preset, me, queueId: "15-3_code")` → same transaction as S1 on `queue/15-3_code/waiting`
3. `alt [someone doing Code was waiting]` → matched at once (S1 steps)
4. `[nobody within 30 s]` (`shouldWiden`) → WaitingScreen → PairingService: `leaveQueue` = transaction that removes my slot only if it is still mine
   - `opt [my slot was already gone]` → wait 3 s (someone matched me a moment ago; the match pointer is on its way)
   - → `findPartner(preset, me)` on the normal `queue/15-3/waiting` → S1 continues

---

## 6. Facts for the class diagram

### 6A. Database design (Firebase Realtime Database) — the lecturer's "class diagram for NoSQL"

The database is a JSON tree, not tables. Each node below can be drawn as a class (stereotype «node» or «collection»), its children as attributes, with keys shown as `{uid}` / `{sessionId}`. Constraints come from `database.rules.json`.

| Node (path) | Attributes (type) | Constraints in the rules | Written by | Read by |
|---|---|---|---|---|
| `users/{uid}` | (container) | read/write only by that uid | owner | owner |
| `users/{uid}/history/{sessionId}` | startedAt (number, ms), focusMin (int), breakMin (int), cycles (int), completed (bool), intent? (string), outcome? (string), steady? (bool) | under owner-only `users/{uid}` | owner (`saveHistory`, `setMyOutcome`) | owner |
| `users/{uid}/settings/quickDefault` | bool | owner only | owner | owner |
| `queue/{presetId}/waiting` | uid (string), joinedAt (number) | signed-in read/write; new value must have both, `uid` must equal the writer's uid; no other children; may be deleted | waiting student / matcher (sets null) | any signed-in user |
| `matches/{uid}` | sessionId (string) | write: any signed-in user; read: only that uid | the matcher (for both) | that user |
| `sessions/{sessionId}` | members/{uid}: true; focusMin, breakMin, cycles (numbers); startedAt (number, server time); status: "active" \| "ended" \| "completed"; endedBy: uid; states/{uid}: "studying" \| "break" \| "away" \| "ended" | read only by members; create only (when it does not exist yet) by a writer who is a member; must have members, focusMin, breakMin, cycles, startedAt, status, states | matcher creates; members update | members |
| per-member maps inside a session | streaks/{uid}: int 0-3650; names/{uid}: string 2-20 (account users only, token has an email); quickEnabled/{uid}: bool; quick/{uid}: {code (fixed list), ts (number)}; intents/{uid}: fixed list, write once; outcomes/{uid}: fixed list, write once; kudos/{uid}: fixed list, write once; awaySince/{uid}: number ≤ now; awayCount/{uid}: int 0-1000 | each written only by that uid **and** that uid must be a member | that member | both members |
| `reports/{reportId}` | sessionId, reporterUid, reportedUid, reason (non-empty string), createdAt (number) | create only (never overwrite), `reporterUid` = writer; nothing else allowed; **nobody can read** | reporter | nobody (only the Firebase console) |
| `lit/{uid}` | server time (number ≤ now) | write only by that uid; read by any signed-in user | owner (`markLit` / `clearLit`) | everyone signed in (Home shows only the count) |
| `.info/serverTimeOffset` | number (ms) | Firebase built-in | Firebase | every client |
| `queue/{presetId}_{intent}/waiting` (Phase 11.2) | same as `queue/{presetId}/waiting` | same rule (any queue key) | same | same |
| `profiles/{uid}` (Phase 11) | name (string 2-20), code (6 chars), public (bool), since (number), streak (int 0-3650), rests (int 0-2), lastDay (date string or ""), day (date string), best, sessions, completed, focusMin, finishPct (0-100), badges (ints), last7 (7 ints) | owner writes, only with an email in the token; every field validated, no others; read by owner, friends, someone the owner sent a request to, or anyone if public | owner (`publishProfile`, `setPublic`) | see rule |
| `codes/{code}` | uid (string), name (string 2-20) | create only for myself, never take another's code; one code readable at a time, no listing | owner | any signed-in user (one at a time) |
| `directory/{uid}` | true | owner only, account only | owner (`setPublic`) | any signed-in user (Everyone list) |
| `online/{uid}` | server time (number ≤ now) | owner only; removed by onDisconnect | owner (`stayOnline`) | any signed-in user |
| `friendRequests/{toUid}/{fromUid}` | name (string 2-20), at (number ≤ now) | only the sender creates it (not to self, not to a friend, not twice); receiver or sender deletes | sender | receiver |
| `friends/{a}/{b}` | true | written only while a request between a and b exists (accept); either friend deletes | the one who accepts (both entries in one update) | owner of `{a}` |
| `invites/{toUid}/{fromUid}` | name, focusMin (1-120), breakMin (1-30), cycles (1-8), at | only the sender, only if they are friends; receiver or sender deletes | sender (`sendInvite`); removed by `acceptInvite` / `cancelInvite` transactions | receiver (all), sender (own) |

Also new: `users/{uid}/history/{sessionId}` has **partner?** (string, the other member's uid), used for the buddy streak.

**Relationships and multiplicities (database):**
- Firebase Auth user (uid) **1 — 0..\*** HistoryEntry (`users/{uid}/history`), keyed by sessionId.
- Firebase Auth user **1 — 0..1** Settings (`quickDefault`).
- Session **1 — 2** members (exactly two uids in `members`); a user **0..\*** sessions over time.
- Session **1 — 0..2** of each per-member entry (state, streak, name, quickEnabled, quick, intent, outcome, kudos, awaySince, awayCount). A clean way to draw this: an association class **SessionMember** (uid + those fields) between Session and User.
- Preset (by `presetId`) **1 — 0..1** waiting slot (one slot per preset).
- User **0..1** match pointer (`matches/{uid}` → sessionId, removed after use).
- Report **\* — 1** Session; Report **\* — 1** reporter (User) and **\* — 1** reported (User).
- User **0..1** lit entry.
- HistoryEntry (sessionId) refers to Session **\* — 1** (the same session appears in both members' histories).
- Phase 11: User **1 — 0..1** Profile; Profile **1 — 1** Code; User **0..1** directory entry and **0..1** online entry.
- User **\* — \*** User through **Friendship** (`friends/{a}/{b}` and `friends/{b}/{a}`, always both); draw it as a self-association on User, or an association class Friendship.
- FriendRequest: **\* — 1** sender (User) and **\* — 1** receiver (User); at most one per pair and direction.
- Invite: **\* — 1** sender, **\* — 1** receiver (both friends); **0..1** per pair; an accepted Invite leads to **1** Session.
- HistoryEntry **\* — 0..1** partner (User), by uid.

**Things that are NOT stored (derived on each phone; worth saying in the report):** the countdown and phase (from `startedAt`), the streak and rest nights (from history), badges, the night sky stars, Day/Week/Month statistics, the window weather and the breath step (from the session id and server time).

### 6B. App classes (Dart, `lib/models` and logic types)

| Class | Attributes | Operations | File |
|---|---|---|---|
| Preset | id: String; focusMin, breakMin, cycles: int | Preset(focus, break, cycles); «factory» custom(focus, break, cycles); label: String (getter) | models/preset.dart |
| SessionModel | members: List\<String\>; focusMin, breakMin, cycles: int; startedAt: DateTime?; status: String; endedBy: String?; states, intents, outcomes, kudos, names: Map\<String,String\>; streaks, awaySince, awayCount: Map\<String,int\>; quickEnabled: Map\<String,bool\>; quick: Map\<String,QuickMessage\> | «factory» fromMap(Map); partnerOf(myUid): String? | models/session_model.dart |
| HistoryEntry | sessionId: String; startedAt: DateTime; focusMin, breakMin, cycles: int; completed: bool; intent, outcome: String?; steady: bool | «factory» fromMap(sessionId, Map); presetId: String (getter) | models/history_entry.dart |
| ReportModel | sessionId, reporterUid, reportedUid, reason: String | — (validation is the function `validateReport`) | models/report_model.dart |
| QuickMessage | code: String; ts: int | — | models/quick_messages.dart |
| BadgeDef | id, title, hint: String | — | services/badge_logic.dart |
| Milestone | badge: BadgeDef; progress, goal: int | fraction: double (getter) | services/badge_logic.dart |
| StreakState | days: int; restsLeft: int | — | services/streak_logic.dart |
| GlowSpec | level: double; tint: GlowTint | — | services/glow_logic.dart |
| SkyStar | x, y: double; lit: bool; twin: bool | — | services/sky_logic.dart |
| BreathState | step: BreathStep; fullness: double; secondsLeft: int | — | services/breath_logic.dart |
| ShareCardData | minutes, streak: int; twin: bool; date: DateTime | — | widgets/share_card.dart |
| PublicProfile (Phase 11) | uid, name, code, lastDay, day: String; public: bool; sinceMs, streak, rests, best, sessions, completed, focusMin, finishPct, badges: int; last7: List\<int\> | «factory» fromMap(uid, Map); streakNow(today): int; last7Now(today): List\<int\> | models/public_profile.dart |
| FriendRequest | fromUid, name: String; at: int | — | services/friends_service.dart |
| Invite | fromUid, name: String; preset: Preset; at: int | — | services/friends_service.dart |
| Insight (Phase 11.3) | kind: InsightKind; text: String | — | services/insights_logic.dart |
| HistoryEntry (changed) | + partner: String? | — | models/history_entry.dart |

**Associations between app classes:**
- SessionModel **◆— 0..\*** QuickMessage (composition: built inside `fromMap`, one per member at most).
- Milestone **— 1** BadgeDef.
- HistoryEntry **..> Preset** (dependency: `presetId` uses `presetIdFor`).
- ReportModel **..> SessionModel** (sessionId, the two uids come from the session).
- Screens depend on services; services depend on models (draw as dependencies if you include them).

**Services (files of functions, not classes):** if you show them, use one class box per file with the stereotype «service» or «utility» and list the functions:
- `auth_service`: signInAnonymously, createAccount, sendVerification, reloadUser, signIn, signOut, sendReset, updateDisplayName, deleteMyData
- `pairing_service`: findPartner, watchMatch, cancelWaiting, clearMatch
- `session_service`: watchSession, serverOffset, markPresence, setMyStreak, setMyName, setMyState, markCompleted, endSession, setQuickEnabled, setMyIntent, setMyOutcome, setAway, setAwayCount, sendKudos, sendQuick
- `history_service`: watchHistory, myStreak, hasHistory, saveHistory
- `report_service`: submitReport
- `lit_service`: markLit, clearLit, watchLit
- `settings_service`: quickDefault, setQuickDefault
- `friends_service` (Phase 11): publishProfile, setPublic, watchProfile, watchProfiles, stayOnline, goOffline, watchOnline, lookupCode, watchFriendIds, watchDirectory, watchRequests, sendRequest, acceptRequest, declineRequest, removeFriend, watchInvites, sendInvite, watchMyInvite, cancelInvite, acceptInvite, declineInvite, clearInviteMatch, deleteSocialData
- `pairing_service` additions: newSessionData, leaveQueue; findPartner / cancelWaiting / clearMatch take an optional queueId
- pure logic added: `friends_logic` (makeFriendCode, normalizeFriendCode, publicStats, lastDays, streakAsOf, last7AsOf, presenceOf, compareStudents, inviteLive, buddyStreak, sessionsWith, togetherLabel), `pairing_logic` (queueIdFor, shouldWiden), `insights_logic` (focusInsights, hourLabel, lengthLabel)
- pure logic (no Firebase, unit tested): `pairing_logic.decide`, `timer_logic` (currentPhase, remainingInPhase, currentCycle, ignitionPhase), `flame_logic`, `streak_logic` (liveStreak, longestStreak, streakFromHistory, roomItems), `history_logic`, `badge_logic`, `breath_logic`, `weather_logic`, `lit_logic`, `glow_logic`, `sky_logic`, `quick_logic`, `validators`

A clear way to explain the architecture in the report: **three layers** — screens (UI) → services (Firebase access) → pure logic and models (no Firebase, unit tested).

---

## 7. Fixed value lists (enumerations)

| Name | Values | Where |
|---|---|---|
| Phase | focus, rest, finished | timer_logic.dart ("rest" because `break` is a Dart keyword) |
| PairingAction | wait, match, overwriteStale, alreadyWaiting | pairing_logic.dart |
| Session status | active, ended, completed | rules + session_service |
| Member state | studying, break, away, ended | rules + session_screen |
| Built-in presets | 25/5 x4 (id "25-5"), 50/10 x2 ("50-10"), 15/3 x4 ("15-3"); 1/1 x2 debug builds only | preset.dart |
| Custom preset id | "c{focus}-{break}-{cycles}", e.g. "c40-8-3" | preset.dart |
| Intent | revise, practice, write, read, code, other | session_extras.dart |
| Outcome | finished, progress, not_today | session_extras.dart |
| Kudos | steady, thanks, great | session_extras.dart |
| Quick message code | good_luck, nice_work, stay_focused, break_time, thanks | quick_messages.dart |
| Report reason | Inappropriate behaviour, Not studying, Spam, Other | report_model.dart |
| Badge id | first, streak3, ten, deep, hours5 | badge_logic.dart |
| RoomItem | tea (day 1), plant (3), shelf (7), brassLamp (14), city (30) | streak_logic.dart |
| StatsRange | day, week, month | history_logic.dart |
| Sky (window weather) | clear, rain, snow, meteors | weather_logic.dart |
| BreathStep | inhale (4 s), hold (4 s), exhale (6 s) | breath_logic.dart |
| LampHue | amber, rose, violet, sky | app_theme.dart |
| Presence (Phase 11) | studying, online, offline | friends_logic.dart |
| InsightKind (Phase 11.3) | time, length, day, trend, tip | insights_logic.dart |
| Friend code alphabet | A-Z and 2-9 without 0, 1, O, I, L; 6 characters | friends_logic.dart |
| GlowTint | warm, cool, flicker, none | glow_logic.dart |

Key numbers: same-work queue **30 s** before widening; invite lasts **2 min**; insights after **3** completed sessions; waiting slot stale after **120 s**; "Still looking" after **45 s**; away grace **10 s**; quick message cooldown **10 s**; verification email cooldown **60 s**; 3-2-1 lighting **3 s**; partner lamp fade **0.6 s**; lit entries ignored after **21 h**; rest night every **7** study days, at most **2**.

---

## 8. Screen map (navigation)

- App start → Intro (about 2 s) → one of: **Check your email** (account not confirmed) / **Main tabs** (confirmed account) / **Welcome** (guest or nobody).
- Welcome → "Continue as guest" → Main tabs; "I have an account" → Sign in.
- Sign in → Main tabs, or Check your email (unconfirmed); "Forgot password?" → Reset password; "New here? Create account" → Create account; "Continue as guest".
- Create account → Check your email → You're all set! → Main tabs.
- Main tabs = **Home | Journey | Friends | Profile** (glass tab bar); a friend's invite banner can appear on top of any tab.
  - Home → (Custom sheet) → Waiting → Session → Summary or the report-sent screen → Home / Waiting again.
  - Journey → "Light your lamp" (when empty) / Create account banner (guests).
  - Friends (accounts only; guests see "Create account") → Friends / Everyone segments → Student profile → Invite length sheet → Waiting for friend → Session; or Add friend / Remove friend.
  - Profile → Display name sheet, I already have an account, Settings.
  - Settings → Allow quick messages, Reduce motion, Your lamp (colour), Create account / Sign in / Display name / Email, Privacy & data (→ Delete my data), Sign out, About.
- Session → partner-left dialog → Waiting (same length) or Home.

---

## 9. Notation checklist before submitting

Use case diagram:
- One rectangle = system boundary named "Study Together"; actors outside it; secondary actors (Firebase, Partner) usually on the right.
- `<<include>>` arrow points **from** the base use case **to** the included one (always happens). `<<extend>>` arrow points **from** the extension **to** the base (optional), with the condition written on it.
- Generalisation arrow (hollow triangle) from Guest student / Account student to Student.
- Use case names are verb phrases ("Find a partner", not "Pairing").

Activity diagram:
- One start (filled circle), end (circle with a ring); decisions are diamonds with **guards in square brackets** on every outgoing edge; merges also diamonds; fork/join bars only for real parallel work (e.g. the partner's lane in A4).
- Swimlanes for Student / App / Firebase make the database steps clear.

Sequence diagram:
- Lifelines with `name:Type` or `:Type`; synchronous calls solid arrow with filled head, returns dashed; asynchronous events from Firebase (listeners) with open arrowheads.
- `alt` for if/else (with guards), `opt` for optional, `loop` for the 1 s timer; activation bars on the lifeline while a call runs.

Class diagram:
- Attributes `name: Type`, operations `name(params): ReturnType`; mark keys (`{uid}`, `{sessionId}`); multiplicities on **both** ends of every association.
- For the database design, explain in the report that Realtime Database is a JSON tree, so "classes" are nodes and associations are by stored ids (no foreign keys enforced, except what the rules check).
