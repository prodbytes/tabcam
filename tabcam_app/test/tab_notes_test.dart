import 'package:flutter_test/flutter_test.dart';
import 'package:tabcam_app/screens/tab_notes.dart';

void main() {
  group('tabNotes', () {
    test('standard tuning by name: each fret its note, the layout kept', () {
      const tab =
          'e|-----0-----3--|\n'
          'B|---1-----1----|\n'
          'G|-0---------2--|\n'
          'D|--------------|\n'
          'A|--------------|\n'
          'E|--------------|';
      expect(
        tabNotes(tab).text,
        'e|-----E-----G--|\n'
        'B|---C-----C----|\n'
        'G|-G---------A--|\n'
        'D|--------------|\n'
        'A|--------------|\n'
        'E|--------------|',
      );
    });

    test('the tuning at the line\'s start: drop D, an Eb', () {
      const tab =
          'Eb|--0--|\n'
          'D|--0-2--|';
      expect(tabNotes(tab).text, 'Eb|--D#-|\nD|--D-E--|');
    });

    test('no names: standard tuning by place, high E on top', () {
      const tab =
          '---3---\n'
          '---0---\n'
          '---0---\n'
          '---0---\n'
          '---2---\n'
          '---3---';
      expect(
        tabNotes(tab).text,
        '---G---\n'
        '---B---\n'
        '---G---\n'
        '---D---\n'
        '---B---\n'
        '---G---',
      );
    });

    test('a bass\'s four lines: G D A E', () {
      expect(
        tabNotes('---2---\n---2---\n---0---\n---3---').text,
        '---A---\n---E---\n---A---\n---G---',
      );
    });

    test('a wide name takes the dash after it; a narrow one, dashes', () {
      // 2 on the high E is F#; 12 is E.
      expect(tabNotes('e|--2--12--|').text, 'e|--F#-E---|');
      // No dash after it: the line grows.
      expect(tabNotes('e|--2h4--|').text, 'e|--F#hG#-|');
    });

    test('techniques and text stay; past the closing bar too', () {
      const tab =
          'Riff A\n'
          'e|--5b7r5--|x3\n'
          'B|--5/7----|';
      expect(
        tabNotes(tab).text,
        'Riff A\n'
        'e|--AbBrA--|x3\n'
        'B|--E/F#---|',
      );
    });

    test('map: an offset in the tab to the same note in the text', () {
      const tab = 'e|--2--12--|';
      final notes = tabNotes(tab);
      expect(notes.text.substring(notes.map(4), notes.map(5)), 'F#');
      expect(notes.text.substring(notes.map(7), notes.map(9)), 'E-');
      expect(notes.map(tab.length), notes.text.length);
    });
  });

  group('tabIntervals', () {
    test('a chord counts from its lowest string: B major, B is I', () {
      const tab =
          'e|--2--|\n'
          'B|--4--|\n'
          'G|--4--|\n'
          'D|--4--|\n'
          'A|--2--|\n'
          'E|-----|';
      expect(
        tabIntervals(tab).text,
        'e|--V--|\n'
        'B|--III|\n'
        'G|--I--|\n'
        'D|--V--|\n'
        'A|--I--|\n'
        'E|-----|',
      );
    });

    test('each chord its own root: C, then G', () {
      const tab =
          'e|-0-3-|\n'
          'B|-1-0-|\n'
          'G|-0-0-|\n'
          'D|-2-0-|\n'
          'A|-3-2-|\n'
          'E|---3-|';
      // III takes the dash after it but leaves one before the next note;
      // the phrase grows by two on every line, so it stays lined up.
      expect(
        tabIntervals(tab).text,
        'e|-III-I--|\n'
        'B|-I---III|\n'
        'G|-V---I--|\n'
        'D|-III-V--|\n'
        'A|-I---III|\n'
        'E|-----I--|',
      );
    });

    test('a note alone counts from the last chord\'s root, before any '
        'chord from the first note; the phrase grows on all its lines', () {
      const tab =
          'e|--0-----|\n'
          'B|--2--3--|\n'
          'G|--2-----|\n'
          'D|--2-----|\n'
          'A|--0-----|\n'
          'E|--------|';
      // A major, then a D (IV) alone.
      expect(
        tabIntervals(tab).text,
        'e|--V------|\n'
        'B|--III-IV-|\n'
        'G|--I------|\n'
        'D|--V------|\n'
        'A|--I------|\n'
        'E|---------|',
      );
      // An A picked one string at a time: the first note is I.
      const arpeggio =
          'e|-----------|\n'
          'B|-----------|\n'
          'G|-----2-----|\n'
          'D|---2---2---|\n'
          'A|-0-------0-|\n'
          'E|-----------|';
      expect(
        tabIntervals(arpeggio).text,
        'e|-----------|\n'
        'B|-----------|\n'
        'G|-----I-----|\n'
        'D|---V---V---|\n'
        'A|-I-------I-|\n'
        'E|-----------|',
      );
    });

    test('the root carries on to the next phrase; the tuning by name', () {
      const tab =
          'D|--0--|\n'
          'A|--0--|\n'
          'D|--0--|\n'
          '\n'
          'D|--2--|';
      // Drop-D power chord: D is I, A is V; then E alone, II.
      expect(
        tabIntervals(tab).text,
        'D|--I--|\n'
        'A|--V--|\n'
        'D|--I--|\n'
        '\n'
        'D|--II-|',
      );
    });

    test('all twelve, flat but for the tritone', () {
      expect(
        [for (var n = 0; n < 12; n++) intervalName(4, (4 + n) % 12)],
        [
          'I', 'bII', 'II', 'bIII', 'III', 'IV', '#IV', 'V', 'bVI', 'VI', //
          'bVII', 'VII',
        ],
      );
    });

    test('map: an offset in the tab to the same note in the text', () {
      const tab = 'e|-0-3-|\nB|-1-0-|\nG|-0-0-|\nD|-2-0-|\nA|-3-2-|\nE|---3-|';
      final shown = tabIntervals(tab);
      // The high E's 3 (G over the G chord's root): I.
      expect(shown.text.substring(shown.map(5), shown.map(5) + 1), 'I');
      expect(shown.map(tab.length), shown.text.length);
    });
  });

  test('Notes goes from the frets to the notes, the intervals and back', () {
    expect(TabNotation.frets.next, TabNotation.notes);
    expect(TabNotation.notes.next, TabNotation.intervals);
    expect(TabNotation.intervals.next, TabNotation.frets);
    expect(TabNotation.frets.show('e|-0-|'), isNull);
    expect(TabNotation.notes.show('e|-0-|')!.text, 'e|-E-|');
    expect(TabNotation.intervals.show('e|-0-|')!.text, 'e|-I-|');
  });
}
