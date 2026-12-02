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
}
