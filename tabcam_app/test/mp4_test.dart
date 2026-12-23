import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabcam_app/capture/m4a.dart';
import 'package:tabcam_app/capture/mp4.dart';

/// A box read back: its type, and where its body starts and ends.
typedef Box = ({String type, int from, int to});

/// The boxes one after another in [bytes] from [from] to [to].
List<Box> boxes(Uint8List bytes, [int from = 0, int? to]) {
  final end = to ?? bytes.length;
  final data = ByteData.sublistView(bytes);
  final out = <Box>[];
  var at = from;
  while (at < end) {
    final size = data.getUint32(at);
    expect(size, greaterThanOrEqualTo(8));
    expect(at + size, lessThanOrEqualTo(end));
    out.add((
      type: String.fromCharCodes(bytes.sublist(at + 4, at + 8)),
      from: at + 8,
      to: at + size,
    ));
    at += size;
  }
  expect(at, end);
  return out;
}

/// The box at [path] inside [inside] (the whole file when null).
Box find(Uint8List bytes, List<String> path, [Box? inside]) {
  var box = inside;
  for (final type in path) {
    final children = box == null
        ? boxes(bytes)
        : boxes(bytes, box.from, box.to);
    box = children.firstWhere(
      (b) => b.type == type,
      orElse: () => fail('no $type in ${children.map((b) => b.type)}'),
    );
  }
  return box!;
}

/// A track read back: its tables, as the players read them.
class Track {
  Track(this.bytes, this.trak);
  final Uint8List bytes;
  final Box trak;

  late final ByteData _data = ByteData.sublistView(bytes);
  Box _in(List<String> path) => find(bytes, path, trak);
  Box get _stbl => _in(['mdia', 'minf', 'stbl']);
  int _u32(Box box, int at) => _data.getUint32(box.from + at);

  String get handler {
    final hdlr = _in(['mdia', 'hdlr']);
    return String.fromCharCodes(bytes.sublist(hdlr.from + 8, hdlr.from + 12));
  }

  /// Its ticks a second, and its length in them.
  (int, int) get clock {
    final mdhd = _in(['mdia', 'mdhd']);
    return (_u32(mdhd, 12), _u32(mdhd, 16));
  }

  /// Its length in the movie's ticks.
  int get length => _u32(_in(['tkhd']), 20);

  /// Each sample's length, in its ticks.
  List<int> get lengths {
    final stts = find(bytes, ['stts'], _stbl);
    return [
      for (var i = 0; i < _u32(stts, 4); i++)
        for (var n = 0; n < _u32(stts, 8 + 8 * i); n++) _u32(stts, 12 + 8 * i),
    ];
  }

  List<int> get sizes {
    final stsz = find(bytes, ['stsz'], _stbl);
    return [for (var i = 0; i < _u32(stsz, 8); i++) _u32(stsz, 12 + 4 * i)];
  }

  /// The key samples (from 1); null: every one is.
  List<int>? get keys {
    final stss = boxes(
      bytes,
      _stbl.from,
      _stbl.to,
    ).where((b) => b.type == 'stss').firstOrNull;
    if (stss == null) return null;
    return [for (var i = 0; i < _u32(stss, 4); i++) _u32(stss, 8 + 4 * i)];
  }

  /// Where each sample is in the file, worked out as a player does: from
  /// the chunks' offsets, how many samples each has, and their sizes.
  List<int> get offsets {
    final stsc = find(bytes, ['stsc'], _stbl);
    final stco = find(bytes, ['stco'], _stbl);
    final chunks = _u32(stco, 4);
    final runs = [
      for (var i = 0; i < _u32(stsc, 4); i++)
        (_u32(stsc, 8 + 12 * i), _u32(stsc, 12 + 12 * i)),
    ];
    final sizes = this.sizes;
    final out = <int>[];
    var sample = 0;
    for (var chunk = 1; chunk <= chunks; chunk++) {
      final count = runs.lastWhere((r) => r.$1 <= chunk).$2;
      var at = _u32(stco, 8 + 4 * (chunk - 1));
      for (var i = 0; i < count; i++) {
        out.add(at);
        at += sizes[sample++];
      }
    }
    expect(sample, sizes.length);
    return out;
  }

  /// Its edit: how much plays, in the movie's ticks, and from where in
  /// its own; null with none.
  (int, int)? get edit {
    final edts = boxes(
      bytes,
      trak.from,
      trak.to,
    ).where((b) => b.type == 'edts').firstOrNull;
    if (edts == null) return null;
    final elst = find(bytes, ['elst'], edts);
    return (_u32(elst, 8), _u32(elst, 12));
  }
}

List<Track> tracks(Uint8List bytes) => [
  for (final b in boxes(
    bytes,
    find(bytes, ['moov']).from,
    find(bytes, ['moov']).to,
  ))
    if (b.type == 'trak') Track(bytes, b),
];

/// A made-up frame: [length] bytes, each [fill].
Uint8List filled(int length, int fill) =>
    Uint8List(length)..fillRange(0, length, fill);

void main() {
  // Frames at an unsteady rate, as a camera in poor light gives them:
  // 0, 61, 106, 173 ms… each a different size, told apart by its bytes.
  const times = [0, 61000, 106000, 173000, 600000, 661000, 1234567];
  final picture = Mp4Picture(
    frames: [
      for (final (i, t) in times.indexed)
        (bytes: filled(100 + i, i + 1), micros: t, key: i == 0 || i == 4),
    ],
    width: 1280,
    height: 720,
    config: Uint8List.fromList([1, 0x42, 0xe0, 0x1f, 0xff, 0xe0, 0]),
    micros: 1500000,
  );

  test('each frame as long as the next one\'s time says, to the tick', () {
    final bytes = mp4Bytes(picture);
    expect(boxes(bytes).map((b) => b.type), ['ftyp', 'moov', 'mdat']);
    final [video] = tracks(bytes);
    expect(video.handler, 'vide');
    expect(video.clock, (mp4VideoTicks, 135000));
    // Without sound the movie counts in the picture's ticks.
    expect(video.length, 135000);
    final lengths = video.lengths;
    expect(lengths.length, times.length);
    // Where each frame starts: its own time, at most half a tick off.
    var at = 0;
    for (final (i, t) in times.indexed) {
      expect(at / mp4VideoTicks, closeTo(t / 1e6, 0.5 / mp4VideoTicks));
      at += lengths[i];
    }
    // The last shows until the video's end.
    expect(at, 135000);
    expect(video.keys, [1, 5]);
    expect(video.edit, isNull);
  });

  test('each frame is where the tables say, the picture\'s and the '
      'sound\'s in turns', () {
    // 1.5 s of sound at 44.1 kHz: 66 frames with 2112 of delay first.
    final aac = [for (var i = 0; i < 67; i++) filled(20 + i % 7, 200 + i % 50)];
    final bytes = mp4Bytes(
      picture,
      sound: Mp4Sound(
        frames: aac,
        sampleRate: 44100,
        channels: 2,
        priming: 2112,
        length: 66150,
      ),
    );
    final [video, sound] = tracks(bytes);
    expect(sound.handler, 'soun');
    final mdat = find(bytes, ['mdat']);
    // Every sample's bytes are its frame's, inside the data box.
    void same(Track track, List<Uint8List> frames) {
      final offsets = track.offsets;
      expect(track.sizes, [for (final f in frames) f.length]);
      for (final (i, f) in frames.indexed) {
        expect(offsets[i], greaterThanOrEqualTo(mdat.from));
        expect(offsets[i] + f.length, lessThanOrEqualTo(mdat.to));
        expect(
          bytes.sublist(offsets[i], offsets[i] + f.length),
          f,
          reason: '$i',
        );
      }
    }

    same(video, [for (final f in picture.frames) f.bytes]);
    same(sound, aac);
    // All of it, and nothing else, is in the data box.
    expect(
      mdat.to - mdat.from,
      picture.frames.fold<int>(0, (n, f) => n + f.bytes.length) +
          aac.fold<int>(0, (n, f) => n + f.length),
    );
    // In turns: the first half second's frames (four), then the sound
    // that plays with them, before the fifth frame.
    final v = video.offsets, s = sound.offsets;
    expect(v[3], lessThan(s[0]));
    expect(s[0], lessThan(v[4]));
    // The sound for that half second, and its delay: 22050 + 2112
    // samples, 24 frames.
    expect(s[23], lessThan(v[4]));
    expect(s[24], greaterThan(v[4]));

    // The movie counts in the sound's samples: the sound plays from
    // past its delay, as long as it is, to the sample; the picture as
    // long as it was said to be.
    expect(sound.clock, (44100, 67 * aacFrameLength));
    expect(sound.edit, (66150, 2112));
    expect(sound.length, 66150);
    expect(video.length, 66150);
    expect(sound.lengths, everyElement(aacFrameLength));
  });

  test('frames out of order, or none, are refused', () {
    expect(
      () => mp4Bytes(
        Mp4Picture(
          frames: [
            (bytes: filled(4, 1), micros: 0, key: true),
            (bytes: filled(4, 2), micros: 66000, key: false),
            (bytes: filled(4, 3), micros: 33000, key: false),
          ],
          width: 2,
          height: 2,
          config: Uint8List(4),
          micros: 100000,
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => mp4Bytes(
        Mp4Picture(
          frames: const [],
          width: 2,
          height: 2,
          config: Uint8List(4),
          micros: 100000,
        ),
      ),
      throwsArgumentError,
    );
  });

  test('a first frame told late still starts the video, the rest as far '
      'after it', () {
    final bytes = mp4Bytes(
      Mp4Picture(
        frames: [
          (bytes: filled(4, 1), micros: 20000, key: true),
          (bytes: filled(4, 2), micros: 120000, key: false),
        ],
        width: 2,
        height: 2,
        config: Uint8List(4),
        micros: 500000,
      ),
    );
    expect(tracks(bytes).single.lengths, [9000, 36000]);
  });
}
