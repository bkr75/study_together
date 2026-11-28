import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_theme.dart';
import 'brand.dart';

/// What the share card shows (DESIGN.md 26). Mine only: never the partner's
/// name, id or anything they wrote.
class ShareCardData {
  final int minutes; // focus minutes of this session
  final int streak; // my live streak in days (0 = none)
  final bool twin; // nobody left the app: a twin star
  final DateTime date;
  const ShareCardData({
    required this.minutes,
    required this.streak,
    required this.twin,
    required this.date,
  });
}

/// Card size: 4:5 portrait, the size Instagram and WhatsApp show in full.
const shareCardSize = Size(1080, 1350);

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// The words on the card, separate from the drawing so they can be tested.
({String big, String unit, String line, String? streak, String date})
shareCardText(ShareCardData d) => (
  big: '${d.minutes}',
  unit: d.minutes == 1 ? 'minute' : 'minutes',
  line: d.twin
      ? 'of focus beside a stranger.\nNeither of us left: a twin star.'
      : 'of focus beside a stranger.',
  streak: d.streak < 2 ? null : '${d.streak} nights in a row',
  date: '${d.date.day} ${_months[d.date.month - 1]} ${d.date.year}',
);

/// Draws the card: the night room with both lamps lit on the desk, my star
/// (and the partner's, joined, for a twin star) in the sky, and the words.
void paintShareCard(Canvas canvas, Size size, ShareCardData d) {
  final w = size.width, h = size.height;
  final t = shareCardText(d);
  // Night sky down to the wall, then the desk.
  final deskTop = h * 0.80;
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.night, AppColors.ink],
      ).createShader(Offset.zero & size),
  );
  canvas.drawRect(
    Rect.fromLTRB(0, deskTop, w, h),
    Paint()..color = AppColors.inkRaised,
  );

  // Small fixed stars (the same on every card, so it feels like one sky).
  final rnd = math.Random(7);
  final faint = Paint()..color = AppColors.star.withValues(alpha: 0.35);
  for (var i = 0; i < 40; i++) {
    canvas.drawCircle(
      Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.45),
      rnd.nextDouble() * 1.8 + 0.6,
      faint,
    );
  }
  // My star (and the twin), top right.
  void star(Offset c, Color color) {
    canvas.drawCircle(
      c,
      46,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: 46)),
    );
    canvas.drawCircle(c, 7, Paint()..color = AppColors.star);
  }

  final me = Offset(w * 0.80, h * 0.13);
  if (d.twin) {
    final partner = me + const Offset(70, 38);
    canvas.drawLine(
      me,
      partner,
      Paint()
        ..color = AppColors.star.withValues(alpha: 0.5)
        ..strokeWidth = 2,
    );
    star(partner, AppColors.seaglass);
  }
  star(me, AppColors.lamp);

  // The two lamps, lit, standing on the desk.
  const lamps = 680.0;
  canvas.save();
  // LampPairPainter puts the desk line at about 0.73 of its square.
  canvas.translate((w - lamps) / 2, deskTop - lamps * 0.70);
  const LampPairPainter().paint(canvas, const Size.square(lamps));
  canvas.restore();

  // Words.
  void text(String s, TextStyle style, Offset at, {double? maxWidth}) {
    final p = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? w - 2 * 88);
    p.paint(canvas, at);
  }

  const left = 88.0;
  text(
    'STUDY TOGETHER',
    AppText.caption.copyWith(
      fontSize: 30,
      letterSpacing: 6,
      fontWeight: FontWeight.w700,
      color: AppColors.star.withValues(alpha: 0.75),
    ),
    const Offset(left, 96),
  );
  text(
    t.big,
    AppText.timer.copyWith(fontSize: 200, height: 1, color: AppColors.star),
    const Offset(left, 170),
  );
  text(
    t.unit,
    AppText.h1.copyWith(fontSize: 56, color: AppColors.lamp),
    const Offset(left, 380),
  );
  text(
    t.line,
    AppText.body.copyWith(
      fontSize: 38,
      height: 1.35,
      color: AppColors.mutedOnDark,
    ),
    const Offset(left, 462),
  );
  if (t.streak != null) {
    text(
      t.streak!,
      AppText.bodyLarge.copyWith(fontSize: 38, color: AppColors.lamp),
      Offset(left, d.twin ? 590 : 540),
    );
  }
  // On the desk: the date and the promise.
  text(
    t.date,
    AppText.body.copyWith(fontSize: 32, color: AppColors.mutedOnDark),
    Offset(left, deskTop + 64),
  );
  final tag = TextPainter(
    text: TextSpan(
      text: 'Study alone, together.',
      style: AppText.body.copyWith(fontSize: 32, color: AppColors.star),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tag.paint(canvas, Offset(w - left - tag.width, deskTop + 64));
}

/// The card as PNG bytes.
Future<Uint8List> renderShareCard(ShareCardData d) async {
  final rec = ui.PictureRecorder();
  paintShareCard(Canvas(rec), shareCardSize, d);
  final img = await rec.endRecording().toImage(
    shareCardSize.width.toInt(),
    shareCardSize.height.toInt(),
  );
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return png!.buffer.asUint8List();
}

/// Opens the phone's share sheet with the card (on the web, where sharing a
/// file is often not possible, it is downloaded instead).
Future<void> shareSessionCard(ShareCardData d, {Rect? origin}) async {
  final bytes = await renderShareCard(d);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'image/png')],
      fileNameOverrides: const ['study-together.png'],
      text: 'Studied alone, together. #StudyTogether',
      sharePositionOrigin: origin, // iPad: where the sheet points from
      downloadFallbackEnabled: true,
    ),
  );
}
