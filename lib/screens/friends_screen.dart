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
import '../services/validators.dart';
import '../theme/app_haptics.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'create_account_screen.dart';
import 'history_screen.dart' show HairlineNote;
import 'profile_screen.dart' show showEditNameSheet;
import 'student_profile_screen.dart';

/// Friends tab (Phase 11, approved by the supervisor on 4 Dec 2026). Two
/// segments: Friends (my code, add by code, requests, my friends) and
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

class _FriendsBodyState extends State<_FriendsBody> {
  _Segment _segment = _Segment.friends;
  final _code = TextEditingController();
  String? _codeError;
  bool _sending = false;

  late final _me = watchProfile(widget.uid);
  late final _friendIds = watchFriendIds(widget.uid);
  late final _requests = watchRequests(widget.uid);
  late final _directory = watchDirectory();
  late final _lit = watchLit().handleError((Object _) {});
  late final _online = watchOnline().handleError((Object _) {});
  // Buddy streaks (Phase 11.1) come from MY history only.
  List<HistoryEntry> _myHistory = const [];
  StreamSubscription<List<HistoryEntry>>? _historySub;

  // watchProfiles() opens one listener per student; keep the stream while
  // the set of students is the same, or every rebuild would reopen them.
  final _profiles = <_Segment, (Set<String>, Stream<Map<String, PublicProfile>>)>{};
  Stream<Map<String, PublicProfile>> _profilesOf(_Segment s, Set<String> ids) {
    final old = _profiles[s];
    if (old != null && old.$1.length == ids.length && old.$1.containsAll(ids)) {
      return old.$2;
    }
    final stream = watchProfiles(ids).asBroadcastStream();
    _profiles[s] = (ids, stream);
    return stream;
  }

  @override
  void initState() {
    super.initState();
    _historySub = watchHistory(widget.uid).listen(
        (h) => setState(() => _myHistory = h),
        onError: (Object _) {});
    // A new code typed: the old error no longer applies.
    _code.addListener(() {
      if (_codeError != null) setState(() => _codeError = null);
    });
  }

  @override
  void dispose() {
    _historySub?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _addByCode(Set<String> friends) async {
    final code = normalizeFriendCode(_code.text);
    if (code == null) {
      setState(() => _codeError = 'A code has 6 letters and numbers.');
      return;
    }
    setState(() {
      _codeError = null;
      _sending = true;
    });
    try {
      final owner = await lookupCode(code);
      String? error;
      if (owner == null) {
        error = 'No student has this code.';
      } else if (owner.uid == widget.uid) {
        error = 'That is your own code.';
      } else if (friends.contains(owner.uid)) {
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
        setState(() => _codeError = error);
      } else {
        AppHaptics.sent();
        _code.clear();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Request sent to ${owner!.name}.')));
      }
    } catch (e) {
      if (mounted) setState(() => _codeError = 'Could not send. Check your connection.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _open(String uid, PublicProfile? p) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => StudentProfileScreen(uid: uid, initial: p)));

  @override
  Widget build(BuildContext context) => StreamBuilder<PublicProfile?>(
        stream: _me,
        builder: (context, me) => StreamBuilder<Set<String>>(
          stream: _friendIds,
          builder: (context, friends) => StreamBuilder<Map<Object?, Object?>?>(
            stream: _lit,
            builder: (context, lit) => StreamBuilder<Map<Object?, Object?>?>(
              stream: _online,
              builder: (context, online) {
                final friendIds = friends.data ?? const <String>{};
                return ListView(
                  padding:
                      EdgeInsets.fromLTRB(24, 8, 24, tabBottomInset(context)),
                  children: [
                    const Text('Friends', style: AppText.h1),
                    const SizedBox(height: 16),
                    _segments(),
                    const SizedBox(height: 20),
                    if (_segment == _Segment.friends)
                      ..._friendsPart(me.data, friendIds, lit.data, online.data)
                    else
                      ..._everyonePart(me.data, friendIds, lit.data, online.data),
                  ],
                );
              },
            ),
          ),
        ),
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
        segments: const [
          ButtonSegment(
              value: _Segment.friends,
              icon: PhosphorIcon(AppIcons.friends, size: 18),
              label: Text('Friends')),
          ButtonSegment(
              value: _Segment.everyone,
              icon: PhosphorIcon(AppIcons.everyone, size: 18),
              label: Text('Everyone')),
        ],
        selected: {_segment},
        onSelectionChanged: (s) => setState(() => _segment = s.first),
      );

  // ---- Friends segment -------------------------------------------------------

  List<Widget> _friendsPart(PublicProfile? me, Set<String> friendIds,
          Map<Object?, Object?>? lit, Map<Object?, Object?>? online) =>
      [
        _codeCard(me),
        const SizedBox(height: 16),
        AppTextField(
          label: "Friend's code",
          icon: AppIcons.addFriend,
          hint: 'For example 4K7 QXP',
          controller: _code,
        ),
        if (_codeError != null) ...[
          const SizedBox(height: 6),
          Text(_codeError!,
              style: AppText.bodySmall.copyWith(color: AppColors.alertOnDark)),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _sending ? null : () => _addByCode(friendIds),
          icon: const PhosphorIcon(AppIcons.addFriend, size: 20),
          label: const Text('Send friend request'),
        ),
        const SizedBox(height: 24),
        StreamBuilder<List<FriendRequest>>(
          stream: _requests,
          builder: (context, snap) {
            final list = snap.data ?? const [];
            if (list.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: GroupedList(
                title: 'Friend requests',
                children: [for (final r in list) _RequestRow(widget.uid, r)],
              ),
            );
          },
        ),
        if (friendIds.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: HairlineNote('No friends yet. Share your code.'),
          )
        else
          StreamBuilder<Map<String, PublicProfile>>(
            stream: _profilesOf(_Segment.friends, friendIds),
            builder: (context, snap) => _studentList(
                'Friends · ${friendIds.length}',
                friendIds,
                snap.data,
                lit,
                online),
          ),
      ];

  Widget _codeCard(PublicProfile? me) {
    final code = me?.code ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(context),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your friend code',
                style: AppText.caption.copyWith(color: mutedOf(context))),
            const SizedBox(height: 4),
            code.isEmpty
                ? Text('Setting up...',
                    style: AppText.body.copyWith(color: mutedOf(context)))
                : Semantics(
                    label: 'Your friend code: ${code.split('').join(' ')}',
                    excludeSemantics: true,
                    child: Text(formatFriendCode(code),
                        style: AppText.h1.copyWith(letterSpacing: 2)),
                  ),
          ]),
        ),
        if (code.isNotEmpty) ...[
          IconButton(
            tooltip: 'Copy code',
            icon: const PhosphorIcon(AppIcons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Code copied.')));
            },
          ),
          IconButton(
            tooltip: 'Share code',
            icon: const PhosphorIcon(AppIcons.share),
            onPressed: () => SharePlus.instance.share(ShareParams(
                text: 'Study with me on Study Together. '
                    'My friend code is ${formatFriendCode(code)}.')),
          ),
        ],
      ]),
    );
  }

  // ---- Everyone segment ------------------------------------------------------

  List<Widget> _everyonePart(PublicProfile? me, Set<String> friendIds,
          Map<Object?, Object?>? lit, Map<Object?, Object?>? online) =>
      [
        Container(
          decoration: cardDecoration(context),
          child: SwitchListTile(
            value: me?.public ?? false,
            // Needs my profile first (the rules validate the whole profile).
            onChanged: me == null
                ? null
                : (on) => setPublic(widget.uid, on).catchError((Object e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Could not save. Try again.')));
                      }
                    }),
            title: const Text('Show me in Everyone', style: AppText.body),
            subtitle: Text(
                'Other students see your nickname, streak and study numbers. '
                'Never your email or your history.',
                style: AppText.bodySmall.copyWith(color: mutedOf(context))),
          ),
        ),
        const SizedBox(height: 24),
        StreamBuilder<Set<String>>(
          stream: _directory,
          builder: (context, snap) {
            final ids = {...?snap.data}..remove(widget.uid);
            if (ids.isEmpty) {
              return const HairlineNote('Nobody here yet');
            }
            return StreamBuilder<Map<String, PublicProfile>>(
              stream: _profilesOf(_Segment.everyone, ids),
              builder: (context, p) => _studentList('Everyone · ${ids.length}',
                  ids, p.data, lit, online,
                  friends: friendIds),
            );
          },
        ),
      ];

  // ---- Shared list -------------------------------------------------------------

  /// [profiles] is null until the first answer arrives (spinner). A student
  /// whose profile cannot be read (e.g. a friend who has not opened the app
  /// since this version) is left out and counted in a quiet note.
  Widget _studentList(String title, Set<String> ids,
      Map<String, PublicProfile>? profiles, Map<Object?, Object?>? lit,
      Map<Object?, Object?>? online,
      {Set<String> friends = const {}}) {
    if (profiles == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final now = DateTime.now();
    final rows = [
      for (final uid in ids)
        if (profiles[uid] != null)
          (
            p: profiles[uid]!,
            presence: presenceOf(uid, lit, online, now.millisecondsSinceEpoch),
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

/// One student: initial with a status dot, nickname, status and streak.
class StudentRow extends StatelessWidget {
  final PublicProfile profile;
  final Presence presence;
  final bool friend;
  final String? together; // buddy streak or "studied together N times"
  final VoidCallback onTap;
  const StudentRow(
      {super.key,
      required this.profile,
      required this.presence,
      required this.onTap,
      this.friend = false,
      this.together});

  @override
  Widget build(BuildContext context) {
    final streak = profile.streakNow(DateTime.now());
    final status = presenceLabel(presence);
    final line = together == null ? status : '$status · $together';
    final streakText = streak > 0 ? '$streak-day streak' : 'No streak yet';
    return Semantics(
      button: true,
      label: '${profile.name}${friend ? ', friend' : ''}, $line, $streakText',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
              if (streak > 0) StreakChip('$streak') else const SizedBox.shrink(),
              const SizedBox(width: 6),
              PhosphorIcon(AppIcons.chevron, size: 18, color: mutedOf(context)),
            ]),
          ),
        ),
      ),
    );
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
  const _RequestRow(this.me, this.request);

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
