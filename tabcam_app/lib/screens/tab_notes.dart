import 'tab_editing.dart';

/// The tab with its notes' names where their frets were, for the Text
/// view's **Notes**: on each string line, every fret number becomes the
/// note it sounds, from the string's tuning, written in sharps (`C`,
/// `C#`, … `B`). [map] takes an offset in the tab to the same place in
/// [text] (the red notes stay on their notes).
typedef TabNotes = ({String text, int Function(int offset) map});

/// The twelve notes from C, in sharps.
const List<String> _names = [
  'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B', //
];

/// Each letter's note, from C.
const Map<String, int> _letters = {
  'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11, //
};

/// A string's name and its first bar, as `e|`, `B |`, `F#|` or `Eb|`.
final RegExp _named = RegExp(r'^\s*([A-Ga-g])([#b]?)\s*\|');

/// A string line, even a short one: dashes, or a name and a bar.
bool _isString(String line) => isTabLine(line) || _named.hasMatch(line);

/// The open strings of a phrase of [count] lines, top to bottom, when
/// they have no names: standard tuning, high E at the top (four or five
/// lines are a bass's, G D A E and B; seven, a seven-string guitar's low
/// B under the six). Null past seven: no tuning is assumed.
List<int>? _standard(int count) => switch (count) {
  4 => const [7, 2, 9, 4],
  5 => const [7, 2, 9, 4, 11],
  <= 6 => const [4, 11, 7, 2, 9, 4].sublist(0, count),
  7 => const [4, 11, 7, 2, 9, 4, 11],
  _ => null,
};

/// The note of a string's [name] (`e`, `D`, `F#`, `Bb`); null: none.
int? _openOf(String line) {
  final m = _named.firstMatch(line);
  if (m == null) return null;
  final letter = _letters[m.group(1)!.toUpperCase()]!;
  final accidental = switch (m.group(2)) {
    '#' => 1,
    'b' => -1,
    _ => 0,
  };
  return (letter + accidental) % 12;
}

/// The name of the note [fret] frets above open string [open].
String noteName(int open, int fret) => _names[(open + fret) % 12];

/// [tab] with its notes' names where their frets were ([TabNotes]). Each
/// string line is tuned by its name (`D|` a D), or else by its place in
/// its phrase, standard tuning ([_standard]). Only what's between the
/// line's name (or its start) and its last bar changes: a repeat count
/// after the closing bar (`|x3`) stays as it is. The layout is kept as
/// close as it can be: a name narrower than its fret is followed by
/// dashes (`12` on the high E: `E-`); a wider one (`F#` for `2`) takes the
/// dash after it, and only where there's none does the line grow by a
/// character. Frets over 36 aren't notes, and stay.
TabNotes tabNotes(String tab) {
  final lines = tab.split('\n');
  final out = StringBuffer();
  // For each offset in [tab], its offset in the text written.
  final map = List<int>.filled(tab.length + 1, 0);
  var from = 0;
  var row = 0;
  while (row < lines.length) {
    if (!_isString(lines[row])) {
      from = _copy(lines[row], from, out, map);
      if (row < lines.length - 1) from = _newline(from, out, map);
      row++;
      continue;
    }
    var last = row;
    while (last + 1 < lines.length && _isString(lines[last + 1])) {
      last++;
    }
    final standard = _standard(last - row + 1);
    for (var k = row; k <= last; k++) {
      final open = _openOf(lines[k]) ?? standard?[k - row];
      from = open == null
          ? _copy(lines[k], from, out, map)
          : _nameFrets(lines[k], open, from, out, map);
      if (k < lines.length - 1) from = _newline(from, out, map);
    }
    row = last + 1;
  }
  map[tab.length] = out.length;
  return (text: out.toString(), map: (int offset) => map[offset]);
}

int _copy(String line, int from, StringBuffer out, List<int> map) {
  for (var i = 0; i < line.length; i++) {
    map[from + i] = out.length;
    out.write(line[i]);
  }
  return from + line.length;
}

int _newline(int from, StringBuffer out, List<int> map) {
  map[from] = out.length;
  out.write('\n');
  return from + 1;
}

bool _isDigit(String c) => c.codeUnitAt(0) ^ 0x30 <= 9;

/// [line], tuned to [open], its frets named.
int _nameFrets(
  String line,
  int open,
  int from,
  StringBuffer out,
  List<int> map,
) {
  final start = _named.firstMatch(line)?.end ?? 0;
  final closing = line.lastIndexOf('|');
  final end = closing >= start ? closing : line.length;
  var i = 0;
  while (i < line.length) {
    if (i < start || i >= end || !_isDigit(line[i])) {
      map[from + i] = out.length;
      out.write(line[i]);
      i++;
      continue;
    }
    var j = i;
    while (j < end && _isDigit(line[j])) {
      j++;
    }
    final fret = int.parse(line.substring(i, j));
    final width = j - i;
    if (width > 2 || fret > 36) {
      for (var k = i; k < j; k++) {
        map[from + k] = out.length;
        out.write(line[k]);
      }
      i = j;
      continue;
    }
    final name = noteName(open, fret);
    for (var k = i; k < j; k++) {
      map[from + k] = out.length;
    }
    out.write(name);
    if (name.length < width) {
      out.write('-' * (width - name.length));
    } else if (name.length > width && j < end && line[j] == '-') {
      // The dash after it makes room: it's gone.
      map[from + j] = out.length;
      j++;
    }
    i = j;
  }
  return from + line.length;
}
