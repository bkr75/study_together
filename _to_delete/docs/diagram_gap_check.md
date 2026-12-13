# Status of the student's diagrams (8 Dec 2026)

The student draws every diagram by hand; this file only records what was checked against the app and the code. Nothing here is a diagram.

## Final set (9 diagrams, all checked against the code on 8 Dec 2026)

| Diagram | Status |
|---|---|
| UC0 use case overview | Done. Has the 8 social use cases (Add friend by code, Answer friend request, Browse friends and Everyone, View a student's profile, Invite a friend to study, Study again, Set weekly pact, Join study hall), with `<<extend>>` conditions and the note that social features need an account with a nickname while the hall is open to guests |
| A1 Find a partner | Correct for the core algorithm. Optional: the queue key is `queue/{presetId}_{intent}` first and widens to `queue/{presetId}` after 30 s |
| A3 Create account | Correct |
| A5 Join a study hall (new) | Done. Matches `joinHall` / `decideHall` (three branches, stale seats, `refreshSeat`, reconnect, cancel) |
| S1 Pairing | Correct for the core algorithm (same optional note as A1) |
| S3 End early | Correct |
| S5 Create account | Correct |
| S7 Invite a friend to study (new) | Done. Matches `sendInvite`, `acceptInvite`, `cancelInvite`, `declineInvite` and the shared transaction on the invite node |
| Class diagram, 2 pages | Done. Page 1 core (with `hall` on Session, `partner` on HistoryEntry, 2..3 members, intent queue path); page 2 social (PublicProfile, Code, FriendRequest, Invite, Pact, Friend, Hall, HallSeat). Types fixed: `lastDay` and `day` are String, `badges` is int |

## What is still open

- The student should export every page as PNG and keep the `.drawio` files.
- Wireframes for the Phase 11-12 screens (Friends, Student profile, Invite wait, Study again, Weekly pact, Study hall) do not exist yet (report 4.4).
- Use case specifications exist for 6 use cases only; the new social ones have none (write the main ones from `docs/uml_facts.md` section 3).
- Optional, only if time is left: S9 Accept a friend request, and the small `queue/{presetId}_{intent}` note on A1 and S1.

## Checks that still apply to the final drawings

- Every sequence diagram names real functions (`findPartner`, `joinHall`, `acceptInvite`, ...). Names are in `docs/uml_facts.md` and `docs/code_excerpts.md`.
- Draw by hand and explain every diagram in the text (AI-generated diagrams get 0 marks).

## Corrections found after the 8 Dec code fixes and a second review (9 Dec 2026)

Checked against the code and the drawings (PNG exports in the FYP folder). The student redraws; nothing here is a diagram.

| Diagram | What is out of date or misplaced | Source |
|---|---|---|
| A1, S1 | Missing the step that removes the old `matches/{me}` **before** the screen listens to `matches/{me}` (`clearOldMatch`, added on 8 Dec) | `lib/screens/waiting_screen.dart` `_start`, `lib/services/pairing_service.dart` `clearOldMatch` |
| S3 | Add that, on B's phone, both buttons of the "partner left" dialog call `endSession()` (added on 8 Dec) | `lib/screens/session_screen.dart` `_closeSession` |
| A5 | "decideHall ignores seats older than 120 s" is drawn in the Firebase lane; `decideHall` runs on the phone inside the transaction. Keep only the transaction call in the Firebase lane (the same applies to `decide` in A1, which is already drawn in the app lane) | `lib/services/hall_logic.dart`, `lib/services/hall_service.dart` |
| A3, S5, S7 | No error found | |
