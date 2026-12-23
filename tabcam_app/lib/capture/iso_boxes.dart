import 'dart:convert';
import 'dart:typed_data';

/// The pieces of an ISO base media file (MP4, M4A): its boxes, written
/// here ([m4aBytes], [mp4Bytes]).

/// The unity matrix of a movie or a track header.
final isoMatrix = Uint8List.fromList([
  ...isoInt(0x10000, 4), ...isoInt(0, 4), ...isoInt(0, 4), //
  ...isoInt(0, 4), ...isoInt(0x10000, 4), ...isoInt(0, 4), //
  ...isoInt(0, 4), ...isoInt(0, 4), ...isoInt(0x40000000, 4),
]);

/// [value] as [bytes] big-endian bytes.
Uint8List isoInt(int value, int bytes) {
  final out = Uint8List(bytes);
  for (var i = bytes - 1; i >= 0; i--) {
    out[i] = value & 0xff;
    value >>= 8;
  }
  return out;
}

Uint8List isoJoin(List<Uint8List> parts) {
  final out = BytesBuilder(copy: false);
  for (final p in parts) {
    out.add(p);
  }
  return out.takeBytes();
}

/// A box: its size, its [type], then [parts].
Uint8List isoBox(String type, List<Uint8List> parts) {
  final body = isoJoin(parts);
  return isoJoin([isoInt(8 + body.length, 4), ascii.encode(type), body]);
}

/// A full box: a box whose body starts with a version (0) and [flags].
Uint8List isoFull(String type, List<Uint8List> parts, {int flags = 0}) =>
    isoBox(type, [isoInt(flags, 4), ...parts]);

/// An MPEG-4 descriptor: its [tag], its size (7 bits a byte), [parts].
Uint8List isoDescriptor(int tag, List<Uint8List> parts) {
  final body = isoJoin(parts);
  final size = <int>[];
  var n = body.length;
  do {
    size.insert(0, (n & 0x7f) | (size.isEmpty ? 0 : 0x80));
    n >>= 7;
  } while (n > 0);
  return isoJoin([
    Uint8List.fromList([tag, ...size]),
    body,
  ]);
}
