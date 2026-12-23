import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'iso_boxes.dart';
import 'm4a.dart';

/// A video frame as an H.264 encoder made it (WebCodecs' VideoEncoder,
/// its `avc` format: each NAL unit after its length): its [bytes], when
/// it shows ([micros], from the video's start) and whether it's a key
/// frame, one that needs no other to decode.
typedef Mp4Frame = ({Uint8List bytes, int micros, bool key});

/// The picture of an MP4 ([mp4Bytes]): H.264 [frames] in the order they
/// were encoded, which is the order they show (no frame is shown before
/// one encoded earlier: the Baseline profile), the first at 0; [width]
/// by [height] pixels; [config], the encoder's decoder description (an
/// `avcC` box's body, the AVCDecoderConfigurationRecord); and how long
/// it is ([micros]): the last frame shows until then.
class Mp4Picture {
  const Mp4Picture({
    required this.frames,
    required this.width,
    required this.height,
    required this.config,
    required this.micros,
  });

  final List<Mp4Frame> frames;
  final int width;
  final int height;
  final Uint8List config;
  final int micros;
}

/// The sound of an MP4 ([mp4Bytes]): AAC-LC [frames] at [sampleRate]
/// with [channels], as [m4aBytes] takes them ([config], [priming] and
/// [length] as there).
class Mp4Sound {
  const Mp4Sound({
    required this.frames,
    required this.sampleRate,
    required this.channels,
    this.config,
    this.priming = 0,
    this.length,
  });

  final List<Uint8List> frames;
  final int sampleRate;
  final int channels;
  final Uint8List? config;
  final int priming;
  final int? length;
}

/// The video track's ticks a second: 1/90000 s, the usual for video, so
/// a frame's time is at most 6 millionths of a second off.
const mp4VideoTicks = 90000;

/// How much of each track goes in a chunk: the two are written in turns,
/// half a second of the picture, then the sound that plays with it, so
/// a player reading the file as it loads has both.
const _chunkMicros = 500000;

/// [picture], with [sound] when there's one, in an MP4 file (ISO base
/// media: an `avc1` track, then an `mp4a` one), its index before its
/// data so it plays as it loads.
///
/// **Every frame shows at its own time**: the picture's frames are as
/// long as the encoder's times say (the next one's time less its own,
/// whatever the rate, steady or not), and the sound starts at the
/// file's start (an edit list skips the AAC encoder's delay, as in
/// [m4aBytes]), so picture and sound are in step by what the file says,
/// not by when either was recorded.
Uint8List mp4Bytes(Mp4Picture picture, {Mp4Sound? sound}) {
  final frames = picture.frames;
  if (frames.isEmpty) throw ArgumentError('A video needs a frame');
  if (picture.width <= 0 || picture.height <= 0) {
    throw ArgumentError('A video needs a size');
  }
  for (var i = 1; i < frames.length; i++) {
    if (frames[i].micros <= frames[i - 1].micros) {
      throw ArgumentError('The frames must be in the order they show');
    }
  }

  // The picture's times, in its track's ticks: each frame until the next.
  int ticks(int micros) => (micros * mp4VideoTicks / 1000000).round();
  final first = frames.first.micros;
  final at = [for (final f in frames) ticks(f.micros - first)];
  final videoTicks = max(at.last + 1, ticks(picture.micros));
  final lengths = [
    for (var i = 0; i < frames.length; i++)
      (i + 1 < frames.length ? at[i + 1] : videoTicks) - at[i],
  ];

  // The sound's.
  final aac = sound?.frames ?? const <Uint8List>[];
  final rate = sound?.sampleRate ?? 0;
  final hasSound = sound != null && aac.isNotEmpty;
  if (hasSound && (rate <= 0 || sound.channels <= 0)) {
    throw ArgumentError('A sound needs a rate and channels');
  }
  final media = aac.length * aacFrameLength;
  final priming = hasSound ? sound.priming.clamp(0, media).toInt() : 0;
  final shown = hasSound
      ? (sound.length ?? media - priming).clamp(0, media - priming).toInt()
      : 0;

  // The movie's own ticks: the sound's rate, so its length is told to
  // the sample; the picture's without sound.
  final movieTicks = hasSound ? rate : mp4VideoTicks;
  int inMovie(int value, int per) => (value * movieTicks / per).round();
  final videoLength = inMovie(videoTicks, mp4VideoTicks);
  final soundLength = shown;
  final movieLength = max(videoLength, soundLength);

  // The chunks, in the order they're written: each track's samples for
  // one stretch of [_chunkMicros], the picture's, then the sound's.
  final chunks = <({bool video, int from, int count})>[];
  var (v, a) = (0, 0);
  for (var end = _chunkMicros; v < frames.length || a < aac.length;) {
    final from = v;
    while (v < frames.length && frames[v].micros - first < end) {
      v++;
    }
    if (v > from) chunks.add((video: true, from: from, count: v - from));
    if (hasSound) {
      // The sound that has played by then (its delay isn't heard).
      final until = v >= frames.length
          ? aac.length
          : min(
              aac.length,
              ((end / 1000000 * rate + priming) / aacFrameLength).ceil(),
            );
      if (until > a) {
        chunks.add((video: false, from: a, count: until - a));
        a = until;
      }
    }
    end += _chunkMicros;
  }
  final data =
      frames.fold<int>(0, (n, f) => n + f.bytes.length) +
      aac.fold<int>(0, (n, f) => n + f.length);
  if (data > 0xffffffff - 0x1000000) {
    throw StateError('The video is too long for one MP4');
  }

  final avc1 = isoBox('avc1', [
    isoInt(0, 6),
    isoInt(1, 2), // its data reference
    isoInt(0, 16),
    isoInt(picture.width, 2),
    isoInt(picture.height, 2),
    isoInt(0x480000, 4), // 72 dots an inch, across and down
    isoInt(0x480000, 4),
    isoInt(0, 4),
    isoInt(1, 2), // a frame a sample
    isoInt(0, 32), // no compressor's name
    isoInt(0x18, 2), // colour, no alpha
    isoInt(0xffff, 2),
    isoBox('avcC', [picture.config]),
  ]);

  /// The tables that say where a track's samples are: which chunks they
  /// are in ([video]'s or the sound's, of [chunks]), each one's size,
  /// and where each chunk starts in the file ([offsets], one a chunk).
  List<Uint8List> where(bool video, List<int> sizes, List<int> offsets) {
    final own = [
      for (final c in chunks)
        if (c.video == video) c.count,
    ];
    // Runs of chunks with as many samples: the first of each run.
    final runs = <(int, int)>[];
    for (var i = 0; i < own.length; i++) {
      if (runs.isEmpty || runs.last.$2 != own[i]) runs.add((i + 1, own[i]));
    }
    return [
      isoFull('stsc', [
        isoInt(runs.length, 4),
        for (final (chunk, count) in runs) ...[
          isoInt(chunk, 4),
          isoInt(count, 4),
          isoInt(1, 4),
        ],
      ]),
      isoFull('stsz', [
        isoInt(0, 4),
        isoInt(sizes.length, 4),
        for (final s in sizes) isoInt(s, 4),
      ]),
      isoFull('stco', [
        isoInt(offsets.length, 4),
        for (final o in offsets) isoInt(o, 4),
      ]),
    ];
  }

  Uint8List track({
    required int id,
    required int length,
    required bool video,
    required List<Uint8List> edits,
    required Uint8List mdhd,
    required String handler,
    required String name,
    required Uint8List header,
    required List<Uint8List> table,
  }) => isoBox('trak', [
    isoFull('tkhd', flags: 3, [
      isoInt(0, 8),
      isoInt(id, 4),
      isoInt(0, 4),
      isoInt(length, 4),
      isoInt(0, 8),
      isoInt(0, 4), // layer, alternate group
      isoInt(video ? 0 : 0x100, 2), // volume
      isoInt(0, 2),
      isoMatrix,
      isoInt(video ? picture.width << 16 : 0, 4),
      isoInt(video ? picture.height << 16 : 0, 4),
    ]),
    ...edits,
    isoBox('mdia', [
      mdhd,
      isoFull('hdlr', [
        isoInt(0, 4),
        ascii.encode(handler),
        isoInt(0, 12),
        ascii.encode('$name\x00'),
      ]),
      isoBox('minf', [
        header,
        isoBox('dinf', [
          isoFull('dref', [
            isoInt(1, 4),
            isoFull('url ', flags: 1, []), // its data is in this file
          ]),
        ]),
        isoBox('stbl', table),
      ]),
    ]),
  ]);

  Uint8List mdhd(int ticks, int length) => isoFull('mdhd', [
    isoInt(0, 8),
    isoInt(ticks, 4),
    isoInt(length, 4),
    isoInt(0x55c4, 2), // 'und'
    isoInt(0, 2),
  ]);

  // The frames' lengths, as runs of frames as long.
  final runs = <(int, int)>[];
  for (final l in lengths) {
    if (runs.isNotEmpty && runs.last.$2 == l) {
      runs[runs.length - 1] = (runs.last.$1 + 1, l);
    } else {
      runs.add((1, l));
    }
  }
  final keys = [
    for (final (i, f) in frames.indexed)
      if (f.key) i + 1,
  ];

  Uint8List moov(int offset) {
    // Where each chunk starts, as they're written one after another.
    final videoOffsets = <int>[];
    final soundOffsets = <int>[];
    var at = offset;
    for (final c in chunks) {
      (c.video ? videoOffsets : soundOffsets).add(at);
      for (var i = c.from; i < c.from + c.count; i++) {
        at += c.video ? frames[i].bytes.length : aac[i].length;
      }
    }
    return isoBox('moov', [
      isoFull('mvhd', [
        isoInt(0, 8), // created, modified
        isoInt(movieTicks, 4),
        isoInt(movieLength, 4),
        isoInt(0x10000, 4), // rate 1
        isoInt(0x100, 2), // volume 1
        isoInt(0, 10),
        isoMatrix,
        isoInt(0, 24),
        isoInt(hasSound ? 3 : 2, 4), // the next track's ID
      ]),
      track(
        id: 1,
        length: videoLength,
        video: true,
        edits: const [],
        mdhd: mdhd(mp4VideoTicks, videoTicks),
        handler: 'vide',
        name: 'VideoHandler',
        header: isoFull('vmhd', flags: 1, [isoInt(0, 8)]),
        table: [
          isoFull('stsd', [isoInt(1, 4), avc1]),
          isoFull('stts', [
            isoInt(runs.length, 4),
            for (final (count, length) in runs) ...[
              isoInt(count, 4),
              isoInt(length, 4),
            ],
          ]),
          // The key frames (left out, every frame is one).
          if (keys.length < frames.length)
            isoFull('stss', [
              isoInt(keys.length, 4),
              for (final k in keys) isoInt(k, 4),
            ]),
          ...where(true, [
            for (final f in frames) f.bytes.length,
          ], videoOffsets),
        ],
      ),
      if (hasSound)
        track(
          id: 2,
          length: soundLength,
          video: false,
          edits: [
            isoBox('edts', [
              isoFull('elst', [
                isoInt(1, 4),
                isoInt(shown, 4),
                isoInt(priming, 4),
                isoInt(0x10000, 4), // rate 1
              ]),
            ]),
          ],
          mdhd: mdhd(rate, media),
          handler: 'soun',
          name: 'SoundHandler',
          header: isoFull('smhd', [isoInt(0, 4)]),
          table: [
            isoFull('stsd', [
              isoInt(1, 4),
              mp4aEntry(
                aac,
                sampleRate: rate,
                channels: sound.channels,
                config:
                    (sound.config == null
                        ? null
                        : audioSpecificConfig(sound.config!)) ??
                    aacConfig(rate, sound.channels),
              ),
            ]),
            isoFull('stts', [
              isoInt(1, 4),
              isoInt(aac.length, 4),
              isoInt(aacFrameLength, 4),
            ]),
            ...where(false, [for (final f in aac) f.length], soundOffsets),
            // Each frame needs the one before it ([m4aBytes]).
            isoFull('sgpd', flags: 0x01000000, [
              ascii.encode('roll'),
              isoInt(2, 4),
              isoInt(1, 4),
              isoInt(0xffff, 2),
            ]),
            isoFull('sbgp', [
              ascii.encode('roll'),
              isoInt(1, 4),
              isoInt(aac.length, 4),
              isoInt(1, 4),
            ]),
          ],
        ),
    ]);
  }

  final ftyp = isoBox('ftyp', [
    ascii.encode('isom'),
    isoInt(0x200, 4),
    ascii.encode('isom'),
    ascii.encode('iso2'),
    ascii.encode('avc1'),
    ascii.encode('mp41'),
  ]);
  final index = moov(0).length;
  final out = BytesBuilder(copy: false)
    ..add(ftyp)
    ..add(moov(ftyp.length + index + 8))
    ..add(isoInt(8 + data, 4))
    ..add(ascii.encode('mdat'));
  for (final c in chunks) {
    for (var i = c.from; i < c.from + c.count; i++) {
      out.add(c.video ? frames[i].bytes : aac[i]);
    }
  }
  return out.takeBytes();
}
