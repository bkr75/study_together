import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData, SystemUiOverlayStyle;
import 'package:share_plus/share_plus.dart';
import '../models/history_entry.dart';
import '../models/public_profile.dart';
import '../services/friends_logic.dart';
import '../services/friends_service.dart';
import '../services/history_service.dart';
import '../services/lit_service.dart';
import '../services/motion_settings.dart';
import '../services/validators.dart';
import '../theme/app_haptics.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'history_screen.dart' show HairlineNote;
import 'invite_wait_screen.dart';
import 'profile_screen.dart' show showEditNameSheet;
import 'student_profile_screen.dart';

/// Friends tab (Phase 11, approved by the supervisor on 4 Dec 2026). Two
/// segments: Friends (requests, my friends; the + button adds a friend) and
/// Everyone (students who chose to be listed). Accounts with a nickname only.
class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  // Night page like Journey and Profile: the ink Theme sits above the page.
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: inkSystemBars,
        child: Theme(data: inkTheme(), child: Builder(builder: _page)),
      );

  Widget _page(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        initialData: FirebaseAuth.instance.currentUser,
        builder: (context, snap) {
          final user = snap.data;
          final Widget body;
          if (user == null || user.isAnonymous) {
            body = _Gate(
              title: 'Study with friends',
              text: 'Create a free account to add friends, see their streaks '
                  'and invite them to study with you.',
              button: 'Create account',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateAccountScreen())),
            );
          } else if (validateDisplayName(user.displayName) != null) {
            body = _Gate(
              title: 'Add a nickname first',
              text: 'Friends see your nickname, never your email.',
              button: 'Add nickname',
              onTap: () => showEditNameSheet(context),
            );
          } else {
            body = _FriendsBody(
                key: ValueKey(user.uid),
                uid: user.uid,
                name: user.displayName!.trim());
          }
          return Scaffold(body: SafeArea(bottom: false, child: body));
        },
      );
}

/// Guest or no nickname: one calm card that says what to do.
class _Gate extends StatelessWidget {
  final String title, text, button;
  final VoidCallback onTap;
  const _Gate(
      {required this.title,
      required this.text,
      required this.button,
      required this.onTap});

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.fromLTRB(24, 8, 24, tabBottomInset(context)),
        children: [
          const Text('Friends', style: AppText.h1),
          const SizedBox(height: 48),
          const Center(child: IconTile.circle(AppIcons.friends)),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: AppText.h2),
          const SizedBox(height: 8),
          Text(text,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: mutedOf(context))),
          const SizedBox(height: 24),
          FilledButton(onPressed: onTap, child: Text(button)),
        ],
      );
}

enum _Segment { friends, everyone }

class _FriendsBody extends StatefulWidget {
  final String uid;
  final String name;
  const _FriendsBody({super.key, required this.uid, required this.name});

  @override
  State<_FriendsBody> createState() => _FriendsBodyState();
}

/// Progressive disclosure (5 Dec 2026, student's UX request): the page shows
/// people first. Things done once (my code, typing a friend's code) live in
/// the "Add a friend" sheet behind the + button; several requests fold into
/// one row; the Everyone switch is a small line, or a banner while hidden.
class _FriendsBodyState extends State<_FriendsBody> {
  _Segment _segment = _Segment.friends;
  bool _requestsOpen = false;

  // Every stream is listened to ONCE here and its latest value kept in the
  // state. (Building StreamBuilders inside the two segments re-listened to
  // the same streams when switching back and forth, which Dart refuses for
  // single-listener streams, and a re-listen gets no "latest value".)
  final _subs = <StreamSubscription<Object?>>[];
  PublicProfile? _me;
  Set<String> _friendIds = const {};
  List<FriendRequest> _requests = const [];
  Set<String> _directoryIds = const {};
  Map<Object?, Object?>? _lit;
  Map<Object?, Object?>? _online;
  // Buddy streaks (Phase 11.1) come from MY history only.
  List<HistoryEntry> _myHistory = const [];

  // Profiles of my friends / of Everyone, re-listened only when the set of
  // students changes. null = not answered yet (spinner).
  Map<String, PublicProfile>? _friendProfiles;
  Map<String, PublicProfile>? _everyoneProfiles;
  StreamSubscription<Map<String, PublicProfile>>? _friendProfilesSub;
  StreamSubscription<Map<String, PublicProfile>>? _everyoneProfilesSub;

  void _keep<T>(Stream<T> stream, void Function(T value) onData) =>
      _subs.add(stream.listen((v) {
        if (mounted) setState(() => onData(v));
      }, onError: (Object _) {}));

  @override
  void initState() {
    super.initState();
    _keep(watchProfile(widget.uid), (p) => _me = p);
    _keep(watchFriendIds(widget.uid), (ids) {
      if (!_sameSet(ids, _friendIds) || _friendProfilesSub == null) {
        _friendProfilesSub?.cancel();
        _friendProfiles = ids.isEmpty ? const {} : null;
        _friendProfilesSub = watchProfiles(ids).listen(
            (p) => mounted ? setState(() => _friendProfiles = p) : null);
      }
      _friendIds = ids;
    });
    _keep(watchRequests(widget.uid), (r) => _requests = r);
    _keep(watchDirectory(), (all) {
      final ids = {...all}..remove(widget.uid);
      if (!_sameSet(ids, _directoryIds) || _everyoneProfilesSub == null) {
        _everyoneProfilesSub?.cancel();
        _everyoneProfiles = ids.isEmpty ? const {} : null;
        _everyoneProfilesSub = watchProfiles(ids).listen(
            (p) => mounted ? setState(() => _everyoneProfiles = p) : null);
      }
      _directoryIds = ids;
    });
    _keep(watchLit(), (v) => _lit = v);
    _keep(watchOnline(), (v) => _online = v);
    _keep(watchHistory(widget.uid), (h) => _myHistory = h);
  }

  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _friendProfilesSub?.cancel();
    _everyoneProfilesSub?.cancel();
    super.dispose();
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  void _open(String uid, PublicProfile? p) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => StudentProfileScreen(uid: uid, initial: p)));

  Future<void> _openAdd() async {
    final sentTo = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true, // lets the sheet move above the keyboard
      showDragHandle: true,
      builder: (_) => _AddFriendSheet(
          uid: widget.uid,
          name: widget.name,
          code: _me?.code ?? '',
          friends: _friendIds),
    );
    if (sentTo != null && mounted) _snack('Request sent to $sentTo.');
  }

  void _shareCode(String code) => SharePlus.instance.share(ShareParams(
      text: 'Study with me on Study Together. '
          'My friend code is ${formatFriendCode(code)}.'));

  /// Straight from the list, the same steps as the profile's Invite button.
  Future<void> _invite(PublicProfile p) async {
    final preset = await showInviteLengthSheet(context, p.name);
    if (preset == null || !mounted) return;
    await Navigator.push(
        context,
        inkRoute(InviteWaitScreen(
            friendUid: p.uid, friendName: p.name, preset: preset)));
  }

  Future<void> _setListed(bool on) async {
    if (on) {
      // Being seen by strangers is a privacy choice: say what they will see.
      final ok = await showConfirmDialog(context,
          icon: AppIcons.listed,
          title: 'Show me in Everyone?',
          body: 'Other students will see your nickname, streak and study '
              'numbers. Never your email or your history. You can hide '
              'again at any time.',
          confirmLabel: 'Show me');
      if (!ok) return;
    }
    try {
      await setPublic(widget.uid, on);
    } catch (_) {
      if (mounted) _snack('Could not save. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.fromLTRB(24, 8, 24, tabBottomInset(context)),
        children: [
          Row(children: [
            const Expanded(child: Text('Friends', style: AppText.h1)),
            IconButton.filled(
              tooltip: 'Add a friend',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.lamp,
                foregroundColor: AppColors.ink,
                minimumSize: const Size(48, 48),
              ),
              onPressed: _openAdd,
              icon: const PhosphorIcon(AppIcons.addFriend, size: 22),
            ),
          ]),
          const SizedBox(height: 16),
          _segments(),
          const SizedBox(height: 24),
          if (_segment == _Segment.friends)
            ..._friendsPart()
          else
            ..._everyonePart(),
        ],
      );

  Widget _segments() => SegmentedButton<_Segment>(
        showSelectedIcon: false,
        // Same look as Journey's Day / Week / Month on the night page.
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.lamp,
          selectedForegroundColor: AppColors.ink,
          foregroundColor: AppColors.star,
          side: const BorderSide(color: AppColors.mutedOnDark),
          minimumSize: const Size(0, 48),
        ),
        segments: [
          const ButtonSegment(
              value: _Segment.friends,
              icon: PhosphorIcon(AppIcons.friends, size: 18),
              label: Text('Friends')),
          const ButtonSegment(
              value: _Segment.everyone,
              icon: PhosphorIcon(AppIcons.everyone, size: 18),
              label: Text('Everyone')),
        ],
        selected: {_segment},
        onSelectionChanged: (s) => setState(() => _segment = s.first),
      );

  // ---- Friends segment -------------------------------------------------------

  List<Widget> _friendsPart() => [
        if (_requests.isNotEmpty) ...[
          _requestsCard(),
          const SizedBox(height: 24),
        ],
        if (_friendIds.isEmpty)
          _emptyFriends()
        else
          _studentList('Friends · ${_friendIds.length}', _friendIds,
              _friendProfiles,
              canInvite: true),
      ];

  /// One request is shown as it is (Accept is one tap away). Two or more fold
  /// into one row that opens in place, so they never push friends down.
  Widget _requestsCard() {
    final one = _requests.length == 1;
    final open = one || _requestsOpen;
    final motion = animationsOn(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: cardDecoration(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!one)
          Semantics(
            button: true,
            expanded: _requestsOpen,
            label: '${_requests.length} friend requests',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => setState(() => _requestsOpen = !_requestsOpen),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(children: [
                  _InitialsStack([for (final r in _requests) r.name]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('${_requests.length} friend requests',
                        style: AppText.body
                            .copyWith(fontWeight: FontWeight.w600)),
                  ),
                  AnimatedRotation(
                    turns: _requestsOpen ? 0.25 : 0,
                    duration: motion
                        ? const Duration(milliseconds: 200)
                        : Duration.zero,
                    child: PhosphorIcon(AppIcons.chevron,
                        size: 18, color: mutedOf(context)),
                  ),
                ]),
              ),
            ),
          ),
        AnimatedSize(
          duration:
              motion ? const Duration(milliseconds: 220) : Duration.zero,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Column(children: [
                  for (final (i, r) in _requests.indexed) ...[
                    if (i > 0 || !one) const Divider(height: 1),
                    _RequestRow(widget.uid, r, key: ValueKey(r.fromUid)),
                  ],
                ])
              : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }

  /// No friends yet: the first thing a new student sees here, so it says
  /// what friends are for and gives the one next step.
  Widget _emptyFriends() {
    final code = _me?.code ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 8),
      const Center(
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: 144,
            child: CustomPaint(painter: LampPairPainter()),
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text('Study with someone you know',
          textAlign: TextAlign.center, style: AppText.h2),
      const SizedBox(height: 8),
      Text(
          'Swap friend codes. Then you can see when they study, '
          'keep a streak together and invite them to a session.',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: mutedOf(context))),
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed: _openAdd,
        icon: const PhosphorIcon(AppIcons.addFriend, size: 20),
        label: const Text('Add a friend'),
      ),
      if (code.isNotEmpty) ...[
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _shareCode(code),
          icon: const PhosphorIcon(AppIcons.share, size: 20),
          label: Text('Share my code  ${formatFriendCode(code)}'),
        ),
      ],
    ]);
  }

  // ---- Everyone segment ------------------------------------------------------

  List<Widget> _everyonePart() {
    final listed = _me?.public ?? false;
    return [
      // While I am hidden, say so first: it explains why nobody sees me.
      if (_me != null && !listed) ...[
        _hiddenBanner(),
        const SizedBox(height: 24),
      ],
      if (_directoryIds.isEmpty)
        const HairlineNote('Nobody here yet')
      else
        _studentList('Everyone · ${_directoryIds.length}', _directoryIds,
            _everyoneProfiles,
            friends: _friendIds),
      if (listed) ...[
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          PhosphorIcon(AppIcons.listed, size: 18, color: mutedOf(context)),
          const SizedBox(width: 8),
          Text('You are shown here',
              style: AppText.bodySmall.copyWith(color: mutedOf(context))),
          TextButton(
              onPressed: () => _setListed(false),
              child: const Text('Hide me')),
        ]),
      ],
    ];
  }

  Widget _hiddenBanner() => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: cardDecoration(context),
        child: Row(children: [
          PhosphorIcon(AppIcons.unlisted, color: mutedOf(context)),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('You are hidden',
                  style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
              Text('Only your friends can see you.',
                  style: AppText.bodySmall.copyWith(color: mutedOf(context))),
            ]),
          ),
          TextButton(
              onPressed: () => _setListed(true), child: const Text('Show me')),
        ]),
      );

  // ---- Shared list -------------------------------------------------------------

  /// [profiles] is null until the first answer arrives (spinner). A student
  /// whose profile cannot be read (e.g. a friend who has not opened the app
  /// since this version) is left out and counted in a quiet note.
  Widget _studentList(
      String title, Set<String> ids, Map<String, PublicProfile>? profiles,
      {Set<String> friends = const {}, bool canInvite = false}) {
    if (profiles == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final now = DateTime.now();
    final rows = [
      for (final uid in ids)
        if (profiles[uid] != null)
          (
            p: profiles[uid]!,
            presence:
                presenceOf(uid, _lit, _online, now.millisecondsSinceEpoch),
          ),
    ]..sort((a, b) => compareStudents(
        (presence: a.presence, streak: a.p.streakNow(now), name: a.p.name),
        (presence: b.presence, streak: b.p.streakNow(now), name: b.p.name)));
    final hidden = ids.length - rows.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (rows.isNotEmpty)
        GroupedList(title: title, children: [
          for (final r in rows)
            StudentRow(
              profile: r.p,
              presence: r.presence,
              friend: friends.contains(r.p.uid),
              together: togetherLabel(_myHistory, r.p.uid, now),
              onTap: () => _open(r.p.uid, r.p),
              // Only someone online can take an invite: a friend who is
              // studying is busy, and one who is away would let it expire.
              onInvite: canInvite && r.presence == Presence.online
                  ? () => _invite(r.p)
                  : null,
            ),
        ]),
      if (hidden > 0)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: HairlineNote(hidden == 1
              ? '1 profile is not available yet'
              : '$hidden profiles are not available yet'),
        ),
    ]);
  }
}

/// "Add a friend": my code to copy or share, and a box for a friend's code.
/// Pops with the friend's nickname after a request is sent.
class _AddFriendSheet extends StatefulWidget {
  final String uid, name, code;
  final Set<String> friends;
  const _AddFriendSheet(
      {required this.uid,
      required this.name,
      required this.code,
      required this.friends});

  @override
  State<_AddFriendSheet> createState() => _AddFriendSheetState();
}

class _AddFriendSheetState extends State<_AddFriendSheet> {
  final _code = TextEditingController();
  String? _error;
  bool _sending = false;
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    // A new code typed: the old error no longer applies, and Send may turn
    // on. Text changes only: the field also notifies when it loses focus
    // (while the sheet closes), and a setState then throws.
    var last = '';
    _code.addListener(() {
      if (_code.text == last || !mounted) return;
      last = _code.text;
      setState(() => _error = null);
    });
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
    } catch (_) {
      return; // e.g. a browser that refuses the clipboard: say nothing false
    }
    AppHaptics.select();
    if (!mounted) return;
    // A snack bar would sit behind the sheet, so the button itself answers.
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2),
        () => mounted ? setState(() => _copied = false) : null);
  }

  Future<void> _send() async {
    final code = normalizeFriendCode(_code.text);
    if (code == null) {
      setState(() => _error = 'A code has 6 letters and numbers.');
      return;
    }
    setState(() => _sending = true);
    try {
      final owner = await lookupCode(code);
      String? error;
      if (owner == null) {
        error = 'No student has this code.';
      } else if (owner.uid == widget.uid) {
        error = 'That is your own code.';
      } else if (widget.friends.contains(owner.uid)) {
        error = '${owner.name} is already your friend.';
      } else {
        try {
          await sendRequest(widget.uid, widget.name, owner.uid);
        } on Exception {
          // The rules refuse a second request while the first is waiting.
          error = 'You already sent ${owner.name} a request.';
        }
      }
      if (!mounted) return;
      if (error != null) {
        setState(() => _error = error);
      } else {
        AppHaptics.sent();
        Navigator.pop(context, owner!.name);
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not send. Check your connection.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Add a friend', style: AppText.h2),
          const SizedBox(height: 4),
          Text('Share your code, or type theirs.',
              style: AppText.bodySmall.copyWith(color: mutedOf(context))),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(context),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Your friend code',
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(color: mutedOf(context))),
              const SizedBox(height: 4),
              code.isEmpty
                  ? Text('Setting up...',
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: mutedOf(context)))
                  : Semantics(
                      label: 'Your friend code: ${code.split('').join(' ')}',
                      excludeSemantics: true,
                      child: Text(formatFriendCode(code),
                          textAlign: TextAlign.center,
                          style: AppText.h1.copyWith(letterSpacing: 4)),
                    ),
              if (code.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copy,
                      icon: PhosphorIcon(
                          _copied ? AppIcons.done : AppIcons.copy,
                          size: 20),
                      label: Text(_copied ? 'Copied' : 'Copy'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => SharePlus.instance.share(ShareParams(
                          text: 'Study with me on Study Together. '
                              'My friend code is ${formatFriendCode(code)}.')),
                      icon: const PhosphorIcon(AppIcons.share, size: 20),
                      label: const Text('Share'),
                    ),
                  ),
                ]),
              ],
            ]),
          ),
          const SizedBox(height: 24),
          AppTextField(
            label: "Friend's code",
            icon: AppIcons.addFriend,
            hint: 'For example 4K7 QXP',
            controller: _code,
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(_error!,
                style: AppText.bodySmall.copyWith(color: AppColors.alertOnDark)),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _sending || _code.text.trim().isEmpty ? null : _send,
            icon: const PhosphorIcon(AppIcons.invite, size: 20),
            label: Text(_sending ? 'Sending...' : 'Send friend request'),
          ),
        ],
      ),
    );
  }
}

/// Up to three overlapping initials for a folded list of requests.
class _InitialsStack extends StatelessWidget {
  final List<String> names;
  const _InitialsStack(this.names);

  @override
  Widget build(BuildContext context) {
    final shown = names.take(3).toList();
    const size = 32.0, step = 20.0;
    return SizedBox(
      width: size + step * (shown.length - 1),
      height: size,
      child: Stack(children: [
        for (final (i, n) in shown.indexed)
          Positioned(
            left: step * i,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.inkRaised),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: PresenceAvatar(
                    name: n, presence: Presence.offline, size: size - 4),
              ),
            ),
          ),
      ]),
    );
  }
}

/// One student: initial with a status dot, nickname, status and streak.
/// [onInvite] (friends who are online) adds a quick Invite button.
class StudentRow extends StatelessWidget {
  final PublicProfile profile;
  final Presence presence;
  final bool friend;
  final String? together; // buddy streak or "studied together N times"
  final VoidCallback onTap;
  final VoidCallback? onInvite;
  const StudentRow(
      {super.key,
      required this.profile,
      required this.presence,
      required this.onTap,
      this.friend = false,
      this.together,
      this.onInvite});

  @override
  Widget build(BuildContext context) {
    final streak = profile.streakNow(DateTime.now());
    final status = presenceLabel(presence);
    final line = together == null ? status : '$status · $together';
    final streakText = streak > 0 ? '$streak-day streak' : 'No streak yet';
    // The invite button sits OUTSIDE the row's Semantics, so a screen reader
    // still finds it (the row merges its own text into one label).
    return Row(children: [
      Expanded(
        child: Semantics(
          button: true,
          label: '${profile.name}${friend ? ', friend' : ''}, $line, $streakText',
          excludeSemantics: true,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    16, 8, onInvite == null ? 16 : 4, 8),
                child: Row(children: [
                  PresenceAvatar(name: profile.name, presence: presence),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            child: Text(profile.name,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body
                                    .copyWith(fontWeight: FontWeight.w600)),
                          ),
                          if (friend) ...[
                            const SizedBox(width: 6),
                            PhosphorIcon(AppIcons.friends,
                                size: 16, color: mutedOf(context)),
                          ],
                        ]),
                        Text(line,
                            style: AppText.caption.copyWith(
                                color: presence == Presence.offline
                                    ? mutedOf(context)
                                    : Theme.of(context).colorScheme.onSurface)),
                      ],
                    ),
                  ),
                  if (streak > 0) StreakChip('$streak'),
                  if (onInvite == null) ...[
                    const SizedBox(width: 6),
                    PhosphorIcon(AppIcons.chevron,
                        size: 18, color: mutedOf(context)),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
      if (onInvite != null)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'Invite ${profile.name} to study',
            color: AppColors.lamp,
            onPressed: onInvite,
            icon: const PhosphorIcon(AppIcons.invite),
          ),
        ),
    ]);
  }
}

/// Small round initial with a status dot: lamp-lit ring while studying,
/// a green dot online, nothing offline. The words next to it say the same,
/// so colour is never the only signal.
class PresenceAvatar extends StatelessWidget {
  final String name;
  final Presence presence;
  final double size;
  const PresenceAvatar(
      {super.key, required this.name, required this.presence, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.seaglassSoft,
            shape: BoxShape.circle,
            border: presence == Presence.studying
                ? Border.all(color: AppColors.lamp, width: 2.5)
                : null,
            boxShadow: presence == Presence.studying
                ? [BoxShadow(color: AppColors.lamp.withValues(alpha: 0.45), blurRadius: 12)]
                : null,
          ),
          child: Text(initial, style: AppText.h3.copyWith(fontSize: size * 0.4)),
        ),
        if (presence == Presence.online)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.inkRaised, width: 2),
              ),
            ),
          ),
      ]),
    );
  }
}

/// A request in the list: name, Accept, Decline.
class _RequestRow extends StatefulWidget {
  final String me;
  final FriendRequest request;
  const _RequestRow(this.me, this.request, {super.key});

  @override
  State<_RequestRow> createState() => _RequestRowState();
}

class _RequestRowState extends State<_RequestRow> {
  bool _busy = false;

  Future<void> _do(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save. Try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        PresenceAvatar(name: r.name, presence: Presence.offline, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.name,
                overflow: TextOverflow.ellipsis,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
            Text('wants to be friends',
                style: AppText.caption.copyWith(color: mutedOf(context))),
          ]),
        ),
        IconButton(
          tooltip: 'Decline',
          onPressed: _busy
              ? null
              : () => _do(() => declineRequest(widget.me, r.fromUid),
                  'Request declined.'),
          icon: const PhosphorIcon(AppIcons.cancel),
        ),
        const SizedBox(width: 4),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _busy
              ? null
              : () {
                  AppHaptics.success();
                  _do(() => acceptRequest(widget.me, r.fromUid),
                      'You and ${r.name} are friends now.');
                },
          child: const Text('Accept'),
        ),
      ]),
    );
  }
}
