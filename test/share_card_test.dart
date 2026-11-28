import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/widgets/share_card.dart';

void main() {
  final day = DateTime(2026, 11, 28);

  test('SC1: the words for a normal session (no partner name anywhere)', () {
    final t = shareCardText(
      ShareCardData(minutes: 100, streak: 0, twin: false, date: day),
    );
    expect(t.big, '100');
    expect(t.unit, 'minutes');
    expect(t.line, 'of focus beside a stranger.');
    expect(t.streak, isNull); // a streak of 0 or 1 is not worth a line
    expect(t.date, '28 Nov 2026');
  });

  test('SC2: a twin star and a streak add their lines', () {
    final t = shareCardText(
      ShareCardData(minutes: 1, streak: 4, twin: true, date: day),
    );
    expect(t.unit, 'minute');
    expect(t.line, contains('twin star'));
    expect(t.streak, '4 nights in a row');
  });

  test('SC3: the card renders as a 1080 x 1350 PNG', () async {
    late Uint8List png;
    await TestWidgetsFlutterBinding.ensureInitialized().runAsync(() async {
      png = await renderShareCard(
        ShareCardData(minutes: 50, streak: 3, twin: true, date: day),
      );
    });
    // PNG signature, then width and height in the IHDR chunk.
    expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    final data = ByteData.sublistView(png);
    expect(data.getUint32(16), 1080);
    expect(data.getUint32(20), 1350);
  });
}
