import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../theme/app_theme.dart';

// Small shared pieces from the Figma components page, kept in one file so a
// reader can see every building block at once.

/// White card with the default border (Figma: radius/md 16, 1.5 px border).
BoxDecoration cardDecoration({Color color = AppColors.surface}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.line, width: 1.5),
    );

/// A coloured square or circle with an icon inside (icon tiles, empty states).
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color color;
  final double size;
  final double radius;
  const IconTile(
    this.icon, {
    super.key,
    this.background = AppColors.lampSoft,
    this.color = AppColors.ink,
    this.size = 40,
    this.radius = 10,
  });

  /// Round version used for empty states and dialogs.
  const IconTile.circle(
    this.icon, {
    super.key,
    this.background = AppColors.lampSoft,
    this.color = AppColors.ink,
    this.size = 64,
  }) : radius = 999;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: PhosphorIcon(icon, color: color, size: size * 0.5),
  );
}

/// Top Bar component: square back button + H2 title.
PreferredSizeWidget topBar(BuildContext context, String title) => AppBar(
  centerTitle: false,
  titleSpacing: 12,
  toolbarHeight: 64,
  leadingWidth: 60, // 20 px margin + 40 px button, as in Figma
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: const PhosphorIcon(PhosphorIconsDuotone.arrowLeft, size: 20),
          ),
        ),
      ),
    ),
  ),
  title: Text(title, style: AppText.h2.copyWith(color: AppColors.ink)),
);

/// Settings Row component: icon tile, title, optional value, chevron or a
/// custom trailing widget (e.g. a Switch).
class SettingsRow extends StatelessWidget {
  final IconData icon;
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
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: cardDecoration(),
        child: Row(
          children: [
            IconTile(icon),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: AppText.body)),
            if (value != null)
              Flexible(
                child: Text(
                  value!,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight),
                ),
              ),
            ?trailing,
            if (trailing == null && onTap != null) ...[
              const SizedBox(width: 8),
              const PhosphorIcon(PhosphorIconsDuotone.caretRight, color: AppColors.mutedOnLight),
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
      style: AppText.caption.copyWith(color: AppColors.mutedOnLight),
    ),
  );
}

/// Stat Tile component: icon, big value, small label.
class StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color? iconBackground; // History uses a round tile, Profile a bare icon
  final String value;
  final String label;
  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor = AppColors.ink,
    this.iconBackground,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 96,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: cardDecoration(),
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
        Text(label, style: AppText.caption.copyWith(color: AppColors.mutedOnLight)),
      ],
    ),
  );
}

/// Avatar component: guest (person icon on sage) or the nickname's initial.
class Avatar extends StatelessWidget {
  final String? name;
  const Avatar({super.key, this.name});

  @override
  Widget build(BuildContext context) {
    final n = name?.trim() ?? '';
    if (n.isEmpty) {
      return const IconTile.circle(
        PhosphorIconsDuotone.user,
        size: 96,
        background: AppColors.seaglassSoft,
        color: AppColors.successText,
      );
    }
    return Container(
      width: 96,
      height: 96,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.lampSoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        n.characters.first.toUpperCase(),
        style: AppText.title.copyWith(color: AppColors.ink),
      ),
    );
  }
}

/// Save Banner component: honey card inviting a guest to create an account.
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
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.lampSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const IconTile(
              PhosphorIconsDuotone.cloudArrowUp,
              background: AppColors.surface,
              color: AppColors.ink,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.h3),
                  Text(
                    body,
                    style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (onCreate != null) ...[
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onCreate,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
            child: const Text('Create account'),
          ),
        ],
      ],
    ),
  );
}

/// Labelled text field (Input Field component): label, icon, optional
/// show-password eye, helper or error text below.
class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final String? helper;
  final IconData icon;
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
      Text(
        widget.label,
        style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w600),
      ),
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
                        ? PhosphorIconsDuotone.eye
                        : PhosphorIconsDuotone.eyeSlash,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : null,
        ),
      ),
    ],
  );
}

/// "Danger" button from Figma: soft red background, red text.
final dangerSoftStyle = FilledButton.styleFrom(
  backgroundColor: AppColors.alertSoft,
  foregroundColor: AppColors.alertText,
);

/// Figma dialog layout: round icon, title, body, then full-width buttons.
/// [actions] gets the dialog's own context, so buttons can pop a value.
Future<T?> showFigmaDialog<T>(
  BuildContext context, {
  required IconData icon,
  Color background = AppColors.lampSoft,
  Color color = AppColors.ink,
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
              style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight),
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
  required IconData icon,
  required String title,
  required String body,
  required String confirmLabel,
  bool danger = false,
}) async =>
    await showFigmaDialog<bool>(
      context,
      icon: icon,
      background: danger ? AppColors.alertSoft : AppColors.lampSoft,
      color: danger ? AppColors.alertText : AppColors.ink,
      title: title,
      body: body,
      actions: (ctx) => [
        FilledButton(
          style: danger ? dangerSoftStyle : null,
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

/// Status Chip component: coloured dot + label (Studying / On Break / ...).
class StatusChip extends StatelessWidget {
  final String label;
  final Color color; // dot colour
  final Color background;
  const StatusChip(
    this.label, {
    super.key,
    required this.color,
    required this.background,
  });

  const StatusChip.studying({super.key})
    : label = 'Studying',
      color = AppColors.successText,
      background = AppColors.seaglassSoft;
  const StatusChip.onBreak({super.key})
    : label = 'On Break',
      color = AppColors.lamp,
      background = AppColors.lampSoft;
  const StatusChip.ended({super.key})
    : label = 'Left',
      color = AppColors.mutedOnLight,
      background = AppColors.paper;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppText.caption.copyWith(color: AppColors.ink)),
      ],
    ),
  );
}

/// Streak Badge component: flame + text on honey.
class StreakChip extends StatelessWidget {
  final String text;
  const StreakChip(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.lampSoft,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PhosphorIcon(
          PhosphorIconsDuotone.lamp,
          size: 16,
          color: AppColors.lamp,
        ),
        const SizedBox(width: 6),
        Text(text, style: AppText.caption.copyWith(color: AppColors.ink)),
      ],
    ),
  );
}

/// A full-height column that still scrolls on small phones or when the
/// keyboard is open, so Spacer() can push buttons to the bottom like Figma.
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
        style: AppText.bodySmall.copyWith(color: AppColors.mutedOnLight),
        children: [
          TextSpan(text: '$text '),
          TextSpan(
            text: link,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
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

/// Red error banner (Sign in – wrong password).
class ErrorBanner extends StatelessWidget {
  final String text;
  const ErrorBanner(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.alertSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PhosphorIcon(PhosphorIconsDuotone.x, color: AppColors.alertText, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppText.bodySmall.copyWith(color: AppColors.alertText),
          ),
        ),
      ],
    ),
  );
}
