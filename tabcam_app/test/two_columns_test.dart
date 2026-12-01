import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabcam_app/library/event_store_memory.dart';
import 'package:tabcam_app/library/library.dart';
import 'package:tabcam_app/screens/tab_editing.dart';
import 'package:tabcam_app/screens/tab_text_view.dart';

/// A made-up riff of four phrases, a blank line between them.
const _phrase = 'e|--3--5--|\nB|-5------|\nG|--------|';
const _riff = 'Intro\n$_phrase\n\n$_phrase\n\nVerse\n$_phrase\n\n$_phrase\n';

(String, String) _halves(String text) {
  final s = splitInHalf(text)!;
  return (text.substring(0, s.leftEnd), text.substring(s.rightStart));
}

void main() {
  group('splitInHalf', () {
    test('breaks at the blank line nearest the middle', () {
      final (left, right) = _halves(_riff);
      expect(left, 'Intro\n$_phrase\n\n$_phrase');
      expect(right, 'Verse\n$_phrase\n\n$_phrase\n');
    });

    test('never cuts a phrase: breaks between two that touch', () {
      const text = '$_phrase\n$_phrase';
      final (left, right) = _halves(text);
      expect(left, _phrase);
      expect(right, _phrase);
    });

    test('no blank line and only string lines: the middle line', () {
      const text = 'e|--1--|\nB|--2--|\nG|--3--|\nD|--4--|';
      final (left, right) = _halves(text);
      expect(left, 'e|--1--|\nB|--2--|');
      expect(right, 'G|--3--|\nD|--4--|');
    });

    test('a line starting with # starts the second column', () {
      const text = '$_phrase\n\n$_phrase\n\n$_phrase\n# Solo\n$_phrase';
      final (left, right) = _halves(text);
      expect(left, '$_phrase\n\n$_phrase\n\n$_phrase');
      expect(right, '# Solo\n$_phrase');
      // Of several, the one nearest the middle; one among the first three
      // lines isn't a break (the tab's heading).
      const marked =
          '# Intro\n$_phrase\n# Verse\n$_phrase\n'
          '$_phrase\n# Outro\n$_phrase\n$_phrase\n$_phrase\n$_phrase';
      expect(_halves(marked).$2, startsWith('# Outro'));
      expect(_halves('# Intro\n$_phrase\n\n$_phrase').$2, _phrase);
      // The first title, under a heading, stays in the first column though
      // nearest the middle; the second starts the second column.
      const headed =
          'A made-up riff\nby nobody\n# Intro\n$_phrase\n$_phrase\n'
          '$_phrase\n$_phrase\n# Outro';
      final (first, second) = _halves(headed);
      expect(first, startsWith('A made-up riff\nby nobody\n# Intro\n'));
      expect(second, '# Outro');
    });

    test('nothing to break: fewer than two lines with text', () {
      expect(splitInHalf(''), isNull);
      expect(splitInHalf('e|--3--|\n\n'), isNull);
    });
  });

  testWidgets('Columns shows the tab split in half, to read', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = Library(PlatformEventStore());
    await library.load();
    final event = await library.update(
      (await library.create(const [])).copyWith(tabText: _riff),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TabTextView(library: library, eventId: event.id),
        ),
      ),
    );

    final toggle = find.byKey(const Key('text-columns'));
    expect(toggle, findsOneWidget);
    // Named Columns, its icon two columns (not Material's three): two
    // bars turned upright, outlined while off.
    expect(
      find.byTooltip('Columns: show the tab in two columns, split in half'),
      findsOneWidget,
    );
    Finder icon(IconData data) => find.descendant(
      of: toggle,
      matching: find.descendant(
        of: find.byType(RotatedBox),
        matching: find.byIcon(data),
      ),
    );
    expect(icon(Icons.view_agenda_outlined), findsOneWidget);
    expect(find.byIcon(Icons.view_column_outlined), findsNothing);
    // First, an icon alone before the labelled buttons.
    expect(
      tester.getTopLeft(toggle).dx,
      lessThan(tester.getTopLeft(find.byIcon(Icons.copy)).dx),
    );
    expect(find.byKey(const Key('text-new-phrase')), findsOneWidget);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    // Filled while on.
    expect(icon(Icons.view_agenda), findsOneWidget);
    expect(
      find.byTooltip('Columns: back to one column, to edit'),
      findsOneWidget,
    );
    // No editor and no editing tools while it's on.
    expect(find.byType(TextField), findsNothing);
    expect(find.byKey(const Key('text-new-phrase')), findsNothing);
    final left = find.byKey(const Key('text-column-left'));
    final right = find.byKey(const Key('text-column-right'));
    expect(
      find.descendant(of: left, matching: find.textContaining('Intro')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: right, matching: find.textContaining('Verse')),
      findsOneWidget,
    );
    // Side by side.
    expect(
      tester.getTopLeft(right).dx,
      greaterThan(tester.getTopLeft(left).dx),
    );
    expect(tester.getTopLeft(right).dy, tester.getTopLeft(left).dy);

    // The line between them, dragged right, widens the left column and
    // narrows the right; a double tap puts it back in the middle. Never
    // past the least each keeps.
    final divider = find.byKey(const Key('text-columns-divider'));
    expect(divider, findsOneWidget);
    final width = tester.getSize(left).width;
    await tester.drag(divider, const Offset(200, 0));
    await tester.pumpAndSettle();
    // (Less the 20 px the test's drag first moves to get past the touch
    // slop, which the handle doesn't follow.)
    expect(tester.getSize(left).width, closeTo(width + 200 - 20, 1));
    expect(
      tester.getTopLeft(right).dx,
      closeTo(tester.getTopRight(left).dx + 12, 1),
    );
    await tester.drag(divider, const Offset(-3000, 0));
    await tester.pumpAndSettle();
    expect(tester.getSize(left).width, closeTo(80, 1));
    await tester.tap(divider);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(divider);
    await tester.pumpAndSettle();
    expect(tester.getSize(left).width, closeTo(width, 1));

    // Off again: back to the editor, the text unchanged.
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byKey(const Key('text-column-left')), findsNothing);
    expect(library.byId(event.id)!.tabText, _riff);
  });
}
