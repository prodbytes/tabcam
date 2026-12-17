import 'tab_editing.dart';

/// The tab with its notes' names where their frets were, for the Text
/// view's **Notes**: on each string line, every fret number becomes the
/// note it sounds, from the string's tuning, written in sharps (`C`,
/// `C#`, … `B`). [map] takes an offset in the tab to the same place in
/// [text] (the red notes stay on their notes).
typedef TabNotes = ({String text, int Function(int offset) map});

/// How the Text view's **Notes** shows the tab, one tap to the next: its
/// frets as written, the notes' names ([tabNotes]) or their intervals
/// ([tabIntervals]).
enum TabNotation {
  frets,
  notes,
  intervals;

  /// The one a tap goes to: frets, notes, intervals, and back.
  TabNotation get next => values[(index + 1) % values.length];

  /// [tab] as this shows it; null for the frets (the tab itself).
  TabNotes? show(String tab) => switch (this) {
    frets => null,
    notes => tabNotes(tab),
    intervals => tabIntervals(tab),
  };
}

/// The twelve notes from C, in sharps.
const List<String> _names = [
  'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B', //
];

/// The intervals from a root, in Roman numerals (not to be mistaken for
/// frets), flat but for the tritone: I, bII, II, bIII, III, IV, #IV, V,
/// bVI, VI, bVII, VII.
const List<String> _degrees = [
  'I', 'bII', 'II', 'bIII', 'III', 'IV', '#IV', 'V', 'bVI', 'VI', 'bVII', //
  'VII',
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

/// The interval from note [root] up to note [note] (both 0–11, from C),
/// in Roman numerals ([_degrees]).
String intervalName(int root, int note) => _degrees[(note - root) % 12];

/// A fret on a string line that names a note: on line [line] of the tab,
/// from [start] to [end] (its digits), sounding [note] (0–11, from C).
typedef _Fret = ({int line, int start, int end, int note});

/// [tab] with its notes' names where their frets were ([TabNotes]). Each
/// string line is tuned by its name (`D|` a D), or else by its place in
/// its phrase, standard tuning ([_standard]). Only what's between the
/// line's name (or its start) and its last bar changes: a repeat count
/// after the closing bar (`|x3`) stays as it is. The layout is kept as
/// close as it can be: a name narrower than its fret is followed by
/// dashes (`12` on the high E: `E-`); a wider one (`F#` for `2`) takes the
/// dash after it, and only where there's none does the line grow by a
/// character. Frets over 36 aren't notes, and stay.
TabNotes tabNotes(String tab) => _rename(tab, (frets) {
  return {for (final f in frets) (f.line, f.start): _names[f.note]};
});

/// [tab] with its notes' intervals where their frets were, for the Text
/// view's **Notes**, third tap: each note's interval from its chord's
/// root, in Roman numerals (`I`, `bIII`, `#IV`, `V`, [intervalName]), so
/// they aren't mistaken for frets. The notes come from the strings'
/// tuning, as [tabNotes]'s do. A chord is the notes of a phrase played
/// together (their frets in the same columns, on two strings or more),
/// and its root is the note on its lowest string: in a B major chord
/// (x24442) the B on the fifth string's second fret is I, the F#s are V
/// and the D# III. A note played alone counts from the last chord's root
/// (the tab's chords carry on from phrase to phrase); before the tab's
/// first chord, from the first note. The layout is kept as [tabNotes]
/// keeps it, a wider name taking the dashes after it.
TabNotes tabIntervals(String tab) {
  int? root;
  return _rename(tab, (frets) {
    final names = <(int, int), String>{};
    final sorted = [...frets]..sort((a, b) => a.start.compareTo(b.start));
    var i = 0;
    while (i < sorted.length) {
      // The frets played together: their columns overlap.
      var j = i + 1;
      var end = sorted[i].end;
      while (j < sorted.length && sorted[j].start < end) {
        if (sorted[j].end > end) end = sorted[j].end;
        j++;
      }
      final group = sorted.sublist(i, j);
      if (group.length > 1) {
        // The lowest string is the line lowest in the phrase.
        root = group.reduce((a, b) => b.line > a.line ? b : a).note;
      }
      root ??= group.first.note;
      for (final f in group) {
        names[(f.line, f.start)] = intervalName(root!, f.note);
      }
      i = j;
    }
    return names;
  });
}

/// [tab] with the frets of its string lines named by [name], given a
/// phrase's frets ([_Fret]) and returning each one's name by its line
/// and start; the rest as it is ([TabNotes]). Each string line is tuned
/// by its name (`D|` a D), or else by its place in its phrase, standard
/// tuning ([_standard]); the phrases are named in order, top to bottom.
TabNotes _rename(
  String tab,
  Map<(int, int), String> Function(List<_Fret> frets) name,
) {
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
    final frets = [
      for (var k = row; k <= last; k++)
        if (_openOf(lines[k]) ?? standard?[k - row] case final open?)
          ..._fretsOf(lines[k], k, open),
    ];
    final names = name(frets);
    final room = _room(lines, row, last, frets, names);
    for (var k = row; k <= last; k++) {
      from = _nameFrets(lines[k], k, names, room, from, out, map);
      if (k < lines.length - 1) from = _newline(from, out, map);
    }
    row = last + 1;
  }
  map[tab.length] = out.length;
  return (text: out.toString(), map: (int offset) => map[offset]);
}

/// How a phrase makes room for names wider than their frets: the dashes
/// each fret's name takes after it ([eaten], by line and start), and the
/// dashes each line gets ([grow], by line, then by the place in the line
/// before which they go).
typedef _Room = ({Map<(int, int), int> eaten, Map<int, Map<int, int>> grow});

/// Room for [names] wider than their frets in the phrase on lines
/// [first] to [last] ([_Room]): each
/// takes the dashes after it, but leaves one before a note that follows
/// (so two names don't run together). What that can't make room for, the
/// phrase grows by, on all its lines at once, so its columns stay lined
/// up: dashes go in after the fret (after the dashes it took) on its
/// line, and at the same place on the others.
_Room _room(
  List<String> lines,
  int first,
  int last,
  List<_Fret> frets,
  Map<(int, int), String> names,
) {
  final eaten = <(int, int), int>{};
  // By the place a fret ended: what its name still needs, and on its
  // line, how much and where it already went.
  final needed = <int, int>{};
  final own = <int, Map<int, ({int rest, int at})>>{};
  for (final f in frets) {
    final name = names[(f.line, f.start)];
    if (name == null) continue;
    final extra = name.length - (f.end - f.start);
    if (extra <= 0) continue;
    final line = lines[f.line];
    final (_, end) = _span(line);
    var dashes = 0;
    while (f.end + dashes < end && line[f.end + dashes] == '-') {
      dashes++;
    }
    final next = f.end + dashes;
    final spare = next < end && _isDigit(line[next]) && dashes > 0
        ? dashes - 1
        : dashes;
    final take = extra < spare ? extra : spare;
    if (take > 0) eaten[(f.line, f.start)] = take;
    final rest = extra - take;
    if (rest > (needed[f.end] ?? 0)) needed[f.end] = rest;
    (own[f.line] ??= {})[f.end] = (rest: rest, at: f.end + take);
  }
  final grow = <int, Map<int, int>>{};
  for (final MapEntry(key: column, value: n) in needed.entries) {
    if (n <= 0) continue;
    for (var k = first; k <= last; k++) {
      final line = lines[k];
      final mine = own[k]?[column];
      var at = mine?.at ?? column;
      final add = n - (mine?.rest ?? 0);
      // Not past the line's last bar (a repeat count after it stays).
      if (add <= 0 || at > _span(line).$2) continue;
      // Not inside a fret's digits.
      while (at < line.length &&
          at > 0 &&
          _isDigit(line[at]) &&
          _isDigit(line[at - 1])) {
        at++;
      }
      final row = grow[k] ??= {};
      row[at] = (row[at] ?? 0) + add;
    }
  }
  return (eaten: eaten, grow: grow);
}

/// Where [line]'s frets can be (between its name, or its start, and its
/// last bar: a repeat count after it, `|x3`, isn't one).
(int, int) _span(String line) {
  final start = _named.firstMatch(line)?.end ?? 0;
  final closing = line.lastIndexOf('|');
  return (start, closing >= start ? closing : line.length);
}

/// The frets of string line [line] (line [k] of the tab), tuned to
/// [open], that name notes: up to two digits, up to fret 36.
List<_Fret> _fretsOf(String line, int k, int open) {
  final (start, end) = _span(line);
  final frets = <_Fret>[];
  var i = start;
  while (i < end) {
    if (!_isDigit(line[i])) {
      i++;
      continue;
    }
    var j = i;
    while (j < end && _isDigit(line[j])) {
      j++;
    }
    final fret = int.parse(line.substring(i, j));
    if (j - i <= 2 && fret <= 36) {
      frets.add((line: k, start: i, end: j, note: (open + fret) % 12));
    }
    i = j;
  }
  return frets;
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

/// [line] (line [k] of the tab), its frets in [names] (by line and
/// start) written as their names, the rest as it is. A name narrower
/// than its fret is followed by dashes; a wider one takes the dashes
/// after it, and the line grows, as [room] says ([_room]).
int _nameFrets(
  String line,
  int k,
  Map<(int, int), String> names,
  _Room room,
  int from,
  StringBuffer out,
  List<int> map,
) {
  final grow = room.grow[k] ?? const <int, int>{};
  void pad(int at) {
    final n = grow[at];
    if (n == null) return;
    out.write((at < line.length && line[at] == ' ' ? ' ' : '-') * n);
  }

  final (_, end) = _span(line);
  var i = 0;
  while (i < line.length) {
    pad(i);
    final name = names[(k, i)];
    if (name == null) {
      map[from + i] = out.length;
      out.write(line[i]);
      i++;
      continue;
    }
    var j = i;
    while (j < end && _isDigit(line[j])) {
      j++;
    }
    final width = j - i;
    for (var m = i; m < j; m++) {
      if (m > i) pad(m);
      map[from + m] = out.length;
    }
    out.write(name);
    if (name.length < width) {
      out.write('-' * (width - name.length));
    }
    // The dashes after it it takes: they're gone.
    final take = room.eaten[(k, i)] ?? 0;
    for (var m = j; m < j + take; m++) {
      if (m > j) pad(m);
      map[from + m] = out.length;
    }
    i = j + take;
  }
  pad(line.length);
  return from + line.length;
}
