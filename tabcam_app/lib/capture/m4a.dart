import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'iso_boxes.dart';

/// The samples in an AAC-LC frame.
const aacFrameLength = 1024;

/// AAC-LC [frames] (raw access units, as WebCodecs' AudioEncoder makes
/// them, [aacFrameLength] samples each) at [sampleRate] with [channels],
/// in an M4A file (ISO base media, `M4A ` brand, one `mp4a` track, its
/// index before its data so it plays as it loads).
///
/// [config] is the encoder's decoder description: the AAC
/// AudioSpecificConfig, or an MPEG-4 ES descriptor that holds it
/// ([audioSpecificConfig]); made from the rate and channels when null or
/// when it holds none. The first [priming] samples are the encoder's
/// delay and [length] the samples that are sound (all the rest when
/// null): an edit list plays those only, so the file is as long as the
/// sound put in. Each frame is also marked as needing the one before it
/// to decode (a `roll` sample group, -1), as Apple's own MP4s are: without
/// it, Apple's decoders (Safari, AVFoundation) cut an AAC encoder's usual
/// delay themselves, and then the edit list's too, losing the sound's
/// first 2112 samples.
Uint8List m4aBytes(
  List<Uint8List> frames, {
  required int sampleRate,
  required int channels,
  Uint8List? config,
  int priming = 0,
  int? length,
}) {
  if (sampleRate <= 0 || channels <= 0) {
    throw ArgumentError('A sound needs a rate and channels');
  }
  final asc =
      (config == null ? null : audioSpecificConfig(config)) ??
      aacConfig(sampleRate, channels);
  final media = frames.length * aacFrameLength;
  final shown = (length ?? media - priming)
      .clamp(0, max(0, media - priming))
      .toInt();
  final data = frames.fold<int>(0, (n, f) => n + f.length);
  if (data > 0xffffffff - 0x100000) {
    throw StateError('The sound is too long for one M4A');
  }

  final mp4a = mp4aEntry(
    frames,
    sampleRate: sampleRate,
    channels: channels,
    config: asc,
  );

  Uint8List moov(int offset) => isoBox('moov', [
    isoFull('mvhd', [
      isoInt(0, 8), // created, modified
      isoInt(sampleRate, 4),
      isoInt(shown, 4),
      isoInt(0x10000, 4), // rate 1
      isoInt(0x100, 2), // volume 1
      isoInt(0, 10),
      isoMatrix,
      isoInt(0, 24),
      isoInt(2, 4), // the next track's ID
    ]),
    isoBox('trak', [
      isoFull('tkhd', flags: 3, [
        isoInt(0, 8),
        isoInt(1, 4), // its ID
        isoInt(0, 4),
        isoInt(shown, 4),
        isoInt(0, 8),
        isoInt(0, 4), // layer, alternate group
        isoInt(0x100, 2), // volume 1
        isoInt(0, 2),
        isoMatrix,
        isoInt(0, 8), // no width or height
      ]),
      isoBox('edts', [
        isoFull('elst', [
          isoInt(1, 4),
          isoInt(shown, 4),
          isoInt(priming, 4),
          isoInt(0x10000, 4), // rate 1
        ]),
      ]),
      isoBox('mdia', [
        isoFull('mdhd', [
          isoInt(0, 8),
          isoInt(sampleRate, 4),
          isoInt(media, 4),
          isoInt(0x55c4, 2), // 'und'
          isoInt(0, 2),
        ]),
        isoFull('hdlr', [
          isoInt(0, 4),
          ascii.encode('soun'),
          isoInt(0, 12),
          ascii.encode('SoundHandler\x00'),
        ]),
        isoBox('minf', [
          isoFull('smhd', [isoInt(0, 4)]),
          isoBox('dinf', [
            isoFull('dref', [
              isoInt(1, 4),
              isoFull('url ', flags: 1, []), // its data is in this file
            ]),
          ]),
          isoBox('stbl', [
            isoFull('stsd', [isoInt(1, 4), mp4a]),
            isoFull('stts', [
              isoInt(frames.isEmpty ? 0 : 1, 4),
              if (frames.isNotEmpty) ...[
                isoInt(frames.length, 4),
                isoInt(aacFrameLength, 4),
              ],
            ]),
            isoFull('stsc', [
              isoInt(frames.isEmpty ? 0 : 1, 4),
              if (frames.isNotEmpty) ...[
                isoInt(1, 4),
                isoInt(frames.length, 4),
                isoInt(1, 4),
              ],
            ]),
            isoFull('stsz', [
              isoInt(0, 4),
              isoInt(frames.length, 4),
              for (final f in frames) isoInt(f.length, 4),
            ]),
            // One chunk: all the frames, in the data box.
            isoFull('stco', [
              isoInt(frames.isEmpty ? 0 : 1, 4),
              if (frames.isNotEmpty) isoInt(offset, 4),
            ]),
            if (frames.isNotEmpty) ...[
              // Version 1: its entries' length, 2 bytes, a roll of -1.
              isoFull('sgpd', flags: 0x01000000, [
                ascii.encode('roll'),
                isoInt(2, 4),
                isoInt(1, 4),
                isoInt(0xffff, 2),
              ]),
              // All the frames in it.
              isoFull('sbgp', [
                ascii.encode('roll'),
                isoInt(1, 4),
                isoInt(frames.length, 4),
                isoInt(1, 4),
              ]),
            ],
          ]),
        ]),
      ]),
    ]),
  ]);

  final ftyp = isoBox('ftyp', [
    ascii.encode('M4A '),
    isoInt(0, 4),
    ascii.encode('M4A '),
    ascii.encode('isom'),
    ascii.encode('mp42'),
  ]);
  final index = moov(0).length;
  final out = BytesBuilder(copy: false)
    ..add(ftyp)
    ..add(moov(ftyp.length + index + 8))
    ..add(isoInt(8 + data, 4))
    ..add(ascii.encode('mdat'));
  for (final f in frames) {
    out.add(f);
  }
  return out.takeBytes();
}

/// The `mp4a` sample entry of AAC-LC [frames] at [sampleRate] with
/// [channels], its `esds` holding [config], the AudioSpecificConfig, and
/// the frames' bits a second (on average and at most over any second).
Uint8List mp4aEntry(
  List<Uint8List> frames, {
  required int sampleRate,
  required int channels,
  required Uint8List config,
}) {
  final asc = config;
  final media = frames.length * aacFrameLength;
  final data = frames.fold<int>(0, (n, f) => n + f.length);
  // Bits a second, on average and at most over any second.
  final seconds = media / sampleRate;
  final average = seconds == 0 ? 0 : (data * 8 / seconds).round();
  final window = max(1, (sampleRate / aacFrameLength).ceil());
  var most = 0;
  var sum = 0;
  for (var i = 0; i < frames.length; i++) {
    sum += frames[i].length;
    if (i >= window) sum -= frames[i - window].length;
    most = max(most, sum);
  }
  final largest = frames.fold<int>(0, (n, f) => max(n, f.length));

  final esds = isoFull('esds', [
    isoDescriptor(3, [
      isoInt(0, 2), // ES_ID
      isoInt(0, 1), // no dependency, URL or OCR stream
      isoDescriptor(4, [
        isoInt(0x40, 1), // MPEG-4 audio
        isoInt(0x15, 1), // an audio stream
        isoInt(largest, 3),
        isoInt(max(most * 8, average), 4),
        isoInt(average, 4),
        isoDescriptor(5, [asc]),
      ]),
      isoDescriptor(6, [isoInt(2, 1)]), // MP4's sync layer
    ]),
  ]);
  final mp4a = isoBox('mp4a', [
    isoInt(0, 6),
    isoInt(1, 2), // its data reference
    isoInt(0, 8),
    isoInt(channels, 2),
    isoInt(16, 2), // sample size
    isoInt(0, 4),
    isoInt(sampleRate < 0x10000 ? sampleRate << 16 : 0, 4),
    esds,
  ]);
  return mp4a;
}

/// Whether [description], an AudioEncoder's decoder description, is an
/// MPEG-4 ES descriptor (Apple's "magic cookie", which WebKit's encoder
/// gives) rather than an AudioSpecificConfig (Chrome's). No
/// AudioSpecificConfig starts with a byte below 8: that would be audio
/// object type 0, none.
bool isEsDescriptor(Uint8List description) =>
    description.isNotEmpty && description[0] < 8;

/// The AAC AudioSpecificConfig in [description], an AudioEncoder's
/// decoder description: itself where it is one; where it's an MPEG-4 ES
/// descriptor ([isEsDescriptor]), the DecoderSpecificInfo in its
/// DecoderConfigDescriptor. Null where it holds none (or is cut short).
Uint8List? audioSpecificConfig(Uint8List description) {
  if (description.isEmpty) return null;
  if (!isEsDescriptor(description)) return description;
  // Each descriptor: its tag, its size (7 bits a byte, at most 4), its
  // body. Null when [at] doesn't start a whole one.
  (int, int, int)? read(int at) {
    if (at >= description.length) return null;
    final tag = description[at++];
    var size = 0;
    for (var i = 0; i < 4; i++) {
      if (at >= description.length) return null;
      final b = description[at++];
      size = (size << 7) | (b & 0x7f);
      if (b & 0x80 == 0) break;
    }
    if (at + size > description.length) return null;
    return (tag, at, at + size);
  }

  // The descriptors from [at] to [end]: the first with [tag].
  (int, int)? find(int tag, int at, int end) {
    while (at < end) {
      final d = read(at);
      if (d == null || d.$3 > end) return null;
      if (d.$1 == tag) return (d.$2, d.$3);
      at = d.$3;
    }
    return null;
  }

  var (start, end) = (0, description.length);
  if (description[start] == 3) {
    // ES_Descriptor: its ID, flags, and what the flags say comes next.
    final es = find(3, 0, end);
    if (es == null || es.$2 - es.$1 < 3) return null;
    var at = es.$1 + 2;
    final flags = description[at++];
    if (flags & 0x80 != 0) at += 2; // the stream it depends on
    if (flags & 0x40 != 0) {
      if (at >= es.$2) return null;
      at += 1 + description[at]; // a URL
    }
    if (flags & 0x20 != 0) at += 2; // the OCR stream
    if (at >= es.$2) return null;
    (start, end) = (at, es.$2);
  }
  if (description[start] == 4) {
    // DecoderConfigDescriptor: 13 bytes, then its DecoderSpecificInfo.
    final config = find(4, start, end);
    if (config == null || config.$2 - config.$1 < 13) return null;
    (start, end) = (config.$1 + 13, config.$2);
  }
  final info = find(5, start, end);
  if (info == null || info.$1 == info.$2) return null;
  return Uint8List.fromList(description.sublist(info.$1, info.$2));
}

/// The AAC-LC AudioSpecificConfig for [sampleRate] and [channels] (1 to
/// 7, or 0 when the stream says).
Uint8List aacConfig(int sampleRate, int channels) {
  const rates = [
    96000, 88200, 64000, 48000, 44100, 32000, 24000, //
    22050, 16000, 12000, 11025, 8000, 7350,
  ];
  final index = rates.indexOf(sampleRate);
  final bits = <(int, int)>[
    (2, 5), // AAC LC
    if (index >= 0) (index, 4) else ...[(15, 4), (sampleRate, 24)],
    (channels, 4),
    (0, 3), // 1024 samples a frame, no core coder, no extension
  ];
  final count = bits.fold<int>(0, (n, b) => n + b.$2);
  final out = Uint8List((count + 7) ~/ 8);
  var at = 0;
  for (final (value, width) in bits) {
    for (var b = width - 1; b >= 0; b--) {
      if ((value >> b) & 1 == 1) out[at ~/ 8] |= 0x80 >> (at % 8);
      at++;
    }
  }
  return out;
}
