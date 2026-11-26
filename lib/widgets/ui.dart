import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

// Small shared building blocks, kept in one file so a reader can see them all
// at once. Colours come from the current Theme, so every widget here works on
// paper (tab screens) and on ink (session flow) without a "dark" flag.

/// Opens a session-flow screen (Waiting, Session, Summary) on the ink theme.
/// The Theme sits ABOVE the screen, so the screen's own context, dialogs and
/// sheets are ink too. Light status-bar icons, because there is no AppBar.
MaterialPageRoute<T> inkRoute<T>(Widget screen) => MaterialPageRoute<T>(
  builder: (_) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Theme(data: inkTheme(), child: screen),
  ),
);

/// Bottom padding for the end of a tab body: floating nav height + safe-area
/// inset (both reported as bottom padding by TabsFrame's Scaffold) + 16, so
/// the last button or row is never hidden behind the pill. Tabs use
/// SafeArea(bottom: false) so this padding is still there to read.
double tabBottomInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom + 16;

/// Transparent-to-paper gradient (top to bottom). Put it over the end of a
/// scrolling area so content fades out instead of being cut mid-line.
/// Taps pass through it.
class PaperFade extends StatelessWidget {
  const PaperFade({super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.paper.withValues(alpha: 0), AppColors.paper],
        ),
      ),
    ),
  );
}

/// Card: white on paper, inkRaised on ink, thin border.
BoxDecoration cardDecoration(BuildContext context) {
  final c = Theme.of(context).colorScheme;
  return BoxDecoration(
    color: c.surface,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: c.outlineVariant, width: 1.5),
  );
}

/// A tinted square or circle with an icon inside (icon tiles, empty states).
class IconTile extends StatelessWidget {
  final AppIcon icon;
  final Color? background; // default: soft lamp tint
  final Color? color; // default: the screen's text colour
  final double size;
  final double radius;
  const IconTile(
    this.icon, {
    super.key,
    this.background,
    this.color,
    this.size = 40,
    this.radius = 10,
  });

  /// Round version used for empty states and dialogs.
  const IconTile.circle(
    this.icon, {
    super.key,
    this.background,
    this.color,
    this.size = 64,
  }) : radius = 999;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? AppColors.lampSoft,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: PhosphorIcon(
      icon,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      size: size * 0.5,
    ),
  );
}

/// Top bar: square back button + title (paper screens only).
PreferredSizeWidget topBar(BuildContext context, String title) => AppBar(
  centerTitle: false,
  titleSpacing: 12,
  toolbarHeight: 64,
  leadingWidth: 68, // 20 px margin + 48 px button
  // In `leading` (not inside the title) so screen readers see a separate
  // "Back" button.
  leading: Padding(
    padding: const EdgeInsets.only(left: 20),
    child: Center(
      child: Semantics(
        button: true,
        label: 'Back',
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.maybePop(context),
          child: Container(
            width: 48,
            height: 48,
            decoration: cardDecoration(context).copyWith(
              borderRadius: BorderRadius.circular(14),
            ),
            child: const PhosphorIcon(AppIcons.back, size: 20),
          ),
        ),
      ),
    ),
  ),
  title: Text(title, style: AppText.h2),
);

/// Grouped list (DESIGN.md 11.5): optional group title, then rows on
/// `surfaceMuted` with radius 20 and hairline dividers. Calmer than a stack
/// of separate cards.
class GroupedList extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  const GroupedList({super.key, this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title != null) SectionLabel(title!),
      Material(
        // Paper: muted grey group; ink (Journey, Profile): the raised ink.
        color: isInk(context) ? AppColors.inkRaised : AppColors.surfaceMuted,
        clipBehavior: Clip.antiAlias, // keeps tap ripples inside the corners
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isInk(context) ? AppColors.lineOnDark : AppColors.line,
            width: 0.5,
          ),
        ),
        child: Column(
          children: [
            for (final (i, row) in children.indexed) ...[
              if (i > 0)
                const Divider(height: 1, thickness: 0.5, indent: 54),
              row,
            ],
          ],
        ),
      ),
    ],
  );
}

/// One row of a [GroupedList]: icon, title, optional value, chevron or a
/// custom trailing widget (e.g. a Switch). At least 56 dp tall.
class SettingsRow extends StatelessWidget {
  final AppIcon icon;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            PhosphorIcon(icon, size: 22),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: AppText.body)),
            if (value != null)
              Flexible(
                child: Text(
                  value!,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodySmall.copyWith(color: mutedOf(context)),
                ),
              ),
            ?trailing,
            if (trailing == null && onTap != null) ...[
              const SizedBox(width: 8),
              // Regular weight: the duotone caret's filled layer looked
              // like a triangle at this size.
              PhosphorIcon(
                AppIcons.chevron,
                size: 18,
                color: mutedOf(context),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Section caption above a group of rows ("ACCOUNT", "SESSIONS"...).
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: AppText.caption.copyWith(color: mutedOf(context)),
    ),
  );
}

/// Stat tile: icon, big Fraunces number, small label. Radius 8 on purpose
/// (DESIGN.md: hero 28, chips 12, stat tiles 8).
class StatTile extends StatelessWidget {
  final AppIcon icon;
  final Color? iconColor;
  final Color? iconBackground; // History uses a round tile, Profile a bare icon
  final String value;
  final String label;
  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor,
    this.iconBackground,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 96,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: cardDecoration(
      context,
    ).copyWith(borderRadius: BorderRadius.circular(8)),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        iconBackground == null
            ? PhosphorIcon(icon, color: iconColor, size: 24)
            : IconTile.circle(
                icon,
                size: 28,
                background: iconBackground!,
                color: iconColor,
              ),
        FittedBox(child: Text(value, style: AppText.h2)),
        Text(label, style: AppText.caption.copyWith(color: mutedOf(context))),
      ],
    ),
  );
}

/// Avatar on a seaglass circle: the nickname's initial, or a small lamp
/// glyph when there is no nickname (guests too).
class Avatar extends StatelessWidget {
  final String? name;
  const Avatar({super.key, this.name});

  @override
  Widget build(BuildContext context) {
    final n = name?.trim() ?? '';
    return Container(
      width: 96,
      height: 96,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.seaglassSoft,
        shape: BoxShape.circle,
      ),
      child: n.isEmpty
          ? PhosphorIcon(
              AppIcons.lamp,
              size: 40,
              // Outline in the text colour: ink on paper, star on ink.
              color: Theme.of(context).colorScheme.onSurface,
              duotoneSecondaryColor: AppColors.lamp,
              duotoneSecondaryOpacity: 1,
            )
          : Text(n.characters.first.toUpperCase(), style: AppText.title),
    );
  }
}

/// Save banner: soft lamp card inviting a guest to create an account.
class SaveBanner extends StatelessWidget {
  final String title;
  final String body;
  final VoidCallback? onCreate; // null = no button (History variant)
  const SaveBanner({
    super.key,
    required this.title,
    required this.body,
    this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    // On ink (Summary) the screen already has its one filled button, and
    // muted text on the amber tint over ink is under 4.5:1, so the banner
    // uses an inkRaised card and an outlined button there.
    final ink = isInk(context);
    return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ink ? AppColors.inkRaised : AppColors.lampSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(
              AppIcons.saveToCloud,
              background: ink
                  ? AppColors.lampSoft
                  : Theme.of(context).colorScheme.surface,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.h3),
                  Text(
                    body,
                    style: AppText.bodySmall.copyWith(color: mutedOf(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (onCreate != null) ...[
          const SizedBox(height: 12),
          ink
              ? OutlinedButton(
                  onPressed: onCreate,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text('Create account'),
                )
              : FilledButton(
                  onPressed: onCreate,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: const Text('Create account'),
                ),
        ],
      ],
    ),
  );
  }
}

/// Labelled text field: label, icon, optional show-password eye, helper or
/// error text below.
class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final String? helper;
  final AppIcon icon;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool password;
  final TextInputType? keyboardType;
  const AppTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.hint,
    this.helper,
    this.validator,
    this.password = false,
    this.keyboardType,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.password;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.label, style: AppText.label),
      const SizedBox(height: 6),
      TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        obscureText: _hidden,
        keyboardType: widget.keyboardType,
        autocorrect: !widget.password,
        style: AppText.body,
        decoration: InputDecoration(
          hintText: widget.hint,
          helperText: widget.helper,
          prefixIcon: PhosphorIcon(widget.icon),
          suffixIcon: widget.password
              ? IconButton(
                  tooltip: _hidden ? 'Show password' : 'Hide password',
                  icon: PhosphorIcon(
                    _hidden
                        ? AppIcons.showPassword
                        : AppIcons.hidePassword,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : null,
        ),
      ),
    ],
  );
}

/// Destructive button: white on alertText (5.4:1), readable on paper and ink.
final dangerStyle = FilledButton.styleFrom(
  backgroundColor: AppColors.alertText,
  foregroundColor: AppColors.surface,
);

/// Dialog layout: round icon, title, body, then full-width buttons.
/// [actions] gets the dialog's own context, so buttons can pop a value.
Future<T?> showFigmaDialog<T>(
  BuildContext context, {
  required AppIcon icon,
  Color? background,
  Color? color,
  required String title,
  required String body,
  required List<Widget> Function(BuildContext dialogContext) actions,
  bool dismissible = true,
}) => showDialog<T>(
  context: context,
  barrierDismissible: dismissible,
  builder: (ctx) => Dialog(
    // A semantics container that names the dialog, so screen readers announce
    // the title and message (the texts merge into it), not only the buttons.
    child: Semantics(
      container: true,
      namesRoute: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: IconTile.circle(
                icon,
                size: 56,
                background: background,
                color: color,
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: AppText.h2, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppText.bodySmall.copyWith(color: mutedOf(ctx)),
            ),
            const SizedBox(height: 20),
            for (final (i, a) in actions(ctx).indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              a,
            ],
          ],
        ),
      ),
    ),
  ),
);

/// Yes/Cancel version of [showFigmaDialog]. True when confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required AppIcon icon,
  required String title,
  required String body,
  required String confirmLabel,
  bool danger = false,
}) async =>
    await showFigmaDialog<bool>(
      context,
      icon: icon,
      background: danger ? AppColors.alertSoft : null,
      color: danger ? Theme.of(context).colorScheme.error : null,
      title: title,
      body: body,
      actions: (ctx) => [
        FilledButton(
          style: danger ? dangerStyle : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
      ],
    ) ==
    true;

/// Colour of a status dot. Resolved per screen: `success` is a dark-only
/// colour, so on paper the darker `successText` is used.
enum ChipTone { success, lamp, muted }

/// Status chip: coloured dot + label (Studying / On break / ...).
class StatusChip extends StatelessWidget {
  final String label;
  final ChipTone tone;
  const StatusChip(this.label, {super.key, this.tone = ChipTone.muted});

  const StatusChip.studying({super.key})
    : label = 'Studying',
      tone = ChipTone.success;
  const StatusChip.onBreak({super.key})
    : label = 'On Break',
      tone = ChipTone.lamp;
  const StatusChip.ended({super.key})
    : label = 'Left',
      tone = ChipTone.muted;

  @override
  Widget build(BuildContext context) {
    final dot = switch (tone) {
      ChipTone.success => isInk(context) ? AppColors.success : AppColors.successText,
      ChipTone.lamp => AppColors.lamp,
      ChipTone.muted => mutedOf(context),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: cardDecoration(
        context,
      ).copyWith(borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: AppText.caption),
        ],
      ),
    );
  }
}

/// Status chip for a session state; empty space while the state is unknown.
Widget statusChipFor(String? state) => switch (state) {
  'studying' => const StatusChip.studying(),
  'break' => const StatusChip.onBreak(),
  null => const SizedBox.shrink(), // not joined yet
  _ => const StatusChip.ended(),
};

/// Streak chip: a small lit lamp + text.
class StreakChip extends StatelessWidget {
  final String text;
  const StreakChip(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.lampSoft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Outline in the text colour (readable), glow layer in lamp amber.
        PhosphorIcon(
          AppIcons.lamp,
          size: 16,
          color: Theme.of(context).colorScheme.onSurface,
          duotoneSecondaryColor: AppColors.lamp,
          duotoneSecondaryOpacity: 1,
        ),
        const SizedBox(width: 6),
        Text(text, style: AppText.caption),
      ],
    ),
  );
}

/// "Partner's streak: N days" under the lamps, only when the partner has a
/// streak (>= 1). A 0 or a missing value shows nothing at all.
class PartnerStreak extends StatelessWidget {
  final int? streak;
  const PartnerStreak(this.streak, {super.key});
  @override
  Widget build(BuildContext context) {
    final n = streak;
    if (n == null || n < 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown, // long text at large scale stays on one line
        child: StreakChip("Partner's streak: $n day${n == 1 ? '' : 's'}"),
      ),
    );
  }
}

/// A full-height column that still scrolls on small phones or when the
/// keyboard is open, so Spacer() can push buttons to the bottom.
class FillScroll extends StatelessWidget {
  final EdgeInsets padding;
  final List<Widget> children;
  const FillScroll({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(24, 8, 24, 20),
    required this.children,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: box.maxHeight - padding.vertical,
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// "Already have an account? Sign in" style line with a bold tappable link.
class LinkLine extends StatelessWidget {
  final String text;
  final String link;
  final VoidCallback onTap;
  const LinkLine(this.text, this.link, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    child: Text.rich(
      TextSpan(
        style: AppText.bodySmall.copyWith(color: mutedOf(context)),
        children: [
          TextSpan(text: '$text '),
          TextSpan(
            text: link,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Shows a snackbar with a friendly message for any auth/database error.
void showError(BuildContext context, Object e, String Function(String) map) {
  final code = (e is FirebaseException) ? e.code : '';
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(map(code))));
}

/// Red error banner (e.g. wrong password). On ink the text stays `star`
/// because `alert` is a fill/icon colour only. On paper the background is
/// white: alertText on the soft red tint is only 4.0:1, on white 5.4:1.
class ErrorBanner extends StatelessWidget {
  final String text;
  const ErrorBanner(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final ink = isInk(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ink ? AppColors.alertSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ink ? AppColors.alert : AppColors.alertText),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(
            AppIcons.cancel,
            color: ink ? AppColors.alert : AppColors.alertText,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppText.bodySmall.copyWith(
                color: ink ? AppColors.star : AppColors.alertText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
