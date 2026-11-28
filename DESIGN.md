# DESIGN.md — Study Together visual & UX identity ("Two Lamps")

Read this BEFORE touching any screen. It overrides the Figma Design System colours/fonts from Phases 2-5 (the student approved the change on 26 Nov 2026). Do not drift back to generic Material defaults.

## 1. Idea
Two desk lamps on a shared library table at night. You never see the other student, only their light.
- Your lamp = you. Partner's lamp = partner. Glow = status.
- Studying = full glow. On break = ~35% glow, cooler tint. Ended/left = lamp goes out (600 ms fade).
- The same metaphor is used in copy, motion, Home hero and the end-of-session "night sky" memento.

## 2. Colour tokens (put them in `lib/theme/app_theme.dart`, no hard-coded colours anywhere else)
| Token | Hex | Use |
|---|---|---|
| ink | #1E2440 | Session-flow background; primary text and primary buttons on light screens |
| inkRaised | #2A3156 | Surfaces on dark screens |
| paper | #EEF0F6 | Background of the 3 tabs (cool mist; NOT cream) |
| surface | #FFFFFF | Cards/sheets on paper |
| lamp | #FFB23F | YOUR lamp, streak, highlights (light only: never a button fill on light screens) |
| seaglass | #8FD6C8 | PARTNER's lamp (second hue so the two people are distinguishable) |
| star | #F2EFE8 | Text/stars on dark screens |
| mutedOnDark | #A9AEC8 | Secondary text on ink |
| mutedOnLight | #5B6280 | Secondary text on paper/surface |
| success | #3FB68B | Fills/icons on dark only |
| successText | #1F7A5A | Success TEXT on light |
| alert | #E5484D | Fills/icons on dark only |
| alertText | #C62F34 | Alert TEXT and destructive buttons on light |

Contrast, computed with the WCAG formula (re-run if a colour changes): star/ink 13.2, amber/ink 8.5, seaglass/ink 9.1, muted/ink 6.9, ink/paper 13.3, mutedOnLight/paper 5.3, successText/paper 4.6, alertText/paper 4.8, white/alertText 5.4.
DO NOT use `success` or `alert` as text on light backgrounds (2.2 and 3.4: fail). DO NOT use `lamp` as text on light backgrounds.
The old coral #E8704F / cream #FFF6EC are retired (2.9:1 contrast, and a generic "AI default" palette).

## 3. Light vs dark
- Tabs (Home, Journey/History, Profile, Settings, auth screens): `paper` background, ink text.
- Session flow (Waiting, Session, Summary): full-screen `ink` background, no bottom nav (immersive).
- No user-facing dark-mode toggle (out of scope).

## 4. Type (bundle as assets like Nunito was; do NOT add google_fonts)
- Fraunces (display, timer, big numbers, screen titles). Use tabular figures for the countdown (`FontFeature.tabularFigures()`).
- DM Sans (body, buttons, labels).
- Scale: display 72/48/32 Fraunces; title 22 Fraunces; body 16 DM Sans; label 14 DM Sans medium; caption 12.
- Remove Nunito assets only after every screen has moved.

## 5. Shape, layout, icons
- Radii: hero 28, chips 12, stat tiles 8 (mixed on purpose, not one radius everywhere).
- At most ONE filled primary button per screen. Secondary = outlined/text.
- Home uses one full-bleed lamp hero, NOT a stack of identical cards.
- Touch targets >= 48x48 dp, 8 dp gap. Text >= 4.5:1.
- Icons: Phosphor duotone replaces Material icons. This is the ONLY allowed new dependency (MIT); say why in report_notes.md. Package: `phosphoricons_flutter` since Phase 9.1 (was `phosphor_flutter` 2.1.0, which does not compile on Flutter >= 3.44). Use icons only through `lib/theme/app_icons.dart`.
  Exception approved by the student (26 Nov 2026): `shared_preferences` (Flutter team, BSD) to store the local "Reduce motion" switch, because nothing already installed can persist local data.
- No progress ring. Time remaining = shrinking "pool of light" between the lamps, plus a thin linear progress line for accessibility.

## 6. Screens
Home (paper): greeting + streak as small lamp icon; lamp hero with CTA "Light your lamp" (the single filled button); preset chips [25/5][50/10][15/3][+ Custom]; intent chips "What are you working on?" (Revise / Practice / Write / Read / Code / Other, optional, stored locally until the session opens); "Together: X min with N partners"; ONE last-session row linking to Journey. Remove the 3-up preset cards and the recent-sessions list. No 7-day strip on Home (Journey shows the week; removed in step 9.0).
Home fits ONE screen without scrolling at 360 x 640 dp, text scale 1.0 (step 9.0). Order: greeting + streak, lamp hero, "Session length" chips in ONE horizontally scrollable row (Custom last), a reserved 48 dp row for the intent chips, the last-session row. The hero's height is flexible (min 112 dp): it takes the space left and its content scales down to fit. At larger text the page scrolls instead. The CTA is pinned above the floating nav, with a 24 dp paper gradient fade above it so scrolled content is never cut mid-line.
Waiting (ink): your lamp lit, partner lamp unlit, "Looking for someone to study beside you...". After 45 s: "Still looking... Students are usually around in the evening." [Keep waiting] [Change session].
Session (ink): phase label + time (Fraunces 72), two lamps with nickname/"Anonymous student" and intent label, pool of light, quick-message chips (existing opt-in rules unchanged), "End session" and "Report a problem" as low-emphasis text buttons.
Summary (ink): "You and <partner> kept your lamps lit for 50 min." -> check-in (Finished / Made progress / Not today) -> kudos to send (fixed list) -> a new star flies into your night sky.
Journey (paper): week chart, stat tiles, grouped list.
Profile (paper): lamp avatar generated from the uid hash (no photos), nickname, NIGHT SKY constellation (one star per session, line between stars of sessions done together; deterministic position from a hash of the session id), 3 stat tiles (total focus, together minutes, best streak), badges, Display name, Settings (gear). Settings stays as built (no theme toggle).

## 7. Motion (one AnimationController; wrap painters in RepaintBoundary; pause when app is backgrounded)
1. Breathing glow: lamp radial gradient radius/opacity follow a sine wave, ~10 s cycle. Break = lower amplitude + cooler tint.
2. Ignition: during the first 3 s of elapsed session time show 3-2-1; both lamps ignite on the same frame. It is derived from `elapsed` (pure function `ignitionPhase(Duration elapsed)` in timer_logic.dart); it must NOT change `currentPhase` / `remainingInPhase`. If the screen opens after 3 s, skip it.
3. Star birth on Summary: the pool of light contracts into a star that floats up to the night sky.
Durations 150-400 ms for UI, ease-out. Respect `MediaQuery.disableAnimations` and a Settings "Reduce motion" switch (local): glow static, no star flight.
No BackdropFilter blur. No confetti. No sounds.

## 8. Copy (warm, quiet, short; no exclamation spam, no productivity-bro language)
| Old | New |
|---|---|
| Find a partner | Light your lamp |
| Waiting for partner... | Looking for someone to study beside you... |
| Your partner left | <name>'s lamp went out. Yours is still lit. |
| Session complete! | You kept your lamp lit for 50 min. |
| Report partner | Report a problem |
Partner shown as nickname or "Anonymous student". Intent/outcome/kudos are fixed IDs rendered from a local string table, never free text.

## 9. Data-model delta (approved 26 Nov 2026; update CLAUDE.md section 5 and database.rules.json)
Under `sessions/{id}`, same per-uid pattern as `states`, `quickEnabled`, `quick`:
```
intents/{uid}:  revise | practice | write | read | code | other     // owner writes once
outcomes/{uid}: finished | progress | not_today                     // owner writes once, at the end
kudos/{uid}:    steady | thanks | great                             // kudos I send; owner writes once; session members read
```
Rules: writable only by that uid AND a session member, `.validate` against the fixed list, write-once (`!data.exists()`). No new top-level nodes. Pairing, queue, timer logic and history/streak logic are untouched. History entries (`users/{uid}/history/{sid}`, owner-only already) may carry optional `intent` and `outcome`.
Give the student the exact rules diff to paste in the console AND a Rules Playground test list (guest/non-member denied; member allowed; invalid value denied; second write denied). If the Playground is flaky, verify by two-device test.

## 10. Never do
Free text anywhere in a session. New top-level RTDB nodes. Changes to pairing/queue/timer logic. Sounds, push, leaderboards, Rive, confetti, google_fonts, flutter_animate. Cream/coral. Two filled buttons on one screen. A uniform card stack as the main layout. Generic "Session complete!" copy.

## 11. Layout language (added 26 Nov 2026 after benchmarking Flow, Forest, Freedom, FocusPomo)
Inspiration only: copy general UI patterns, NEVER another app's logo, icons, illustrations, names or copy. The signature stays Two Lamps (sections 1-8); this section sets the calm, airy structure around it.
1. Airy and quiet: 24 px side padding, generous vertical space, fewer boxes. Prefer sections and grouped lists over a stack of separate cards. Only ONE strong accent colour per screen.
2. Bottom navigation = a floating pill (inset from the screen edges, soft shadow, rounded), 3 icons: Home, Journey, Profile. The active tab has a soft filled pill behind its icon. Icons only, but each has a Semantics label and tooltip (accessibility).
3. Timer numerals: very large, light weight (Fraunces Light 300, tabular figures; bundle the static Light TTF as an asset). Under the timer, one small dot per cycle (filled = done, lamp-coloured pulsing = current, faint = upcoming), derived from the existing `cycles` and `currentPhase`.
4. Duration choices are pills (selected = filled ink on light screens), not cards, in ONE row that scrolls sideways (never wraps to a second line). "+ Custom" is the last pill, with a pencil icon.
5. Settings and Privacy: grouped lists on `surfaceMuted` (#F3F4F8, radius 20, hairline dividers, 56 dp rows). Group titles: Session, General, Account and privacy, About. Toggles use the lamp/ink style, not default Material.
6. Journey = a Statistics page: big number + unit ("12 sessions", "6 h 40 m focused"), a segmented control D / W / M, a week bar chart with day initials (M T W T F S S) under the bars, and a centred empty state with hairlines on both sides ("No sessions yet"). Month and day views are computed locally from history by pure functions with tests.
7. When intents exist (Phase 9): "Focus by subject" = horizontal bars with percentage and minutes per intent, computed locally from history.
8. Welcome: one calm screen. Three benefit rows (icon, short title, one line): "Study next to someone", "No chat, no camera, no pressure", "Your progress is saved". Then "Continue as guest" (the only filled button) and "I have an account". Add "Free. No ads." Do not add onboarding slides or questions.
9. Night sky (Profile/Summary): completed session = lit star, ended-early session = dim star (like a pile of finished vs abandoned items). A big number sits above it: "Lamps lit".
10. Profile has NO ads, upsells or "Pro" banners. Identity -> stats (total focus, together minutes, best streak) -> night sky -> badges -> Settings (gear).
11. Optional (only if time remains after Phase 10): a one-line private note after a session, stored only in the user's own history (never shown to the partner), shown under the session in Journey. This is not chat.

## 12. Room light (approved by the student, 26 Nov 2026)
The Two Lamps idea stays; this section makes the LIGHT the interface. Where it conflicts with 6 or 11.8, this section wins.
1. **The lamp is a real object** (`LampPainter`, same 100 x 115 grid): weighted base whose top catches the light, a stem, a curved metal dome shade with a sheen, a rim that glows from inside when lit, a pull chain with a bead, and when lit a halo, a soft-edged cone (`MaskFilter.blur`, not BackdropFilter) and a pool of light on the desk.
2. **The desk scene** (`DeskScene` in `lib/widgets/desk_scene.dart`): a night room seen from the side. My lamp in front (amber), my partner's further back and smaller (seaglass). Each lit lamp washes the wall with its colour, the desk edge catches my light, and the stars fade as the room fills with light. A lit room = someone is studying.
3. **Switch-on moment** (the commit of "I will study now"): the chain is pulled down and springs back, the filament flickers once, the lamp warms up to full (650 ms total, ease-out). One light haptic on the tap. Tapping again skips to the end; with motion off the lamp is simply on. Pure functions `switchPull(t)` and `switchLevel(t)` (tests R1-R3).
4. **Welcome** is now ink and immersive: the desk scene with another student's lamp already glowing (breathing) and mine out. Title "Study beside someone." "Continue as guest" pulls my chain. The benefit rows of 11.8 are replaced by two lines of copy. "I have an account" stays as the outlined button.
5. **Home hero** = the desk scene with my lamp out and a faint hint of a partner lamp. "Light your lamp" runs the switch-on moment, then opens Waiting (where my lamp is lit). The lamp is off again on return. Nothing on Home loops.
6. **Haptics map** (`lib/theme/app_haptics.dart`): the only place a haptic strength is chosen. select = duration pill; switchOn = chain click; phaseChange = focus/break/finish; partnerJoined = a partner sat down. Never `heavyImpact`, never per frame.
7. **Waiting** = the desk with my lamp lit (breathing) and an empty seat. When a match arrives, the seat's lamp comes on dimly ("break" look: seated, not studying yet), the copy says "Someone sat down beside you.", one `partnerJoined` haptic, and the session opens 600 ms later (at once with motion off).
8. **Session** = the desk (about 30% of the screen height, 170-260 px) under the timer and cycle dots. Both lamps follow their status (studying / break / out). The pool of light lies on the desk between the lamps and shrinks with the time left in the phase. The 3-2-1 number sits between the dark lamps; both ignite on the same frame, with one `phaseChange` haptic. Names and status chips sit centred under each lamp (`DeskLabels`). The progress line, quick messages and the two text buttons are unchanged.
9. **Summary** = the same desk: completed = both lamps still lit; ended early = mine lit, the partner's out. It replaces the big round icon.
10. Removed as no longer used: `LampSide`, `PoolOfLight` (the pool now lives in `DeskScene`).

## 13. Home is the room (approved by the student, 26 Nov 2026)
Overrides section 3 for Home only (Journey and Profile stay paper for now) and the Home layout in 6 and 11.
1. **Ink, edge to edge.** Home uses the ink theme with a light status bar. The desk scene fills the full width (no card, no radius) between the greeting and the controls. The greeting and the streak chip sit on the wall.
2. **Controls on the desk.** Below the room, the desk surface (`inkRaised`) continues under the session-length pills, the reserved intent row, the last-session line and the CTA, so the controls sit on the desk in front of the lamps. Pills on the desk: selected = lamp fill with ink text (8.5:1), others outlined (`mutedOnDark`) with star text. The last session is one quiet line (`LastSessionLine`): icon whose shape AND colour differ (done/cancel), "25 / 5 session", "Today · 10:42 · Completed", chevron; tapping it opens Journey (FR4).
3. **Pull the chain.** My unlit lamp is interactive: drag down on it and the chain follows the finger (`DeskSceneState.dragTravel` 56 px); letting go past 60% lights the lamp (same switch-on moment and haptic as the button), less than that springs the chain back. A small "pull" label sits next to the bead. One-tap alternatives (WCAG 2.5.7 Dragging Movements): tapping the lamp, and the "Light your lamp" button, which stays the one filled button. For screen readers the lamp is a button ("Your lamp, out", hint "Lights your lamp"). A pull and a tap can never open two waiting screens (`_lighting` guard).
4. **Window on the wall.** The stars and a crescent moon are only seen through a window (top right, above the lamp shades, `DeskGeometry.window`); they fade as the room fills with light. No window when the wall is too short (e.g. Home on a 360 x 640 phone). New token `AppColors.night` (#151A30) for the sky in the window.
5. **Nav on Home.** The floating pill switches to its night look on Home: ink pill, star/muted icons, desk-coloured fade. Paper look on the other tabs.
6. Requirements kept: FR4 (presets + Custom, history access), streak on Home (small, secondary as in IR 2.2.7), IR 2.4.9 accessibility (labels on every control, colour never the only signal, contrast), Home still fits 360 x 640 at text x1.0 with no scrolling (test H1).

## 14. Night pages: Journey and Profile (approved by the student, 26 Nov 2026)
All three tabs are now night pages; sections 3 and 11 are overridden for Journey and Profile. Pushed screens (Settings, Privacy, sign in, create account) stay paper for now.
1. Journey and Profile use the ink theme with a light status bar (the Theme sits above the page, so sheets, dialogs and snackbars opened from them are ink too).
2. Shared widgets follow the theme instead of fixed paper colours: `GroupedList` (inkRaised + lineOnDark on ink), `SettingsRow` chevron, `HistoryRow` (success / successText by theme, muted by theme), `BarChart` (today = lamp on ink, ink on paper), `Avatar` outline. They still look exactly as before on paper (Settings).
3. Journey's D / W / M control: selected = lamp fill with ink text (8.5:1), others star text, mutedOnDark border.
4. **Night sky on Profile** (the constellation of section 6 and 11.9, now built): "N lamps lit" as a big number, then a window onto the sky with one star per session in the user's own history: completed = bright star with a soft amber glow, ended early = small dim star (size AND brightness differ, not colour alone). Positions come from `starSpot(sessionId)` (FNV-1a hash, the same on every phone); at most 120 stars, newest kept. One sentence for screen readers. Order on Profile: identity -> stats -> night sky -> badges -> settings rows (11.10).
5. Badges on ink: earned = lamp tint, duotone icon lit in amber, text in the text colour; locked = card, muted text, lock icon.
6. Nav pill: night look on every tab (ink pill on the desk colour on Home; raised-ink pill on the ink page of Journey and Profile).

## 15. The whole app is night (approved by the student, 26 Nov 2026)
Section 3 ("Light vs dark") is replaced: every screen uses the ink theme. `main.dart` sets `theme: inkTheme()`, so Settings, Privacy, Sign in, Create account, Reset password, Account created and the custom-length sheet are ink too.
1. Paper-only colours in those screens now follow the theme (`mutedOf(context)`, `colorScheme.onSurface`), or use the dark-only tokens: `success` for ticks, lamp fill + ink tick for the agreement checkbox (on) / mutedOnDark outline (off).
2. New token `alertOnDark` (#FF8A8F): destructive TEXT on ink or inkRaised (5.5:1 on inkRaised). `alert` and `alertText` fail as text on ink (about 3:1). The filled danger button is unchanged (white on alertText, 5.4:1).
3. `appTheme()` (paper) is kept only because older widget tests build with it; no screen uses it. `PaperFade` was removed (unused).
4. Contrast tests C17-C20 cover the new pairs.

## 16. Intent, check-in, thank-you and star birth (approved by the student, 26 Nov 2026)
Builds the loop already approved in sections 6, 7.3 and 9 (CLAUDE.md section 5 data model). No free text anywhere: only fixed ids, drawn from `lib/models/session_extras.dart`.
1. **Home, "Working on"** (in the 48 px row reserved since step 9.0): Revise / Practice / Write / Read / Code / Other, optional, single choice, tap again to clear. 36 px chips with a 48 px touch target. Kept on the phone until the session opens, then written once to `sessions/{id}/intents/{uid}` and saved in my history entry.
2. **Session:** each lamp's label shows the intent on a caption line under the name (the line is always reserved, so both status chips stay level).
3. **Summary, "How did it go?"** (Finished it / Made progress / Not today): choosing is the commit of the session's end. One `success` haptic, the pool of light on the desk shrinks while a star rises from it on a curve into the window (`starPath`, 1.2 s ease-in-out), and stays there; ended early = a small dim star. Saved once to `sessions/{id}/outcomes/{uid}` and `users/{uid}/history/{id}/outcome` in one multi-path `update()`. With motion off the star is simply in the window. If saving fails, the choice is undone and a snackbar says so.
4. **Summary, "Thank <name>"** (Steady company / Thanks for studying with me / Great focus): sent once to `sessions/{id}/kudos/{uid}`, `sent` haptic. The partner's thank-you appears live in a seaglass-bordered card ("<name> sent you"), announced to screen readers.
5. **Rules:** `intents`, `outcomes`, `kudos` under `sessions/{id}`: written only by that uid, only once (`!data.exists()`), only a fixed id (`.matches(...)`), only by a member. Must be deployed (`firebase deploy --only database`, or paste `database.rules.json` in the console); until then these writes are refused and the app says so.

## 17. Shared flame (approved by the student, 27 Nov 2026)
The partner's presence becomes a shared commitment (Köhler effect: effort rises when one's part is indispensable and visible; Forest/Flora: a visible loss keeps the phone down).
1. **Leaving counts only during focus, after the 3-2-1** (`shouldMarkAway`). On `AppLifecycleListener.onHide` the app writes, in one update, `states/{uid} = "away"` and `awaySince/{uid} = server time`.
2. **10-second grace** (`awayGrace`): the partner's phone shows "away" only once 10 s have passed on the server clock (`shownState`, `isFlickering`), so a quick reply to a message is never seen.
3. **On the partner's phone** the lamp turns dim and grey-tinted and flickers unevenly (`GlowTint.flicker`, `flickerAt`); its chip says "Away from the app"; the screen reader hears "partner away from the app". With motion off it is simply dim. The partner never sees which app was opened.
4. **Coming back** (`onShow`): my lamp is studying again at once. An absence longer than the grace counts: `awayCount/{uid}` goes up and a snackbar says "Your lamp flickered while you were away. Welcome back."
5. **"Steady flame · N min"** under the cycle dots during focus: minutes since either lamp last flickered (or since the lamps were lit). UI only.
6. **Twin star:** a completed session where neither member's `awayCount` is above 0 (`steadyFlame`) gives a twin star on Summary (two stars rising together, joined by a thread of light) and in the Profile night sky; `users/{uid}/history/{id}/steady = true`.
7. **Rules:** `states` also accepts "away"; `awaySince/{uid}` (number, not in the future) and `awayCount/{uid}` (integer 0-1000) are written only by that member. Privacy & data tells the user about the flicker.

## 18. Live streak: the room grows (approved by the student, 27 Nov 2026)
The streak is no longer only a number.
1. **Rest nights** (`liveStreak`): every 7 study days in a row earn one rest night (at most 2 held). A missed day spends one instead of breaking the streak; with none left the streak breaks and the rest nights go too. No session yet today is not "missed". `streakFromHistory` now uses it, so Home, Summary and the partner see the same number.
2. **Things in my room** (`roomItems`): day 1 a cup of tea with steam; day 3 a small plant; day 7 the plant has grown and a shelf of books is on the wall; day 14 my lamp's base and stem turn to brass; day 30 city lights appear in the window. The partner's tea, plant and brass lamp show on their side (from their shared streak number). Drawn by `RoomPainter` and `LampPainter`; sized to each lamp, skipped where there is no room.
3. **Summary:** the streak chip, then "New on your desk: a small plant." on the day's first completed session that reaches a new item, "You have 1 rest night: one missed day will not break your streak.", and "Next on your desk: a shelf of books in 2 days."
4. No new data: computed on the phone from the user's own history.

## 19. One room, calm session, glass, lamp colours (approved by the student, 28 Nov 2026)
Overrides the "No BackdropFilter blur" line of section 7 for the nav pill only.
1. **One continuous room:** Welcome, Home, Waiting, Session and Summary give their desk scene the same `Hero` tag (`roomHeroTag`), so moving between them carries the room (it moves and resizes) instead of cutting to a new picture. `HeroMode` is off when motion is reduced: the screens simply change.
2. **Calm session:** during focus (after the 3-2-1) the quick messages and the End / Report buttons fade out 5 s (`calmAfter`) after the last touch, leaving the room and the time. A touch anywhere brings them back (the first touch only wakes them; it never presses a hidden button). Never hidden on a break, in the 3-2-1, or when a screen reader is on (`controlsShown`). The progress line (screen-reader text) always stays.
3. **Glass nav pill:** a `BackdropFilter` blur (sigma 18) behind a 60% tinted pill with a faint lighter top edge; the page fade behind it now stops at 70% (`glassFade`) so the glass has something to blur. The only blur in the app, kept small for slower phones.
4. **Lamp colours:** Settings, General, "Your lamp": Amber (default), Rose, Violet, Sky (`LampHue`, `lampHues`). `AppColors.lamp` and `lampSoft` now follow the choice, so my lamp, the room's light, the filled buttons, selected pills and chips all change together; MyApp rebuilds every widget on a change without losing the open screen. Stored on the phone only (`services/lamp_color.dart`, shared_preferences, loaded before the first frame). Every hue keeps ink text >= 7:1 and works as text on ink (tests C21-C22); none is close to the partner's seaglass. The swatches are radio buttons with labels, and the chosen one has a ring and a tick.

## 20. Glass nav in the iPhone style, Journey progress (approved by the student, 28 Nov 2026)
1. **Glass nav pill:** the same frosted pill (section 19), now with: a blur that is also 1.5x more saturated, a light rim that is brightest at the top-left and bottom-right, a soft shadow outside the glass, and a light "lens" (the lamp tint) that glides to the chosen tab (320 ms). While pressed the lens swells to 112%. A finger dragged across the pill scrubs the tabs: the lens follows at once and the tab changes as it enters the next cell, with one selection tick per change (`AppHaptics.select`). Tapping a tab, dragging and screen-reader activation all end in `onSelect`. Motion off: no glide, no swell.
2. **Tab fade:** changing tab fades the page in from 40% to 100% in 180 ms (`MainTabs._fade`); the pages stay alive, only opacity moves. Off with reduced motion.
3. **Journey progress card:** above the Day / Week / Month switch: the live streak (with rest nights left) and the next locked badge with a progress bar (`nextMilestone`). Personal only: no friends, no ranking (IR 1.5.4, CLAUDE.md out-of-scope list). The big numbers also show "N% finished" (`finishedPercent`) once the range has sessions.

## 21. Liquid glass tab bar (approved by the student, 28 Nov 2026)
Replaces the frosted pill of sections 19.3 and 20.1. The student asked for the real iPhone (iOS 26) glass, which a blur alone cannot give.
1. **Package:** `liquid_glass_renderer` (pinned `0.2.0-dev.4`) draws the bar as real glass with a GPU fragment shader: it bends (refracts) and lights what is behind it, with a bright rim. Springs come from `motor` (pinned `1.1.0`, already used inside the package). Impeller only: on the web build `fake: kIsWeb` swaps in the package's lightweight look-alike.
2. **Look on the night pages:** a pane slightly lighter than the page (star 9% over the page's ink at 35%), saturation 1.05 (more turned the ink into blue plastic on the emulator), light 1.1 from the top-left, and a soft night shadow below the bar. Icons with small 11 px labels underneath, like the iPhone tab bar; label text scale capped at 1.3 so it stays inside the 60 dp bar.
3. **Lens:** at rest the chosen tab has the soft lamp tint. While a finger is down, or while the selection travels, the tint turns into a clear glass lens (refraction 1.15, a little colour fringe) that swells 14 dp on each side, magnifies the icon under it, squashes with speed (jelly) and settles with a bouncy spring. A touch glow in the lamp colour follows the finger.
4. **Interaction:** tap a tab; or drag along the bar: the lens follows the finger with rubber-band resistance at the ends, a selection tick plays each time it enters a new tab, and on release it settles on the nearest tab (a quick flick nudges it one further). Reduced motion: no springs, no jelly.

## 22. App icon, launch screen and opening moment (approved by the student, 28 Nov 2026)
1. **One mark everywhere:** `LampPairPainter` (lib/widgets/brand.dart) draws the two lamps side by side: mine (lamp colour) left, the partner's (seaglass) right, their pools of light meeting on a shared desk. `tool/render_brand_test.dart` renders the icon and launch images from it, so they match the app exactly.
2. **App icon:** both lamps lit on a night gradient (iOS, older Android); Android adaptive icon = the lamps on plain ink, kept inside the round mask's safe circle. Generated by `flutter_launcher_icons` (build-time only). App name on Android: "Study Together".
3. **Launch screen:** ink with the two lamps, the partner's lit and mine out (someone is already studying; join them). `flutter_native_splash` (build-time only) for Android < 12, Android 12+ (inside the system circle) and iOS; the web build keeps its own page. The lamps are `launchLampsSize` (178 dp) wide on every platform.
4. **Opening moment (`IntroScreen`):** the first Flutter frame draws the same picture in the same place (shifted by half the Android navigation bar so it does not jump), then my chain is pulled, my lamp lights, and "Study Together / Study alone, together." rise in. 2.2 s in all, then a 450 ms fade into Welcome or Home. A tap skips it. Reduced motion: both lamps lit at once, moves on after 0.9 s. The system bars match the app everywhere (`inkSystemBars` in app_theme.dart): light icons, a clear status bar and an ink Android navigation bar, like the launch screen, so there is no black strip at the bottom. On Home the desk reaches the bottom edge, so there the navigation bar is inkRaised, the desk's colour.

## 23. Breathe together (approved by the student, 28 Nov 2026)
During every break, under the timer: two soft lights, my lamp's colour and my partner's seaglass, guide one breath every 14 s (in 4, hold 4, out 6). Breathing in, the lights grow and drift together until they overlap; breathing out, they part. The word and a countdown sit under them ("Breathe in  3"), with "Breathe together · in step with your partner". Both phones compute the breath from the time since the break started on the shared server clock (`breathAt`, `timeIntoBreak`), so partners are always on the same breath; nothing is written. Motion off: the lights move in one-second steps with the session screen; screen readers hear one calm description instead of a cue every few seconds. No sound, no haptics (it must not pull attention back to the phone).

## 24. Same window, same weather (approved by the student, 28 Nov 2026)
In a session the room's window shows weather that both partners share: a clear night, soft rain, falling snow or a meteor shower, picked from the session id (`skyFor`, FNV-1a hash, written so the web and Android compute the same number). Rain and snow are 16 drops or flakes behind a thin cloud veil; shooting stars cross the window in 1.2 s, every 9 s in a meteor shower and every 40 s on a clear night. Every position is computed from the shared server time (`particleAt`, `shootingStar`), so a shooting star crosses both partners' windows in the same second, without anything being sent. A caption under the lamps says "Outside your shared window: soft rain". Only in the session (other screens keep the plain night). Motion off: a still picture, no shooting stars.

## 25. Lamps lit now (approved by the student, 28 Nov 2026)
Home shows how many other students are in a study session right now, as a number only: a two-line note on the wall beside the window ("7 lamps are lit / right now", or "No lamps lit yet. / Be the first tonight.") and one small warm window per student in a far skyline inside the room's window (at most 12). No names, no list, no ranking (IR 1.5.4). Data: `lit/{uid}` = server time, written when the session screen opens, removed when it closes, and removed by the server if the app disconnects (`onDisconnect`); entries older than 21 h are ignored. Rules: owner writes only, any signed-in user reads. If the node cannot be read (e.g. rules not deployed), Home simply shows no note.

## 26. Share your night (approved by the student, 28 Nov 2026)
After a completed session, Summary has "Share your night" (outlined, under the numbers). It draws a 1080 x 1350 card (4:5, shown in full by Instagram and WhatsApp) straight onto a canvas: the night sky with my star (and the partner's, joined, for a twin star), the two lamps lit on the desk, the minutes in big Fraunces, "of focus beside a stranger.", "N nights in a row" from a streak of 2, the date and "Study alone, together." It never shows the partner's name or anything about them, so sharing keeps the session anonymous. The phone's share sheet opens with the image; on the web the image is downloaded instead. Package: `share_plus` (13.3.1).

## 27. Confirmed email and password twice (approved by the student, 28 Nov 2026)
Replaces the non-blocking email verification. Firebase emails a link, not a code (a code would need the paid Blaze plan and Cloud Functions).
1. **Create account** has a "Confirm password" box under Password; "Passwords do not match" until both are the same (`validatePasswordAgain`).
2. **Check your email** (`VerifyEmailScreen`) comes right after Create account, instead of "You're all set!": envelope tile, "Open the link we sent to" + the address, a spam-folder hint, then [I've opened the link] (filled), "Send the email again" (60 s countdown) and "Wrong email? Start again". Back is blocked. Coming back to the app (resume) checks again by itself; once the link was opened, "You're all set!" follows.
3. **The gate:** an email account that is not confirmed always opens on this screen: after Sign in, and on start-up (`main.dart` reloads the account first, so a link opened since is seen). Guests are never asked.
4. Profile no longer has "Resend verification email" (the screen above owns it); its Verified chip stays.
5. **Wrong email? Start again:** a red confirm ("Start again?"), then the password (Firebase needs a recent sign-in to delete), then the unconfirmed account and anything saved in it are deleted (`deleteMyData`) and the app goes back to Welcome. So a wrong or someone else's address does not stay taken in Firebase. Firebase itself must create the account before it can email the link; that is why it appears in the console until it is confirmed or deleted.
6. **When the email is sent:** by this screen, as it opens after Create account and after Sign in (`sendNow`), and a failure shows as a red message (it used to be hidden). On start-up nothing is sent (one email per launch would be spam): the screen says "To use your account, confirm <address>" and the button reads "Send the email". After a send it reads "Open the link we sent to" and "Email sent to <address>."
7. No data-model or rules change.
