import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../library/library.dart';
import '../library/meta_names.dart';

/// How many of a capture's takes are kept as Cam saves new ones: the last
/// [last] (by when each was made; the takes the user keeps besides them),
/// the older ones going to the capture's Deleted (`Library.pruneTakes`).
/// Picked on the sidebar's Takes heading, from [choices] or all (null),
/// and kept on this device (the library's `takes` meta file); 10 until
/// the user picks.
class KeepTakes extends ChangeNotifier {
  KeepTakes._(this.library);

  static final Expando<KeepTakes> _of = Expando();

  /// The setting of [library]'s app.
  static KeepTakes of(Library library) => _of[library] ??= KeepTakes._(library);

  /// The meta file it's kept in.
  static const String metaName = MetaNames.takes;

  /// What the user picks from, besides all of them.
  static const List<int> choices = [3, 5, 10, 20];

  /// The last takes kept until the user picks.
  static const int byDefault = 10;

  final Library library;
  int? _last = byDefault;
  Future<void>? _loading;

  /// The last takes kept; null: all of them.
  int? get last => _last;

  /// Reads the device's setting (once).
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final json = await library.readMeta(metaName);
      if (json == null) return;
      final last = (jsonDecode(json) as Map)['last'];
      if (last is! int) return;
      final now = last <= 0 ? null : last;
      if (now == _last) return;
      _last = now;
      notifyListeners();
    } on Object catch (e) {
      debugPrint('TabCam: takes kept unreadable: $e');
    }
  }

  /// Keeps the last [last] takes from now on; null: all of them.
  Future<void> set(int? last) async {
    await load();
    if (last != null && last <= 0) last = null;
    if (last == _last) return;
    _last = last;
    notifyListeners();
    try {
      await library.writeMeta(metaName, jsonEncode({'last': last ?? 0}));
    } on Object catch (e) {
      debugPrint('TabCam: takes kept not saved: $e');
    }
  }
}
