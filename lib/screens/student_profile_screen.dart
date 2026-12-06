import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../models/history_entry.dart';
import '../models/preset.dart';
import '../models/public_profile.dart';
import '../services/badge_logic.dart';
import '../services/friends_logic.dart';
import '../services/friends_service.dart';
import '../services/history_logic.dart';
import '../services/history_service.dart';
import '../services/lit_service.dart';
import '../services/pact_logic.dart';
import '../theme/app_haptics.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_preset_dialog.dart';
import '../widgets/ui.dart';
import 'friends_screen.dart' show PresenceAvatar;
import 'history_screen.dart' show WeekChart;
import 'invite_wait_screen.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

/// Another student's profile (Phase 11): their public numbers and the last
/// 7 days. A friend can be invited to study or removed; anyone else can be
/// sent a friend request. Never shows email or history rows.
class StudentProfileScreen extends StatefulWidget {
  final String uid;
  final PublicProfile? initial; // shown at once while the live one loads
  const StudentProfileScreen({super.key, required this.uid, this.initial});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final _me = FirebaseAuth.instance.currentUser!;
  late final _profile = watchProfile(widget.uid);
  late final _friends = watchFriendIds(_me.uid);
  late final _lit = watchLit().handleError((Object _) {});
  late final _online = watchOnline().handleError((Object _) {});
  late final _pact = watchPact(_me.uid, widget.uid).handleError((Object _) {});
  bool _busy = false;
  // Buddy streak (Phase 11.1): from MY history only.
  List<HistoryEntry> _myHistory = const [];
  StreamSubscription<List<HistoryEntry>>? _historySub;

  @override
  void initState() {
    super.initState();
    _historySub = watchHistory(_me.uid).listen(
        (h) => setState(() => _myHistory = h),
        onError: (Object _) {});
  }

  @override
  void dispose() {
    _historySub?.cancel();
    super.dispose();
  }

  String get _myName => _me.displayName?.trim() ?? '';

  void _snack(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> _request(PublicProfile p) async {
    setState(() => _busy = true);
    try {
      await sendRequest(_me.uid, _myName, p.uid);
      AppHaptics.sent();
      if (mounted) _snack('Request sent to ${p.name}.');
    } catch (_) {
      if (mounted) _snack('You already sent ${p.name} a request.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(PublicProfile p) async {
    final ok = await showConfirmDialog(context,
        icon: AppIcons.removeFriend,
        title: 'Remove ${p.name}?',
        body: 'You will no longer see each other in Friends or be able to '
            'invite each other. You can add each other again with a code.',
        confirmLabel: 'Remove',
        danger: true);
    if (!ok) return;
    try {
      await removeFriend(_me.uid, p.uid);
      if (mounted) _snack('${p.name} was removed from your friends.');
    } catch (_) {
      if (mounted) _snack('Could not remove. Try again.');
    }
  }

  Future<void> _setPact(PublicProfile p, int? current) async {
    final goal = await showPactGoalSheet(context, p.name, current);
    if (goal == null || !mounted) return;
    try {
      await setPact(_me.uid, p.uid, goal);
      AppHaptics.select();
    } catch (_) {
      if (mounted) _snack('Could not save the pact. Try again.');
    }
  }

  Future<void> _clearPact(PublicProfile p) async {
    try {
      await clearPact(_me.uid, p.uid);
    } catch (_) {
      if (mounted) _snack('Could not remove the pact. Try again.');
    }
  }

  Future<void> _invite(PublicProfile p) async {
    final preset = await showInviteLengthSheet(context, p.name);
    if (preset == null || !mounted) return;
    await Navigator.push(
        context,
        inkRoute(InviteWaitScreen(
            friendUid: p.uid, friendName: p.name, preset: preset)));
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: inkSystemBars,
        child: Theme(data: inkTheme(), child: Builder(builder: _page)),
      );

  Widget _page(BuildContext context) => Scaffold(
        appBar: topBar(context, 'Student'),
        // The listeners that never go away are outside; only the profile's
        // own builder changes what it shows (a stream is listened to once).
        body: StreamBuilder<Set<String>>(
          stream: _friends,
          builder: (context, f) => StreamBuilder<Map<Object?, Object?>?>(
            stream: _lit,
            builder: (context, lit) => StreamBuilder<Map<Object?, Object?>?>(
              stream: _online,
              builder: (context, online) => StreamBuilder<PublicProfile?>(
                stream: _profile,
                initialData: widget.initial,
                builder: (context, snap) {
                  final p = snap.data;
                  if (p == null) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                          snap.connectionState == ConnectionState.waiting
                              ? 'Loading...'
                              : 'This profile is private now.',
                          textAlign: TextAlign.center,
                          style:
                              AppText.body.copyWith(color: mutedOf(context))),
                    );
                  }
                  return _content(
                    p,
                    friend: f.data?.contains(p.uid) ?? false,
                    presence: presenceOf(p.uid, lit.data, online.data,
                        DateTime.now().millisecondsSinceEpoch),
                  );
                },
              ),
            ),
          ),
        ),
      );

  Widget _content(PublicProfile p,
      {required bool friend, required Presence presence}) {
    final now = DateTime.now();
    final streak = p.streakNow(now);
    final week = p.last7Now(now);
    final weekTotal = week.fold(0, (a, b) => a + b);
    final since = p.sinceMs > 0
        ? DateTime.fromMillisecondsSinceEpoch(p.sinceMs)
        : null;
    final me = p.uid == _me.uid;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Center(child: PresenceAvatar(name: p.name, presence: presence, size: 96)),
        const SizedBox(height: 10),
        Text(p.name, textAlign: TextAlign.center, style: AppText.h2),
        const SizedBox(height: 6),
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
          StatusChip(presenceLabel(presence),
              tone: switch (presence) {
                Presence.studying => ChipTone.lamp,
                Presence.online => ChipTone.success,
                Presence.offline => ChipTone.muted,
              }),
          if (friend) const StatusChip('Friend', tone: ChipTone.success),
        ]),
        if (!me && togetherLabel(_myHistory, p.uid, now) != null) ...[
          const SizedBox(height: 10),
          Center(
            child: StreakChip(
                _togetherText(togetherLabel(_myHistory, p.uid, now)!,
                    sessionsWith(_myHistory, p.uid))),
          ),
        ],
        if (since != null) ...[
          const SizedBox(height: 8),
          Text('Member since ${_months[since.month - 1]} ${since.year}',
              textAlign: TextAlign.center,
              style: AppText.bodySmall.copyWith(color: mutedOf(context))),
        ],
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
              child: StatTile(
                  icon: AppIcons.lamp,
                  value: '$streak day${streak == 1 ? '' : 's'}',
                  label: 'Streak')),
          const SizedBox(width: 10),
          Expanded(
              child: StatTile(
                  icon: AppIcons.badgeTen,
                  value: '${p.best} day${p.best == 1 ? '' : 's'}',
                  label: 'Best streak')),
          const SizedBox(width: 10),
          Expanded(
              child: StatTile(
                  icon: AppIcons.completed,
                  value: '${p.completed}',
                  label: 'Completed')),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: StatTile(
                  icon: AppIcons.timer,
                  value: formatMinutes(p.focusMin),
                  label: 'Total focus')),
          const SizedBox(width: 10),
          Expanded(
              child: StatTile(
                  icon: AppIcons.finish,
                  value: '${p.finishPct}%',
                  label: 'Finished')),
          const SizedBox(width: 10),
          Expanded(
              child: StatTile(
                  icon: AppIcons.badgeDeepFocus,
                  value: '${p.badges} of ${badges.length}',
                  label: 'Badges')),
        ]),
        const SizedBox(height: 24),
        SectionLabel('Last 7 days · ${formatMinutes(weekTotal)} focused'),
        const SizedBox(height: 8),
        WeekChart(week, today: now),
        const SizedBox(height: 28),
        if (!me && friend) ...[
          StreamBuilder<Pact?>(
            stream: _pact,
            builder: (context, snap) => _PactCard(
              name: p.name,
              pact: snap.data,
              progress: pactProgress(_myHistory, p.uid, now),
              onSet: () => _setPact(p, snap.data?.goal),
              onClear: () => _clearPact(p),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            // Someone in a session cannot take an invite (it would wait for
            // two minutes and expire), so wait until they finish.
            onPressed: presence == Presence.studying ? null : () => _invite(p),
            icon: const PhosphorIcon(AppIcons.invite, size: 20),
            label: Text(presence == Presence.studying
                ? '${p.name} is studying now'
                : 'Invite to study'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _remove(p),
            icon: const PhosphorIcon(AppIcons.removeFriend, size: 20),
            label: const Text('Remove friend'),
          ),
        ] else if (!me)
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _request(p),
            icon: const PhosphorIcon(AppIcons.addFriend, size: 20),
            label: const Text('Add friend'),
          ),
      ],
    );
  }
}

/// Weekly pact (Phase 12.2): the goal both friends share and the sessions
/// finished together since Monday, as lit lamps (a number is also spoken).
class _PactCard extends StatelessWidget {
  final String name;
  final Pact? pact;
  final int progress;
  final VoidCallback onSet;
  final VoidCallback onClear;
  const _PactCard(
      {required this.name,
      required this.pact,
      required this.progress,
      required this.onSet,
      required this.onClear});

  @override
  Widget build(BuildContext context) {
    final muted = AppText.caption.copyWith(color: mutedOf(context));
    final goal = pact?.goal;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
            header: true,
            child: const Text('Weekly pact', style: AppText.bodyLarge)),
        const SizedBox(height: 4),
        if (goal == null) ...[
          Text(
              'Pick how many sessions you two finish together this week. '
              'You both see the same count.',
              style: muted),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const PhosphorIcon(AppIcons.cycles, size: 20),
            label: const Text('Set a weekly goal'),
            onPressed: onSet,
          ),
        ] else ...[
          Text('You and $name · ${pactLine(progress, goal)}', style: muted),
          const SizedBox(height: 12),
          // One lamp per session of the goal; the finished ones are lit.
          Semantics(
            label: '${pactLine(progress, goal)} with $name',
            excludeSemantics: true,
            child: Wrap(spacing: 10, runSpacing: 8, children: [
              for (var i = 0; i < goal; i++)
                PhosphorIcon(AppIcons.lamp,
                    size: 28,
                    color: i < progress ? AppColors.lamp : mutedOf(context),
                    duotoneSecondaryColor:
                        i < progress ? AppColors.star : mutedOf(context),
                    duotoneSecondaryOpacity: i < progress ? 1 : 0.4),
            ]),
          ),
          const SizedBox(height: 8),
          Text(pactToGo(progress, goal) ?? 'Well done, you kept it.',
              style: AppText.body),
          const SizedBox(height: 8),
          Row(children: [
            TextButton(onPressed: onSet, child: const Text('Change goal')),
            TextButton(onPressed: onClear, child: const Text('Remove')),
          ]),
        ],
      ]),
    );
  }
}

/// 1 to 7 sessions a week. Returns the chosen number, or null if closed.
Future<int?> showPactGoalSheet(
        BuildContext context, String name, int? current) =>
    showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Weekly pact', style: AppText.h2),
              const SizedBox(height: 4),
              Text(
                  'How many sessions will you and $name finish together '
                  'this week? Either of you can change it.',
                  style: AppText.bodySmall.copyWith(color: mutedOf(sheet))),
              const SizedBox(height: 16),
              // A grid of four columns (4 + 3), centred: seven round buttons
              // of 52 dp never fit one row on a phone.
              Center(
                  child: SizedBox(
                      width: 4 * 52 + 3 * 12,
                      child: Wrap(spacing: 12, runSpacing: 12, children: [
                for (var n = pactMinGoal; n <= pactMaxGoal; n++)
                  Semantics(
                    button: true,
                    selected: n == current,
                    label: '$n session${n == 1 ? '' : 's'} a week',
                    excludeSemantics: true,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(sheet, n),
                      child: Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          color:
                              n == current ? AppColors.lamp : Colors.transparent,
                          shape: CircleBorder(
                              side: BorderSide(
                                  color: n == current
                                      ? AppColors.lamp
                                      : AppColors.mutedOnDark)),
                        ),
                        child: Text('$n',
                            style: AppText.label.copyWith(
                                color: n == current
                                    ? AppColors.ink
                                    : AppColors.star)),
                      ),
                    ),
                  ),
              ]))),
            ],
          ),
        ),
      ),
    );

/// "2 days together · 5 sessions", or just "Studied together twice".
String _togetherText(String label, int sessions) => label.endsWith('together')
    ? '$label · $sessions session${sessions == 1 ? '' : 's'}'
    : label;

/// Which session to invite a friend to: the same lengths as Home, plus
/// Custom. Returns null if the sheet is closed.
Future<Preset?> showInviteLengthSheet(BuildContext context, String name) =>
    showModalBottomSheet<Preset>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Study with $name', style: AppText.h2),
              const SizedBox(height: 4),
              Text('Pick a session. $name has 2 minutes to accept.',
                  style: AppText.bodySmall.copyWith(color: mutedOf(sheet))),
              const SizedBox(height: 12),
              GroupedList(children: [
                for (final p in presets)
                  SettingsRow(
                    icon: AppIcons.timer,
                    title: '${p.focusMin} / ${p.breakMin}',
                    value: '${p.cycles} cycle${p.cycles == 1 ? '' : 's'}',
                    onTap: () => Navigator.pop(sheet, p),
                  ),
                SettingsRow(
                  icon: AppIcons.edit,
                  title: 'Custom',
                  onTap: () async {
                    final p = await showCustomPresetDialog(sheet);
                    if (p != null && sheet.mounted) Navigator.pop(sheet, p);
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
    );
