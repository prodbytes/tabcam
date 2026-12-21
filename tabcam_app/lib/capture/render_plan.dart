import 'dart:math';
import 'dart:ui' show Color, Rect, Size;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';

import '../library/page_edit.dart';
import 'edit_formats.dart';
import 'stem_split.dart';
import 'take_log.dart';

/// What Download makes of an edit.
enum RenderKind {
  /// The video as edited.
  video,

  /// The video as edited, without any sound (everything else kept).
  silent,

  /// The sound alone, as edited (the picture and what's drawn over it
  /// left out).
  sound,
}

/// A piece of the song lane: from [at] in the output (0 is the kept
/// part's start), the song from [from] to [to], played at [speed] (1 for
/// now: songs played at another speed come later).
@immutable
class SongClip {
  const SongClip({
    required this.at,
    required this.from,
    required this.to,
    this.speed = 1,
  });

  final Duration at;
  final Duration from;
  final Duration to;
  final double speed;

  /// How long it plays in the output.
  Duration get length => (to - from) * (1 / speed);

  /// Where it ends in the output.
  Duration get end => at + length;

  Map<String, Object?> toJson() => {
    'atMs': at.inMilliseconds,
    'fromMs': from.inMilliseconds,
    'toMs': to.inMilliseconds,
    'speed': speed,
  };

  @override
  bool operator ==(Object other) =>
      other is SongClip &&
      other.at == at &&
      other.from == from &&
      other.to == to &&
      other.speed == speed;

  @override
  int get hashCode => Object.hash(at, from, to, speed);

  @override
  String toString() => 'SongClip(at $at: $from–$to×$speed)';
}

/// The video's own sound, at [volume] (0 to 2: its lane's level through
/// the master's, `PageEdit.ownLevel`; 0 only in a preview's plan, for a
/// lane that isn't heard), its channels and balance as [stereo] says
/// (`PageEdit.ownStereo`), then its instruments at their levels as
/// [stems] says (`PageEdit.ownStems`, [StemSplit]).
@immutable
class OwnLane {
  const OwnLane({
    this.volume = 1,
    this.stereo = LaneStereo.standard,
    this.stems = LaneStems.none,
  });

  final double volume;
  final LaneStereo stereo;
  final LaneStems stems;

  /// Whether its sound is as recorded: its channels, balance and
  /// instruments (its volume aside).
  bool get asRecorded => stereo.isStandard && !stems.changes;

  @override
  bool operator ==(Object other) =>
      other is OwnLane &&
      other.volume == volume &&
      other.stereo == stereo &&
      other.stems == stems;

  @override
  int get hashCode => Object.hash(volume, stereo, stems);

  @override
  String toString() => 'OwnLane($volume, $stereo, $stems)';
}

/// The song lane: the capture's page [page], its [file] (left out of a
/// preview's plan), at [volume] (0 to 2: its lane's level through the
/// master's, `PageEdit.songLevel`), its channels and balance as [stereo]
/// says (`PageEdit.songStereo`), then its instruments as [stems] says
/// (`PageEdit.songStems`), heard in [clips], in output order, silent
/// between them.
@immutable
class SongLane {
  const SongLane({
    this.file,
    this.page,
    this.volume = 1,
    this.stereo = LaneStereo.standard,
    this.stems = LaneStems.none,
    this.clips = const [],
  });

  final XFile? file;
  final String? page;
  final double volume;
  final LaneStereo stereo;
  final LaneStems stems;
  final List<SongClip> clips;

  /// Whether its sound is as recorded: its channels, balance and
  /// instruments (its volume aside).
  bool get asRecorded => stereo.isStandard && !stems.changes;

  @override
  bool operator ==(Object other) =>
      other is SongLane &&
      other.file == file &&
      other.page == page &&
      other.volume == volume &&
      other.stereo == stereo &&
      other.stems == stems &&
      listEquals(other.clips, clips);

  @override
  int get hashCode =>
      Object.hash(file, page, volume, stereo, stems, Object.hashAll(clips));

  @override
  String toString() => 'SongLane($page, $volume, $stereo, $stems, $clips)';
}

/// Where a layer sits on the frame: by a corner, a margin in from it
/// ([PlanLayer.marginU]), or along the whole bottom, as wide as the frame
/// (the tab's bands).
enum LayerAnchor { topLeft, bottomRight, bottomFull }

/// What a layer shows: drawn by the app, the same in the preview
/// (`EditLayers`) and in the file (as a PNG, `layerImages`), so the
/// preview is what Download makes. Equal looks are one image.
@immutable
sealed class LayerLook {
  const LayerLook();
}

/// A neckline of the tab, [line], as a band along the bottom
/// (`bandPicture`'s look), looking as [style] says ([TabLayout]): drawn
/// [width] pixels wide (the frame's width, where it's known, so a
/// renderer never scales it up), and, grown past its default size, never
/// higher than [maxAspect] of its width (null: no such bound).
final class BandLook extends LayerLook {
  const BandLook(
    this.line, {
    this.style = EditTabStyle.standard,
    this.maxAspect,
    this.width = bandWidth,
  });

  final String line;
  final EditTabStyle style;
  final double? maxAspect;
  final int width;

  /// How many lines of text it has.
  int get lines => '\n'.allMatches(line).length + 1;

  @override
  bool operator ==(Object other) =>
      other is BandLook &&
      other.line == line &&
      other.style == style &&
      other.maxAspect == maxAspect &&
      other.width == width;

  @override
  int get hashCode => Object.hash(line, style, maxAspect, width);

  @override
  String toString() =>
      'BandLook($line${style.isStandard ? '' : ', $style'}, $width px)';
}

/// How wide a band is drawn by default, in pixels; the video scales it to
/// its own width.
const int bandWidth = TabLayout.width;

/// The tab's bands' sizes, as fractions of their width (the frame's):
/// their text at most [text] high (times its style's size; smaller when
/// a line wouldn't fit), each line [lineHeight] times that, [pad] above
/// and below (at a size under 1, that much less). A band grown past its
/// default size is never higher than [grownTo] of the frame's height (a
/// frame of unknown shape taken as a landscape 16:9 one), nor than it is
/// at its default size, if that's more. Drawn [width] pixels wide, or as
/// wide as the frame, up to [maxWidth]. Never smaller than the frame's
/// shape lets it be read ([minSizeOf]). Its text is outlined in its
/// background's colour as the background fades below its default
/// opacity ([outlineOf]): fully from [outlineFull] down.
abstract final class TabLayout {
  static const width = 1280;
  static const maxWidth = 4096;
  static const text = 1 / 48;
  static const lineHeight = 1.2;
  static const pad = 1 / 64;
  static const grownTo = 0.4;
  static const landscape = 16 / 9;
  static const outlineFull = 0.5;

  /// tabs.cam's gold (the app's seed colour).
  static const gold = Color(0xFFE0A030);

  /// The app theme's primary and secondary colours, as its dark scheme
  /// has them (`ColorScheme.fromSeed` of [gold], the scheme made for
  /// dark backgrounds): fixed here, so a video looks the same whatever
  /// the device's theme.
  static const primary = Color(0xFFF2BE6E);
  static const secondary = Color(0xFFDCC3A1);

  /// [colors]' background and text.
  static (Color, Color) colorsOf(TabColors colors) => switch (colors) {
    TabColors.dark => (const Color(0xFF000000), const Color(0xFFFFFFFF)),
    TabColors.gold => (const Color(0xFF000000), gold),
    TabColors.primary => (const Color(0xFF000000), primary),
    TabColors.secondary => (const Color(0xFF000000), secondary),
  };

  /// How strong the outline around a band's text is (0: none, 1: opaque)
  /// at a background [opacity]: none at its default opacity (70%, which
  /// always carried the text alone) and up, full at [outlineFull] and
  /// down (a faint background reads poorly on its own), in between in
  /// proportion.
  static double outlineOf(double opacity) =>
      ((EditTabStyle.defaultOpacity - opacity) /
              (EditTabStyle.defaultOpacity - outlineFull))
          .clamp(0.0, 1.0);

  /// The smallest size a band is drawn at over a [frame] that size (null:
  /// not known, taken as a landscape 16:9 one): its text, against the
  /// frame's short side, never smaller than at [EditTabStyle.minSize] on
  /// a 16:9 landscape frame (its width is the frame's, so on a portrait
  /// or square one that's about 90%), to the nearest 5%.
  static double minSizeOf(Size? frame) {
    const least = EditTabStyle.minSize;
    if (frame == null || frame.width <= 0 || frame.height <= 0) return least;
    final short = min(frame.width, frame.height) / frame.width;
    return (max(least, least * landscape * short) * 20).round() / 20;
  }

  /// [style] as it's drawn over a [frame] that size: no smaller than
  /// [minSizeOf] lets it be.
  static EditTabStyle drawnOf(EditTabStyle style, Size? frame) {
    final least = minSizeOf(frame);
    return style.size >= least ? style : style.copyWith(size: least);
  }

  /// The padding above and below the text of a band at [size].
  static double padAt(double size) => pad * min(1, size);

  /// How high [band]'s text is drawn at most (a line too long for the
  /// band gets smaller), as a fraction of its width.
  static double textOf(BandLook band) {
    final size = band.style.size;
    final wanted = text * size;
    final most = band.maxAspect;
    if (most == null || size <= 1) return wanted;
    final fits = (most - 2 * padAt(size)) / (band.lines * lineHeight);
    return min(wanted, max(fits, text));
  }

  /// The bound on a band of [style] over a [frame] that size (null: not
  /// known): none at its default size or smaller.
  static double? maxAspectOf(EditTabStyle style, Size? frame) {
    if (style.size <= 1) return null;
    final known = frame != null && frame.width > 0 && frame.height > 0;
    return grownTo * (known ? frame.height / frame.width : 1 / landscape);
  }

  /// How wide a band is drawn over a [frame] that size (null: not known).
  static int widthOf(Size? frame) {
    if (frame == null || frame.width <= 0 || frame.height <= 0) return width;
    return frame.width.round().clamp(width, maxWidth);
  }
}

/// The video's title, at its top left: one or two [lines] (the first
/// larger), white on a see-through dark box ([TitleLayout]).
final class TitleLook extends LayerLook {
  const TitleLook(this.lines);

  final List<String> lines;

  @override
  bool operator ==(Object other) =>
      other is TitleLook && listEquals(other.lines, lines);

  @override
  int get hashCode => Object.hashAll(lines);

  @override
  String toString() => 'TitleLook($lines)';
}

/// The watermark, at the bottom right: [text], one small line, white and
/// see-through ([WatermarkLayout]).
final class WatermarkLook extends LayerLook {
  const WatermarkLook(this.text);

  final String text;

  @override
  bool operator ==(Object other) =>
      other is WatermarkLook && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'WatermarkLook($text)';
}

/// The title's sizes, as fractions of the frame's short side: its first
/// line's text [line1] high, its second's [line2] (80% of it), each line
/// [lineHeight] times its text; the box [padV] above and below them and
/// [padH] either side, [margin] in from the top left. And its times
/// ([titleLayers]): a [card] at the kept part's start, fading in over
/// [fade], held for [hold] and fading out over [fade]; and one at its
/// end, fading in over [fade] and held to the end. On a kept part shorter
/// than [apart] (no room for both cards apart) it stays on throughout,
/// fading in over [fade]. Lines are at most [maxChars] long, and there
/// are at most [maxLines].
abstract final class TitleLayout {
  static const line1 = 0.05;
  static const line2 = 0.04;
  static const lineHeight = 1.25;
  static const padV = 0.0125;
  static const padH = 0.02;
  static const margin = 0.035;
  static const fade = Duration(seconds: 6);
  static const hold = Duration(seconds: 3);
  static const card = Duration(seconds: 15);
  static const apart = Duration(seconds: 40);
  static const maxLines = EditTitle.maxLines;
  static const maxChars = EditTitle.maxChars;

  /// How high the box is, for [lines] lines (one or two).
  static double heightU(int lines) =>
      2 * padV + line1 * lineHeight + (lines > 1 ? line2 * lineHeight : 0);
}

/// The watermark's sizes, as fractions of the frame's short side: its
/// text [text] high, in a strip [heightU] high, [margin] in from the
/// bottom right corner (over the tab's bands, where they're drawn).
abstract final class WatermarkLayout {
  static const text = 0.022;
  static const heightU = 0.03;
  static const margin = 0.03;
}

/// Something drawn over the video ([look]), from [from] to [to] in the
/// output (null: to its end), placed by [anchor]: [heightU] high (for a
/// corner's; a bottom band is as wide as the frame, as high as its image
/// makes it), [marginU] in from the corner and the bottom right's
/// [liftU] higher, all as fractions of the frame's short side, so they're
/// the same on a portrait and a landscape video, and no one but the
/// renderer needs the frame's size; and [liftW] higher still, as a
/// fraction of the frame's width (none of today's layers is lifted: the
/// watermark sits in the corner, over the tab's bands). It fades
/// in over [fadeIn] from [from], to [opacity], and out over [fadeOut] to
/// [to] (none without an end). Layers of one [id] (`tab`, `title`,
/// `mark`) never overlap in time.
@immutable
class PlanLayer {
  const PlanLayer({
    required this.id,
    required this.look,
    required this.anchor,
    this.heightU = 0,
    this.marginU = 0,
    this.liftU = 0,
    this.liftW = 0,
    this.from = Duration.zero,
    this.to,
    this.fadeIn = Duration.zero,
    this.fadeOut = Duration.zero,
    this.opacity = 1,
  });

  final String id;
  final LayerLook look;
  final LayerAnchor anchor;
  final double heightU;
  final double marginU;
  final double liftU;
  final double liftW;
  final Duration from;
  final Duration? to;
  final Duration fadeIn;
  final Duration fadeOut;
  final double opacity;

  /// Whether [at] in the output is in its time, [from] to [to].
  bool within(Duration at) => at >= from && (to == null || at < to!);

  /// How opaque it is at [at] in the output, 0 to [opacity]: 0 outside
  /// it, rising from 0 over [fadeIn] from its start, falling to 0 over
  /// [fadeOut] to its end.
  double alphaAt(Duration at) {
    if (!within(at)) return 0;
    var level = 1.0;
    if (fadeIn > Duration.zero) {
      level = min(level, (at - from).inMicroseconds / fadeIn.inMicroseconds);
    }
    if (fadeOut > Duration.zero && to != null) {
      level = min(level, (to! - at).inMicroseconds / fadeOut.inMicroseconds);
    }
    return opacity * level;
  }

  /// Where it's drawn on a [frame] (upright, as it shows), an [image] that
  /// size drawn into it (scaled, its shape kept).
  Rect rectIn(Size frame, Size image) {
    final short = min(frame.width, frame.height);
    if (image.width <= 0 || image.height <= 0) return Rect.zero;
    if (anchor == LayerAnchor.bottomFull) {
      final height = frame.width * image.height / image.width;
      return Rect.fromLTWH(0, frame.height - height, frame.width, height);
    }
    final height = heightU * short;
    final width = height * image.width / image.height;
    final margin = marginU * short;
    return switch (anchor) {
      LayerAnchor.topLeft => Rect.fromLTWH(margin, margin, width, height),
      _ => Rect.fromLTWH(
        frame.width - margin - width,
        frame.height - margin - liftU * short - liftW * frame.width - height,
        width,
        height,
      ),
    };
  }

  /// The method channel's description of it, its look being the plan's
  /// [image]th image.
  Map<String, Object?> toChannel(int image) => {
    'id': id,
    'image': image,
    'anchor': anchor.name,
    'heightU': heightU,
    'marginU': marginU,
    'liftU': liftU,
    'liftW': liftW,
    'fromMs': from.inMilliseconds,
    'toMs': to?.inMilliseconds,
    'fadeInMs': fadeIn.inMilliseconds,
    'fadeOutMs': fadeOut.inMilliseconds,
    'opacity': opacity,
  };

  @override
  bool operator ==(Object other) =>
      other is PlanLayer &&
      other.id == id &&
      other.look == look &&
      other.anchor == anchor &&
      other.heightU == heightU &&
      other.marginU == marginU &&
      other.liftU == liftU &&
      other.liftW == liftW &&
      other.from == from &&
      other.to == to &&
      other.fadeIn == fadeIn &&
      other.fadeOut == fadeOut &&
      other.opacity == opacity;

  @override
  int get hashCode => Object.hash(
    id,
    look,
    anchor,
    heightU,
    marginU,
    liftU,
    liftW,
    from,
    to,
    fadeIn,
    fadeOut,
    opacity,
  );

  @override
  String toString() => 'PlanLayer($id $look, $from–$to)';
}

/// A build that draws the tab over takes it's already in the picture of
/// (`--dart-define=TABCAM_TAB_OVER_BURNED=true`): to check by eye that
/// the bands drawn sit over the burned ones, at the same frames (the
/// time base and the lag). Never on in a release.
const tabOverBurned = bool.fromEnvironment('TABCAM_TAB_OVER_BURNED');

/// Whether a take with [log] (none: not a take, or one saved before
/// takes kept one) can have its tab drawn over it: it has a tab, and it
/// isn't in its picture already ([TakeLog.burned]).
bool tabOffered(TakeLog? log) =>
    log?.tab != null && (!log!.burned || tabOverBurned);

/// The tab's bands over the kept part, from [start] to [end] in the
/// file, of a take whose log has [tab] and [lagMs]: each neckline from
/// when it showed until the next ([bandsOf], a turn back to the same one
/// carrying it on), at its time in the file ([TakeTab.fileMarks]), in
/// the output, cut to it (what falls outside is left out); looking as
/// [style] says, over a [frame] that size (null: not known; [BandLook]),
/// never smaller than it can be read there ([TabLayout.drawnOf]).
List<PlanLayer> tabLayers(
  TakeTab tab,
  int lagMs,
  Duration start,
  Duration end, {
  EditTabStyle style = EditTabStyle.standard,
  Size? frame,
}) {
  final length = end - start;
  if (length <= Duration.zero) return const [];
  final layers = <PlanLayer>[];
  final drawn = TabLayout.drawnOf(style, frame);
  final maxAspect = TabLayout.maxAspectOf(drawn, frame);
  final width = TabLayout.widthOf(frame);
  for (final band in bandsOf(tab.fileMarks(lagMs))) {
    var from = band.start - start;
    var to = (band.end ?? end) - start;
    if (from < Duration.zero) from = Duration.zero;
    if (to > length) to = length;
    if (to <= from) continue;
    layers.add(
      PlanLayer(
        id: 'tab',
        look: BandLook(
          tab.lines[band.line],
          style: drawn,
          maxAspect: maxAspect,
          width: width,
        ),
        anchor: LayerAnchor.bottomFull,
        from: from,
        to: to,
      ),
    );
  }
  return layers;
}

/// The title over a kept part [length] long (zero: not known), showing
/// [lines] (as [titleText] cleans them) at the top left ([TitleLayout]):
/// a card at the start, fading in over [TitleLayout.fade], held and
/// fading out over as long again; and one at the end, fading in over
/// [TitleLayout.fade] and held to the end (under the video's fade to
/// black, where there's one). On a kept part shorter than
/// [TitleLayout.apart] one layer throughout, fading in over
/// [TitleLayout.fade] (at most half the kept part). Empty when there's
/// nothing to show.
List<PlanLayer> titleLayers(List<String> lines, Duration length) {
  final text = titleText(lines);
  if (text.isEmpty) return const [];
  PlanLayer card({
    Duration from = Duration.zero,
    Duration? to,
    Duration fadeIn = Duration.zero,
    Duration fadeOut = Duration.zero,
  }) => PlanLayer(
    id: 'title',
    look: TitleLook(text),
    anchor: LayerAnchor.topLeft,
    heightU: TitleLayout.heightU(text.length),
    marginU: TitleLayout.margin,
    from: from,
    to: to,
    fadeIn: fadeIn,
    fadeOut: fadeOut,
  );
  const fade = TitleLayout.fade;
  if (length <= Duration.zero) return [card(fadeIn: fade)];
  if (length < TitleLayout.apart) {
    return [card(fadeIn: PageEdit.fadeWithin(fade, length))];
  }
  return [
    card(to: TitleLayout.card, fadeIn: fade, fadeOut: fade),
    card(from: length - TitleLayout.card, fadeIn: fade),
  ];
}

/// [lines] as a title shows them: each trimmed and at most
/// [TitleLayout.maxChars] long ([clipChars]), the empty ones left out, at most
/// [TitleLayout.maxLines].
List<String> titleText(List<String> lines) => [
  for (final line in lines)
    if (line.trim() case final t when t.isNotEmpty)
      clipChars(t, TitleLayout.maxChars),
].take(TitleLayout.maxLines).toList();

/// The title's lines a video edited by [edit] shows, of a capture whose
/// own are [title] ([captureTitleLines]): the edit's own text, else the
/// capture's; none when it's off.
List<String> shownTitle(PageEdit? edit, List<String> title) =>
    titleText(switch (edit?.title) {
      final shown? => shown.linesOr(title),
      null => title,
    });

/// The watermark's text, on every video and in every language: the
/// app's name, nothing else.
const watermarkText = 'tabs.cam';

/// The watermark, [text], in the bottom right corner, the whole video
/// through, over the tab's bands where they're drawn ([WatermarkLayout]).
PlanLayer watermarkLayer(String text) => PlanLayer(
  id: 'mark',
  look: WatermarkLook(text),
  anchor: LayerAnchor.bottomRight,
  heightU: WatermarkLayout.heightU,
  marginU: WatermarkLayout.margin,
);

/// The default title of a capture named [title], by [artist]: the name
/// (a copy's " (copy)" left off) and the artist, two lines; with no
/// artist, a name like "Blue Riff by Made-up Band" (or with " – " or
/// " - ") split into the two. A name the app gave it ("Tab 2026-11-11
/// 10:00", `defaultTitle`) is no title.
List<String> captureTitleLines(String title, String artist) {
  var name = title.trim();
  const copy = ' (copy)';
  while (name.endsWith(copy)) {
    name = name.substring(0, name.length - copy.length).trimRight();
  }
  if (_appTitle.hasMatch(name)) name = '';
  final by = artist.trim();
  if (by.isEmpty && name.isNotEmpty) {
    for (final separator in const [' by ', ' – ', ' - ']) {
      final at = name.indexOf(separator);
      if (at <= 0) continue;
      final song = name.substring(0, at).trim();
      final band = name.substring(at + separator.length).trim();
      if (song.isNotEmpty && band.isNotEmpty) return titleText([song, band]);
    }
  }
  if (name.isEmpty) return const [];
  return titleText([name, by]);
}

/// A name the app gives a new capture (`defaultTitle`).
final _appTitle = RegExp(r'^Tab \d{4}-\d{2}-\d{2} \d{2}:\d{2}$');

/// The fades of an output [length] long: in from black (and silence)
/// over [fadeIn] from its start, out to black over [fadeOut] to its end,
/// both straight lines; the picture (with what's drawn over it) is as
/// bright, and both lanes as loud, as [levelAt] says.
@immutable
class Fades {
  const Fades({
    this.fadeIn = Duration.zero,
    this.fadeOut = Duration.zero,
    this.length = Duration.zero,
  });

  static const none = Fades();

  final Duration fadeIn;
  final Duration fadeOut;
  final Duration length;

  /// Whether there's any.
  bool get any => fadeIn > Duration.zero || fadeOut > Duration.zero;

  /// How much of the picture and the sound comes through at [at] in the
  /// output, 0 (black and silent) to 1: rising from 0 at its start over
  /// [fadeIn], falling to 0 at its end over [fadeOut]. Before its start
  /// it's as at its start, after its end as at its end: black and silent
  /// only on a side that fades, so a frame drawn a little past a hard cut
  /// (a fade of 0) isn't.
  double levelAt(Duration time) {
    if (!any) return 1;
    final at = time < Duration.zero
        ? Duration.zero
        : time > length
        ? length
        : time;
    var level = 1.0;
    if (fadeIn > Duration.zero && at < fadeIn) {
      level = at.inMicroseconds / fadeIn.inMicroseconds;
    }
    final left = length - at;
    if (fadeOut > Duration.zero && left < fadeOut) {
      level = min(level, left.inMicroseconds / fadeOut.inMicroseconds);
    }
    return level.clamp(0.0, 1.0);
  }

  /// How dark the black drawn over the picture is at [at]: 1 − [levelAt].
  double blackAt(Duration at) => 1 - levelAt(at);

  @override
  bool operator ==(Object other) =>
      other is Fades &&
      other.fadeIn == fadeIn &&
      other.fadeOut == fadeOut &&
      other.length == length;

  @override
  int get hashCode => Object.hash(fadeIn, fadeOut, length);

  @override
  String toString() => 'Fades($fadeIn in, $fadeOut out of $length)';
}

/// What moves sound in a plan: what the preview's players must seek again
/// for when it changes (a volume alone doesn't move anything).
@immutable
class PlanTimeline {
  const PlanTimeline(this.start, this.end, this.song, this.clips);

  final Duration start;
  final Duration end;
  final String? song;
  final List<SongClip> clips;

  @override
  bool operator ==(Object other) =>
      other is PlanTimeline &&
      other.start == start &&
      other.end == end &&
      other.song == song &&
      listEquals(other.clips, clips);

  @override
  int get hashCode => Object.hash(start, end, song, Object.hashAll(clips));
}

/// How an edit is rendered: the one description that Download hands to
/// the platform's renderer (`VideoEditing.render`) and that the preview
/// plays (`EditedPlayback`). Derived from the edit, never stored. Times
/// are in the output, where 0 is the kept part's start, except [start]
/// and [end], the kept part of [input].
///
/// The two lanes are mixed: the video's own sound ([own]) and the song
/// ([song]), each at its volume. Over the picture, its [layers]: the tab,
/// as it showed while a take recorded (from the take's log), the
/// watermark and the title. It fades in from black over [fadeIn] and
/// out to black over [fadeOut] ([fades]): the picture, with what's drawn
/// over it, and both lanes' volumes ramping with it.
@immutable
class RenderPlan {
  const RenderPlan({
    required this.start,
    required this.end,
    this.input,
    this.duration = Duration.zero,
    this.format = EditFormat.mp4,
    this.video = true,
    this.own = const OwnLane(),
    this.song,
    this.layers = const [],
    this.keepsFormat = false,
    this.fadeIn = Duration.zero,
    this.fadeOut = Duration.zero,
  });

  /// The plan of [edit] (null: the whole video as it is) for [kind], made
  /// in [formats]: [input] is the video, [duration] long, a file with
  /// [inputExtension]; [songFile] the song lane's file, [songLength]
  /// long. A [preview]'s plan leaves the files out, and keeps a lane that
  /// isn't heard (muted, or at 0%) at volume 0, so muting and unmuting
  /// only change a volume and move nothing; Download's leaves it out.
  /// The video's [takeLog] (one of Cam's takes) puts its tab over it
  /// ([tabLayers]), where it can be ([tabOffered]) and the edit doesn't
  /// turn it off ([PageEdit.tab]), even with no edit (the tab is on by
  /// default), looking as the edit says ([PageEdit.tabStyle]) over the
  /// video's [frame] (its size as shown, in pixels; null: not known). The
  /// [title] is the capture's ([captureTitleLines]): the title's text
  /// unless the edit has its own ([PageEdit.title]), drawn unless it's
  /// turned off, at the kept part's start and its end ([titleLayers]).
  /// The [watermark] (its text; null: none, as in
  /// the file screen's player) is drawn unless the edit turns it off
  /// ([PageEdit.watermark]) and the one downloading has Premium now
  /// ([premium], or a build without the service): an edit a Premium user
  /// made downloads with it for anyone else; it sits in the bottom right
  /// corner, over the tab where it's drawn. The sound alone has no
  /// layers. It fades in and out as the edit says (3 s each by default,
  /// none at most half the kept part long:
  /// [PageEdit.fadeWithin]), unless not [fades] (the file screen's player,
  /// which loops the video, leaves them to Download).
  factory RenderPlan.of(
    PageEdit? edit, {
    XFile? input,
    Duration duration = Duration.zero,
    String? inputExtension,
    XFile? songFile,
    Duration songLength = Duration.zero,
    RenderKind kind = RenderKind.video,
    EditFormats formats = EditFormats.standard,
    TakeLog? takeLog,
    List<String> title = const [],
    String? watermark,
    bool premium = false,
    bool preview = false,
    bool fades = true,
    Size? frame,
  }) {
    final start = edit?.start ?? Duration.zero;
    final end = edit?.end ?? duration;
    final length = end - start;
    final audible = kind != RenderKind.silent;
    OwnLane? own;
    if (audible && (edit == null || edit.ownAudible)) {
      own = OwnLane(
        volume: edit?.ownLevel ?? 1,
        stereo: edit?.ownStereo ?? LaneStereo.standard,
        stems: edit?.ownStems ?? LaneStems.none,
      );
    } else if (audible && preview) {
      own = OwnLane(
        volume: 0,
        stereo: edit?.ownStereo ?? LaneStereo.standard,
        stems: edit?.ownStems ?? LaneStems.none,
      );
    }
    SongLane? song;
    if (audible &&
        edit != null &&
        edit.hasSong &&
        (preview || edit.songAudible)) {
      // Lined up by itself (auto): where Cam noted it playing in the
      // take, moved as the edit moved it. Placed by hand (or auto with no
      // log to line it up by): one clip, as the bar places it.
      final logged = edit.songMode == SongMode.auto
          ? LoggedSong.of(takeLog)
          : null;
      final List<SongClip> clips;
      if (logged != null && logged.page == edit.trackId) {
        clips = logged.clipsIn(edit, songLength);
      } else {
        final span = trackSpan(
          length,
          songLength,
          edit.offset,
          trackStart: edit.trackStart,
          trackEnd: edit.trackEnd,
        );
        clips = [
          if (span != null)
            SongClip(at: span.gap, from: span.from, to: span.to),
        ];
      }
      song = SongLane(
        file: songFile,
        page: edit.trackId,
        volume: edit.songAudible ? edit.songLevel : 0,
        stereo: edit.songStereo,
        stems: edit.songStems,
        clips: clampClips(clips, length),
      );
    }
    final video = kind != RenderKind.sound;
    final layers = <PlanLayer>[];
    if (video) {
      if (tabOffered(takeLog) && (edit?.tab ?? true)) {
        layers.addAll(
          tabLayers(
            takeLog!.tab!,
            takeLog.lagMs,
            start,
            end,
            style: edit?.tabStyle ?? EditTabStyle.standard,
            frame: frame,
          ),
        );
      }
      if (watermark != null && !(edit?.watermark == false && premium)) {
        layers.add(watermarkLayer(watermark));
      }
      layers.addAll(titleLayers(shownTitle(edit, title), length));
    }
    return RenderPlan(
      start: start,
      end: end,
      input: input,
      duration: duration,
      format: video ? formats.video : formats.sound,
      video: video,
      own: own,
      song: song,
      layers: layers,
      keepsFormat:
          kind != RenderKind.sound && formats.keepsAsIs(inputExtension),
      fadeIn: fades
          ? PageEdit.fadeWithin(edit?.fadeIn ?? PageEdit.defaultFade, length)
          : Duration.zero,
      fadeOut: fades
          ? PageEdit.fadeWithin(edit?.fadeOut ?? PageEdit.defaultFade, length)
          : Duration.zero,
    );
  }

  /// The video (a path on Android and iOS, bytes on the web); left out of
  /// a preview's plan.
  final XFile? input;

  /// How long [input] is (zero: not known).
  final Duration duration;

  /// The part of [input] kept.
  final Duration start;
  final Duration end;

  /// The file made.
  final EditFormat format;

  /// Whether the picture goes in: false for the sound alone.
  final bool video;

  /// The video's own sound; null: left out.
  final OwnLane? own;

  /// The song lane; null: none.
  final SongLane? song;

  /// What's drawn over the picture, in the order drawn (none for the
  /// sound alone).
  final List<PlanLayer> layers;

  /// Whether [input] is already a file in [format] (or MPEG-4), so one
  /// the plan doesn't change can be saved as it is.
  final bool keepsFormat;

  /// How long it fades in from black (and silence) at its start, and out
  /// to black at its end ([fades]); 0: none. At most half its [length]
  /// each.
  final Duration fadeIn;
  final Duration fadeOut;

  /// Its fades, over its [length].
  Fades get fades => Fades(fadeIn: fadeIn, fadeOut: fadeOut, length: length);

  /// The [layers]' looks, each once, in the order first used: the images
  /// the renderers are given ([toChannel]'s `images`).
  List<LayerLook> get looks => {for (final l in layers) l.look}.toList();

  /// How long the output is.
  Duration get length => end - start;

  /// Whether the video's own sound is heard in the output.
  bool get ownHeard => own != null && own!.volume > 0;

  /// Whether the song is heard in the output.
  bool get songHeard =>
      song != null && song!.volume > 0 && song!.clips.isNotEmpty;

  /// Whether the output has any sound in it.
  bool get hasSound => ownHeard || songHeard;

  /// This plan with the video's own sound alone in it, the song lane left
  /// out: one of the files of Download's zip of the edit's parts, as
  /// [songAlone] is. Each is as it is in the mix (its level, channels,
  /// balance, instruments and the fades), from the kept part's start, so
  /// the two played together from their starts are the edit's sound.
  RenderPlan get ownAlone => _lanes(own, null);

  /// This plan with the song alone in it, placed as the edit places it,
  /// the video's own sound left out ([ownAlone]).
  RenderPlan get songAlone => _lanes(null, song);

  RenderPlan _lanes(OwnLane? own, SongLane? song) => RenderPlan(
    start: start,
    end: end,
    input: input,
    duration: duration,
    format: format,
    video: video,
    own: own,
    song: song,
    layers: layers,
    keepsFormat: keepsFormat,
    fadeIn: fadeIn,
    fadeOut: fadeOut,
  );

  /// Whether Download can save [input] as it is: the whole video, its own
  /// sound as it is (its level, channels, balance and instruments) and nothing else (nothing drawn over it, no fades),
  /// already in the format made. Only then is no file made.
  bool get passthrough =>
      video &&
      keepsFormat &&
      layers.isEmpty &&
      !fades.any &&
      start <= Duration.zero &&
      end >= duration &&
      own?.volume == 1 &&
      own!.asRecorded &&
      song == null;

  /// What moves sound in it ([PlanTimeline]).
  PlanTimeline get timeline =>
      PlanTimeline(start, end, song?.page, song?.clips ?? const []);

  /// Where the song is at [at] in the output; null in a gap.
  Duration? songAt(Duration at) =>
      song == null ? null : songAtIn(song!.clips, at);

  /// The method channel's arguments for `render`
  /// (`tabcam/video_edit`): writing to [output], its progress reported
  /// as [job]; the layers' [images] (PNGs, one per look, as [looks]
  /// orders them; `layerImages`).
  Map<String, Object?> toChannel({
    required String output,
    int? job,
    List<Uint8List> images = const [],
  }) {
    if (layers.isNotEmpty && images.length != looks.length) {
      throw ArgumentError('A plan with layers needs their images');
    }
    final index = {for (final (i, look) in looks.indexed) look: i};
    return {
      'input': input?.path,
      'output': output,
      'video': video,
      'startMs': start.inMilliseconds,
      'endMs': end.inMilliseconds,
      if (own case final own?)
        'own': {
          'volume': own.volume,
          if (!own.stereo.isStandard) 'mix': own.stereo.matrix,
          if (own.stems.gains case final gains?)
            'stems': StemSplit.toChannel(gains),
        },
      if (song case final song?)
        'song': {
          'path': song.file?.path,
          'volume': song.volume,
          if (!song.stereo.isStandard) 'mix': song.stereo.matrix,
          if (song.stems.gains case final gains?)
            'stems': StemSplit.toChannel(gains),
          'clips': [for (final c in song.clips) c.toJson()],
        },
      if (layers.isNotEmpty) ...{
        'images': images,
        'layers': [for (final l in layers) l.toChannel(index[l.look]!)],
      },
      if (fadeIn > Duration.zero) 'fadeInMs': fadeIn.inMilliseconds,
      if (fadeOut > Duration.zero) 'fadeOutMs': fadeOut.inMilliseconds,
      'job': ?job,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is RenderPlan &&
      other.input == input &&
      other.duration == duration &&
      other.start == start &&
      other.end == end &&
      other.format == format &&
      other.video == video &&
      other.own == own &&
      other.song == song &&
      listEquals(other.layers, layers) &&
      other.keepsFormat == keepsFormat &&
      other.fadeIn == fadeIn &&
      other.fadeOut == fadeOut;

  @override
  int get hashCode => Object.hash(
    input,
    duration,
    start,
    end,
    format,
    video,
    own,
    song,
    Object.hashAll(layers),
    keepsFormat,
    fadeIn,
    fadeOut,
  );

  @override
  String toString() =>
      'RenderPlan($start–$end of ${input?.name}, ${format.label}, '
      'video $video, own $own, song $song, ${layers.length} layers, '
      'fades $fadeIn/$fadeOut)';
}

/// The song a take's log lines up by itself ([SongMode.auto]): the one
/// Cam noted playing along longest ([page]; at its own speed: a song
/// played at another speed is noted, but no renderer plays one at another
/// speed yet, so those segments are left out), and where it played in the
/// take's file ([clips], in order: each `at` a time in the file, the log's
/// lag after the take's clock, moved by what the take's own sound told of
/// it, [TakeLog.sync], when it was found there: [measured]).
@immutable
class LoggedSong {
  const LoggedSong(
    this.page,
    this.clips, {
    this.measured = false,
    this.notedAt,
  });

  final String page;

  /// Never empty.
  final List<SongClip> clips;

  /// Whether [clips] are where the song was found in the take's sound
  /// ([TakeSync.found]), not only where the log noted it.
  final bool measured;

  /// Where the first clip is by the log alone (as [clips] were before the
  /// song was found in the take's sound); null: there.
  final Duration? notedAt;

  /// The song [log] lines up; null when it noted none (a take saved
  /// before Cam noted the song, or none played along).
  static LoggedSong? of(TakeLog? log) {
    if (log == null) return null;
    final segments = log.linedSong;
    if (segments.isEmpty) return null;
    final measured = log.sync?.page == segments.first.page && log.sync!.found;
    List<SongClip> clips({required bool synced}) {
      final clips = <SongClip>[];
      for (final s in segments) {
        var at = log.songFileMs(s, synced: synced);
        var from = s.from;
        final to = s.from + (s.to - s.at);
        // Playing as the take started: it played from the file's first
        // frame (the lag before the take's clock started) too.
        if (s.at <= 0) {
          final back = min(at, from);
          at -= back;
          from -= back;
        }
        // Before the file's start (its sound told so): cut there.
        if (at < 0) {
          from -= at;
          at = 0;
        }
        if (to <= from) continue;
        clips.add(
          SongClip(
            at: Duration(milliseconds: at),
            from: Duration(milliseconds: from),
            to: Duration(milliseconds: to),
          ),
        );
      }
      clips.sort((a, b) => a.at.compareTo(b.at));
      return clips;
    }

    final lined = clips(synced: true);
    if (lined.isEmpty) return null;
    return LoggedSong(
      segments.first.page,
      List.unmodifiable(lined),
      measured: measured,
      notedAt: measured ? clips(synced: false).firstOrNull?.at : null,
    );
  }

  /// [edit] with this song in its lane, lined up by itself (`song` not
  /// said: [SongMode.auto] with a song picked), its track keys placing
  /// the first clip as a song placed by hand is: what older apps play,
  /// and where it starts from when it's placed by hand here.
  PageEdit placed(PageEdit edit) => edit.copyWith(
    song: null,
    trackId: page,
    trackStart: clips.first.from,
    trackEnd: clips.first.to,
    offset: clips.first.at - edit.start,
  );

  /// How far [edit] moved the song from where it's lined up (its offset,
  /// less the first clip's): ‹ and › and a drag move it all. An edit that
  /// kept it where the log alone had it (kept before the song was found
  /// in the take's sound) didn't move it: it follows what was found.
  Duration shiftOf(PageEdit edit) {
    if (notedAt case final noted? when edit.offset == noted - edit.start) {
      return Duration.zero;
    }
    return edit.offset - (clips.first.at - edit.start);
  }

  /// Where the song starts and stops in the take's file, clip by clip, as
  /// [edit] has it ([shiftOf]; none past the song's end, [songLength],
  /// when known), in order, each once, those within the file ([duration]
  /// long): where a cut falls on the song's own edges.
  List<Duration> marksIn(
    PageEdit edit,
    Duration duration, {
    Duration songLength = Duration.zero,
  }) {
    final marks = <Duration>{};
    for (final c in clipsIn(edit, songLength)) {
      if (c.to <= c.from) continue;
      // In the file: the output's times start at the kept part's.
      for (final at in [c.at + edit.start, c.end + edit.start]) {
        if (at >= Duration.zero && at <= duration) marks.add(at);
      }
    }
    return marks.toList()..sort();
  }

  /// Its clips in [edit]'s output (0 its kept part's start), moved as the
  /// edit moved it ([shiftOf]), none past the song's end ([songLength],
  /// when known); not cut to the output yet ([clampClips]).
  List<SongClip> clipsIn(PageEdit edit, Duration songLength) {
    final shift = shiftOf(edit);
    return [
      for (final c in clips)
        SongClip(
          at: c.at - edit.start + shift,
          from: c.from,
          to: songLength > Duration.zero && c.to > songLength
              ? songLength
              : c.to,
        ),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is LoggedSong &&
      other.page == page &&
      other.measured == measured &&
      other.notedAt == notedAt &&
      listEquals(other.clips, clips);

  @override
  int get hashCode =>
      Object.hash(page, measured, notedAt, Object.hashAll(clips));
}

/// [edit] with the song [logged] lines up, where that's the page's
/// default: no edit (the whole video, [duration] long; none when that
/// isn't known) or one that says no song (none picked, nor taken out:
/// `song: off` stays out). Any other stays as it is.
PageEdit? withLoggedSong(
  PageEdit? edit,
  LoggedSong? logged, {
  required Duration duration,
}) {
  if (logged == null || !takesLoggedSong(edit)) return edit;
  if (edit == null) {
    if (duration <= Duration.zero) return null;
    return logged.placed(PageEdit(start: Duration.zero, end: duration));
  }
  return logged.placed(edit);
}

/// Whether [edit] leaves a take's song to its log ([withLoggedSong]):
/// none, or one that says no song.
bool takesLoggedSong(PageEdit? edit) =>
    edit == null || (edit.song == null && edit.trackId == null);

/// Where the song is at [at] in the output, from [clips] (in output
/// order); null in a gap between them, or past them.
Duration? songAtIn(List<SongClip> clips, Duration at) {
  var low = 0;
  var high = clips.length - 1;
  SongClip? found;
  // The last clip that starts at or before [at].
  while (low <= high) {
    final mid = (low + high) >> 1;
    if (clips[mid].at <= at) {
      found = clips[mid];
      low = mid + 1;
    } else {
      high = mid - 1;
    }
  }
  if (found == null || at >= found.end) return null;
  return found.from + (at - found.at) * found.speed;
}

/// [clips] cut to the output, [length] long: what falls before its start
/// or after its end is cut off (from the song too), what's left of none is
/// dropped; in output order. No renderer ever plays past the video's end.
List<SongClip> clampClips(List<SongClip> clips, Duration length) {
  final kept = <SongClip>[];
  for (final clip in clips) {
    if (clip.speed <= 0 || clip.to <= clip.from) continue;
    var at = clip.at;
    var from = clip.from;
    var to = clip.to;
    if (at < Duration.zero) {
      from += -at * clip.speed;
      at = Duration.zero;
    }
    final room = length - at;
    if (room <= Duration.zero) continue;
    final most = from + room * clip.speed;
    if (to > most) to = most;
    if (to <= from) continue;
    kept.add(SongClip(at: at, from: from, to: to, speed: clip.speed));
  }
  kept.sort((a, b) => a.at.compareTo(b.at));
  return kept;
}
