import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/theme/app_icons.dart';

// Phase 9.1: the icon package was swapped (phosphor_flutter 2.1.0 ->
// phosphoricons_flutter). The expected codepoints below were generated from
// the OLD package's source, so this proves every AppIcons entry still draws
// the same glyphs from the same Phosphor font (fill layer, outline layer).
void main() {
  test('A1: every duotone AppIcon keeps its old fill + outline codepoints', () {
    const expected = [
      (AppIcons.back, 0xe058, 0xe059), // arrowLeft
      (AppIcons.home, 0xe2c2, 0xe2c3), // house
      (AppIcons.journey, 0xe39c, 0xe39d), // path
      (AppIcons.profile, 0xe4c2, 0xe4c3), // user
      (AppIcons.settings, 0xe272, 0xe273), // gearSix
      (AppIcons.lamp, 0xe638, 0xe639), // lamp
      (AppIcons.partners, 0xe4d6, 0xe4d7), // users
      (AppIcons.partnerLeft, 0xe4ce, 0xe4cf), // userMinus
      (AppIcons.endSession, 0xe42a, 0xe42b), // signOut
      (AppIcons.quickMessages, 0xe168, 0xe169), // chatCircle
      (AppIcons.noChat, 0xe15e, 0xe15f), // chatSlash
      (AppIcons.radioOn, 0xeb08, 0xeb09), // radioButton
      (AppIcons.radioOff, 0xe18a, 0xe18b), // circle
      (AppIcons.completed, 0xe46a, 0xe46b), // star
      (AppIcons.finish, 0xe244, 0xe245), // flag
      (AppIcons.focusTime, 0xe19a, 0xe19b), // clock
      (AppIcons.cycles, 0xe3f6, 0xe3f9), // repeat
      (AppIcons.timer, 0xe492, 0xe493), // timer
      (AppIcons.edit, 0xe3b4, 0xe3b5), // pencilSimple
      (AppIcons.decrease, 0xe32a, 0xe32b), // minus
      (AppIcons.increase, 0xe3d4, 0xe3d5), // plus
      (AppIcons.tip, 0xe2dc, 0xe2dd), // lightbulb
      (AppIcons.done, 0xe182, 0xe183), // check
      (AppIcons.cancel, 0xe4f6, 0xe4f7), // x
      (AppIcons.badgeTen, 0xe67e, 0xe67f), // trophy
      (AppIcons.badgeDeepFocus, 0xe74e, 0xe74f), // brain
      (AppIcons.badgeLocked, 0xe308, 0xe309), // lockSimple
      (AppIcons.nickname, 0xe4c2, 0xe4c3), // user
      (AppIcons.email, 0xe218, 0xe219), // envelopeSimple
      (AppIcons.verifyEmail, 0xe216, 0xe217), // envelopeOpen
      (AppIcons.password, 0xe308, 0xe309), // lockSimple
      (AppIcons.showPassword, 0xe220, 0xe221), // eye
      (AppIcons.hidePassword, 0xe224, 0xe225), // eyeSlash
      (AppIcons.signIn, 0xe428, 0xe429), // signIn
      (AppIcons.signOut, 0xe42a, 0xe42b), // signOut
      (AppIcons.replaceGuest, 0xe1a0, 0xe1a1), // clockCounterClockwise
      (AppIcons.saveToCloud, 0xe1ae, 0xe1af), // cloudArrowUp
      (AppIcons.progressSaved, 0xe1b0, 0xe1b1), // cloudCheck
      (AppIcons.reduceMotion, 0xe6a2, 0xe6a3), // sparkle
      (AppIcons.privacy, 0xe40c, 0xe40f), // shieldCheck
      (AppIcons.deleteData, 0xe4a6, 0xe4a7), // trash
      (AppIcons.about, 0xe2ce, 0xe2cf), // info
      (AppIcons.sdg, 0xe810, 0xe811), // handHeart
    ];
    expect(expected, hasLength(43));
    for (final (icon, fill, outline) in expected) {
      expect(icon.primary.codePoint, fill); // fill layer (drawn faint)
      expect(icon.secondary.codePoint, outline); // outline layer
      expect(icon.primary.fontFamily, 'PhosphorDuotone');
      expect(icon.secondary.fontFamily, 'PhosphorDuotone');
    }
  });

  test('A2: the chevron is the regular-weight caret-right (0xe13a)', () {
    const IconData c = AppIcons.chevron;
    expect(c.codePoint, 0xe13a);
    expect(c.fontFamily, 'PhosphorRegular');
  });
}
