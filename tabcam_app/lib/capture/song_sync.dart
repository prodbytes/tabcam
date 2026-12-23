import 'dart:math';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';

import 'sound_reader.dart';
import 'take_log.dart';

/// Finds the song played along in a take's own sound, to line the two up
/// as well as they can be: the log has where Cam noted the song playing
/// (the player's word, and the take's lag), good to a tenth of a second
/// or so; the take's microphone heard the song from the speaker, so
/// where it really is can be measured, to the millisecond, and kept with
/// the log ([TakeLog.sync]). On the device, from the files it has:
/// nothing is uploaded. See specs/cam.md, "What a take keeps".
///
/// Each of the song's longer segments is looked for on its own, in up to
/// [windows] windows of [window] spread along it: the take's sound in
/// each against the song's, by their phase-weighted cross-correlation
/// ([correlation]). Each window's own best match tells where the song is
/// there; a straight line through them, the clocks' **drift** (the
/// take's and the song's players running a little apart, some parts
/// per million). The windows' correlations are then added up, each
/// moved by the drift to the segment's middle, so the song stands out
/// as many times more clearly as there are windows, over the guitar and
/// the room (each window alone can be swamped), and where it is is told
/// for the segment's middle, off by half as much at either end
/// ([combine]).
abstract final class SongSync {
  /// The sample rate the sounds are compared at: 8 kHz is plenty to tell
  /// a millisecond, and cheap.
  static const int rate = 8000;

  /// Each window compared.
  static const Duration window = Duration(seconds: 8);

  /// The most windows along a segment: one every [window] or so.
  static const int windows = 4;

  /// The most drift between the take's clock and the song's believed
  /// (a phone's and a player's clocks are within some tens of parts per
  /// million): more is a window's wrong match.
  static const double driftMost = 300e-6;

  /// How far either way from where the log has it the song is looked
  /// for: the lag's error, the player's, and a speaker's delay (a
  /// Bluetooth one's can be a quarter of a second).
  static const Duration reach = Duration(milliseconds: 600);

  /// The shortest segment looked for: less can match by chance.
  static const Duration shortest = Duration(seconds: 3);

  /// The most segments measured (the longest): the rest take the song's
  /// shift.
  static const int most = 6;

  /// How clearly a match must stand out to count ([SoundOffset.score]): a
  /// match by chance, over this many places, stays under 5, and a guitar
  /// in the song's key and time, without the song, under 10 or so; the
  /// song from a speaker, even well under the guitar, is over 20.
  static const double clear = 14;

  /// How many times higher than the next best place, a twentieth of a
  /// second or more away, a match must stand ([SoundOffset.lead]): one
  /// of two about as good, a beat apart, could be the wrong one.
  static const double ahead = 1.3;

  /// Tests compare on their own thread (no other runs under a fake clock).
  @visibleForTesting
  static bool inline = false;

  /// Measures where the song [log] lines up ([TakeLog.linedSong]) is in
  /// [take], whose sound is compared with [song]'s, both read with
  /// [reader]. Null when it can't be told now (a file that can't be
  /// read here: worth another try elsewhere); found in none of its
  /// segments, a sync that says so ([SyncFrom.none]). Before each
  /// segment it waits for [wait] (a take recording, which comes first).
  static Future<TakeSync?> measure({
    required TakeLog log,
    required XFile take,
    required XFile song,
    required SoundReader reader,
    Future<void> Function()? wait,
  }) async {
    final segments = [...log.linedSong]
      ..removeWhere((s) => s.to - s.at < shortest.inMilliseconds)
      ..sort((a, b) => (b.to - b.at).compareTo(a.to - a.at));
    if (segments.isEmpty) return null;
    final page = segments.first.page;
    final clips = <SyncClip>[];
    var read = false;
    for (final s in segments.take(most)) {
      final length = s.to - s.at;
      final part = min(length, window.inMilliseconds);
      final count = min(windows, (length / window.inMilliseconds).ceil());
      // Where the log has the segment: in the file, and in the song.
      final inFile0 = log.songFileMs(s, synced: false);
      final parts = <SoundWindow>[];
      for (var k = 0; k < count; k++) {
        await wait?.call();
        // Spread along the segment; one alone, from its middle.
        final skip = count == 1
            ? (length - part) ~/ 2
            : (length - part) * k ~/ (count - 1);
        final inFile = inFile0 + skip;
        final inSong = s.from + skip;
        final from = max(0, inFile - reach.inMilliseconds);
        final heard = await reader.samples(
          take,
          from: Duration(milliseconds: from),
          length: Duration(
            milliseconds: inFile + part + reach.inMilliseconds - from,
          ),
          rate: rate,
        );
        final played = await reader.samples(
          song,
          from: Duration(milliseconds: inSong),
          length: Duration(milliseconds: part),
          rate: rate,
        );
        if (heard == null || played == null) continue;
        read = true;
        parts.add((
          heard: heard,
          played: played,
          expected: (inFile - from) * rate ~/ 1000,
          // Its middle, in samples along the segment.
          middle: (skip + part / 2) * rate / 1000,
        ));
      }
      if (parts.isEmpty) continue;
      final of = (parts: parts, reach: reach.inMilliseconds * rate ~/ 1000);
      // Off the screen's thread (but on the web, which has one).
      final found = inline ? _combined(of) : await compute(_combined, of);
      if (found == null) continue;
      debugPrint(
        'TabCam: sync: segment at ${s.at} ms: ${found.offset}, '
        'drift ${(found.drift * 1e6).toStringAsFixed(1)} ppm '
        'over ${parts.length} windows',
      );
      final at = found.offset;
      if (at.score < clear || at.lead < ahead) continue;
      clips.add(
        SyncClip(
          at: s.at,
          ms: (at.samples * 1000 / rate).round(),
          score: (at.score * 10).round() / 10,
        ),
      );
    }
    if (!read) return null;
    if (clips.isEmpty) return TakeSync(page: page, from: SyncFrom.none);
    final shifts = [for (final c in clips) c.ms]..sort();
    clips.sort((a, b) => a.at.compareTo(b.at));
    return TakeSync(
      page: page,
      from: SyncFrom.sound,
      ms: shifts[(shifts.length - 1) ~/ 2],
      clips: List.unmodifiable(clips),
    );
  }

  /// How far either way from where the Song lane has the song now
  /// Auto-align looks for it ([align]): further than the measure
  /// ([reach]), for a lane moved by hand, or a song placed by eye.
  static const Duration alignReach = Duration(seconds: 2);

  /// How clearly a match must stand out for Auto-align ([align]) to
  /// count it: more than the measure's [clear], as it looks over more
  /// than three times as many places (a guitar without the song, made-up
  /// riffs in tests, stays under 13 there).
  static const double alignClear = 16;

  /// How far apart, in ms, the windows found by the sound can be before
  /// Auto-align says it's rough ([SongAlign.rough]): the song may drift
  /// along the take, or a window matched a beat off.
  static const int roughMs = 30;

  /// How far from each other windows clear on their own may be to be
  /// taken together, when their sum isn't clear ([align]): further, one
  /// of them matched by chance.
  static const int agreeMs = 250;

  /// The rhythm pass's prior: the song looked for mostly within this of
  /// where the lane has it ([onsetAlign]), as a Gaussian's spread: a
  /// match a beat apart about as good goes to the nearer, while one half
  /// as good again a beat further is still taken (made-up riffs with the
  /// lane 420 ms off, at 87 and 96 bpm, were found a beat off with 400).
  static const Duration rhythmPrior = Duration(milliseconds: 700);

  /// How alike the take's onsets and the song's must be to count
  /// ([OnsetOffset.match]), and how clearly that place must stand out
  /// ([OnsetOffset.score]): set on made-up riffs (test/song_sync_test.dart,
  /// group `align`): a guitar in the song's time, its notes up to 30 ms
  /// off the beat, matched 0.15 to 0.28; one in another tempo 0.11 at
  /// most (a guitar at the song's tempo on another riff matches as well:
  /// its beats are lined up, which beat is the guess).
  static const double rhythmMatch = 0.13;
  static const double rhythmClear = 4;

  /// Auto-align, the editor's magic button: where the song is in [take]
  /// against where the Song lane has it now ([clips], each a clip of it
  /// in the take's file), read with [reader]. Looked for as [measure]
  /// does (each clip of [shortest] or more a segment, the [most] longest,
  /// up to [windows] windows of [window] along each, the correlations
  /// added up, the drift taken out), [reach] either way of the lane; where
  /// the song isn't in the take's sound (headphones), by a guide: one
  /// of [guides] (each opened only when tried) that's as long as the
  /// song ([songLength]) and whose notes the take's are on
  /// ([noteAlign]); else by the rhythm: the
  /// take's onsets against the song's ([onsetAlign]), near the lane's
  /// place. [progress] is told the windows read, of how many. Null when
  /// nothing could be read; else what was found ([SongAlign.found]), its
  /// shift from where the lane has it.
  static Future<SongAlign?> align({
    required XFile take,
    required XFile song,
    required SoundReader reader,
    required List<LaneClip> clips,
    Duration reach = alignReach,
    List<Future<XFile> Function()> guides = const [],
    Duration? songLength,
    void Function(int done, int of)? progress,
  }) async {
    final segments = [...clips]
      ..removeWhere((c) => c.lengthMs < shortest.inMilliseconds)
      ..sort((a, b) => b.lengthMs.compareTo(a.lengthMs));
    final planned = [
      for (final c in segments.take(most))
        (
          clip: c,
          part: min(c.lengthMs, window.inMilliseconds),
          count: min(windows, (c.lengthMs / window.inMilliseconds).ceil()),
        ),
    ];
    final total = planned.fold(0, (n, p) => n + p.count);
    if (total == 0) return null;
    final reachMs = reach.inMilliseconds;
    final reachS = reachMs * rate ~/ 1000;
    var done = 0;
    var read = false;
    final shifts = <int>[];
    final told = <int>[];
    var (scores, lead) = (<double>[], double.infinity);
    final rhythm = <OnsetWindow>[];
    for (final p in planned) {
      final c = p.clip;
      final parts = <SoundWindow>[];
      for (var k = 0; k < p.count; k++) {
        progress?.call(done++, total);
        final skip = p.count == 1
            ? (c.lengthMs - p.part) ~/ 2
            : (c.lengthMs - p.part) * k ~/ (p.count - 1);
        final inFile = c.fileMs + skip;
        final from = max(0, inFile - reachMs);
        final heard = await reader.samples(
          take,
          from: Duration(milliseconds: from),
          length: Duration(milliseconds: inFile + p.part + reachMs - from),
          rate: rate,
        );
        final played = await reader.samples(
          song,
          from: Duration(milliseconds: c.songMs + skip),
          length: Duration(milliseconds: p.part),
          rate: rate,
        );
        if (heard == null || played == null) continue;
        read = true;
        parts.add((
          heard: heard,
          played: played,
          expected: (inFile - from) * rate ~/ 1000,
          middle: (skip + p.part / 2) * rate / 1000,
        ));
      }
      if (parts.isEmpty) continue;
      final of = (parts: parts, reach: reachS);
      // Off the screen's thread (but on the web, which has one).
      final found = inline ? _aligned(of) : await compute(_aligned, of);
      rhythm.addAll(found.onsets);
      final at = found.offset;
      int ms(SoundOffset o) => (o.samples * 1000 / rate).round();
      final clearOnes = [
        for (final w in found.each)
          if (w != null && w.score >= alignClear && w.lead >= ahead) ms(w),
      ]..sort();
      debugPrint(
        'TabCam: align: clip at ${c.fileMs} ms: $at, windows '
        '${[for (final w in found.each) w == null ? '-' : '${ms(w)}']}',
      );
      final int shift;
      if (at != null && at.score >= alignClear && at.lead >= ahead) {
        shift = ms(at);
        scores.add(at.score);
        lead = min(lead, at.lead);
      } else if (clearOnes.length >= 2 &&
          clearOnes.last - clearOnes.first <= agreeMs) {
        // The windows clear on their own, but not added up: they
        // disagree a little (the song drifting, or moved within it).
        shift = clearOnes[(clearOnes.length - 1) ~/ 2];
        scores.add(alignClear);
        lead = min(lead, ahead);
      } else {
        continue;
      }
      shifts.add(shift);
      told
        ..add(shift)
        ..addAll(clearOnes.where((w) => (w - shift).abs() <= agreeMs));
    }
    progress?.call(total, total);
    if (!read) return null;
    if (shifts.isNotEmpty) {
      shifts.sort();
      return SongAlign(
        from: AlignFrom.sound,
        ms: shifts[(shifts.length - 1) ~/ 2],
        spreadMs: told.reduce(max) - told.reduce(min),
        score: scores.reduce((a, b) => a + b) / scores.length,
        lead: lead,
      );
    }
    // Not in the take's sound: by a guide, a recording of the part
    // played, on the song's own times.
    if (segments.isNotEmpty && songLength != null) {
      final g = await _byGuide(
        take: take,
        guides: guides,
        songLength: songLength,
        reader: reader,
        clip: segments.first,
        reach: reachMs,
      );
      if (g != null) {
        return SongAlign(
          from: AlignFrom.guide,
          ms: g.offset.ms,
          spreadMs: g.offset.spreadMs,
          score: g.offset.notes.toDouble(),
          lead: g.offset.lead,
          guide: g.guide,
        );
      }
    }
    // Nor by a guide: by the rhythm, the guitar's onsets against the
    // song's, near where the lane has it.
    final r = onsetAlign(
      rhythm,
      reach: reachMs ~/ 10,
      prior: rhythmPrior.inMilliseconds / 10,
    );
    debugPrint('TabCam: align: by the rhythm: $r');
    if (r == null || r.match < rhythmMatch || r.score < rhythmClear) {
      return const SongAlign(from: null, ms: 0);
    }
    return SongAlign(
      from: AlignFrom.rhythm,
      ms: r.ms,
      score: r.score,
      lead: r.lead,
    );
  }

  /// One clip's windows compared ([align]): their correlations added up
  /// ([combine], with each one's own), and their onsets, for the rhythm.
  static ({
    SoundOffset? offset,
    List<SoundOffset?> each,
    List<OnsetWindow> onsets,
  })
  _aligned(({List<SoundWindow> parts, int reach}) of) {
    final c = _combine(of.parts, reach: of.reach);
    const per = rate ~/ onsetRate;
    return (
      offset: c?.offset,
      each: c?.each ?? const [],
      onsets: [
        for (final w in of.parts)
          (
            heard: onsets(w.heard),
            played: onsets(w.played),
            expected: (w.expected / per).round(),
          ),
      ],
    );
  }

  /// The most of a take's song clip looked at for its notes
  /// ([_byGuide]).
  static const Duration guideMost = Duration(minutes: 6);

  /// How far a guide's length may be from the song's, in ms, to be one
  /// of its arrangement (a decoder's padding is some tens of ms):
  /// recordings exported together, the song without a part and that
  /// part alone, are as long to the sample.
  static const int guideSameMs = 150;

  /// What a match by a guide must come to, to count
  /// ([GuideOffset.clear]): at least [guideNotes] of the take's notes
  /// on the guide's, [guideShare] of the guide's; the place
  /// [guideLead] times as good as the next best a twelfth of a second
  /// or more away; and the take's thirds within [guideAgreeMs] of the
  /// whole. Set on a real take (a guitar plugged in, the song in
  /// Bluetooth headphones, the capture's recording of the guitar part
  /// as its guide): 28 notes, 68% of the guide's, a lead of 1.7 to
  /// 1.9 and the same answer to the millisecond wherever the lane was
  /// within 1.2 s, its thirds within 4 ms; against the whole mix 5
  /// notes, against the backing track none. The answer is as good as
  /// the playing: counting softer attacks too ([notes]) moved it up
  /// to 8 ms, so it's told to about a hundredth of a second.
  static const int guideNotes = 16;
  static const double guideShare = 0.25;
  static const double guideLead = 1.4;
  static const int guideAgreeMs = 30;

  /// The song lined up **by a guide**: one of [guides], a recording as
  /// long as the song ([guideSameMs]: the same arrangement, on the
  /// same times) of the part played in the take, whose notes the
  /// take's are matched to ([noteAlign]) along [clip], the song's
  /// longest, [reach] ms either way of where the lane has it. The
  /// first guide that matches clearly, and which it was; null when
  /// none does (or none could be read).
  static Future<({GuideOffset offset, int guide})?> _byGuide({
    required XFile take,
    required List<Future<XFile> Function()> guides,
    required Duration songLength,
    required SoundReader reader,
    required LaneClip clip,
    required int reach,
  }) async {
    if (guides.isEmpty) return null;
    final length = min(clip.lengthMs, guideMost.inMilliseconds);
    final from = max(0, clip.fileMs - reach);
    Float32List? heard;
    const tail = 2000;
    for (final (i, open) in guides.indexed) {
      // Opened only now, when it's tried: none is, for a song found in
      // the take's sound.
      final XFile guide;
      try {
        guide = await open();
      } on Object catch (e) {
        debugPrint('TabCam: align: guide ${i + 1} not opened: $e');
        continue;
      }
      // As long as the song: what there is of it from 2 s before the
      // song's end.
      final before = max(0, songLength.inMilliseconds - tail);
      final end = await reader.samples(
        guide,
        from: Duration(milliseconds: before),
        length: const Duration(milliseconds: 2 * tail),
        rate: rate,
      );
      if (end == null) continue;
      final guideMs = before + end.length * 1000 ~/ rate;
      if ((guideMs - songLength.inMilliseconds).abs() > guideSameMs) continue;
      final played = await reader.samples(
        guide,
        from: Duration(milliseconds: clip.songMs),
        length: Duration(milliseconds: length),
        rate: rate,
      );
      heard ??= await reader.samples(
        take,
        from: Duration(milliseconds: from),
        length: Duration(milliseconds: clip.fileMs + length + reach - from),
        rate: rate,
      );
      if (heard == null) return null;
      if (played == null) continue;
      final of = (
        heard: heard,
        played: played,
        expected: (clip.fileMs - from).toDouble(),
        reach: reach,
      );
      final found = inline ? _guided(of) : await compute(_guided, of);
      debugPrint('TabCam: align: by guide ${i + 1}: $found');
      if (found != null && found.clear) return (offset: found, guide: i);
    }
    return null;
  }

  static GuideOffset? _guided(
    ({Float32List heard, Float32List played, double expected, int reach}) of,
  ) => noteAlign(
    notes(of.heard),
    notes(of.played),
    expected: of.expected,
    reach: of.reach,
  );

  /// The notes played in [samples]: each one's **attack**, where the
  /// sound rises fastest (its loudness over 4 ms, every half
  /// millisecond, above 150 Hz; a rise of two fifths or more over 10 ms,
  /// above all it was in the 12.5 ms before those, no two within 50 ms,
  /// and none more than 30 dB under the loudest), and its **pitch**
  /// ([pitchOf]) as it rings after. A plucked string's attack is a few
  /// ms long, so its time is told to a millisecond or two. Soft
  /// attacks (a note slurred from the last, a recording with its
  /// attacks pressed down) aren't counted: on the real take
  /// ([guideNotes]) a rise of a fifth counted twice the notes, less
  /// clearly placed.
  static List<PlayedNote> notes(
    Float32List samples, {
    int rate = SongSync.rate,
  }) {
    final n = samples.length;
    final hop = max(1, rate ~/ 2000);
    final win = max(2, rate ~/ 250);
    if (n < win + hop * 64) return const [];
    // Above 150 Hz (a one-pole high-pass, twice): hum and thumps out.
    final y = Float64List(n);
    final a = exp(-2 * pi * 150 / rate);
    var (x1, y1, x2, y2) = (0.0, 0.0, 0.0, 0.0);
    for (var i = 0; i < n; i++) {
      final s = samples[i];
      final o1 = a * (y1 + s - x1);
      x1 = s;
      y1 = o1;
      final o2 = a * (y2 + o1 - x2);
      x2 = o1;
      y2 = o2;
      y[i] = o2;
    }
    final sums = Float64List(n + 1);
    for (var i = 0; i < n; i++) {
      sums[i + 1] = sums[i] + y[i] * y[i];
    }
    final count = (n - win) ~/ hop;
    final level = Float64List(count);
    var loudest = 0.0;
    for (var i = 0; i < count; i++) {
      level[i] = sqrt(max(0, sums[i * hop + win] - sums[i * hop]) / win);
      if (level[i] > loudest) loudest = level[i];
    }
    if (loudest <= 0) return const [];
    for (var i = 0; i < count; i++) {
      level[i] = log(level[i] + 1e-4 * loudest);
    }
    // 10 ms, and 50 ms, in hops; and 12.5 ms, the longest period of a
    // note looked for ([pitchOf]): a low note's loudness, over a window
    // shorter than its period, goes up and down with each one, and a
    // rise counts from the most it was in the period before.
    const over = 20;
    const apart = 100;
    const period = 25;
    double rise(int i) {
      var before = level[i - over];
      for (var j = max(0, i - over - period); j < i - over; j++) {
        if (level[j] > before) before = level[j];
      }
      return level[i] - before;
    }

    final found = <({double ms, double pitch, double peak})>[];
    var top = double.negativeInfinity;
    for (var i = over + 1; i < count - 1;) {
      final d = rise(i);
      if (d > 0.35 && d >= rise(i - 1) && d >= rise(i + 1)) {
        // Where it rises fastest, in the 20 ms up to here.
        var at = max(1, i - 2 * over);
        for (var j = at; j <= i; j++) {
          if (level[j + 1] - level[j] > level[at + 1] - level[at]) at = j;
        }
        var peak = level[i];
        for (var j = i; j < min(count, i + 60); j++) {
          if (level[j] > peak) peak = level[j];
        }
        final sample = at * hop + win ~/ 2;
        found.add((
          ms: sample * 1000 / rate,
          pitch: pitchOf(y, sample, rate: rate),
          peak: peak,
        ));
        if (peak > top) top = peak;
        i += apart;
      } else {
        i++;
      }
    }
    return [
      for (final f in found)
        if (f.peak > top - 3.5) (ms: f.ms, pitch: f.pitch),
    ];
  }

  /// The pitch of the note that rings in [sound] from [at] (a sample):
  /// in semitones (MIDI's: 69 is A at 440 Hz), from the 80 ms starting
  /// 10 ms after it, by their autocorrelation: the shortest period
  /// (80 Hz to 1 kHz) nine tenths as alike as the best, told between
  /// samples by a parabola. NaN when nothing repeats well enough (a
  /// drum, a chord, noise) or the sound ends first.
  static double pitchOf(Float64List sound, int at, {int rate = SongSync.rate}) {
    final from = at + rate ~/ 100;
    final length = rate * 8 ~/ 100;
    final (lo, hi) = (rate ~/ 1000, rate ~/ 80);
    if (from < 0 || from + length > sound.length || lo < 2) return double.nan;
    var mean = 0.0;
    for (var i = from; i < from + length; i++) {
      mean += sound[i];
    }
    mean /= length;
    // How alike it is to itself each lag later, lo − 1 to hi + 1.
    final alike = Float64List(hi - lo + 3);
    var best = 0.0;
    for (var lag = lo - 1; lag <= hi + 1; lag++) {
      var (dot, a, b) = (0.0, 0.0, 0.0);
      for (var i = from; i < from + length - lag; i++) {
        final (u, v) = (sound[i] - mean, sound[i + lag] - mean);
        dot += u * v;
        a += u * u;
        b += v * v;
      }
      final r = a > 0 && b > 0 ? dot / sqrt(a * b) : 0.0;
      alike[lag - lo + 1] = r;
      if (lag >= lo && lag <= hi && r > best) best = r;
    }
    if (best < 0.5) return double.nan;
    for (var i = 1; i < alike.length - 1; i++) {
      final (p, q, r) = (alike[i - 1], alike[i], alike[i + 1]);
      if (q < 0.9 * best || q < p || q < r) continue;
      final bend = p - 2 * q + r;
      final lag = lo - 1 + i + (bend < 0 ? 0.5 * (p - r) / bend : 0.0);
      return 69 + 12 * log(rate / lag / 440) / ln2;
    }
    return double.nan;
  }

  /// Whether two pitches ([pitchOf]) are the same note, in any octave
  /// (an octave is easily told wrong): within half a semitone.
  static bool sameNote(double a, double b) {
    if (a.isNaN || b.isNaN) return false;
    final apart = ((a - b) % 12 + 12) % 12;
    return apart <= 0.5 || apart >= 11.5;
  }

  /// Where the [guide]'s notes are in the [take]'s ([notes]): the part
  /// played in the take is the guide's, so its notes are the guide's
  /// notes, each a little early or late as a person plays them, all
  /// later by what's looked for. A guide's note is expected
  /// [expected] ms later in the take; every pair of the same note
  /// ([sameNote]) within [reach] ms of that says how much later it'd
  /// be, and where most agree (within 28 ms, counted every 4) is the
  /// place: the pitches make it stand out, where the rhythm alone
  /// repeats every beat. Then each guide's note is paired with the
  /// take's nearest same note within 80 ms of the place, and the
  /// middle one of how late those are (of the ones within 45 ms of it)
  /// is the answer: a player's own timing, some tens of ms either way
  /// a note, is averaged out over them. Null when no two notes pair.
  static GuideOffset? noteAlign(
    List<PlayedNote> take,
    List<PlayedNote> guide, {
    required double expected,
    required int reach,
  }) {
    const bin = 4;
    final counts = Float64List(2 * reach ~/ bin + 1);
    var pitched = 0;
    for (final g in guide) {
      if (g.pitch.isNaN) continue;
      pitched++;
      for (final t in take) {
        final d = t.ms - g.ms - expected;
        if (d.abs() > reach || !sameNote(t.pitch, g.pitch)) continue;
        counts[((d + reach) / bin).round().clamp(0, counts.length - 1)]++;
      }
    }
    if (pitched == 0) return null;
    // Over 7 bins: 28 ms.
    double around(int i) {
      var sum = 0.0;
      for (var j = max(0, i - 3); j <= min(counts.length - 1, i + 3); j++) {
        sum += counts[j];
      }
      return sum;
    }

    var best = 0;
    var most = 0.0;
    for (var i = 0; i < counts.length; i++) {
      final c = around(i);
      if (c > most) (best, most) = (i, c);
    }
    if (most < 2) return null;
    var next = 0.0;
    for (var i = 0; i < counts.length; i++) {
      if ((i - best).abs() * bin >= 80) next = max(next, around(i));
    }
    final place = best * bin - reach + expected;
    // Each guide's note with the take's nearest same note.
    final late = <({double at, double ms})>[];
    for (final g in guide) {
      if (g.pitch.isNaN) continue;
      double? nearest;
      for (final t in take) {
        final d = t.ms - g.ms - place;
        if (d.abs() > 80 || !sameNote(t.pitch, g.pitch)) continue;
        if (nearest == null || d.abs() < nearest.abs()) nearest = d;
      }
      if (nearest != null) late.add((at: g.ms, ms: nearest));
    }
    if (late.length < 2) return null;
    double middle(Iterable<double> values) {
      final sorted = [...values]..sort();
      final n = sorted.length;
      return n.isOdd
          ? sorted[n ~/ 2]
          : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2;
    }

    final rough = middle(late.map((l) => l.ms));
    final core = [
      for (final l in late)
        if ((l.ms - rough).abs() <= 45) l,
    ]..sort((a, b) => a.at.compareTo(b.at));
    if (core.length < 2) return null;
    final by = middle(core.map((l) => l.ms));
    // How far the take's thirds are from the whole.
    var spread = 0.0;
    for (var k = 0; k < 3; k++) {
      final part = core.sublist(
        core.length * k ~/ 3,
        core.length * (k + 1) ~/ 3,
      );
      if (part.isEmpty) continue;
      spread = max(spread, (middle(part.map((l) => l.ms)) - by).abs());
    }
    return GuideOffset(
      ms: (place + by - expected).round(),
      notes: core.length,
      share: core.length / pitched,
      lead: next <= 0 ? double.infinity : most / next,
      spreadMs: spread.round(),
    );
  }

  /// Onset frames a second ([onsets]): a hundredth of a second each.
  static const int onsetRate = 100;

  /// [samples]' onsets, [onsetRate] a second: for each hundredth of a
  /// second, how much louder it is than the one before (the rise of the
  /// log of its loudness; a fall is 0), less its mean over the half
  /// second either side, the whole scaled to unit length (all zero where
  /// nothing rises). A guitar played in time with a song shares its
  /// onsets, not its sound.
  static Float32List onsets(Float32List samples, {int rate = SongSync.rate}) {
    final per = rate ~/ onsetRate;
    final n = samples.length ~/ per;
    final out = Float32List(n);
    if (n < 2) return out;
    var was = 0.0;
    for (var i = 0; i < n; i++) {
      var sq = 0.0;
      for (var j = i * per; j < (i + 1) * per; j++) {
        sq += samples[j] * samples[j];
      }
      final level = log(sqrt(sq / per) + 1e-4);
      out[i] = i == 0 ? 0 : max(0, level - was);
      was = level;
    }
    // Less the mean around it (by running sums): a steady rise (a
    // tremolo, a crowd) isn't an onset.
    const around = onsetRate ~/ 2;
    final sums = Float64List(n + 1);
    for (var i = 0; i < n; i++) {
      sums[i + 1] = sums[i] + out[i];
    }
    var length = 0.0;
    for (var i = 0; i < n; i++) {
      final a = max(0, i - around);
      final b = min(n, i + around + 1);
      out[i] -= (sums[b] - sums[a]) / (b - a);
      length += out[i] * out[i];
    }
    if (length <= 1e-12) return out..fillRange(0, n, 0);
    final scale = 1 / sqrt(length);
    for (var i = 0; i < n; i++) {
      out[i] *= scale;
    }
    return out;
  }

  /// Where the song's onsets are in the take's ([onsets]), over every
  /// window at once: their cross-correlation for lags −[reach] to
  /// [reach] frames from where each window expects them, added up over
  /// the windows (a match a beat off may line up in one window, not in
  /// all; the right one in all), its peak taken from it weighted by a
  /// Gaussian [prior] frames wide around 0 (where the lane has it: rhythm
  /// matches about as well a beat apart, and the lane is good to a few
  /// tenths of a second), between frames by a parabola. How clearly
  /// ([OnsetOffset.score]) and how many times higher than the next best
  /// place 15 frames or more away ([OnsetOffset.lead]) are told on the
  /// unweighted sum, so a match a beat away about as good shows as a low
  /// lead. Null when nothing could be compared.
  static OnsetOffset? onsetAlign(
    List<OnsetWindow> windows, {
    required int reach,
    required double prior,
  }) {
    final sum = Float64List(2 * reach + 1);
    var any = false;
    for (final w in windows) {
      final (heard, played) = (w.heard, w.played);
      for (var d = -reach; d <= reach; d++) {
        final shift = w.expected + d;
        final i0 = max(0, -shift);
        final i1 = min(played.length, heard.length - shift);
        if (i1 <= i0) continue;
        var dot = 0.0;
        for (var i = i0; i < i1; i++) {
          dot += played[i] * heard[i + shift];
        }
        sum[d + reach] += dot;
        any = true;
      }
    }
    if (!any || sum.length < 3) return null;
    double weighted(int i) {
      final d = (i - reach) / prior;
      return sum[i] * exp(-0.5 * d * d);
    }

    var best = 1;
    for (var i = 2; i < sum.length - 1; i++) {
      if (weighted(i) > weighted(best)) best = i;
    }
    if (weighted(best) <= 0) return null;
    var (total, squares, count) = (0.0, 0.0, 0);
    var next = double.negativeInfinity;
    for (var i = 0; i < sum.length; i++) {
      final away = (i - best).abs();
      if (away > 5) {
        total += sum[i];
        squares += sum[i] * sum[i];
        count++;
      }
      if (away >= 15 && sum[i] > next) next = sum[i];
    }
    if (count < 4) return null;
    final mean = total / count;
    final spread = sqrt(max(0, squares / count - mean * mean));
    if (spread <= 0) return null;
    final (a, b, c) = (weighted(best - 1), weighted(best), weighted(best + 1));
    final bend = a - 2 * b + c;
    final fraction = bend < 0 ? (0.5 * (a - c) / bend).clamp(-0.5, 0.5) : 0.0;
    final top = sum[best];
    return OnsetOffset(
      ms: ((best - reach + fraction) * 1000 / onsetRate).round(),
      score: (top - mean) / spread,
      lead: next <= mean ? double.infinity : (top - mean) / (next - mean),
      match: top / windows.length,
    );
  }

  static ({SoundOffset offset, double drift})? _combined(
    ({List<SoundWindow> parts, int reach}) of,
  ) => combine(of.parts, reach: of.reach, rate: rate);

  /// Where the song is in a segment from its [parts] (each a window of
  /// the take's sound, the song's there, where the song's first sample
  /// would be in it, and the window's middle along the segment, in
  /// samples), looked for within [reach] samples either way: how many
  /// samples later than expected it is at the windows' middle, how
  /// clearly, and the drift (how much later per sample along, from the
  /// windows' own matches; 0 from one window, or matches too unclear to
  /// tell it). Null when nothing could be compared, or the match is at
  /// the edge of where it's looked for.
  static ({SoundOffset offset, double drift})? combine(
    List<SoundWindow> parts, {
    required int reach,
    int rate = SongSync.rate,
  }) {
    final c = _combine(parts, reach: reach, rate: rate);
    final at = c?.offset;
    return c == null || at == null ? null : (offset: at, drift: c.drift);
  }

  /// [combine]'s work, with each window's own best match too ([each], as
  /// [offsetOf] tells it; null where it has none), and the sum's
  /// ([offset]; null at its edge). Null when nothing could be compared.
  static ({SoundOffset? offset, double drift, List<SoundOffset?> each})?
  _combine(
    List<SoundWindow> parts, {
    required int reach,
    int rate = SongSync.rate,
  }) {
    // Each window's correlation over where it's looked for, as a score
    // (its spread 1, its mean 0), and its own best match.
    final curves = <(Float64List, double, SoundOffset?)>[];
    for (final w in parts) {
      final c = correlation(
        w.heard,
        w.played,
        expected: w.expected,
        reach: reach,
        rate: rate,
      );
      if (c == null) continue;
      final z = _scored(c.values);
      if (z == null) continue;
      // Relative to where it's expected, from -reach on.
      final rel = Float64List(2 * reach + 1)
        ..fillRange(0, 2 * reach + 1, double.nan);
      for (var i = 0; i < z.length; i++) {
        final r = c.from + i - w.expected + reach;
        if (r >= 0 && r < rel.length) rel[r] = z[i];
      }
      curves.add((rel, w.middle, _peak(rel, reach, rate)));
    }
    if (curves.isEmpty) return null;
    // The drift: a straight line through the windows' own clear matches.
    var drift = 0.0;
    final clearOnes = [
      for (final (_, middle, at) in curves)
        if (at != null && at.score >= clear * 0.5 && at.lead >= 1.1)
          (middle, at.samples),
    ];
    if (clearOnes.length >= 2) {
      final mx =
          clearOnes.map((p) => p.$1).reduce((a, b) => a + b) / clearOnes.length;
      final my =
          clearOnes.map((p) => p.$2).reduce((a, b) => a + b) / clearOnes.length;
      var (sxy, sxx) = (0.0, 0.0);
      for (final (x, y) in clearOnes) {
        sxy += (x - mx) * (y - my);
        sxx += (x - mx) * (x - mx);
      }
      if (sxx > 0) drift = (sxy / sxx).clamp(-driftMost, driftMost);
    }
    // Added up, each moved by the drift to the windows' middle.
    final middle =
        curves.map((c) => c.$2).reduce((a, b) => a + b) / curves.length;
    final sum = Float64List(2 * reach + 1);
    final counts = Int32List(2 * reach + 1);
    for (final (rel, at, _) in curves) {
      final shift = (drift * (at - middle)).round();
      for (var r = 0; r < sum.length; r++) {
        final from = r + shift;
        if (from < 0 || from >= rel.length) continue;
        final v = rel[from];
        if (v.isNaN) continue;
        sum[r] += v;
        counts[r]++;
      }
    }
    final most = counts.reduce(max);
    for (var r = 0; r < sum.length; r++) {
      // Where fewer windows reach (the edges), as if the rest were
      // average there.
      sum[r] = counts[r] == 0 ? double.nan : sum[r] / sqrt(most);
    }
    return (
      offset: _peak(sum, reach, rate),
      drift: drift,
      each: [for (final c in curves) c.$3],
    );
  }

  /// [values] as scores: their mean taken out, divided by their spread;
  /// null when they're all alike.
  static Float64List? _scored(Float64List values) {
    var (sum, squares) = (0.0, 0.0);
    for (final v in values) {
      sum += v;
      squares += v * v;
    }
    final mean = sum / values.length;
    final spread = sqrt(max(0, squares / values.length - mean * mean));
    if (spread <= 0) return null;
    return Float64List.fromList([for (final v in values) (v - mean) / spread]);
  }

  /// The best match in [curve] (over lags −[reach] to [reach], NaN where
  /// nothing was compared), as [offsetOf] tells it: null at the edge of
  /// what was compared.
  static SoundOffset? _peak(Float64List curve, int reach, int rate) {
    var best = -1;
    var (first, last) = (-1, -1);
    for (var i = 0; i < curve.length; i++) {
      if (curve[i].isNaN) continue;
      if (first < 0) first = i;
      last = i;
      if (best < 0 || curve[i] > curve[best]) best = i;
    }
    if (best < 0 || best == first || best == last) return null;
    if (curve[best - 1].isNaN || curve[best + 1].isNaN) return null;
    var (sum, squares, count) = (0.0, 0.0, 0);
    for (var i = first; i <= last; i++) {
      final v = curve[i];
      if (v.isNaN || (i - best).abs() <= rate ~/ 500) continue;
      sum += v;
      squares += v * v;
      count++;
    }
    if (count < 4) return null;
    final mean = sum / count;
    final spread = sqrt(max(0, squares / count - mean * mean));
    if (spread <= 0) return null;
    final (a, b, c) = (curve[best - 1], curve[best], curve[best + 1]);
    final bend = a - 2 * b + c;
    final fraction = bend < 0 ? (0.5 * (a - c) / bend).clamp(-0.5, 0.5) : 0.0;
    var next = double.negativeInfinity;
    for (var i = first; i <= last; i++) {
      final v = curve[i];
      if (!v.isNaN && (i - best).abs() > rate ~/ 20 && v > next) next = v;
    }
    return SoundOffset(
      best + fraction - reach,
      (b - mean) / spread,
      next <= mean ? double.infinity : (b - mean) / (next - mean),
    );
  }

  /// Where [played] (the song's samples) is in [heard] (the take's),
  /// looked for within [reach] samples either way of [expected] (where
  /// its first sample would be in [heard]): how many samples later than
  /// that it is (to a fraction), and how clearly. Null when there's too
  /// little to compare, or either is silent.
  ///
  /// The generalized cross-correlation, its phase weighted (GCC-PHAT):
  /// the two spectra multiplied, each frequency's level mostly taken
  /// out, so the match is a sharp peak whatever the speaker, the room
  /// and the microphone did to the song's tone, and the guitar played
  /// over it only raises the floor. Frequencies under 100 Hz (hum, a
  /// phone's handling) and over 3.6 kHz are left out.
  static SoundOffset? offsetOf(
    Float32List heard,
    Float32List played, {
    required int expected,
    required int reach,
    int rate = SongSync.rate,
  }) {
    final c = correlation(
      heard,
      played,
      expected: expected,
      reach: reach,
      rate: rate,
    );
    if (c == null) return null;
    final rel = Float64List(2 * reach + 1)
      ..fillRange(0, 2 * reach + 1, double.nan);
    for (var i = 0; i < c.values.length; i++) {
      final r = c.from + i - expected + reach;
      if (r >= 0 && r < rel.length) rel[r] = c.values[i];
    }
    return _peak(rel, reach, rate);
  }

  /// How well [played], moved d samples on, matches [heard], for each d
  /// from where it's looked for ([from], within [reach] of [expected]) on:
  /// the phase-weighted cross-correlation (see [offsetOf]). Null when
  /// there's too little to compare, or either is silent.
  static ({Float64List values, int from})? correlation(
    Float32List heard,
    Float32List played, {
    required int expected,
    required int reach,
    int rate = SongSync.rate,
  }) {
    if (played.length < rate || heard.length < rate) return null;
    final from = max(expected - reach, -(played.length - rate));
    final to = min(expected + reach, heard.length - rate);
    if (to - from < 8) return null;
    // Long enough that nothing wraps round into the places looked at.
    final room = max(heard.length, to + played.length) + max(0, -from);
    var n = 1;
    while (n < room) {
      n <<= 1;
    }
    final (hr, hi) = (Float64List(n), Float64List(n));
    final (pr, pi) = (Float64List(n), Float64List(n));
    if (!_fill(hr, heard) || !_fill(pr, played)) return null;
    fft(hr, hi);
    fft(pr, pi);
    // heard × conj(played), each bin's level mostly taken out.
    final low = (100 * n / rate).ceil();
    final high = (min(3600, rate * 0.45) * n / rate).floor();
    for (var k = 0; k <= n ~/ 2; k++) {
      final j = k == 0 ? 0 : n - k;
      if (k < low || k > high) {
        hr[k] = hi[k] = hr[j] = hi[j] = 0;
        continue;
      }
      final re = hr[k] * pr[k] + hi[k] * pi[k];
      final im = hi[k] * pr[k] - hr[k] * pi[k];
      final level = sqrt(re * re + im * im);
      final w = level <= 0 ? 0.0 : 1 / pow(level, _whiten);
      hr[k] = re * w;
      hi[k] = im * w;
      // The other half mirrors it (the sounds are real).
      hr[j] = hr[k];
      hi[j] = -hi[k];
    }
    fft(hr, hi, inverse: true);
    // hr[d]: how well played, moved d samples on, matches heard (d under
    // 0 wraps round to the end).
    double at(int d) => hr[d < 0 ? d + n : d];
    return (
      values: Float64List.fromList([for (var d = from; d <= to; d++) at(d)]),
      from: from,
    );
  }

  /// How much of each frequency's level is taken out (1: all of it, the
  /// phase alone; 0: none, the plain cross-correlation): most of it, so
  /// a frequency the song hardly has doesn't count as much as one it's
  /// loud in.
  static const double _whiten = 0.8;

  /// [samples] into [into] (the rest zeros), its mean taken out; false
  /// when it's silent.
  static bool _fill(Float64List into, Float32List samples) {
    var sum = 0.0;
    for (final v in samples) {
      sum += v;
    }
    final mean = sum / samples.length;
    var energy = 0.0;
    for (var i = 0; i < samples.length; i++) {
      final v = samples[i] - mean;
      into[i] = v;
      energy += v * v;
    }
    return energy / samples.length > 1e-10;
  }

  /// The Fourier transform of [re] + i·[im], in place (their length a
  /// power of two); [inverse]: back again (not scaled: a peak's place
  /// and its height over the rest don't change with it).
  static void fft(Float64List re, Float64List im, {bool inverse = false}) {
    final n = re.length;
    assert(n > 0 && n & (n - 1) == 0 && im.length == n);
    // Bit-reversed order.
    for (var i = 1, j = 0; i < n; i++) {
      var bit = n >> 1;
      for (; j & bit != 0; bit >>= 1) {
        j ^= bit;
      }
      j ^= bit;
      if (i < j) {
        final (r, m) = (re[i], im[i]);
        re[i] = re[j];
        im[i] = im[j];
        re[j] = r;
        im[j] = m;
      }
    }
    for (var size = 2; size <= n; size <<= 1) {
      final half = size >> 1;
      final angle = (inverse ? 2 : -2) * pi / size;
      final (stepR, stepI) = (cos(angle), sin(angle));
      for (var start = 0; start < n; start += size) {
        var (wr, wi) = (1.0, 0.0);
        for (var k = 0; k < half; k++) {
          final (a, b) = (start + k, start + k + half);
          final tr = re[b] * wr - im[b] * wi;
          final ti = re[b] * wi + im[b] * wr;
          re[b] = re[a] - tr;
          im[b] = im[a] - ti;
          re[a] += tr;
          im[a] += ti;
          final next = wr * stepR - wi * stepI;
          wi = wr * stepI + wi * stepR;
          wr = next;
        }
      }
    }
  }
}

/// One window of a segment to compare ([SongSync.combine]): the take's
/// sound there, the song's, where the song's first sample would be in
/// the take's ([expected]), and the window's [middle] along the segment,
/// in samples.
typedef SoundWindow = ({
  Float32List heard,
  Float32List played,
  int expected,
  double middle,
});

/// Where a sound was found in another ([SongSync.offsetOf]): [samples]
/// later than expected (earlier when negative), and how clearly: how far
/// the match stands above the others, in their spread ([score]).
@immutable
class SoundOffset {
  const SoundOffset(this.samples, this.score, [this.lead = double.infinity]);

  final double samples;
  final double score;

  /// How many times higher the match stands than the next best place,
  /// a twentieth of a second or more away.
  final double lead;

  @override
  String toString() =>
      'SoundOffset($samples samples, score $score, lead $lead)';
}

/// Where the Song lane has the song now, a clip of it ([SongSync.align]):
/// from [fileMs] in the take's file, the song from [songMs], [lengthMs]
/// long.
typedef LaneClip = ({int fileMs, int songMs, int lengthMs});

/// One window's onsets for the rhythm ([SongSync.onsetAlign]): the
/// take's, the song's, and where the song's first frame would be in the
/// take's ([expected], in frames).
typedef OnsetWindow = ({Float32List heard, Float32List played, int expected});

/// A note heard in a sound ([SongSync.notes]): when its attack is (ms
/// from the sound's start) and its pitch (semitones, 69 the A at
/// 440 Hz; NaN when it has none to tell).
typedef PlayedNote = ({double ms, double pitch});

/// Where a guide's notes were found in the take's
/// ([SongSync.noteAlign]): [ms] later than expected; how many of the
/// take's notes are on the guide's ([notes]), what share of the
/// guide's that is ([share]), how many times better the place is than
/// the next best ([lead]), and how far the take's thirds are from the
/// whole ([spreadMs]).
@immutable
class GuideOffset {
  const GuideOffset({
    required this.ms,
    required this.notes,
    required this.share,
    required this.lead,
    required this.spreadMs,
  });

  final int ms;
  final int notes;
  final double share;
  final double lead;
  final int spreadMs;

  /// Whether it counts ([SongSync.guideNotes] and the rest).
  bool get clear =>
      notes >= SongSync.guideNotes &&
      share >= SongSync.guideShare &&
      lead >= SongSync.guideLead &&
      spreadMs <= SongSync.guideAgreeMs;

  @override
  String toString() =>
      'GuideOffset($ms ms, $notes notes, '
      '${(share * 100).round()}% of the guide\'s, '
      'lead ${lead.toStringAsFixed(2)}, spread $spreadMs ms)';
}

/// How Auto-align found the song ([SongAlign.from]).
enum AlignFrom {
  /// The song heard in the take's sound.
  sound,

  /// The take's notes on a guide's: a recording of the part played, as
  /// long as the song (the same arrangement), so where the take's notes
  /// are against the guide's is where the take is against the song.
  /// Good to the player's own timing, averaged over the notes.
  guide,

  /// The take's onsets matching the song's: the guitar played in time
  /// with it, heard in headphones. It could be a beat off.
  rhythm,
}

/// What Auto-align found ([SongSync.align]).
@immutable
class SongAlign {
  const SongAlign({
    required this.from,
    required this.ms,
    this.spreadMs = 0,
    this.score = 0,
    this.lead = 0,
    this.guide,
  });

  /// How it was found; null: it wasn't (neither by the sound nor by the
  /// rhythm).
  final AlignFrom? from;

  /// How much later than where the lane has it the song is (earlier when
  /// negative), in ms.
  final int ms;

  /// How far apart the clips and windows that found it by the sound
  /// were, in ms.
  final int spreadMs;

  /// How clearly, and how many times higher than the next best place
  /// (the sound's [SoundOffset] or the rhythm's [OnsetOffset]).
  final double score;
  final double lead;

  /// Which of the guides it was found by ([AlignFrom.guide]): its place
  /// in the list given.
  final int? guide;

  bool get found => from != null;

  /// Found by the sound, but its parts disagree ([SongSync.roughMs]).
  bool get rough => from == AlignFrom.sound && spreadMs > SongSync.roughMs;

  @override
  String toString() =>
      'SongAlign(${from?.name ?? 'not found'}, $ms ms, spread $spreadMs ms, '
      'score ${score.toStringAsFixed(1)}, lead ${lead.toStringAsFixed(2)})';
}

/// Where the song's onsets were found in the take's
/// ([SongSync.onsetAlign]): [ms] later than expected, how clearly
/// ([score]: the peak over the rest, in their spread) and how many times
/// higher than the next best place ([lead]).
@immutable
class OnsetOffset {
  const OnsetOffset({
    required this.ms,
    required this.score,
    required this.lead,
    required this.match,
  });

  final int ms;
  final double score;
  final double lead;

  /// How alike the two onsets are there, a window's on average: their
  /// correlation, 1 the same, 0 nothing in common.
  final double match;

  @override
  String toString() =>
      'OnsetOffset($ms ms, score ${score.toStringAsFixed(1)}, '
      'lead ${lead.toStringAsFixed(2)}, match ${match.toStringAsFixed(3)})';
}
