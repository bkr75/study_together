# Use case specifications (DRAFT for Chapter 4.2)

**Status: draft written by the AI at the student's request, from the facts in `docs/uml_facts.md` section 3 (checked against the code).** The lecturer and the viva expect these in the student's own words. Read every line, change the wording to your own, and remove anything you cannot explain. Use-case IDs match the use case diagram (UC12, UC14, UC20, UC21, UC23, UC2 + UC3). The IR FR numbers are left for you to fill.

---

## UC12 Find a partner

| Field | Description |
|---|---|
| **Use case** | UC12 Find a partner |
| **IR FR** | |
| **Primary actor** | Student (guest or account) |
| **Secondary actors** | Firebase Realtime Database; the other waiting student |
| **Brief description** | The student asks to study with an anonymous partner. The system pairs them with another student who chose the same session length. |
| **Trigger** | The student taps "Light your lamp" on Home. |
| **Preconditions** | 1. The student is signed in. 2. A session length is selected (25/5 by default). 3. The phone is online. |
| **Includes / extends** | Includes UC9 Choose session length. Extended by UC13 Cancel waiting and UC11 Say what I am working on. |

**Main flow**

| Step | Actor | System |
|---|---|---|
| 1 | Chooses a length (optionally "Working on") and taps "Light your lamp". | |
| 2 | | Opens the Waiting screen and starts listening for a match first, so a very fast match is not missed. |
| 3 | | Runs a database transaction on the queue slot of that exact length. |
| 4 | | The slot is empty, so the system writes the student's uid and the time, sets "remove on disconnect", and shows "Looking for someone...". |
| 5 | | Later, another student with the same length runs the same transaction, finds this uid and takes the slot. |
| 6 | | That student's phone creates the session and both match pointers in one atomic update. |
| 7 | | The waiting student's phone receives the session id, shows "Someone sat down beside you.", clears its match pointer, and opens the Session screen. |

**Alternative flows**

| ID | Condition | What happens |
|---|---|---|
| A1 | The slot holds another uid older than 2 minutes | The entry is treated as abandoned and overwritten; the student waits. |
| A2 | The slot already holds the student's own uid (double tap) | The transaction aborts; nothing changes. |
| A3 | The slot holds another fresh uid | The student is the one who matches: steps 5-6 are done by this phone and the Session opens at once. |
| A4 | Two students tap at the same moment | The transaction lets only one take the slot; the other retries and sees the new value, so nobody is matched twice. |
| A5 | No match after 45 s | The text changes to "Still looking..." with "Keep waiting" and "Change session". |
| A6 | The student taps Cancel, Change session or the back button | The slot is removed only if it still holds the student's uid; the match pointer is cleared; Home opens. |

**Exceptions**

| ID | Condition | What happens |
|---|---|---|
| E1 | The app is closed while waiting | The server removes the slot (`onDisconnect`). |
| E2 | A database error | An error banner is shown on the Waiting screen. |

| Field | Description |
|---|---|
| **Postconditions** | Success: both students are members of one new session and both apps open it. Cancel: no queue slot of the student remains. |
| **Data written** | `queue/{presetId}/waiting`, `sessions/{id}`, `matches/{uidA}`, `matches/{uidB}` |

---

## UC14 Study in a synchronized session

| Field | Description |
|---|---|
| **Use case** | UC14 Study in a synchronized session |
| **IR FR** | |
| **Primary actor** | Student |
| **Secondary actors** | Partner; Firebase Realtime Database |
| **Brief description** | Both students study with the same timer and see each other's status (Studying, On Break, Away, Left). No chat. |
| **Trigger** | The Session screen opens after a match. |
| **Preconditions** | A session exists and both students are its members. |
| **Includes / extends** | Includes UC15 See partner status. Extended by UC16 (leave the app), UC18/UC19 (quick messages), UC20 (end early), UC21 (report). UC17 Breathe together appears during breaks. UC22 and UC23 can end it. |

**Main flow**

| Step | Actor | System |
|---|---|---|
| 1 | | Registers "set my state to ended" on disconnect, and marks the student's lamp as lit (removed on disconnect). |
| 2 | | Publishes the student's quick-message switch (off by default), the nickname (account users only), the optional "Working on", and the streak number. |
| 3 | | Listens to the session and reads the server clock offset once. |
| 4 | | Every second computes elapsed time = phone time + offset - start time, then the phase (focus or break) and the remaining time. The timer only refreshes the screen; it never writes the countdown. |
| 5 | Studies and watches the timer and the partner's lamp. | Shows the same countdown on both phones. |
| 6 | | When the phase changes, writes the student's state once ("studying" or "break") and gives a haptic. |
| 7 | | When all cycles are done, UC23 Finish the session runs. |

**Alternative flows:** the student leaves the app (UC16); sends a quick message (UC19); ends early (UC20); reports (UC21); the partner leaves (UC22).

| Field | Description |
|---|---|
| **Postconditions** | On leaving the screen the student's "lit" entry is removed. |
| **Data written** | `states/{me}`, `streaks/{me}`, `names/{me}`, `intents/{me}`, `quickEnabled/{me}`, `lit/{me}` |

---

## UC20 End session early (with UC22 Partner left)

| Field | Description |
|---|---|
| **Use case** | UC20 End session early |
| **IR FR** | |
| **Primary actor** | Student |
| **Secondary actors** | Partner; Firebase Realtime Database |
| **Brief description** | The student stops before the timer ends. The partner is told and can find a new partner. |
| **Trigger** | The student taps "End session". |
| **Preconditions** | The session is active. |
| **Includes / extends** | Extends UC14. Triggers UC22 on the partner's phone. |

**Main flow**

| Step | Actor | System |
|---|---|---|
| 1 | Taps "End session". | Shows the dialog "End session early?" with "Keep studying" and "End session". |
| 2 | Confirms "End session". | Saves the student's history entry as not completed. |
| 3 | | Sets the student's state to "ended", the session status to "ended", and records who ended it. |
| 4 | | Opens the Summary as "Session ended early". |

**Partner's side (UC22):** the partner's phone sees the status "ended" (or the student's state "ended"), saves the partner's own history as ended early, fades the student's lamp (0.6 s), then shows "...'s lamp went out. Yours is still lit." with "Light your lamp again" and "Back to home".

**Alternative flows:** the student taps "Keep studying" - nothing changes. The app crashes or loses connection - the server sets the state to "ended", which triggers the partner's side the same way.

**Business rule:** if the timer has already finished, "finished" wins over "partner left", because both phones finish at the same moment.

| Field | Description |
|---|---|
| **Postconditions** | The session is ended; both students have a history entry marked not completed. |
| **Data written** | `users/{uid}/history/{sessionId}`, `sessions/{id}/states`, `status`, `endedBy` |

---

## UC21 Report partner

| Field | Description |
|---|---|
| **Use case** | UC21 Report partner |
| **IR FR** | |
| **Primary actor** | Student |
| **Secondary actors** | Firebase Realtime Database |
| **Brief description** | The student reports the partner's behaviour with a reason from a fixed list. The session ends for the reporter. |
| **Trigger** | The student taps "Report a problem". |
| **Preconditions** | The session is active. |
| **Includes / extends** | Extends UC14. Includes "Choose a reason". Ends the session in the same way as UC20. |

**Main flow**

| Step | Actor | System |
|---|---|---|
| 1 | Taps "Report a problem". | Opens a sheet: "Reports are anonymous. The session ends for you right away." |
| 2 | Chooses one reason (Inappropriate behaviour, Not studying, Spam, Other) and taps "Send report". | |
| 3 | | Validates: the reason is in the list, both uids exist, and the reported uid is not the student's own. |
| 4 | | Writes the report: session id, reporter, reported, reason, time. |
| 5 | | Ends the session like UC20 (history marked not completed, status "ended"). |
| 6 | | Opens "Thanks for letting us know" with "Back to home". |

**Exception:** validation or the write fails - a message is shown and the student stays in the session.

| Field | Description |
|---|---|
| **Postconditions** | A report record exists; the session is ended. |
| **Security** | Reports can be created but are never readable by normal users (database rule `.read: false`). |
| **Data written** | `reports/{id}`, plus the same data as UC20 |

---

## UC23 Finish the session

| Field | Description |
|---|---|
| **Use case** | UC23 Finish the session |
| **IR FR** | |
| **Primary actor** | Student (the timer starts it, not a button) |
| **Secondary actors** | Partner; Firebase Realtime Database |
| **Brief description** | When all focus and break cycles have passed, the session finishes normally and a summary opens. |
| **Trigger** | The one-second check finds the phase is "finished" (elapsed >= (focus + break) x cycles). |
| **Preconditions** | The session is active. |
| **Includes / extends** | Part of UC14. Leads to UC24 Check in, UC25 Thank partner, UC26 Share your night, UC27 Light your lamp again. |

**Main flow**

| Step | Actor | System |
|---|---|---|
| 1 | | Saves the student's history entry as completed, with "steady" if nobody left the app during focus (twin star). |
| 2 | | If the status is still "active", sets it to "completed" (both phones may write the same value). |
| 3 | | Opens the Summary: minutes kept, streak, a new room item, and the twin star if steady. |

**Business rule:** the state is not set to "ended" here, so the partner never sees a normal finish as "left".

| Field | Description |
|---|---|
| **Postconditions** | The session is completed; the history entry and streak are saved. |
| **Data written** | `users/{uid}/history/{sessionId}`, `sessions/{id}/status` |

---

## UC2 + UC3 Create account and confirm email

| Field | Description |
|---|---|
| **Use case** | UC2 Create account (includes UC3 Confirm email) |
| **IR FR** | |
| **Primary actor** | Guest student |
| **Secondary actors** | Firebase Authentication; the student's email inbox |
| **Brief description** | A guest links an email and password to the same account, then confirms the email before the account can be used. History and streak are kept. |
| **Trigger** | The student taps "Create account" (Profile, Journey, or Summary). |
| **Preconditions** | The student is a guest (if nobody is signed in, a guest is created first). |
| **Includes / extends** | Includes UC3 Confirm email. UC3 is extended by "Send the email again" and "Start again (wrong email)". |

**Main flow**

| Step | Actor | System |
|---|---|---|
| 1 | Enters an optional nickname, email, password (twice), and ticks the privacy box. | |
| 2 | | Validates: email format, password of at least 8 characters, both passwords equal, nickname 2-20 characters if given. |
| 3 | | Links the email and password to the current user (same uid, so history stays). |
| 4 | | Saves the nickname and refreshes the sign-in token. |
| 5 | | Opens "Check your email" and sends the confirmation link. |
| 6 | Opens the link in the email. | Firebase marks the email as confirmed. |
| 7 | Returns to the app or taps "I've opened the link". | Reloads the user; the email is confirmed, so "You're all set!" and Home open. |

**Alternative flows**

| ID | Condition | What happens |
|---|---|---|
| A1 | Not confirmed yet | A message says so; the student can wait. |
| A2 | "Send the email again" | A new link is sent; a 60 s wait applies before the next one. |
| A3 | "Wrong email? Start again" | After a confirm dialog and the password, the unconfirmed account and its data are deleted and Welcome opens. |

**Exceptions:** email already used, weak password, no network - a readable message is shown.

| Field | Description |
|---|---|
| **Business rule** | An unconfirmed account always opens on "Check your email", after Sign in and when the app starts. Guests are never asked. |
| **Postconditions** | The account has a confirmed email and the same uid as the guest. |
| **Data written** | Firebase Authentication user (email, nickname); history and streak unchanged |
