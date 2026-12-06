import 'package:flutter/widgets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

// The ONLY file that imports the icon package. Screens and widgets use
// AppIcons.* (names by meaning) and the PhosphorIcon widget re-exported here,
// so the package can be swapped by editing this file and pubspec.yaml.
//
// Package: phosphoricons_flutter (Phosphor Icons, same icon fonts as the
// old phosphor_flutter 2.1.0). The old package made its icons a subclass of
// Flutter's IconData, which Flutter 3.44 / Dart 3.12 forbids (IconData is a
// `final class`), so it no longer compiles. This one keeps duotone icons in
// their own class that holds two plain IconData layers.
export 'package:phosphoricons_flutter/phosphoricons_flutter.dart'
    show PhosphorIcon;

/// Type of every icon parameter in the app: a two-layer duotone icon. The
/// one regular icon (chevron) is a plain IconData; PhosphorIcon draws both.
typedef AppIcon = PhosphorDuotoneIconData;

/// Phosphor duotone icons (DESIGN.md 5), plus one regular-weight chevron.
abstract final class AppIcons {
  // Navigation
  static const back = PhosphorIconsDuotone.arrowLeft;
  static const home = PhosphorIconsDuotone.house;
  static const journey = PhosphorIconsDuotone.path;
  static const profile = PhosphorIconsDuotone.user;
  static const settings = PhosphorIconsDuotone.gearSix;
  // Regular weight: the duotone caret's fill looked like a triangle.
  static const IconData chevron = PhosphorIconsRegular.caretRight;

  // Lamp and session
  static const lamp = PhosphorIconsDuotone.lamp;
  static const partners = PhosphorIconsDuotone.users;
  static const partnerLeft = PhosphorIconsDuotone.userMinus;
  static const endSession = PhosphorIconsDuotone.signOut;
  static const quickMessages = PhosphorIconsDuotone.chatCircle;
  static const radioOn = PhosphorIconsDuotone.radioButton;
  static const radioOff = PhosphorIconsDuotone.circle;
  static const completed = PhosphorIconsDuotone.star;
  static const finish = PhosphorIconsDuotone.flag; // ended early, first badge
  static const focusTime = PhosphorIconsDuotone.clock;
  static const cycles = PhosphorIconsDuotone.repeat;
  static const timer = PhosphorIconsDuotone.timer;
  static const edit = PhosphorIconsDuotone.pencilSimple;
  static const decrease = PhosphorIconsDuotone.minus;
  static const increase = PhosphorIconsDuotone.plus;
  static const tip = PhosphorIconsDuotone.lightbulb;
  static const share = PhosphorIconsDuotone.shareNetwork; // share card

  // Results
  static const done = PhosphorIconsDuotone.check;
  static const cancel = PhosphorIconsDuotone.x;

  // Badges
  static const badgeTen = PhosphorIconsDuotone.trophy;
  static const badgeDeepFocus = PhosphorIconsDuotone.brain;
  static const badgeLocked = PhosphorIconsDuotone.lockSimple;

  // Account
  static const nickname = PhosphorIconsDuotone.user;
  static const email = PhosphorIconsDuotone.envelopeSimple;
  static const verifyEmail = PhosphorIconsDuotone.envelopeOpen;
  static const password = PhosphorIconsDuotone.lockSimple;
  static const showPassword = PhosphorIconsDuotone.eye;
  static const hidePassword = PhosphorIconsDuotone.eyeSlash;
  static const signIn = PhosphorIconsDuotone.signIn;
  static const signOut = PhosphorIconsDuotone.signOut;
  static const replaceGuest = PhosphorIconsDuotone.clockCounterClockwise;
  static const saveToCloud = PhosphorIconsDuotone.cloudArrowUp;

  // Settings, privacy, about
  static const reduceMotion = PhosphorIconsDuotone.sparkle;
  static const privacy = PhosphorIconsDuotone.shieldCheck;
  static const deleteData = PhosphorIconsDuotone.trash;
  static const about = PhosphorIconsDuotone.info;
  static const sdg = PhosphorIconsDuotone.handHeart;

  // Friends page (Phase 11)
  static const friends = PhosphorIconsDuotone.usersThree;
  static const hall = PhosphorIconsDuotone.usersThree; // study hall button
  static const addFriend = PhosphorIconsDuotone.userPlus;
  static const removeFriend = PhosphorIconsDuotone.userMinus;
  static const invite = PhosphorIconsDuotone.paperPlaneTilt;
  static const copy = PhosphorIconsDuotone.copy;
  static const everyone = PhosphorIconsDuotone.globeHemisphereWest;
  static const memberSince = PhosphorIconsDuotone.calendarBlank;
  static const performance = PhosphorIconsDuotone.chartBar;
  static const listed = PhosphorIconsDuotone.eye; // shown in Everyone
  static const unlisted = PhosphorIconsDuotone.eyeSlash; // hidden from Everyone
}
