import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_icons.dart';
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../models/session_extras.dart';
import '../models/session_model.dart';
import '../services/flame_logic.dart';
import '../services/friends_logic.dart';
import '../services/friends_service.dart';
import '../services/history_service.dart';
import '../services/motion_settings.dart';
import '../services/save_prompt.dart';
import '../services/session_service.dart';
import '../services/streak_logic.dart';
import '../theme/app_haptics.dart';
import '../theme/app_theme.dart';
import '../widgets/desk_scene.dart';
import '../widgets/lamp.dart';
import '../widgets/share_card.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'home_screen.dart';
import 'main_tabs.dart';
import 'waiting_screen.dart';

/// Back to the tabs, then straight into the queue with the same settings.
/// Uses the normal pairing flow (WaitingScreen), nothing new.
void findNewPartner(BuildContext context, SessionModel s) {
  final nav = Navigator.of(context);
  nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainTabs()), (_) => false);
  nav.push(inkRoute(
      WaitingScreen(preset: Preset.custom(s.focusMin, s.breakMin, s.cycles))));
}

/// Summary (ink): session complete or ended early. DESIGN.md 16: the
/// check-in ("How did it go?") lets the pool of light become a star that
/// rises into the window, then a thank-you to the partner, and the
/// partner's thank-you appears live when it arrives.
class SummaryScreen extends StatefulWidget {
  final String sessionId;
  final SessionModel session; // the session as it was when it ended
  final bool completed;
  const SummaryScreen(
      {super.key,
      required this.sessionId,
      required this.session,
      required this.completed});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen>
    with SingleTickerProviderStateMixin {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  // My history, read once into state: the desk shows my streak's things and
  // the streak lines below use the same list (one listener, not two).
  StreamSubscription<List<HistoryEntry>>? _histSub;
  List<HistoryEntry>? _hist;

  /// Live streak (DESIGN.md 18): the streak chip, what is new on my desk
  /// today (only on the day's first completed session, when the streak
  /// just reached that day), my rest nights, and what comes next.
  List<Widget> _streakNews(List<HistoryEntry> history) {
    final now = DateTime.now();
    final st = liveStreakFromHistory(history, now);
    final firstToday = history
            .where((h) =>
                h.completed &&
                h.startedAt.year == now.year &&
                h.startedAt.month == now.month &&
                h.startedAt.day == now.day)
            .length ==
        1;
    final fresh = firstToday ? newRoomItem(st.days) : null;
    final next = nextRoomItem(st.days);
    final muted = AppText.caption.copyWith(color: mutedOf(context));
    return [
      Center(
          child: StreakChip(
              'Streak: ${st.days} day${st.days == 1 ? '' : 's'}')),
      if (fresh != null) ...[
        const SizedBox(height: 10),
        Text('New on your desk: ${roomItemName[fresh]}.',
            textAlign: TextAlign.center, style: AppText.bodyLarge),
      ],
      if (st.restsLeft > 0) ...[
        const SizedBox(height: 6),
        Text(
            'You have ${st.restsLeft} rest night${st.restsLeft == 1 ? '' : 's'}: '
            'one missed day will not break your streak.',
            textAlign: TextAlign.center,
            style: muted),
      ],
      if (next != null) ...[
        const SizedBox(height: 6),
        Text(
            'Next on your desk: ${roomItemName[next.$1]} in ${next.$2} '
            'day${next.$2 == 1 ? '' : 's'}.',
            textAlign: TextAlign.center,
            style: muted),
      ],
    ];
  }
  // Live session: my saved check-in / kudos and the partner's kudos.
  StreamSubscription<SessionModel>? _sub;
  SessionModel? _live;
  // The star rising from the desk into the window (1.2 s, once).
  late final _star = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));

  bool _saveBanner = false; // inline "Save your progress", see initState
  String? _outcome; // chosen here (shown at once, saved in the background)
  String? _kudos; // sent here

  // "Study again?" (Phase 12.1): am I already friends with them, did they ask
  // me, did I ask. Only watched when the card can show at all.
  Set<String> _friendIds = {};
  Set<String> _askedMe = {};
  bool _sent = false;
  bool _askBusy = false;
  final _askSubs = <StreamSubscription>[];

  @override
  void initState() {
    super.initState();
    final partnerUid = widget.session.partnerOf(_uid);
    if (widget.completed &&
        partnerUid != null &&
        widget.session.names[partnerUid] != null &&
        widget.session.names[_uid] != null) {
      _askSubs.add(watchFriendIds(_uid).listen((f) {
        if (mounted) setState(() => _friendIds = f);
      }, onError: (Object _) {}));
      _askSubs.add(watchRequests(_uid).listen((r) {
        if (mounted) setState(() => _askedMe = {for (final x in r) x.fromUid});
      }, onError: (Object _) {}));
    }
    // Guests only, after a completed session, once per install (local flag).
    takeSaveBanner(
      guest: FirebaseAuth.instance.currentUser?.isAnonymous ?? false,
      completed: widget.completed,
    ).then((show) {
      if (show && mounted) setState(() => _saveBanner = true);
    });
    _histSub = watchHistory(_uid).listen((h) {
      if (mounted) setState(() => _hist = h);
    });
    _sub = watchSession(widget.sessionId).listen((s) {
      if (!mounted) return;
      setState(() {
        _live = s;
        // Saved earlier (e.g. the screen was reopened): show it as done,
        // with the star already resting in the window.
        final saved = s.outcomes[_uid];
        if (_outcome == null && saved != null) {
          _outcome = saved;
          _star.value = 1;
        }
        _kudos ??= s.kudos[_uid];
      });
    });
  }

  /// One tap: ask them (or accept if they asked me first). The names are the
  /// nicknames both of us already shared in the session.
  Future<void> _studyAgain(String partnerUid, bool accept) async {
    if (_askBusy) return;
    final myName = widget.session.names[_uid]!;
    setState(() => _askBusy = true);
    try {
      accept
          ? await acceptRequest(_uid, partnerUid)
          : await sendRequest(_uid, myName, partnerUid);
      AppHaptics.sent();
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      debugPrint('study again failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not send the request. Try again.')));
      }
    } finally {
      if (mounted) setState(() => _askBusy = false);
    }
  }

  @override
  void dispose() {
    for (final s in _askSubs) {
      s.cancel();
    }
    _sub?.cancel();
    _histSub?.cancel();
    _star.dispose();
    super.dispose();
  }

  /// Share card (DESIGN.md 26): draws my night as an image and opens the
  /// phone's share sheet. [button] tells an iPad where the sheet points from.
  Future<void> _share(BuildContext button, int minutes, bool twin) async {
    final box = button.findRenderObject() as RenderBox?;
    try {
      await shareSessionCard(
        ShareCardData(
          minutes: minutes,
          streak: _hist == null ? 0 : streakFromHistory(_hist!, DateTime.now()),
          twin: twin,
          date: DateTime.now(),
        ),
        origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
    } catch (e) {
      debugPrint('share failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Sharing is not available on this device.')));
      }
    }
  }

  /// The check-in is the commit of the session's ending: one haptic on the
  /// tap, the star rises at once, the save runs in the background. If the
  /// save is refused (e.g. already saved), the choice is undone and said.
  void _checkIn(String outcome) {
    if (_outcome != null) return; // once
    setState(() => _outcome = outcome);
    AppHaptics.success();
    animationsOn(context) ? _star.forward(from: 0) : _star.value = 1;
    setMyOutcome(widget.sessionId, _uid, outcome).catchError((Object e) {
      if (!mounted) return;
      setState(() => _outcome = null);
      _star.value = 0;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Your check-in was not saved. Try again.')));
    });
  }

  void _thank(String kudos) {
    if (_kudos != null) return; // once
    setState(() => _kudos = kudos);
    AppHaptics.sent();
    sendKudos(widget.sessionId, _uid, kudos).catchError((Object e) {
      if (!mounted) return;
      setState(() => _kudos = null);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Your thank-you was not sent. Try again.')));
    });
  }

  /// The card under the thank-you. Empty list = nothing to show.
  List<Widget> _studyAgainCard(
      String? partnerUid, String? partner, String? myName) {
    final state = studyAgainState(
      completed: widget.completed,
      partnerName: partner,
      myName: myName,
      alreadyFriends: partnerUid != null && _friendIds.contains(partnerUid),
      theyAsked: partnerUid != null && _askedMe.contains(partnerUid),
      sent: _sent,
    );
    if (state == StudyAgain.hidden || partnerUid == null) return const [];
    final muted = AppText.caption.copyWith(color: mutedOf(context));
    final (title, body) = switch (state) {
      StudyAgain.friends => (
          'You and $partner are friends',
          'Find them on the Friends tab and invite them to study any time.'
        ),
      StudyAgain.sent => (
          'Request sent to $partner',
          'If they accept, you can invite each other to study.'
        ),
      StudyAgain.theyAsked => (
          '$partner would like to study with you again',
          'Accept to become friends and invite each other any time.'
        ),
      _ => (
          'Study with $partner again?',
          'Add them as a friend. They only see your nickname, and they can say no.'
        ),
    };
    return [
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(context),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: AppText.bodyLarge),
              ),
              const SizedBox(height: 4),
              Text(body, style: muted),
              if (state == StudyAgain.canAsk ||
                  state == StudyAgain.theyAsked) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const PhosphorIcon(AppIcons.addFriend, size: 20),
                  label: Text(state == StudyAgain.theyAsked
                      ? 'Accept $partner'
                      : 'Add $partner as a friend'),
                  onPressed: _askBusy
                      ? null
                      : () => _studyAgain(
                          partnerUid, state == StudyAgain.theyAsked),
                ),
              ],
            ]),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final live = _live ?? s;
    final done = widget.completed;
    final minutes = s.focusMin * s.cycles;
    final partnerUid = s.partnerOf(_uid);
    // Partner shown only by nickname; without one, the shorter copy.
    final partner = s.names[partnerUid];
    final received = partnerUid == null ? null : live.kudos[partnerUid];
    // Shared flame (DESIGN.md 17): a full session where nobody left the app
    // gives a twin star.
    final twin = done && steadyFlame(s.members, s.awayCount);
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const SizedBox(height: 8),
          // The same desk as the session: after a full session both lamps
          // are still lit; ended early, only mine is (the partner's is out).
          // The pool of light on the desk shrinks as the star rises from it.
          SizedBox(
            height: 260,
            child: Stack(children: [
              Positioned.fill(
                child: Breathing(
                  builder: (context, breath) => AnimatedBuilder(
                    animation: _star,
                    builder: (context, _) => DeskScene(
            hero: true,
                      myState: 'studying',
                      myStreak: _hist == null
                          ? 0
                          : streakFromHistory(_hist!, DateTime.now()),
                      partnerStreak: s.streaks[partnerUid] ?? 0,
                      partnerState: done ? 'studying' : 'ended',
                      partnerName: partner ?? 'Anonymous student',
                      breath: breath,
                      poolFraction: 1 - _star.value,
                      radius: 28,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                  child: StarBirth(progress: _star, lit: done, twin: twin)),
            ]),
          ),
          const SizedBox(height: 24),
          Text(
              done
                  ? (partner == null
                      ? 'You kept your lamp lit for $minutes min.'
                      : 'You and $partner kept your lamps lit for $minutes min.')
                  : 'Session ended early',
              textAlign: TextAlign.center,
              style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              done
                  ? 'Nice work. Rest your eyes for a minute.'
                  : "That's okay. Every minute of focus counts, and you can "
                      "start again whenever you're ready.",
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          const SizedBox(height: 24),
          const SectionLabel('How did it go?'),
          _Choices(
            labels: outcomeLabels,
            chosen: _outcome,
            onPick: _checkIn,
            spokenPrefix: 'How did it go',
          ),
          if (_outcome != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  twin
                      ? 'Neither of you left the app: a twin star.'
                      : done
                          ? 'A new star is in your night sky.'
                          : 'A small star is in your night sky. It still counts.',
                  style: AppText.caption.copyWith(color: mutedOf(context))),
            ),
          const SizedBox(height: 20),
          SectionLabel('Thank ${partner ?? 'your partner'}'),
          _Choices(
            labels: kudosLabels,
            chosen: _kudos,
            onPick: _thank,
            spokenPrefix: 'Send a thank-you',
          ),
          // The partner's thank-you, live; it fades in when it arrives.
          AnimatedSwitcher(
            duration: animationsOn(context)
                ? const Duration(milliseconds: 300)
                : Duration.zero,
            child: received == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    key: const ValueKey('received'),
                    padding: const EdgeInsets.only(top: 16),
                    child: _Received(
                        from: partner ?? 'Your partner',
                        text: kudosLabels[received]!),
                  ),
          ),
          // Study again? (Phase 12.1): a stranger becomes a friend, by choice.
          ..._studyAgainCard(partnerUid, partner, s.names[_uid]),
          // Numbers only for a full session: they come straight from the
          // session settings, nothing has to be estimated.
          if (done) ...[
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: StatTile(
                    icon: AppIcons.focusTime,
                    iconColor: AppColors.lamp,
                    value: '$minutes min',
                    label: 'Focused'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                    icon: AppIcons.cycles,
                    iconColor: AppColors.seaglass,
                    value: '${s.cycles} / ${s.cycles}',
                    label: 'Cycles'),
              ),
            ]),
            const SizedBox(height: 14),
            if (_hist != null) ..._streakNews(_hist!),
            // Share card (DESIGN.md 26): an image of my night, mine only.
            const SizedBox(height: 8),
            Builder(
              builder: (button) => OutlinedButton.icon(
                icon: const PhosphorIcon(AppIcons.share, size: 20),
                label: const Text('Share your night'),
                onPressed: () => _share(button, minutes, twin),
              ),
            ),
          ],
          // Same banner as Profile, inline (no sheet), below the stats.
          if (_saveBanner) ...[
            const SizedBox(height: 20),
            SaveBanner(
              title: 'Save your progress',
              body: 'Create a free account so your history and streak stay '
                  'with you.',
              onCreate: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateAccountScreen())),
            ),
          ],
          const Spacer(),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => findNewPartner(context, s),
            child: Text(done ? 'Light your lamp again' : 'Light your lamp'),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => goHome(context), child: const Text('Back to home')),
        ]),
      ),
    );
  }
}

/// One row of fixed choices (check-in or thank-you), chosen once. The chosen
/// one is lit (lamp fill, ink text 8.5:1, plus a tick: not colour alone);
/// once chosen, the others are disabled. Wraps to a second line if needed.
class _Choices extends StatelessWidget {
  final Map<String, String> labels; // id -> text
  final String? chosen;
  final ValueChanged<String> onPick;
  final String spokenPrefix;
  const _Choices(
      {required this.labels,
      required this.chosen,
      required this.onPick,
      required this.spokenPrefix});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in labels.entries)
            _choice(context, e.key, e.value),
        ],
      );

  Widget _choice(BuildContext context, String id, String text) {
    final on = chosen == id;
    final locked = chosen != null && !on;
    return Semantics(
      button: true,
      selected: on,
      enabled: chosen == null,
      label: '$spokenPrefix: $text',
      excludeSemantics: true,
      child: Opacity(
        opacity: locked ? 0.45 : 1,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: chosen == null ? () => onPick(id) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: ShapeDecoration(
              color: on ? AppColors.lamp : Colors.transparent,
              shape: StadiumBorder(
                side: BorderSide(
                    color: on ? AppColors.lamp : AppColors.mutedOnDark),
              ),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (on) ...[
                const PhosphorIcon(AppIcons.done,
                    size: 16, color: AppColors.ink),
                const SizedBox(width: 6),
              ],
              Text(text,
                  style: AppText.label
                      .copyWith(color: on ? AppColors.ink : AppColors.star)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The partner's thank-you: a soft seaglass card (their lamp's colour) with
/// who sent it and the fixed phrase. Announced to screen readers when it
/// appears.
class _Received extends StatelessWidget {
  final String from;
  final String text;
  const _Received({required this.from, required this.text});

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        label: '$from sent you: $text',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.inkRaised,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.seaglass, width: 1.5),
          ),
          child: Row(children: [
            const PhosphorIcon(AppIcons.lamp,
                size: 22,
                color: AppColors.star,
                duotoneSecondaryColor: AppColors.seaglass,
                duotoneSecondaryOpacity: 1),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$from sent you',
                        style:
                            AppText.caption.copyWith(color: mutedOf(context))),
                    Text(text, style: AppText.bodyLarge),
                  ]),
            ),
          ]),
        ),
      );
}

/// Report sent (ink, still part of the session flow).
class ReportSentScreen extends StatelessWidget {
  const ReportSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FillScroll(children: [
          const SizedBox(height: 24),
          const Center(
            child: IconTile.circle(AppIcons.done,
                size: 96,
                background: AppColors.inkRaised,
                color: AppColors.success),
          ),
          const SizedBox(height: 20),
          const Text('Thanks for letting us know',
              textAlign: TextAlign.center, style: AppText.h1),
          const SizedBox(height: 12),
          Text(
              "We've recorded your report and ended the session.",
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          const Spacer(),
          FilledButton(
              onPressed: () => goHome(context),
              child: const Text('Back to home')),
        ]),
      ),
    );
  }
}
