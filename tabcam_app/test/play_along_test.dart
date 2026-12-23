import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camera_platform_interface/camera_platform_interface.dart';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:tabcam_app/capture/head_gestures.dart';
import 'package:tabcam_app/capture/keep_takes.dart';
import 'package:tabcam_app/capture/level_meter.dart';
import 'package:tabcam_app/capture/link_frame.dart';
import 'package:tabcam_app/capture/media.dart';
import 'package:tabcam_app/capture/backing_track.dart';
import 'package:tabcam_app/capture/camera_list.dart';
import 'package:tabcam_app/capture/play_along_screen.dart';
import 'package:tabcam_app/capture/play_along_sidebar.dart';
import 'package:tabcam_app/capture/auto_pass.dart';
import 'package:tabcam_app/capture/sound_reader.dart';
import 'package:tabcam_app/capture/take_log.dart';
import 'package:tabcam_app/capture/take_h264.dart';
import 'package:tabcam_app/capture/take_priority.dart';
import 'package:tabcam_app/capture/take_syncer.dart';
import 'package:tabcam_app/capture/waveform.dart';
import 'package:tabcam_app/capture/take_recorder.dart';
import 'package:tabcam_app/capture/take_sound.dart';
import 'package:tabcam_app/dictionary/dictionary_sidebar.dart';
import 'package:tabcam_app/l10n/app_localizations.dart';
import 'package:tabcam_app/library/capture_event.dart';
import 'package:tabcam_app/library/event_store_memory.dart';
import 'package:tabcam_app/library/library.dart';
import 'package:tabcam_app/screens/delete_confirm.dart';
import 'package:tabcam_app/screens/event_screen.dart';
import 'package:tabcam_app/screens/file_delete.dart';
import 'package:tabcam_app/screens/game_controller.dart';
import 'package:tabcam_app/screens/messages.dart';
import 'package:tabcam_app/screens/sidebar_widths.dart';
import 'package:tabcam_app/screens/video_edit_screen.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_camera.dart';
import 'mini_player_test.dart' show FakeVideoPlatform;

/// Head gestures, faked: the test makes them.
class FakeHeads implements HeadTracking {
  FakeHeads(this.onGesture);

  final void Function(HeadGesture) onGesture;
  int frames = 0;
  bool disposed = false;

  @override
  bool active = true;

  /// Whether it was told a take records, each time it was told.
  final List<bool> recordings = [];

  @override
  set recording(bool recording) => recordings.add(recording);

  @override
  void onImage(CameraImage image) => frames++;

  @override
  final ValueNotifier<bool> face = ValueNotifier(true);

  @override
  set camera(CameraController camera) {}

  @override
  void dispose() => disposed = true;
}

/// The web's take recorder, faked: whether a microphone opens, whether
/// starting fails, and whether it lends its sound to the camera.
class FakeTakeRecorder implements TakeRecorder {
  bool sound = true;
  bool lends = true;
  Object? startError;
  int prepared = 0;
  int started = 0;
  int lent = 0;

  /// The microphones it lists, which it opens from ([opens]: false for
  /// one that won't), and what it was told, in turn (with `prepare`).
  List<TakeMic> mics = const [];
  bool opens = true;
  final List<String?> used = [];
  final List<String> order = [];

  @override
  Future<void> prepare() async {
    prepared++;
    order.add('prepare');
  }

  @override
  Future<List<TakeMic>> microphones() async => mics;

  @override
  Future<bool> useMicrophone(String? id) async {
    used.add(id);
    order.add('use $id');
    return opens;
  }

  /// What it tells the level meter.
  double? level;

  @override
  Future<double?> peak() async => level;

  /// The input volumes it was told, in turn.
  final List<double> gains = [];

  @override
  void setGain(double gain) => gains.add(gain);

  @override
  Future<bool> hasSound() async => sound;

  @override
  Future<bool> lendSoundToCamera() async {
    lent++;
    return lends;
  }

  @override
  Future<void> start() async {
    if (startError case final error?) throw error;
    started++;
    stopped = false;
  }

  /// How long it had recorded when the take's clock started, in ms.
  double? sinceStart = 120;

  @override
  double? msSinceStart() => started > 0 ? sinceStart : null;

  /// What it says the song plays through: [told] as the take starts,
  /// [toldAtStop] (when set) once it has stopped; and how often it was
  /// asked, or what it throws.
  TakeOutput? told;
  TakeOutput? toldAtStop;
  Object? outputError;
  int outputs = 0;
  bool stopped = false;

  @override
  Future<TakeOutput?> output() async {
    outputs++;
    if (outputError case final error?) throw error;
    return stopped && toldAtStop != null ? toldAtStop : told;
  }

  @override
  Future<XFile> stop() async {
    stopped = true;
    return _stopped();
  }

  Future<XFile> _stopped() async => XFile.fromData(
    Uint8List.fromList([7, started]),
    name: 'take.webm',
    mimeType: 'video/webm',
  );

  @override
  void dispose() {}
}

/// The level meter beside Rec: how many segments it lights.
int litSegments(WidgetTester tester) =>
    (tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byKey(const Key('cam-rec-level')),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as LevelMeterPainter)
        .lit;

/// The temporary folder, in a test's own.
class _Paths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Paths(this.temporary);

  final String temporary;

  @override
  Future<String?> getTemporaryPath() async => temporary;
}

const _back = CameraDescription(
  name: 'back',
  lensDirection: CameraLensDirection.back,
  sensorOrientation: 0,
);
const _front = CameraDescription(
  name: 'front',
  lensDirection: CameraLensDirection.front,
  sensorOrientation: 0,
);

/// A made-up riff, three necklines long.
const _tab = '''
[Riff]
e|--0--3--|
B|--1--1--|

e|--5--7--|
B|--5--8--|

e|--12-10-|
B|--13-12-|
''';

/// Rec's tooltip while recording.
const _stopKeys = 'Stop (+) · new take (/ or ,) · redo (.)';

/// The bar's Stop (Rec's, [_stopKeys], or Play's), not the sidebar's: a
/// take opens the sidebar, whose frame has a Stop too.
final _camStop = find.byElementPredicate((e) {
  final w = e.widget;
  if (w is! Tooltip || (w.message != 'Stop' && w.message != _stopKeys)) {
    return false;
  }
  var inSidebar = false;
  e.visitAncestorElements((a) {
    inSidebar = a.widget.key == const Key('cam-along-sidebar');
    return !inSidebar;
  });
  return !inSidebar;
});

/// The play-along list's own "Play along" heading (not the tab named so
/// above it, in Cam's view).
Finder alongHeading() => find.descendant(
  of: find.byKey(const Key('cam-along-sidebar')),
  matching: find.text('Play along'),
);

void main() {
  late FakeCameraPlatform camera;
  late FakeVideoPlatform video;
  setUp(() {
    CameraPlatform.instance = camera = FakeCameraPlatform();
    VideoPlayerPlatform.instance = video = FakeVideoPlatform();
    SidebarWidths.instance.clear();
    DictionaryState.instance.clear();
    // Takes are named by when they start: 10:00 today, then a minute
    // later each time.
    final today = DateTime.now();
    var minutes = 0;
    PlayAlongScreen.now = () =>
        DateTime(today.year, today.month, today.day, 10, minutes++);
    // Android (the tests' platform) records the take's sound in the app
    // where it can; here it can't, so the camera does, unless a test
    // fakes it (the Android group).
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          TakeSound.channel,
          (call) async => call.method == 'prepare'
              ? {'ok': false, 'reason': 'not in tests'}
              : null,
        );
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(TakeSound.channel, null);
    PlayAlongScreen.now = DateTime.now;
  });

  Future<void> frames(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// The count-in a take always has before its song plays, passed.
  Future<void> countedIn(WidgetTester tester) async {
    await tester.pump(BackingTrack.countInLength);
    await frames(tester);
  }

  Future<(Library, String)> capture(WidgetTester tester, {String? tab}) async {
    final library = Library(PlatformEventStore(), null, (_) async => null);
    late String id;
    await tester.runAsync(() async {
      await library.load();
      // Play plays at once (the count-in has tests of its own).
      await library.writeMeta(BackingTrack.metaName, '{"countIn":false}');
      final event = await library.create([
        img.encodeJpg(img.Image(width: 8, height: 8)),
      ]);
      id = (await library.update(event.copyWith(tabText: tab))).id;
    });
    return (library, id);
  }

  Widget app(Widget home) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  /// Pumps until [done] (a take saved, say), for up to a few seconds.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 50 && !done(); i++) {
      await frames(tester);
    }
    expect(done(), isTrue);
  }

  /// Whether Rec is back (the take saved).
  bool recReady(WidgetTester tester) {
    // Rec's own button (its menu's arrow is beside it).
    final rec = find
        .descendant(
          of: find.byKey(const Key('cam-rec')),
          matching: find.byType(IconButton),
        )
        .first;
    final button = tester.widget<IconButton>(rec);
    return button.tooltip == 'Rec (+ or .)' && button.onPressed != null;
  }

  String shown(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('neckline'))).data!;

  group("a camera that won't start", () {
    const webcam = CameraDescription(
      name: 'USB Webcam',
      lensDirection: CameraLensDirection.external,
      sensorOrientation: 0,
    );
    const infrared = CameraDescription(
      name: 'Integrated IR Camera',
      lensDirection: CameraLensDirection.external,
      sensorOrientation: 0,
    );

    test('infrared cameras go last; NotReadable is told apart', () {
      expect(orderCameras([infrared, webcam, _front]), [
        webcam,
        _front,
        infrared,
      ]);
      expect(looksInfrared('Integrated IR Camera'), isTrue);
      expect(looksInfrared('Windows Hello Infrared'), isTrue);
      expect(looksInfrared('Logitech BRIO'), isFalse);
      expect(looksInfrared('Iriun Webcam'), isFalse);
      expect(
        cameraNotReadable(CameraException('cameraNotReadable', 'x')),
        isTrue,
      );
      expect(
        cameraNotReadable(CameraException('CameraAccessDenied', 'x')),
        isFalse,
      );
      expect(cameraNotReadable(StateError('x')), isFalse);
    });

    testWidgets('Cam opens the next camera when the first won\'t start', (
      tester,
    ) async {
      final (library, id) = await capture(tester, tab: _tab);
      camera.unreadable.add(infrared.name);
      await tester.pumpWidget(
        app(
          PlayAlongScreen(
            library: library,
            eventId: id,
            cameras: () async => [infrared, webcam],
          ),
        ),
      );
      await frames(tester);
      expect(camera.opened, [infrared.name, webcam.name]);
      expect(find.byKey(const Key('preview')), findsOneWidget);
      expect(find.byKey(const Key('cam-try-again')), findsNothing);
    });

    testWidgets('none starting: it says another app may hold it, with Try '
        'again and Flip camera; Try again opens it once it\'s free', (
      tester,
    ) async {
      final (library, id) = await capture(tester, tab: _tab);
      camera.unreadable.addAll([webcam.name, _back.name]);
      await tester.pumpWidget(
        app(
          PlayAlongScreen(
            library: library,
            eventId: id,
            cameras: () async => [webcam, _back],
          ),
        ),
      );
      await frames(tester);
      expect(find.byKey(const Key('preview')), findsNothing);
      expect(
        find.textContaining('another app may be using it'),
        findsOneWidget,
      );
      expect(find.byTooltip('Flip camera'), findsOneWidget);

      // The other app lets go of it.
      camera.unreadable.clear();
      await tester.tap(find.byKey(const Key('cam-try-again')));
      await frames(tester);
      expect(find.byKey(const Key('preview')), findsOneWidget);
      expect(camera.opened.last, webcam.name);
    });
  });

  testWidgets('In Cam, H shows the keyboard shortcuts and doesn\'t turn the '
      'tab; shut, the keys turn it again', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(app(EventScreen(library: library, eventId: id)));
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam')));
    await frames(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    // Cam's own button (the capture's, under it, is the capture's).
    final button = find.descendant(
      of: find.byType(PlayAlongScreen),
      matching: find.byKey(const Key('keys-help')),
    );
    expect(button, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
    await frames(tester);
    expect(find.byKey(const Key('keys-help-overlay')), findsOneWidget);
    expect(find.text('Takes'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
    await frames(tester);
    expect(find.byKey(const Key('keys-help-overlay')), findsNothing);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);
    // The button too, and the keys are Cam's again after it.
    await tester.tap(button);
    await frames(tester);
    expect(find.byKey(const Key('keys-help-overlay')), findsOneWidget);
    await tester.tap(find.text('Close'));
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);
  });

  testWidgets('Cam opens the front camera with the tab, one neckline at a '
      'time; keys move along it', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(app(EventScreen(library: library, eventId: id)));
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam')));
    await frames(tester);
    expect(find.byType(PlayAlongScreen), findsOneWidget);
    expect(find.byKey(const Key('preview')), findsOneWidget);
    expect(shown(tester), '[Riff]\ne|--0--3--|\nB|--1--1--|');
    expect(find.text('1 / 3'), findsOneWidget);

    // Any key: the next; Backspace, ←, ↑ and Page Up: the one before.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(shown(tester), 'e|--5--7--|\nB|--5--8--|');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);
    // The last stays the last.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);
    for (final back in [
      LogicalKeyboardKey.backspace,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await tester.sendKeyEvent(back);
      await tester.pump();
    }
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);
    // Shift alone is no key press.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);

    // A tap on the neckline, and its arrows.
    await tester.tap(find.byKey(const Key('neckline')));
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous phrase (↑)'));
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);
  });

  testWidgets('Tab hides the tab from the screen and shows it again; '
      'hidden, keys still turn it', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(app(EventScreen(library: library, eventId: id)));
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam')));
    await frames(tester);
    expect(find.byKey(const Key('neckline')), findsOneWidget);
    expect(find.text('Hide tab'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cam-tab')));
    await tester.pump();
    expect(find.byKey(const Key('neckline')), findsNothing);
    expect(find.text('Show tab'), findsOneWidget);

    // Hidden, a key still turns it (the keys came back to Cam).
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    await tester.tap(find.byKey(const Key('cam-tab')));
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('Hide tab'), findsOneWidget);
  });

  testWidgets('Rec records a take into the capture, saved at once as the '
      'camera recorded it: no tab burned in (no "Adding the tab" card), its '
      'log keeping the tab apart from its picture; Play plays it back', (
    tester,
  ) async {
    final (library, id) = await capture(tester, tab: _tab);
    // What used to burn the tab in: never called.
    final overlays = <MethodCall>[];
    const overlay = MethodChannel('tabcam/take_overlay');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(overlay, (call) async {
      overlays.add(call);
      return (call.arguments as Map)['output'];
    });
    addTearDown(() => messenger.setMockMethodCallHandler(overlay, null));
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_back, _front],
        ),
      ),
    );
    await frames(tester);
    expect(camera.opened, ['front']);
    // Nothing to play yet.
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: find.byKey(const Key('cam-play')),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.recording, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.tap(_camStop);
    await tester.pump();
    expect(find.text('Adding the tab to the video…'), findsNothing);
    await until(tester, () => recReady(tester));
    expect(camera.recording, isFalse);
    expect(overlays, isEmpty);
    expect(find.text('Adding the tab to the video…'), findsNothing);
    expect(find.text('Take 10:00 added to the capture'), findsOneWidget);
    var pages = library.byId(id)!.pages;
    expect(pages, hasLength(2));
    expect(pages.last.kind, PageKind.video);
    expect(pages.last.title, 'Take 10:00');
    // Marked as Cam's take.
    expect(pages.last.take, isTrue);
    // What's saved is the camera's file as it is.
    late Uint8List saved;
    await tester.runAsync(
      () async => saved = await library.original(library.byId(id)!, pages.last),
    );
    expect(saved, [9, 1]);
    // Its log: the tab not in its picture (the editor draws it), the
    // necklines it showed, each turn, and the lag, told from the camera's
    // start and stop.
    final log = pages.last.takeLog!;
    expect(log.burned, isFalse);
    expect(log.tab!.lines, [
      '[Riff]\ne|--0--3--|\nB|--1--1--|',
      'e|--5--7--|\nB|--5--8--|',
    ]);
    expect([for (final (_, line) in log.tab!.marks) line], [0, 1]);
    expect(log.tab!.marks.first.$1, 0);
    // The editor's bands: the first neckline, then the second.
    final bands = bandsOf(log.tab!.fileMarks(log.lagMs));
    expect([for (final b in bands) b.line], [0, 1]);
    expect(bands.first.start, Duration.zero);
    expect(bands.last.end, isNull);
    expect(log.lagFrom, LagFrom.bounds);
    expect(log.lagRaw.keys, [
      'startCallMs',
      'startReturnMs',
      'stopCallMs',
      'stopReturnMs',
    ]);
    expect(log.lagRaw['startCallMs'], lessThanOrEqualTo(0));
    expect(log.lagMs, greaterThanOrEqualTo(0));
    expect(log.song, isEmpty);

    // A second take, a minute later: Take 10:01.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    pages = library.byId(id)!.pages;
    expect(pages.last.title, 'Take 10:01');

    await tester.tap(find.byTooltip('Play'));
    await frames(tester);
    expect(video.playing, hasLength(1));
    expect(find.byKey(const Key('preview')), findsNothing);
    await tester.tap(_camStop);
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(find.byKey(const Key('preview')), findsOneWidget);
  });

  testWidgets('a take\'s log keeps every turn of the tab as it came (with '
      'Auto-pass off, the tab hidden), the phrase passes as before; '
      'the tab never in its picture, the log says so', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    // Hidden, it still turns, and the turn is noted.
    await tester.tap(find.byKey(const Key('cam-tab')));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    // Auto-pass off: a turn, but no pass of the take's.
    await tester.tap(find.byKey(const Key('cam-auto-pass')));
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));

    var take = library.byId(id)!.pages.last;
    final log = take.takeLog!;
    expect(log.burned, isFalse);
    expect(log.tab!.lines, hasLength(3));
    expect([for (final (_, line) in log.tab!.marks) line], [0, 1, 2, 1]);
    // The phrase passes leave the turn made with Auto-pass off out.
    final marks = [
      for (final (ms, line) in log.tab!.marks)
        (Duration(milliseconds: ms), line),
    ];
    List<(PassDirection, int, int)> passes(PhraseTimes times) => [
      for (final p in times.passes) (p.direction, p.line, p.count),
    ];
    final saved = passes(library.phrasesOf(id, take.id));
    expect(saved, passes(takePhrases(marks, skip: {3})));
    expect(saved, isNot(passes(takePhrases(marks))));
    expect(saved, isNotEmpty);

    // The next take, too: only what it showed.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    take = library.byId(id)!.pages.last;
    expect(take.title, 'Take 10:01');
    expect(take.takeLog!.burned, isFalse);
    // Only the neckline it showed: the second.
    expect(take.takeLog!.tab!.lines, ['e|--5--7--|\nB|--5--8--|']);
    expect(take.takeLog!.tab!.marks, [(0, 0)]);
  });

  testWidgets('with no tab, a take\'s log has none', (tester) async {
    final (library, id) = await capture(tester);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    final log = library.byId(id)!.pages.last.takeLog!;
    expect(log.tab, isNull);
    expect(log.burned, isFalse);
  });

  testWidgets('reopened, Cam plays the capture\'s last take, its necklines '
      'turning as its log says (lag and all), even those its tab has no '
      'more', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    // An older take, recorded when the tab had another first line.
    const old = 'e|--3--5--|\nB|--3--5--|';
    final log = TakeLog(
      burned: false,
      lagMs: 200,
      lagFrom: LagFrom.bounds,
      tab: TakeTab.of(
        [old, 'e|--12-10-|\nB|--13-12-|'],
        [(Duration.zero, 0), (const Duration(seconds: 5), 1)],
      ),
    );
    await tester.runAsync(() async {
      await library.addMedia(
        library.byId(id)!,
        [
          Media(
            XFile.fromData(Uint8List.fromList([5, 5]), name: 'take.mp4'),
            PageKind.video,
            'mp4',
          ),
        ],
        take: true,
        takeLog: log,
      );
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.text('1 / 3'), findsOneWidget);

    video.position = const Duration(seconds: 1);
    await tester.tap(find.byTooltip('Play'));
    await frames(tester);
    expect(video.playing, hasLength(1));
    // Its own first line, no longer the tab's: shown as it was.
    expect(shown(tester), old);
    expect(find.text('1 / 3'), findsNothing);
    // 5 s on the take's clock is 5.2 s in the file.
    video.position = const Duration(milliseconds: 5100);
    await frames(tester);
    expect(shown(tester), old);
    video.position = const Duration(milliseconds: 5300);
    await frames(tester);
    expect(shown(tester), 'e|--12-10-|\nB|--13-12-|');
    expect(find.text('3 / 3'), findsOneWidget);

    await tester.tap(_camStop);
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(find.text('3 / 3'), findsOneWidget);
  });

  /// Adds a take ([extension]'s) to capture [id], as another device's
  /// arrives.
  Future<void> addTake(
    WidgetTester tester,
    Library library,
    String id, {
    String extension = 'mp4',
  }) => tester.runAsync(() async {
    await library.addMedia(
      library.byId(id)!,
      [
        Media(
          XFile.fromData(Uint8List.fromList([5, 5]), name: 'take.$extension'),
          PageKind.video,
          extension,
        ),
      ],
      take: true,
      takeLog: const TakeLog(burned: true),
    );
  });

  bool playEnabled(WidgetTester tester) =>
      tester
          .widget<IconButton>(
            find.descendant(
              of: find.byKey(const Key('cam-play')),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed !=
      null;

  testWidgets('while the take Play plays opens (its file still arriving), '
      'Rec and . wait, and Play, showing Stop, lets it go', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await addTake(tester, library, id);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(recReady(tester), isTrue);

    var hold = video.createHold = Completer<void>();
    await tester.tap(find.byTooltip('Play'));
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(recReady(tester), isFalse);
    // (1 is the sidebar song's play / pause, not Rec.)
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await frames(tester);
    expect(camera.recording, isFalse);
    // Play again: let go of; it opens to be let go of at once.
    await tester.tap(_camStop);
    await frames(tester);
    expect(recReady(tester), isTrue);
    hold.complete();
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(video.disposed, [video.lastPlayer]);
    expect(find.byTooltip('Play'), findsOneWidget);

    // Waited for, it plays.
    hold = video.createHold = Completer<void>();
    await tester.tap(find.byTooltip('Play'));
    await frames(tester);
    expect(recReady(tester), isFalse);
    hold.complete();
    await frames(tester);
    expect(video.playing, hasLength(1));
    await tester.tap(_camStop);
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(recReady(tester), isTrue);
  });

  testWidgets('on iOS, Play passes over a take it can\'t play (a WebM, '
      'recorded in a browser) for the last it can', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(TakeAudio.channel, (_) async => null);
    addTearDown(
      () => messenger.setMockMethodCallHandler(TakeAudio.channel, null),
    );
    expect(takePlaysHere('video/webm'), isTrue);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      expect(takePlaysHere('video/webm'), isFalse);
      expect(takePlaysHere('video/mp4'), isTrue);
      final (library, id) = await capture(tester, tab: _tab);
      await addTake(tester, library, id, extension: 'webm');
      Widget cam() => app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      );
      await tester.pumpWidget(cam());
      await frames(tester);
      // Only a WebM: nothing to play.
      expect(playEnabled(tester), isFalse);

      // An MP4 before it: that one.
      await tester.pumpWidget(const SizedBox());
      await addTake(tester, library, id);
      await addTake(tester, library, id, extension: 'webm');
      await tester.pumpWidget(cam());
      await frames(tester);
      expect(playEnabled(tester), isTrue);
      await tester.tap(find.byTooltip('Play'));
      await frames(tester);
      expect(video.playing, hasLength(1));
      await tester.tap(_camStop);
      await frames(tester);
      await tester.pumpWidget(const SizedBox());
      await frames(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a tab with a neckline twice: the take just recorded plays '
      'back on the copy that showed, and leaves Cam there', (tester) async {
    // The third staff the same as the second (the log keeps its text once).
    const twice = '''
e|--0--3--|
B|--1--1--|

e|--5--7--|
B|--5--8--|

e|--5--7--|
B|--5--8--|
''';
    final (library, id) = await capture(tester, tab: twice);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await tester.tap(find.byTooltip('Next phrase (↓)'));
    await tester.pump();
    await tester.tap(find.byTooltip('Next phrase (↓)'));
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    final log = library.byId(id)!.pages.last.takeLog!;
    expect(log.tab!.lines, hasLength(2));
    expect([for (final (_, line) in log.tab!.marks) line], [0, 1, 1]);

    // Back to the first line, then Play from the take's end.
    await tester.tap(find.byTooltip('Previous phrase (↑)'));
    await tester.pump();
    await tester.tap(find.byTooltip('Previous phrase (↑)'));
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);
    video.position = const Duration(minutes: 1);
    await tester.tap(find.byTooltip('Play'));
    await frames(tester);
    expect(video.playing, hasLength(1));
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await frames(tester);
    expect(find.text('3 / 3'), findsOneWidget);
  });

  testWidgets('recording comes first: on iOS the take\'s sound is set up '
      'when Cam opens and again as a take starts; while it records, head '
      'gestures look less often and sync waits; the take plays back mixed '
      'with others', (tester) async {
    final audio = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(TakeAudio.channel, (call) async {
      audio.add(call.method);
      return call.method == 'output'
          ? {
              'route': 'bluetooth',
              'name': 'Buds',
              'latencyMs': 160,
              'from': 'session',
            }
          : null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(TakeAudio.channel, null),
    );
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final (library, id) = await capture(tester, tab: _tab);
      late FakeHeads heads;
      await tester.pumpWidget(
        app(
          PlayAlongScreen(
            library: library,
            eventId: id,
            cameras: () async => [_front],
            headTracking: (_, onGesture) => heads = FakeHeads(onGesture),
            takeRecorder: () => null,
          ),
        ),
      );
      await frames(tester);
      // The camera records sound, at a bitrate for music; the microphone
      // joins it now, and the session is set, before any take.
      final settings = camera.settings.single!;
      expect(settings.enableAudio, isTrue);
      expect(settings.audioBitrate, TakePriority.iosAudioBitrate);
      expect(camera.prepared, 1);
      expect(audio, ['prepare']);
      expect(TakePriority.recording.value, isFalse);

      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(camera.recording, isTrue);
      // What the song plays through, asked as the take's clock starts.
      expect(audio, ['prepare', 'prepare', 'output']);
      expect(TakePriority.recording.value, isTrue);
      expect(heads.recordings, [true]);

      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      expect(camera.recording, isFalse);
      expect(library.byId(id)!.pages.last.title, 'Take 10:00');
      expect(TakePriority.recording.value, isFalse);
      expect(heads.recordings, [true, false]);
      // And again once it stopped; the log has it, the session's latency
      // as a hint.
      expect(audio, ['prepare', 'prepare', 'output', 'output']);
      expect(
        library.byId(id)!.pages.last.takeLog!.out,
        TakeOutput(
          route: OutRoute.bluetooth,
          id: TakeOutput.fingerprint('Buds'),
          latencyMs: 160,
          from: OutFrom.session,
        ),
      );

      // Played back, the take leaves others' sound playing.
      await tester.tap(find.byTooltip('Play'));
      await frames(tester);
      expect(video.playing, hasLength(1));
      expect(video.mixes, isNotEmpty);
      expect(video.mixes, everyElement(isTrue));
      await tester.tap(_camStop);
      await frames(tester);

      // Closed: the session's mode back to the default.
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(audio.last, 'release');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  group('iOS: a take every browser plays', () {
    /// The calls on `tabcam/video_edit` ([TakeH264]); the codec the take
    /// is told to be in; while set, `h264` waits for it; and what `h264`
    /// fails with, if it's to.
    late List<String> calls;
    late String? codec;
    Completer<void>? converting;
    PlatformException? fail;
    late Directory dir;

    Future<void> open(WidgetTester tester) async {
      calls = [];
      codec = 'avc1';
      converting = null;
      fail = null;
      await tester.runAsync(() async {
        dir = await Directory.systemTemp.createTemp('take_h264_test');
      });
      addTearDown(() => dir.deleteSync(recursive: true));
      final paths = PathProviderPlatform.instance;
      addTearDown(() => PathProviderPlatform.instance = paths);
      PathProviderPlatform.instance = _Paths(dir.path);
      // No waveform for the take's row: its sound would be read on the
      // same channel.
      Waveform.opener = () => null;
      addTearDown(() => Waveform.opener = SoundReader.open);
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(TakeAudio.channel, (_) async => null);
      messenger.setMockMethodCallHandler(TakeH264.channel, (call) async {
        calls.add(call.method);
        if (call.method == 'codec') return codec;
        await converting?.future;
        if (fail case final error?) throw error;
        final output = (call.arguments as Map)['output'] as String;
        File(output).writeAsBytesSync([8, 8]);
        return output;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(TakeAudio.channel, null);
        messenger.setMockMethodCallHandler(TakeH264.channel, null);
      });
    }

    Future<Uint8List> saved(WidgetTester tester, Library library, String id) =>
        tester
            .runAsync(
              () => library.original(
                library.byId(id)!,
                library.byId(id)!.pages.last,
              ),
            )
            .then((bytes) => bytes!);

    Future<void> take(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      await tester.tap(_camStop);
      await frames(tester);
    }

    testWidgets('an H.264 take is saved as it is; an HEVC one is made H.264 '
        'as it\'s saved, a card saying so meanwhile', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await open(tester);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(
          app(
            PlayAlongScreen(
              library: library,
              eventId: id,
              cameras: () async => [_front],
              headTracking: (_, _) => null,
              takeRecorder: () => null,
            ),
          ),
        );
        await frames(tester);

        await take(tester);
        await until(tester, () => recReady(tester));
        expect(calls, ['codec']);
        expect(await saved(tester, library, id), [9, 1]);

        codec = 'hvc1';
        converting = Completer<void>();
        await take(tester);
        await until(tester, () => calls.length == 3);
        await tester.pump();
        expect(calls, ['codec', 'codec', 'h264']);
        expect(
          find.text('Saving the take so every browser plays it…'),
          findsOneWidget,
        );
        converting!.complete();
        await until(tester, () => recReady(tester));
        expect(
          find.text('Saving the take so every browser plays it…'),
          findsNothing,
        );
        final pages = library.byId(id)!.pages;
        expect(pages.last.title, 'Take 10:01');
        expect(pages.last.takeLog!.burned, isFalse);
        expect(await saved(tester, library, id), [8, 8]);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('should making it H.264 fail, the take is saved as recorded, '
        'and a message says so', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await open(tester);
        codec = 'hvc1';
        fail = PlatformException(code: 'failed', message: 'export failed');
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(
          app(
            PlayAlongScreen(
              library: library,
              eventId: id,
              cameras: () async => [_front],
              headTracking: (_, _) => null,
              takeRecorder: () => null,
            ),
          ),
        );
        await frames(tester);
        await take(tester);
        await until(tester, () => recReady(tester));
        expect(calls, ['codec', 'h264']);
        expect(library.byId(id)!.pages.last.title, 'Take 10:00');
        expect(await saved(tester, library, id), [9, 1]);
        expect(
          find.textContaining(
            'The take was saved as the camera recorded it, which some '
            'browsers can\'t play: export failed',
          ),
          findsOneWidget,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  testWidgets('1 pauses and plays the song in the sidebar, as the space bar '
      '(the top row\'s or the keypad\'s), and presses no Rec; recording, '
      'its pause stops the take, saved; with the sidebar hidden, it turns '
      'the tab as any key', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(video.playing, isEmpty);

    // 1: the song plays; the keypad's 1, it pauses. No take, and the tab
    // isn't turned.
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await frames(tester);
    expect(video.playing, hasLength(1));
    expect(camera.recording, isFalse);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpad1);
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(camera.recording, isFalse);
    // The space bar, the same.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(video.playing, hasLength(1));
    expect(find.text('1 / 3'), findsOneWidget);

    // Recording, 1 pausing the song stops the take too, saved as Stop
    // saves it.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.recording, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await until(tester, () => recReady(tester));
    expect(video.playing, isEmpty);
    expect(camera.recording, isFalse);
    expect(library.byId(id)!.pages, hasLength(3));
    expect(find.text('1 / 3'), findsOneWidget);
    // Playing again starts no take.
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await frames(tester);
    expect(video.playing, hasLength(1));
    expect(camera.recording, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await frames(tester);
    expect(video.playing, isEmpty);

    // The sidebar hidden: 1 turns the tab, as any key.
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await frames(tester);
    expect(find.text('2 / 3'), findsOneWidget);
    expect(camera.recording, isFalse);
    expect(video.playing, isEmpty);
  });

  testWidgets('a game controller\'s buttons are Cam\'s keys: ✕ plays and '
      'pauses the song, the D-pad turns the tab, L1 does nothing, △ starts '
      'a take', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    Future<void> pad(int button) async {
      GameController.press(button, down: true);
      GameController.press(button, down: false);
      await frames(tester);
    }

    // ✕, the space bar: the song plays, and pauses.
    await pad(0);
    expect(video.playing, hasLength(1));
    expect(find.text('1 / 3'), findsOneWidget);
    await pad(0);
    expect(video.playing, isEmpty);
    // The D-pad's ↓ and ↑: the next phrase, and back.
    await pad(13);
    expect(find.text('2 / 3'), findsOneWidget);
    await pad(12);
    expect(find.text('1 / 3'), findsOneWidget);
    // L1: no key.
    await pad(4);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(camera.recording, isFalse);
    expect(video.playing, isEmpty);
    // △, the /: a take starts.
    await pad(3);
    expect(camera.recording, isTrue);
  });

  testWidgets('the space bar pausing the song while a take records stops '
      'the take, saved as Stop saves it; not recording, it only pauses; '
      'playing starts no take; the sidebar\'s Pause button lets the take '
      'record on', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(library.byId(id)!.pages, hasLength(2));

    // Not recording: space plays and pauses, no take.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(video.playing, hasLength(1));
    expect(camera.recording, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(camera.recording, isFalse);
    expect(library.byId(id)!.pages, hasLength(2));

    // Rec plays the song along; space pauses it and stops the take, which
    // is kept.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await countedIn(tester);
    expect(camera.recording, isTrue);
    expect(video.playing, hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await until(tester, () => recReady(tester));
    expect(video.playing, isEmpty);
    expect(camera.recording, isFalse);
    final pages = library.byId(id)!.pages;
    expect(pages, hasLength(3));
    expect(pages.last.kind, PageKind.video);

    // Space plays it again: no take starts.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(video.playing, hasLength(1));
    expect(camera.recording, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(video.playing, isEmpty);

    // The sidebar's own Pause, while a take records: the take records on.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await countedIn(tester);
    expect(camera.recording, isTrue);
    expect(video.playing, hasLength(1));
    await tester.tap(find.byKey(const Key('cam-along-toggle')));
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(camera.recording, isTrue);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(library.byId(id)!.pages, hasLength(4));
  });

  testWidgets('/ saves the take and starts a new one (the main keyboard\'s '
      'or the keypad\'s); held, it doesn\'t repeat; not recording, it '
      'starts a take; it doesn\'t turn the tab', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    List<EventPage> pages() => library.byId(id)!.pages;

    // Not recording: / starts a take, as Rec.
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(pages(), hasLength(1));
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);

    // Recording: / saves Take 10:00 and records again; held, no more.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.slash);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.slash);
      await frames(tester);
    }
    await until(tester, () => pages().length == 2 && camera.recording);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.slash);
    await frames(tester);
    expect(camera.recordings, 1);
    expect(camera.recording, isTrue);
    expect(pages(), hasLength(2));
    expect(pages().last.title, 'Take 10:00');
    expect(find.text('Take 10:00 added to the capture'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: find.byKey(const Key('cam-rec')),
              matching: find.byType(IconButton),
            ),
          )
          .tooltip,
      _stopKeys,
    );

    // The keypad's / too.
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadDivide);
    await until(tester, () => pages().length == 3 && camera.recording);
    expect(pages().last.title, 'Take 10:01');
    expect(camera.recordings, 2);

    // Ctrl + / is no new take: it turns the tab as any key.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(pages(), hasLength(3));
    expect(find.text('3 / 3'), findsOneWidget);

    // Stop saves the last: Take 10:02.
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(camera.recording, isFalse);
    expect(pages(), hasLength(4));
    expect(pages().last.title, 'Take 10:02');
  });

  testWidgets('+ is Rec\'s key: it starts a take and, recording, stops and '
      'saves it (the main keyboard\'s, with Shift or without, the '
      'keypad\'s, or a + another key types); held, it doesn\'t repeat; it '
      'doesn\'t turn the tab', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    List<EventPage> pages() => library.byId(id)!.pages;
    String? tip() => tester
        .widget<IconButton>(
          find.descendant(
            of: find.byKey(const Key('cam-rec')),
            matching: find.byType(IconButton),
          ),
        )
        .tooltip;
    expect(tip(), 'Rec (+ or .)');

    // (+ is Shift's on the = key here, as on a US keyboard.)
    // Not recording: + starts a take, as Rec; the tab stays.
    await tester.sendKeyEvent(
      LogicalKeyboardKey.add,
      physicalKey: PhysicalKeyboardKey.equal,
    );
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(camera.starts, 1);
    expect(pages(), hasLength(1));
    expect(find.text('1 / 3'), findsOneWidget);
    expect(tip(), _stopKeys);

    // Recording: + stops and saves it, as Stop; held, nothing more (no
    // take started again).
    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.add,
      physicalKey: PhysicalKeyboardKey.equal,
    );
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyRepeatEvent(
        LogicalKeyboardKey.add,
        physicalKey: PhysicalKeyboardKey.equal,
      );
      await frames(tester);
    }
    await until(tester, () => recReady(tester));
    await tester.sendKeyRepeatEvent(
      LogicalKeyboardKey.add,
      physicalKey: PhysicalKeyboardKey.equal,
    );
    await tester.sendKeyUpEvent(
      LogicalKeyboardKey.add,
      physicalKey: PhysicalKeyboardKey.equal,
    );
    await frames(tester);
    expect(camera.recording, isFalse);
    expect(camera.starts, 1);
    expect(camera.recordings, 1);
    expect(pages(), hasLength(2));
    expect(pages().last.title, 'Take 10:00');
    expect(find.text('1 / 3'), findsOneWidget);

    // The keypad's + starts the next; the + key without Shift (=) stops
    // it.
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadAdd);
    await frames(tester);
    expect(camera.recording, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await until(tester, () => recReady(tester));
    expect(pages(), hasLength(3));

    // A + another key types (a layout with a key of its own): Rec's too.
    await tester.sendKeyEvent(LogicalKeyboardKey.bracketRight, character: '+');
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(camera.starts, 3);

    // Ctrl + + is the browser's zoom, no Stop: it turns the tab as any
    // key.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(
      LogicalKeyboardKey.add,
      physicalKey: PhysicalKeyboardKey.equal,
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(find.text('2 / 3'), findsOneWidget);

    await tester.sendKeyEvent(
      LogicalKeyboardKey.add,
      physicalKey: PhysicalKeyboardKey.equal,
    );
    await until(tester, () => recReady(tester));
    expect(camera.recording, isFalse);
    expect(pages(), hasLength(4));
  });

  testWidgets('. throws the take away and starts a new one (the main '
      'keyboard\'s or the keypad\'s): only the last is kept; held, it '
      'doesn\'t repeat; not recording, it starts a take; it doesn\'t turn '
      'the tab', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    List<EventPage> pages() => library.byId(id)!.pages;

    // Not recording: . starts a take, as Rec.
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(pages(), hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);

    // Recording: . throws the take away and records again; held, no more.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.period);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.period);
      await frames(tester);
    }
    await until(tester, () => camera.recordings == 1 && camera.recording);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.period);
    await frames(tester);
    expect(camera.recordings, 1);
    expect(camera.starts, 2);
    expect(camera.recording, isTrue);
    expect(pages(), hasLength(1));
    expect(find.text('Take thrown away: recording it again'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);

    // The keypad's . too.
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadDecimal);
    await until(tester, () => camera.recordings == 2 && camera.recording);
    expect(pages(), hasLength(1));

    // Ctrl + . is no new take: it turns the tab as any key.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(find.text('3 / 3'), findsOneWidget);

    // Stop saves the last, the only one kept, named by when it
    // started: the third start, 10:02.
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(camera.recordings, 3);
    expect(pages(), hasLength(2));
    expect(pages().last.title, 'Take 10:02');
  });

  testWidgets('/ or . pressed again while the take is saved for the next '
      'does nothing; the next starts once it\'s saved', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    List<EventPage> pages() => library.byId(id)!.pages;

    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.recording, isTrue);

    final hold = camera.stopHold = Completer<void>();
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await frames(tester);
    // Saving: the camera stopped, no new take yet.
    expect(camera.recording, isFalse);
    expect(camera.recordings, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadDecimal);
    await frames(tester);
    expect(camera.recording, isFalse);
    expect(pages(), hasLength(1));
    // Rec is dead meanwhile.
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: find.byKey(const Key('cam-rec')),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );

    hold.complete();
    await until(tester, () => pages().length == 2 && camera.recording);
    await frames(tester);
    // One take saved, one recording: the presses meanwhile did nothing.
    expect(pages().last.title, 'Take 10:00');
    expect(camera.recordings, 1);
    expect(camera.recording, isTrue);

    camera.stopHold = null;
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(pages(), hasLength(3));
    expect(pages().last.title, 'Take 10:01');
  });

  testWidgets('., / and Rec pressed again while a take starts do nothing: '
      'one recording starts', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    List<EventPage> pages() => library.byId(id)!.pages;

    final hold = camera.startHold = Completer<void>();
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await frames(tester);
    expect(camera.starts, 1);
    expect(camera.recording, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadDecimal);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.starts, 1);

    camera.startHold = null;
    hold.complete();
    await until(tester, () => camera.recording);
    await frames(tester);
    expect(camera.starts, 1);
    expect(find.textContaining("Couldn't record"), findsNothing);

    // One take, saved at Stop.
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(camera.recordings, 1);
    expect(pages(), hasLength(2));
    expect(pages().last.title, 'Take 10:00');
  });

  testWidgets('the keypad\'s decimal key typing "," (a European layout on '
      'the web) is . too; the comma key is /, a new take', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    List<EventPage> pages() => library.byId(id)!.pages;

    // The comma key, not recording: a take, as /; the tab stays.
    await tester.sendKeyEvent(LogicalKeyboardKey.comma);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);

    // The keypad's decimal key, typing ",", is .: the take thrown away
    // and recorded again.
    await tester.sendKeyEvent(
      LogicalKeyboardKey.comma,
      physicalKey: PhysicalKeyboardKey.numpadDecimal,
      character: ',',
    );
    await until(tester, () => camera.recordings == 1 && camera.recording);
    expect(pages(), hasLength(1));
    expect(find.text('2 / 3'), findsOneWidget);

    // The comma key, recording: the take kept, the next recorded.
    await tester.sendKeyEvent(LogicalKeyboardKey.comma);
    await until(tester, () => pages().length == 2 && camera.recording);
    expect(camera.recordings, 2);
    expect(pages().last.title, 'Take 10:01');

    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(pages(), hasLength(3));
  });

  testWidgets('/ keeps the take when the next can\'t start', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.recording, isTrue);

    camera.startError = CameraException('busy', 'the camera is busy');
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await until(tester, () => recReady(tester));
    expect(camera.recording, isFalse);
    final pages = library.byId(id)!.pages;
    expect(pages, hasLength(2));
    expect(pages.last.title, 'Take 10:00');
    // Its message, then the failure's.
    expect(find.text('Take 10:00 added to the capture'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining("Couldn't record"), findsOneWidget);
  });

  testWidgets('without a text tab, it says so', (tester) async {
    final (library, id) = await capture(tester);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_back],
        ),
      ),
    );
    await frames(tester);
    expect(find.textContaining('No text tab yet'), findsOneWidget);
    expect(find.byKey(const Key('neckline')), findsNothing);
  });

  testWidgets('head gestures are off when Cam opens; switched on, a nod '
      'turns the tab; they switch off', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    FakeHeads? heads;
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, onGesture) => heads = FakeHeads(onGesture),
        ),
      ),
    );
    await frames(tester);
    // Off at first: no frames, and a gesture does nothing.
    expect(find.byTooltip('Head gestures off'), findsOneWidget);
    expect(camera.streaming, isFalse);
    expect(heads!.active, isFalse);
    heads!.onGesture(HeadGesture.next);
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);

    // Switched on: the camera's frames go to it.
    await tester.tap(find.byKey(const Key('cam-heads')));
    await frames(tester);
    expect(camera.streaming, isTrue);
    expect(heads!.active, isTrue);
    expect(find.byTooltip(RegExp('^Head gestures on')), findsOneWidget);
    // Seeing a face: the theme's primary colour.
    final context = tester.element(find.byKey(const Key('cam-heads')));
    expect(
      tester.widget<IconButton>(find.byKey(const Key('cam-heads'))).color,
      Theme.of(context).colorScheme.primary,
    );

    heads!.onGesture(HeadGesture.next);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);
    heads!.onGesture(HeadGesture.next);
    heads!.onGesture(HeadGesture.previous);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);

    // Recording, the frames still go to it.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.streaming, isTrue);
    heads!.onGesture(HeadGesture.next);
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(camera.streaming, isTrue);

    // Off: no frames, and a gesture does nothing.
    await tester.tap(find.byKey(const Key('cam-heads')));
    await frames(tester);
    expect(find.byTooltip('Head gestures off'), findsOneWidget);
    expect(camera.streaming, isFalse);
    expect(heads!.active, isFalse);
    heads!.onGesture(HeadGesture.previous);
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);

    // Off, a take streams no frames either (on iOS each would be copied
    // on the queue that writes the take's sound).
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(camera.streaming, isFalse);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(camera.streaming, isFalse);

    await tester.pumpWidget(const SizedBox());
    expect(heads!.disposed, isTrue);
  });

  testWidgets('with a camera that streams no frames (the web\'s), head '
      'gestures still work, and it records', (tester) async {
    camera.imageStreaming = false;
    final (library, id) = await capture(tester, tab: _tab);
    FakeHeads? heads;
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, onGesture) => heads = FakeHeads(onGesture),
        ),
      ),
    );
    await frames(tester);
    expect(camera.streaming, isFalse);
    expect(heads!.active, isFalse);
    // Switched on: the tracker reads the preview itself.
    await tester.tap(find.byKey(const Key('cam-heads')));
    await frames(tester);
    expect(camera.streaming, isFalse);
    expect(heads!.active, isTrue);

    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(camera.recording, isTrue);
    heads!.onGesture(HeadGesture.next);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(camera.recordings, 1);

    await tester.tap(find.byKey(const Key('cam-heads')));
    await frames(tester);
    expect(heads!.active, isFalse);
    heads!.onGesture(HeadGesture.next);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  group('web: no take without its sound', () {
    Future<(Library, String)> open(
      WidgetTester tester,
      FakeTakeRecorder recorder,
    ) async {
      camera.imageStreaming = false;
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(
        app(
          PlayAlongScreen(
            library: library,
            eventId: id,
            cameras: () async => [_front],
            headTracking: (_, _) => null,
            takeRecorder: () => recorder,
          ),
        ),
      );
      await frames(tester);
      return (library, id);
    }

    testWidgets('with no microphone (refused, or none), Rec records '
        'nothing and says why', (tester) async {
      final recorder = FakeTakeRecorder()..sound = false;
      final (library, id) = await open(tester, recorder);
      expect(recorder.prepared, 1);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(recorder.started, 0);
      expect(camera.starts, 0);
      expect(camera.recording, isFalse);
      expect(find.textContaining('No take without its sound'), findsOneWidget);
      expect(recReady(tester), isTrue);
      expect(library.byId(id)!.pages, hasLength(1));
      expect(TakePriority.recording.value, isFalse);
    });

    testWidgets('the recorder failing, the camera records the take alone '
        'with the microphone\'s sound', (tester) async {
      final recorder = FakeTakeRecorder()
        ..startError = StateError('the camera isn\'t showing yet');
      final (library, id) = await open(tester, recorder);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(recorder.lent, 1);
      expect(camera.recording, isTrue);
      // The same take either way: nothing to say.
      expect(find.byType(SnackBar), findsNothing);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      expect(library.byId(id)!.pages.last.title, 'Take 10:00');
      // No tab in its picture, its log says; the lag told by the bounds.
      final log = library.byId(id)!.pages.last.takeLog!;
      expect(log.burned, isFalse);
      expect(log.tab!.lines, hasLength(1));
      expect(log.lagFrom, LagFrom.bounds);
    });

    testWidgets('a take recorded by the recorder: no tab in its picture, '
        'its log says, its lag the recorder\'s', (tester) async {
      final recorder = FakeTakeRecorder()..sinceStart = 86.6;
      final (library, id) = await open(tester, recorder);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(recorder.started, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pump();
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      final log = library.byId(id)!.pages.last.takeLog!;
      expect(log.burned, isFalse);
      expect(log.lagMs, 87);
      expect(log.lagFrom, LagFrom.recorder);
      expect(log.lagRaw['recorderStartMs'], -87);
      expect([for (final (_, line) in log.tab!.marks) line], [0, 1]);
    });

    testWidgets('a take notes what the browser plays through: as it '
        'started, marked changed when it\'s another at the stop; none when '
        'it can\'t tell', (tester) async {
      final recorder = FakeTakeRecorder()
        ..told = const TakeOutput(
          route: OutRoute.wired,
          latencyMs: 12,
          from: OutFrom.browser,
        );
      final (library, id) = await open(tester, recorder);
      Future<TakeLog> take() async {
        await tester.tap(find.byTooltip('Rec (+ or .)'));
        await frames(tester);
        await tester.tap(_camStop);
        await until(tester, () => recReady(tester));
        return library.byId(id)!.pages.last.takeLog!;
      }

      expect((await take()).out, recorder.told);
      expect(recorder.outputs, 2);

      recorder.toldAtStop = const TakeOutput(
        route: OutRoute.speaker,
        from: OutFrom.browser,
      );
      expect((await take()).out, recorder.told!.copyWith(changed: true));

      recorder.outputError = StateError('no outputs');
      final log = await take();
      expect(log.out, isNull);
      expect(library.byId(id)!.pages, hasLength(4));
    });

    testWidgets('the recorder failing and the microphone not lent, no take', (
      tester,
    ) async {
      final recorder = FakeTakeRecorder()
        ..startError = StateError('no recorder')
        ..lends = false;
      final (library, id) = await open(tester, recorder);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(recorder.lent, 1);
      expect(camera.starts, 0);
      expect(camera.recording, isFalse);
      expect(find.textContaining('No take without its sound'), findsOneWidget);
      expect(recReady(tester), isTrue);
      expect(library.byId(id)!.pages, hasLength(1));
    });
  });

  group('Rec\'s menu: the microphone', () {
    const usb = TakeMic('usb-1', 'USB Audio Interface');
    const webcam = TakeMic('cam-2', '');

    Future<(Library, String)> open(
      WidgetTester tester,
      FakeTakeRecorder recorder, {
      Library? library,
      String? id,
    }) async {
      camera.imageStreaming = false;
      final (lib, eventId) = library != null
          ? (library, id!)
          : await capture(tester, tab: _tab);
      await tester.pumpWidget(
        app(
          PlayAlongScreen(
            library: lib,
            eventId: eventId,
            cameras: () async => [_front],
            headTracking: (_, _) => null,
            takeRecorder: () => recorder,
          ),
        ),
      );
      await frames(tester);
      return (lib, eventId);
    }

    IconButton arrow(WidgetTester tester) =>
        tester.widget<IconButton>(find.byKey(const Key('cam-rec-device')));

    bool checked(WidgetTester tester, Key key) =>
        tester.widget<CheckedPopupMenuItem<Object?>>(find.byKey(key)).checked;

    testWidgets('the arrow beside Rec lists the microphones, the default '
        'checked; one picked opens for the takes, is kept, and opens first '
        'when Cam opens again', (tester) async {
      final recorder = FakeTakeRecorder()..mics = [usb, webcam];
      final (library, id) = await open(tester, recorder);
      // The default chosen: the recorder told so before it opened.
      expect(recorder.order, ['use null', 'prepare']);
      expect(find.byTooltip('Microphone'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cam-rec-device')));
      await frames(tester);
      expect(find.text('Record from'), findsOneWidget);
      expect(find.text('Default microphone'), findsOneWidget);
      expect(find.text('USB Audio Interface'), findsOneWidget);
      // No name from the system: Cam names it by its place in the list.
      expect(find.text('Microphone 2'), findsOneWidget);
      expect(checked(tester, const Key('cam-mic-default')), isTrue);
      expect(checked(tester, const Key('cam-mic-usb-1')), isFalse);

      await tester.tap(find.byKey(const Key('cam-mic-usb-1')));
      await frames(tester);
      expect(recorder.used.last, 'usb-1');
      String? settings;
      await tester.runAsync(
        () async => settings = await library.readMeta('cam'),
      );
      expect(jsonDecode(settings!), {'autoPass': true, 'mic': 'usb-1'});

      // Checked now; picking it again changes nothing.
      await tester.tap(find.byKey(const Key('cam-rec-device')));
      await frames(tester);
      expect(checked(tester, const Key('cam-mic-usb-1')), isTrue);
      expect(checked(tester, const Key('cam-mic-default')), isFalse);
      await tester.tap(find.byKey(const Key('cam-mic-usb-1')));
      await frames(tester);
      expect(recorder.used, [null, 'usb-1']);

      // Cam again: the microphone opens from the one kept.
      await tester.pumpWidget(const SizedBox());
      await frames(tester);
      final again = FakeTakeRecorder()..mics = [usb];
      await open(tester, again, library: library, id: id);
      expect(again.order, ['use usb-1', 'prepare']);

      // Back to the default.
      await tester.tap(find.byKey(const Key('cam-rec-device')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('cam-mic-default')));
      await frames(tester);
      expect(again.used.last, isNull);
      await tester.runAsync(
        () async => settings = await library.readMeta('cam'),
      );
      expect(jsonDecode(settings!), {'autoPass': true});
    });

    testWidgets('one that won\'t open says so (the default records); the '
        'arrow does nothing while a take records', (tester) async {
      final recorder = FakeTakeRecorder()
        ..mics = [usb]
        ..opens = false;
      await open(tester, recorder);
      await tester.tap(find.byKey(const Key('cam-rec-device')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('cam-mic-usb-1')));
      await frames(tester);
      expect(
        find.text(
          'Couldn\'t open USB Audio Interface: takes record from the '
          'default microphone.',
        ),
        findsOneWidget,
      );
      // The default chosen instead, as it's what records.
      expect(recorder.used, [null, 'usb-1', null]);
      await tester.tap(find.byKey(const Key('cam-rec-device')));
      await frames(tester);
      expect(checked(tester, const Key('cam-mic-default')), isTrue);
      expect(checked(tester, const Key('cam-mic-usb-1')), isFalse);
      await tester.tapAt(Offset.zero);
      await frames(tester);

      expect(arrow(tester).onPressed, isNotNull);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(recorder.started, 1);
      expect(arrow(tester).onPressed, isNull);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      expect(arrow(tester).onPressed, isNotNull);
    });

    testWidgets('the level meter beside Rec shows how loud the microphone '
        'is, in a take and between takes', (tester) async {
      final recorder = FakeTakeRecorder();
      await open(tester, recorder);
      expect(find.byKey(const Key('cam-rec-level')), findsOneWidget);
      expect(
        find.byTooltip('Microphone level: tap to set the input volume'),
        findsOneWidget,
      );
      expect(litSegments(tester), 0);
      recorder.level = 0.5;
      await frames(tester);
      // -6 dBFS: the greens and yellows, no red.
      expect(litSegments(tester), 10);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      recorder.level = 1;
      await frames(tester);
      expect(litSegments(tester), LevelBallistics.segments);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      recorder.level = null;
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      expect(litSegments(tester), 0);
    });

    testWidgets('the level meter tapped sets the input volume: up louder, '
        'down quieter, at once, kept, and Reset back to 0 dB; not while a '
        'take records', (tester) async {
      final recorder = FakeTakeRecorder();
      final (library, id) = await open(tester, recorder);
      // As it comes, told as Cam opened.
      expect(recorder.gains, [1.0]);
      String? settings;
      Future<Object?> kept() async {
        await tester.runAsync(
          () async => settings = await library.readMeta('cam'),
        );
        return jsonDecode(settings!);
      }

      Slider slider() =>
          tester.widget<Slider>(find.byKey(const Key('cam-gain')));
      await tester.tap(find.byKey(const Key('cam-rec-gain')));
      await frames(tester);
      expect(find.text('Input volume'), findsOneWidget);
      expect(find.text('0 dB'), findsOneWidget);
      expect(slider().value, 0);
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('cam-gain-reset')))
            .onPressed,
        isNull,
      );
      // Up: louder.
      await tester.drag(
        find.byKey(const Key('cam-gain')),
        const Offset(0, -40),
      );
      await frames(tester);
      expect(slider().value, greaterThan(0));
      expect(recorder.gains.last, greaterThan(1));
      // Down: quieter.
      slider().onChanged!(-6);
      await frames(tester);
      expect(find.text('\u22126 dB'), findsOneWidget);
      expect(recorder.gains.last, closeTo(0.501, 0.001));
      slider().onChanged!(6);
      await frames(tester);
      expect(find.text('+6 dB'), findsOneWidget);
      expect(recorder.gains.last, closeTo(1.995, 0.001));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await frames(tester);
      expect(find.text('Input volume'), findsNothing);
      expect(await kept(), {'autoPass': true, 'gainDb': 6});

      // Cam again: the volume kept, told as it opens.
      await tester.pumpWidget(const SizedBox());
      await frames(tester);
      final again = FakeTakeRecorder();
      await open(tester, again, library: library, id: id);
      expect(again.gains.single, closeTo(1.995, 0.001));
      await tester.tap(find.byKey(const Key('cam-rec-gain')));
      await frames(tester);
      expect(find.text('+6 dB'), findsOneWidget);
      await tester.tap(find.byKey(const Key('cam-gain-reset')));
      await frames(tester);
      expect(find.text('0 dB'), findsOneWidget);
      expect(again.gains.last, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await frames(tester);
      expect(await kept(), {'autoPass': true});

      // A take keeps the volume it started with.
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(again.started, 1);
      await tester.tap(find.byKey(const Key('cam-rec-gain')));
      await frames(tester);
      expect(find.text('Input volume'), findsNothing);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
    });

    testWidgets('no arrow in the preview, nor where the camera records the '
        'sound (Android, the app\'s microphone unavailable)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(
          app(
            PlayAlongScreen(
              library: library,
              eventId: id,
              cameras: () async => [_front],
              headTracking: (_, _) => null,
              takeRecorder: () => null,
            ),
          ),
        );
        await frames(tester);
        expect(find.byKey(const Key('cam-rec')), findsOneWidget);
        expect(find.byKey(const Key('cam-rec-device')), findsNothing);
        // Nor a level meter: the camera's sound isn't read.
        expect(find.byKey(const Key('cam-rec-level')), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('Android: the take\'s sound recorded by the app', () {
    /// The calls on `tabcam/take_sound`, and what the camera was doing at
    /// each (started recordings, recording).
    late List<(String, int, bool)> calls;
    late List<Object?> stopArgs;
    late List<Object?> prepareArgs;

    /// What the native side does: [prepared] for `prepare` (then
    /// [preparedAgain], if set, for the next ones), the files `stop` gives
    /// in turn ([takes]), or an error for a method in [fail].
    late Map<String, Object?> prepared;
    late Map<String, Object?>? preparedAgain;
    late List<String> takes;
    late Map<String, PlatformException> fail;
    late String? warning;
    late Directory dir;

    /// What `inputs` gives, and `choose`'s arguments.
    late List<Map<String, Object?>> inputs;
    late List<Object?> chooseArgs;

    /// What `output` gives (then [outputAtStop], if set, once the camera
    /// stopped), and what the camera was doing at each `output` (kept
    /// apart from [calls]: it's read beside the take's calls).
    late Map<String, Object?>? output;
    late Map<String, Object?>? outputAtStop;
    late List<(int, bool)> outputCalls;

    setUp(() {
      output = {
        'route': 'bluetooth',
        'name': 'Buds',
        'latencyMs': null,
        'from': 'devices',
      };
      outputAtStop = null;
      outputCalls = [];
      inputs = [];
      chooseArgs = [];
      calls = [];
      stopArgs = [];
      prepareArgs = [];
      preparedAgain = null;
      prepared = {
        'ok': true,
        'source': 'unprocessed',
        'sampleRate': 48000,
        'channels': 2,
      };
      takes = [];
      fail = {};
      warning = null;
    });

    Future<void> open(WidgetTester tester, {int takeCount = 1}) async {
      await tester.runAsync(() async {
        dir = await Directory.systemTemp.createTemp('take_sound_test');
        for (var i = 0; i < takeCount; i++) {
          final file = File('${dir.path}/take-$i.mp4');
          await file.writeAsBytes([5, i]);
          takes.add(file.path);
        }
      });
      addTearDown(() => dir.deleteSync(recursive: true));
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(TakeSound.channel, (call) async {
        if (call.method == 'output') {
          outputCalls.add((camera.starts, camera.recording));
          if (fail['output'] case final error?) throw error;
          return camera.recording || outputAtStop == null
              ? output
              : outputAtStop;
        }
        calls.add((call.method, camera.starts, camera.recording));
        if (fail[call.method] case final error?) throw error;
        return switch (call.method) {
          'prepare' => () {
            prepareArgs.add(call.arguments);
            return prepareArgs.length > 1
                ? preparedAgain ?? prepared
                : prepared;
          }(),
          'inputs' => inputs,
          'choose' => () {
            chooseArgs.add(call.arguments);
            return {...prepared, 'routed': 'USB', 'fellBack': false};
          }(),
          'stop' => () {
            stopArgs.add(call.arguments);
            return {
              'path': takes.removeAt(0),
              'leadMs': 120.0,
              'warning': warning,
            };
          }(),
          _ => null,
        };
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(TakeSound.channel, null),
      );
    }

    List<String> methods() => [for (final (m, _, _) in calls) m];

    Widget cam(Library library, String id) => PlayAlongScreen(
      library: library,
      eventId: id,
      cameras: () async => [_front],
      headTracking: (_, _) => null,
      takeRecorder: () => null,
    );

    testWidgets('Rec\'s menu lists the inputs (the phone\'s own named by '
        'Cam), picks one, and Cam opens from it the next time', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        inputs = [
          {'id': '15|Pixel|bottom', 'name': 'bottom', 'builtIn': true},
          {'id': '11|Scarlett 2i2|', 'name': 'Scarlett 2i2', 'builtIn': false},
        ];
        await open(tester);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        expect(prepareArgs, [
          {'ask': true, 'device': null},
        ]);
        await tester.tap(find.byKey(const Key('cam-rec-device')));
        await frames(tester);
        expect(find.text('Phone microphone (bottom)'), findsOneWidget);
        await tester.tap(find.byKey(const Key('cam-mic-11|Scarlett 2i2|')));
        await frames(tester);
        expect(chooseArgs, [
          {'device': '11|Scarlett 2i2|'},
        ]);
        expect(find.textContaining('Couldn\'t open'), findsNothing);

        await tester.pumpWidget(const SizedBox());
        await frames(tester);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        expect(prepareArgs.last, {'ask': true, 'device': '11|Scarlett 2i2|'});
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the level meter reads the app\'s microphone '
        '(tabcam/take_level), apart from the take\'s calls', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final messenger = tester.binding.defaultBinaryMessenger;
      double? level = 0.5;
      var asked = 0;
      messenger.setMockMethodCallHandler(TakeSound.levelChannel, (call) async {
        asked++;
        return call.method == 'peak' ? level : null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(TakeSound.levelChannel, null),
      );
      try {
        await open(tester);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        expect(litSegments(tester), 10);
        expect(asked, greaterThan(0));
        expect(methods(), ['prepare']);
        // Not read: nothing lit.
        level = null;
        await tester.pump(const Duration(seconds: 4));
        await tester.pump();
        expect(litSegments(tester), 0);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the input volume goes to the app\'s microphone '
        '(tabcam/take_level gain)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final messenger = tester.binding.defaultBinaryMessenger;
      final gains = <Object?>[];
      messenger.setMockMethodCallHandler(TakeSound.levelChannel, (call) async {
        if (call.method == 'gain') gains.add(call.arguments);
        return call.method == 'peak' ? 0.1 : null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(TakeSound.levelChannel, null),
      );
      try {
        await open(tester);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        // As it comes (the app's microphone keeps the last one set).
        expect(gains, [
          {'gain': 1.0},
        ]);
        await tester.tap(find.byKey(const Key('cam-rec-gain')));
        await frames(tester);
        tester.widget<Slider>(find.byKey(const Key('cam-gain'))).onChanged!(
          -12,
        );
        await frames(tester);
        expect((gains.last! as Map)['gain'] as double, closeTo(0.251, 0.001));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await frames(tester);
        // The take's sound doesn't hear of it: another channel.
        expect(methods(), ['prepare']);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the camera opens without sound; Rec starts the sound before '
        'the camera, Stop puts it into the take (and that\'s the take: no '
        'burn after); '
        '/ does it again; . drops the take, its sound with it; closed, the '
        'microphone is closed', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await open(tester, takeCount: 2);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        expect(methods(), ['prepare']);
        expect(camera.settings.single!.enableAudio, isFalse);

        await tester.tap(find.byTooltip('Rec (+ or .)'));
        await frames(tester);
        expect(camera.recording, isTrue);
        // The sound started before the camera; the camera's start told
        // once it recorded.
        expect(calls, [
          ('prepare', 0, false),
          ('start', 0, false),
          ('videoStarted', 1, true),
        ]);

        await tester.tap(_camStop);
        await until(tester, () => recReady(tester));
        expect(calls.sublist(3), [
          ('videoStopping', 1, true),
          ('stop', 1, false),
        ]);
        // The camera's video went to the sound, and what came back is the
        // take, saved as it is.
        expect(stopArgs.single, containsPair('video', isA<String>()));
        var pages = library.byId(id)!.pages;
        expect(pages.last.title, 'Take 10:00');
        expect(pages.last.takeLog!.burned, isFalse);
        late Uint8List saved;
        await tester.runAsync(
          () async =>
              saved = await library.original(library.byId(id)!, pages.last),
        );
        expect(saved, [5, 0]);
        expect(find.textContaining('without its sound'), findsNothing);

        // / : the take saved with its sound, and the next started the
        // same way.
        await tester.sendKeyEvent(LogicalKeyboardKey.slash);
        await frames(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.slash);
        await until(
          tester,
          () => library.byId(id)!.pages.length == 3 && camera.recording,
        );
        expect(methods().sublist(5), [
          'start',
          'videoStarted',
          'videoStopping',
          'stop',
          'start',
          'videoStarted',
        ]);
        pages = library.byId(id)!.pages;
        await tester.runAsync(
          () async =>
              saved = await library.original(library.byId(id)!, pages.last),
        );
        expect(saved, [5, 1]);

        // . : the take thrown away, its sound dropped (not put into it),
        // and the next started the same way.
        await tester.sendKeyEvent(LogicalKeyboardKey.period);
        await until(tester, () => camera.recordings == 3 && camera.recording);
        expect(methods().sublist(11), [
          'videoStopping',
          'cancel',
          'start',
          'videoStarted',
        ]);
        expect(library.byId(id)!.pages, hasLength(3));

        await tester.pumpWidget(const SizedBox());
        await tester.pump();
        expect(methods().last, 'release');
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the take\'s log notes what the song played through (read '
        'as the clock starts and again after the stop, the name only as a '
        'fingerprint) and the sound\'s lead', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await open(tester);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        expect(outputCalls, isEmpty);
        await tester.tap(find.byTooltip('Rec (+ or .)'));
        await frames(tester);
        // Once the camera records, as the take's clock starts.
        expect(outputCalls, [(1, true)]);
        await tester.tap(_camStop);
        await until(tester, () => recReady(tester));
        // Again once it stopped.
        expect(outputCalls, [(1, true), (1, false)]);
        final log = library.byId(id)!.pages.last.takeLog!;
        expect(
          log.out,
          TakeOutput(
            route: OutRoute.bluetooth,
            id: TakeOutput.fingerprint('Buds'),
            from: OutFrom.devices,
          ),
        );
        expect(log.toJson().toString(), isNot(contains('Buds')));
        expect(log.lagRaw['soundLeadMs'], 120);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('headphones taken off during the take: the output noted is '
        'the start\'s, marked changed', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      outputAtStop = {'route': 'speaker', 'from': 'devices'};
      try {
        await open(tester);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        await tester.tap(find.byTooltip('Rec (+ or .)'));
        await frames(tester);
        await tester.tap(_camStop);
        await until(tester, () => recReady(tester));
        final out = library.byId(id)!.pages.last.takeLog!.out!;
        expect(out.route, OutRoute.bluetooth);
        expect(out.changed, isTrue);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the output can\'t be read: the take is saved all the same, '
        'without it', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      fail['output'] = PlatformException(code: 'failed');
      try {
        await open(tester);
        final (library, id) = await capture(tester, tab: _tab);
        await tester.pumpWidget(app(cam(library, id)));
        await frames(tester);
        await tester.tap(find.byTooltip('Rec (+ or .)'));
        await frames(tester);
        await tester.tap(_camStop);
        await until(tester, () => recReady(tester));
        final pages = library.byId(id)!.pages;
        expect(pages.last.title, 'Take 10:00');
        expect(pages.last.takeLog!.out, isNull);
        expect(pages.last.takeLog!.toJson().containsKey('out'), isFalse);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('where the app can\'t record the sound (no microphone '
        'source works), the camera records it, as before', (tester) async {
      prepared = {'ok': false, 'reason': 'No microphone could be opened'};
      await open(tester);
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(app(cam(library, id)));
      await frames(tester);
      expect(camera.settings.single!.enableAudio, isTrue);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(camera.recording, isTrue);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      // Only prepared (and released when Cam closes).
      expect(methods(), ['prepare']);
      expect(library.byId(id)!.pages.last.title, 'Take 10:00');
    });

    testWidgets('the microphone refused when the app asked, then allowed at '
        'the camera\'s prompt (the camera opened with sound): the app '
        'records the sound after all', (tester) async {
      prepared = {
        'ok': false,
        'reason': 'The microphone isn\'t allowed',
        'refused': true,
      };
      preparedAgain = {
        'ok': true,
        'source': 'unprocessed',
        'sampleRate': 48000,
        'channels': 2,
      };
      await open(tester);
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(app(cam(library, id)));
      await frames(tester);
      // Asked once; prepared again, without asking, once the camera opened.
      expect(camera.settings.single!.enableAudio, isTrue);
      expect(prepareArgs, [
        {'ask': true, 'device': null},
        {'ask': false, 'device': null},
      ]);
      expect(calls.last, ('prepare', 0, false));
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(camera.recording, isTrue);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      expect(methods(), [
        'prepare',
        'prepare',
        'start',
        'videoStarted',
        'videoStopping',
        'stop',
      ]);
      late Uint8List saved;
      await tester.runAsync(
        () async => saved = await library.original(
          library.byId(id)!,
          library.byId(id)!.pages.last,
        ),
      );
      expect(saved, [5, 0]);
    });

    testWidgets('the microphone refused, and still not usable once the '
        'camera opened: the camera records the sound', (tester) async {
      prepared = {
        'ok': false,
        'reason': 'The microphone isn\'t allowed',
        'refused': true,
      };
      preparedAgain = {'ok': false, 'reason': 'No microphone could be opened'};
      await open(tester);
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(app(cam(library, id)));
      await frames(tester);
      expect(camera.settings.single!.enableAudio, isTrue);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(camera.recording, isTrue);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      expect(methods(), ['prepare', 'prepare']);
      expect(library.byId(id)!.pages.last.title, 'Take 10:00');
    });

    testWidgets('the sound not starting (the microphone busy), no take, '
        'and a message says why', (tester) async {
      fail['start'] = PlatformException(
        code: 'failed',
        message: 'The microphone is in use',
      );
      await open(tester);
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(app(cam(library, id)));
      await frames(tester);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(camera.starts, 0);
      expect(camera.recording, isFalse);
      expect(
        find.textContaining(
          "Couldn't record: PlatformException(failed, "
          'The microphone is in use',
        ),
        findsOneWidget,
      );
      expect(recReady(tester), isTrue);
      expect(library.byId(id)!.pages, hasLength(1));
      expect(TakePriority.recording.value, isFalse);
    });

    testWidgets('the camera not starting, the sound is dropped', (
      tester,
    ) async {
      await open(tester);
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(app(cam(library, id)));
      await frames(tester);
      camera.startError = CameraException('busy', 'The camera is busy');
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      expect(methods(), ['prepare', 'start', 'cancel']);
      expect(camera.recording, isFalse);
      expect(library.byId(id)!.pages, hasLength(1));
    });

    testWidgets('the sound not put in: the take is kept, and a message says '
        'it has no sound', (tester) async {
      fail['stop'] = PlatformException(
        code: 'failed',
        message: 'No sound was recorded',
      );
      await open(tester);
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(app(cam(library, id)));
      await frames(tester);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      final pages = library.byId(id)!.pages;
      expect(pages.last.title, 'Take 10:00');
      late Uint8List saved;
      await tester.runAsync(
        () async =>
            saved = await library.original(library.byId(id)!, pages.last),
      );
      // The camera's own.
      expect(saved, [9, 1]);
      expect(
        find.text(
          'The take was saved without its sound: No sound was '
          'recorded',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a sound with a problem: the take is kept with it, and a '
        'message says what', (tester) async {
      warning = 'the microphone gave only silence';
      await open(tester);
      final (library, id) = await capture(tester, tab: _tab);
      await tester.pumpWidget(app(cam(library, id)));
      await frames(tester);
      await tester.tap(find.byTooltip('Rec (+ or .)'));
      await frames(tester);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      final pages = library.byId(id)!.pages;
      expect(pages.last.title, 'Take 10:00');
      late Uint8List saved;
      await tester.runAsync(
        () async =>
            saved = await library.original(library.byId(id)!, pages.last),
      );
      expect(saved, [5, 0]);
      expect(
        find.text("Check the take's sound: the microphone gave only silence"),
        findsOneWidget,
      );
    });
  });

  testWidgets('where head gestures can\'t work, there\'s no switch', (
    tester,
  ) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.byKey(const Key('cam-heads')), findsNothing);
    expect(camera.streaming, isFalse);
  });

  testWidgets('back from Cam, the capture shows its new takes', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(EventScreen(library: library, eventId: id, initialText: true)),
    );
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam')));
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    // Saved before going back (here without the tab: no native code).
    expect(library.byId(id)!.pages, hasLength(2));
    await tester.pageBack();
    await tester.pump();
    await frames(tester);
    expect(find.byType(PlayAlongScreen), findsNothing);
    // The list, not the Text view, with the take in it.
    expect(find.text('Take 10:00'), findsOneWidget);
  });

  testWidgets('Play along: the sidebar opens with the first file loaded, '
      'paused, in a frame at its top; a recording or link from it plays '
      'there; space pauses and plays it; Stop and 0 go back to the start; '
      '← and → skip in it, ↑ and ↓ turn the tab; '
      'hidden, it pauses and space turns the tab', (tester) async {
    // Tall enough for the sidebar to list its files under its tabs and
    // its frame.
    tester.view
      ..physicalSize = const Size(800, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (library, id) = await capture(tester, tab: _tab);
    late String audio, youTube;
    await tester.runAsync(() async {
      var event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'lesson.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
      audio = event.pages.last.id;
      await library.renamePage(id, audio, 'Lesson');
      event = await library.addLink(
        library.byId(id)!,
        Uri.parse('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
        title: 'Backing track',
      );
      youTube = event.pages.last.id;
    });
    final links = <LinkFrameController>[];
    final commands = <LinkCommand>[];
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
          linkFrame: (link) {
            if (!links.contains(link)) {
              links.add(link);
              link.command = (command) async => commands.add(command);
            }
            return const SizedBox(key: Key('fake-link-frame'));
          },
        ),
      ),
    );
    await frames(tester);
    // Open, with the first file (the recording, not the photo) loaded in
    // the frame, paused.
    expect(find.byKey(const Key('cam-along-sidebar')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('cam-along-sidebar')),
        matching: find.byKey(const Key('cam-along-frame')),
      ),
      findsOneWidget,
    );
    // In the sidebar: its row, and the frame's name.
    expect(
      find.descendant(
        of: find.byKey(const Key('cam-along-sidebar')),
        matching: find.text('Lesson'),
      ),
      findsNWidgets(2),
    );
    // In the main row too.
    expect(
      find.descendant(
        of: find.byKey(const Key('video-edit-main-row')),
        matching: find.text('Lesson'),
      ),
      findsOneWidget,
    );
    expect(find.text('Backing track'), findsOneWidget);
    expect(video.playing, isEmpty);
    expect(find.byKey(const Key('cam-along-stop')), findsOneWidget);

    // Repeat is on: it loops; tapped, it doesn't.
    expect(video.looping.values.single, isTrue);
    await tester.tap(find.byKey(const Key('cam-along-repeat')));
    await frames(tester);
    expect(video.looping.values.single, isFalse);
    expect(find.byTooltip('Repeat off'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cam-along-repeat')));
    await frames(tester);
    expect(video.looping.values.single, isTrue);

    // » and « go 10 seconds forward and back, not before the start.
    await tester.tap(find.byKey(const Key('cam-along-forward')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam-along-forward')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam-along-back')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam-along-back')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('cam-along-back')));
    await frames(tester);
    expect(video.seeks, const [
      Duration(seconds: 10),
      Duration(seconds: 20),
      Duration(seconds: 10),
      Duration.zero,
      Duration.zero,
    ]);
    video.seeks.clear();

    // Play, then Stop.
    await tester.tap(find.byKey(const Key('cam-along-toggle')));
    await frames(tester);
    expect(video.playing, hasLength(1));
    await tester.tap(find.byKey(const Key('cam-along-stop')));
    await frames(tester);
    expect(video.playing, isEmpty);

    // Hidden (the frame with it, paused) and shown again.
    await tester.tap(find.byKey(const Key('cam-along-toggle')));
    await frames(tester);
    expect(video.playing, hasLength(1));
    // 0: back to the start, playing on.
    video.seeks.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
    await frames(tester);
    expect(video.seeks, const [Duration.zero]);
    expect(video.playing, hasLength(1));

    // ← and →: back and on in the track, the tab staying; ↓ and ↑ turn
    // the tab.
    final line = shown(tester);
    video.seeks.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await frames(tester);
    expect(video.seeks, hasLength(2));
    expect(video.seeks.last, lessThan(video.seeks.first));
    expect(shown(tester), line);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await frames(tester);
    expect(shown(tester), isNot(line));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await frames(tester);
    expect(shown(tester), line);
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    expect(find.byKey(const Key('cam-along-sidebar')), findsNothing);
    expect(find.byKey(const Key('cam-along-frame')), findsNothing);
    expect(video.playing, isEmpty);
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    expect(find.byKey(const Key('cam-along-sidebar')), findsOneWidget);

    // The recording, tapped in the sidebar: plays in its frame.
    await tester.tap(find.byKey(ValueKey('cam-along-$audio')));
    await frames(tester);
    expect(video.playing, hasLength(1));

    // Space pauses and plays it; the neckline stays.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(video.playing, hasLength(1));
    // Other keys still turn the tab.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);

    // The link, in its place: the recording stops.
    await tester.tap(find.byKey(ValueKey('cam-along-$youTube')));
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(find.byKey(const Key('fake-link-frame')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(commands, [LinkCommand.pause]);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await frames(tester);
    expect(commands, [LinkCommand.pause, LinkCommand.play]);
    await tester.tap(find.byKey(const Key('cam-along-stop')));
    await frames(tester);
    expect(commands.last, LinkCommand.stop);

    // Hidden: space turns the tab again.
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);
  });

  testWidgets('the play-along sidebar\'s edge drags it wider and narrower, '
      'kept for the next screen; a double tap puts it back', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    Widget cam() => app(
      PlayAlongScreen(
        library: library,
        eventId: id,
        cameras: () async => [_front],
        headTracking: (_, _) => null,
        takeRecorder: () => null,
      ),
    );
    await tester.pumpWidget(cam());
    await frames(tester);
    final sidebar = find.byKey(const Key('cam-along-sidebar'));
    final split = find.byKey(const Key('cam-along-split'));
    double width() => tester.getSize(sidebar).width;
    // Half the 800 px screen, at most 360.
    expect(width(), 360);
    await tester.drag(split, const Offset(-120, 0));
    await frames(tester);
    final wider = width();
    expect(wider, inInclusiveRange(450, 480));
    expect(SidebarWidths.instance.of(SidebarWidths.playAlong), wider);
    // Another screen's sidebar is as wide.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(cam());
    await frames(tester);
    expect(width(), wider);
    // Not narrower than the least.
    await tester.drag(split, const Offset(600, 0));
    await frames(tester);
    expect(width(), SidebarWidths.min);
    await tester.tap(split);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(split);
    await frames(tester);
    expect(width(), 360);
  });

  testWidgets('the dictionary opens beside Cam; typing in it doesn\'t turn '
      'the tab, and closed, the keys turn it again', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dictionary')));
    await frames(tester);
    expect(find.byKey(const Key('dictionary-sidebar')), findsOneWidget);
    expect(find.byKey(const Key('preview')), findsOneWidget);
    await tester.showKeyboard(find.byKey(const Key('dictionary-query')));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.enterText(find.byKey(const Key('dictionary-query')), 'Am');
    await frames(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.byKey(const Key('dictionary-chord')), findsOneWidget);
    await tester.tap(find.byKey(const Key('dictionary-close')));
    await frames(tester);
    expect(find.byKey(const Key('dictionary-sidebar')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('with nothing to play along, no Play along', (tester) async {
    final (library, id) = await capture(tester);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.byKey(const Key('cam-along')), findsNothing);
    expect(find.byKey(const Key('cam-along-sidebar')), findsNothing);
    expect(find.byKey(const Key('cam-along-frame')), findsNothing);
  });

  testWidgets('Play along opens when a file to play along with arrives '
      'after Cam opens, and stays hidden once hidden', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.byKey(const Key('cam-along-sidebar')), findsNothing);

    // A recording arrives (a sync, say): the sidebar opens, with it
    // loaded, paused.
    await tester.runAsync(
      () => library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]),
    );
    await frames(tester);
    expect(find.byKey(const Key('cam-along-sidebar')), findsOneWidget);
    expect(find.byKey(const Key('cam-along-frame')), findsOneWidget);
    expect(video.playing, isEmpty);

    // Hidden by the user, another arriving doesn't open it again.
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    await tester.runAsync(
      () => library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([2]), name: 'riff2.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]),
    );
    await frames(tester);
    expect(find.byKey(const Key('cam-along-sidebar')), findsNothing);
  });

  testWidgets('a PDF is listed in the sidebar to follow; tapped, it shows '
      'in a pane on the left of the camera, and hides tapped again or '
      'closed; hiding the sidebar keeps it', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    late String pdf;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'sheet.pdf'),
          PageKind.pdf,
          'pdf',
        ),
      ]);
      pdf = event.pages.last.id;
      await library.renamePage(id, pdf, 'Sheet');
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
          pdfView: (_, _, page) =>
              SizedBox(key: ValueKey('fake-pdf-${page.id}')),
        ),
      ),
    );
    await frames(tester);
    // The sidebar opens for the PDF alone: nothing to play, so no frame.
    final sidebar = find.byKey(const Key('cam-along-sidebar'));
    expect(sidebar, findsOneWidget);
    expect(find.byKey(const Key('cam-along-frame')), findsNothing);
    expect(find.text('Follow a PDF'), findsOneWidget);
    expect(alongHeading(), findsNothing);
    final tile = find.byKey(ValueKey('cam-along-$pdf'));
    expect(
      find.descendant(of: tile, matching: find.text('Sheet')),
      findsOneWidget,
    );
    final pane = find.byKey(const Key('cam-pdf-pane'));
    expect(pane, findsNothing);

    // Tapped: the PDF in a pane on the left, the tile marked.
    await tester.tap(tile);
    await tester.pump();
    expect(pane, findsOneWidget);
    expect(find.byKey(ValueKey('fake-pdf-$pdf')), findsOneWidget);
    expect(tester.widget<ListTile>(tile).selected, isTrue);
    expect(
      tester.getTopLeft(pane).dx,
      lessThan(tester.getTopLeft(find.byKey(const Key('neckline'))).dx),
    );
    expect(tester.getTopLeft(pane).dx, lessThan(tester.getTopLeft(sidebar).dx));

    // Its separator dragged: narrower to the left, wider to the right
    // (a smaller camera); kept for the next time it shows; a double tap:
    // back to its width.
    final width = tester.getSize(pane).width;
    final split = find.byKey(const Key('cam-pdf-split'));
    await tester.drag(split, const Offset(-100, 0));
    await tester.pump();
    expect(tester.getSize(pane).width, closeTo(width - 100, 1));
    await tester.drag(split, const Offset(50, 0));
    await tester.pump();
    expect(tester.getSize(pane).width, closeTo(width - 50, 1));
    // Not past the camera's narrowest.
    await tester.drag(split, const Offset(5000, 0));
    await tester.pump();
    expect(
      tester.getTopLeft(sidebar).dx - tester.getTopRight(pane).dx,
      greaterThanOrEqualTo(PlayAlongBeside.minChild),
    );
    await tester.drag(split, const Offset(-5000, 0));
    await tester.pump();
    expect(tester.getSize(pane).width, PlayAlongBeside.minPdf);
    await tester.drag(split, const Offset(150, 0));
    await tester.pump();
    final dragged = tester.getSize(pane).width;
    await tester.tap(tile);
    await tester.pump();
    await tester.tap(tile);
    await tester.pump();
    expect(tester.getSize(pane).width, dragged);
    await tester.tap(split);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(split);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getSize(pane).width, width);

    // Tapped again: hidden.
    await tester.tap(tile);
    await tester.pump();
    expect(pane, findsNothing);
    expect(tester.widget<ListTile>(tile).selected, isFalse);

    // Closed from the pane.
    await tester.tap(tile);
    await tester.pump();
    expect(pane, findsOneWidget);
    await tester.tap(find.byKey(const Key('cam-pdf-close')));
    await tester.pump();
    expect(pane, findsNothing);

    // The sidebar hidden keeps the PDF showing; the keys still turn the tab.
    await tester.tap(tile);
    await tester.pump();
    await tester.tap(find.byKey(const Key('cam-along')));
    await tester.pump();
    expect(sidebar, findsNothing);
    expect(pane, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('2 / 3'), findsOneWidget);

    // The PDF deleted: the pane closes.
    await tester.runAsync(() {
      final event = library.byId(id)!;
      return library.deletePage(
        event,
        event.pages.singleWhere((p) => p.id == pdf),
      );
    });
    await frames(tester);
    expect(pane, findsNothing);
  });

  testWidgets('Rec starts the song in the sidebar\'s player; one playing '
      'already plays on; with the sidebar hidden, nothing starts', (
    tester,
  ) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    video.position = Duration.zero;
    // Each take saved with a song noted has it looked for in its sound
    // (a reader is opened for it), once the take is saved.
    var readers = 0;
    TakeSyncer.reset();
    // Only the syncer's: the rows' waveforms read with none.
    Waveform.opener = () => null;
    addTearDown(() => Waveform.opener = SoundReader.open);
    SoundReader.opener = () {
      readers++;
      return null;
    };
    addTearDown(() => SoundReader.opener = null);
    // Loaded in the frame, not playing: Rec plays it, after the take's
    // count-in (the count-in switched off or not).
    expect(video.playing, isEmpty);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(video.playing, isEmpty);
    await countedIn(tester);
    expect(video.playing, hasLength(1));
    expect(readers, 0);
    // The take's Stop leaves it playing; Rec again doesn't pause it.
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(video.playing, hasLength(1));
    await until(tester, () => readers == 1);
    // The take's log notes the song as it played, from its start, so the
    // editor lines it up by itself.
    final riff = library
        .byId(id)!
        .pages
        .singleWhere((p) => p.extension == 'm4a');
    final first = library.byId(id)!.pages.last.takeLog!.song;
    expect(first, hasLength(1));
    expect(first.single.page, riff.id);
    expect(first.single.from, 0);
    expect(first.single.to, greaterThan(first.single.at));
    // Somewhere along it as the next take starts.
    video.position = const Duration(seconds: 5);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(video.playing, hasLength(1));
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    // Playing already: from the take's start.
    final second = library.byId(id)!.pages.last.takeLog!.song;
    expect(second.single.page, riff.id);
    expect(second.single.at, 0);

    // The sidebar hidden (which pauses it): Rec starts nothing.
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    expect(video.playing, isEmpty);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    expect(video.playing, isEmpty);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    // No song played along: none noted, and none looked for.
    expect(library.byId(id)!.pages.last.takeLog!.song, isEmpty);
    await frames(tester);
    expect(readers, 2);

    // With it showing again, 1 plays the song and pauses it, no take.
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    expect(video.playing, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await frames(tester);
    expect(camera.recording, isFalse);
    expect(video.playing, hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await frames(tester);
    expect(camera.recording, isFalse);
    expect(video.playing, isEmpty);
  });

  testWidgets('/ and . with a song in the sidebar stop it at once, back at '
      'its start, while the take is saved (/) or thrown away (.), and play '
      'it from there with the next take, after its count-in, recording or '
      'not', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    // Not recording, . starts a take and the song from its start, after
    // the take's count-in.
    expect(video.playing, isEmpty);
    video.position = const Duration(seconds: 20);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(video.playing, isEmpty);
    expect(video.seeks, [Duration.zero]);
    await countedIn(tester);
    expect(video.playing, hasLength(1));

    // /: the song stops at once, back at its start, while the take is
    // saved…
    video.position = const Duration(seconds: 40);
    final hold = camera.stopHold = Completer<void>();
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await frames(tester);
    expect(video.playing, isEmpty);
    expect(video.seeks, [Duration.zero, Duration.zero]);
    expect(camera.recording, isFalse);

    // …and plays from there with the next take, after its count-in.
    hold.complete();
    await until(
      tester,
      () => library.byId(id)!.pages.length == 3 && camera.recording,
    );
    await frames(tester);
    expect(library.byId(id)!.pages.last.title, 'Take 10:00');
    expect(video.playing, isEmpty);
    await countedIn(tester);
    expect(video.playing, hasLength(1));
    expect(video.seeks, [Duration.zero, Duration.zero]);

    // .: the song stops at once, back at its start, the take is thrown
    // away, and it plays from there with the new take.
    camera.stopHold = null;
    video.position = const Duration(seconds: 30);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await until(tester, () => camera.recordings == 2 && camera.recording);
    await frames(tester);
    expect(video.seeks, [Duration.zero, Duration.zero, Duration.zero]);
    expect(video.playing, isEmpty);
    await countedIn(tester);
    expect(video.playing, hasLength(1));
    expect(library.byId(id)!.pages, hasLength(3));

    // Stop leaves the song playing; . then starts a take with it from
    // its start again.
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(library.byId(id)!.pages.last.title, 'Take 10:02');
    expect(video.playing, hasLength(1));
    video.position = const Duration(seconds: 10);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(video.seeks, List.filled(4, Duration.zero));
    expect(video.playing, isEmpty);
    await countedIn(tester);
    expect(video.playing, hasLength(1));
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(library.byId(id)!.pages, hasLength(5));
  });

  testWidgets('Redo and New take, beside Rec: Redo only while a take '
      'records, throwing it away; New take keeping it; both with the song '
      'back at its start, after the count-in', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    // The photo and the song.
    List<EventPage> pages() => library.byId(id)!.pages;
    expect(pages(), hasLength(2));
    Finder button(String key) => find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(IconButton),
    );
    IconButton widget(String key) => tester.widget<IconButton>(button(key));

    // In the strip after Rec, before Play, labelled.
    final rec = tester.getRect(find.byKey(const Key('cam-rec')));
    final redo = tester.getRect(find.byKey(const Key('cam-redo')));
    final next = tester.getRect(find.byKey(const Key('cam-new-take')));
    final play = tester.getRect(find.byKey(const Key('cam-play')));
    expect(redo.left, greaterThanOrEqualTo(rec.right));
    expect(next.left, greaterThanOrEqualTo(redo.right));
    expect(play.left, greaterThanOrEqualTo(next.right));
    expect(find.text('Redo'), findsOneWidget);
    expect(find.text('New take'), findsOneWidget);

    // Not recording: no take to redo; New take records one with the song
    // from its start.
    expect(widget('cam-redo').onPressed, isNull);
    expect(
      widget('cam-new-take').tooltip,
      'New take (/ or ,): record a take with the song from its start, its '
      '2 s count-in first',
    );
    video.position = const Duration(seconds: 20);
    await tester.tap(button('cam-new-take'));
    await frames(tester);
    expect(camera.recording, isTrue);
    expect(video.seeks, [Duration.zero]);
    expect(video.playing, isEmpty);
    await countedIn(tester);
    expect(video.playing, hasLength(1));

    // Recording: Redo throws the take away and records it again, the song
    // back at its start, counting in again.
    expect(
      widget('cam-redo').tooltip,
      'Redo (.): throw this take away and record it again from the start, '
      'its 2 s count-in first',
    );
    video.position = const Duration(seconds: 30);
    await tester.tap(button('cam-redo'));
    await until(tester, () => camera.recordings == 1 && camera.recording);
    await frames(tester);
    expect(find.text('Take thrown away: recording it again'), findsOneWidget);
    expect(pages(), hasLength(2));
    expect(video.seeks, [Duration.zero, Duration.zero]);
    expect(video.playing, isEmpty);
    await countedIn(tester);
    expect(video.playing, hasLength(1));

    // New take keeps it and records the next, from the start again.
    expect(
      widget('cam-new-take').tooltip,
      'New take (/ or ,): keep this take and record the next from the '
      'start, its 2 s count-in first',
    );
    video.position = const Duration(seconds: 40);
    await tester.tap(button('cam-new-take'));
    await until(tester, () => pages().length == 3 && camera.recording);
    await frames(tester);
    expect(pages().last.title, 'Take 10:01');
    expect(video.seeks, List.filled(3, Duration.zero));
    expect(video.playing, isEmpty);
    await countedIn(tester);
    expect(video.playing, hasLength(1));

    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(pages(), hasLength(4));
    expect(widget('cam-redo').onPressed, isNull);
  });

  testWidgets('every button with a key names it in its tooltip: the '
      'phrase\'s ↑ and ↓, the takes\', the player\'s', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    String? tip(String key) => tester
        .widget<IconButton>(
          find
              .descendant(
                of: find.byKey(Key(key)),
                matching: find.byType(IconButton),
                matchRoot: true,
              )
              .first,
        )
        .tooltip;
    IconButton phraseArrow(String tooltip) => tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );

    // The phrase's arrows are ↑ and ↓, as the keys that pass it.
    expect(
      (phraseArrow('Previous phrase (↑)').icon as Icon).icon,
      Icons.keyboard_arrow_up,
    );
    expect(
      (phraseArrow('Next phrase (↓)').icon as Icon).icon,
      Icons.keyboard_arrow_down,
    );
    // The takes'.
    expect(tip('cam-rec'), 'Rec (+ or .)');
    expect(
      tip('cam-new-take'),
      'New take (/ or ,): record a take with the song from its start, its '
      '2 s count-in first',
    );
    // The player's, in the sidebar.
    expect(tip('cam-along-restart'), 'Back to the start (0)');
    expect(tip('cam-along-back'), 'Back 10 seconds (←)');
    expect(tip('cam-along-toggle'), 'Play (space)');
    expect(tip('cam-along-forward'), 'Forward 10 seconds (→)');
    // The keys' overlay.
    expect(find.byTooltip('Keyboard shortcuts (H)'), findsOneWidget);
  });

  testWidgets('Phrase passes: recording along with a song notes each turn '
      'at its position, marked in its player; another time through, '
      'auto-pass turns the tab there (a pass by hand right after it is the '
      'same pass); off, it does not; forgotten, they are gone', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    late String song;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'song.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
      song = event.pages.last.id;
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    Future<void> at(num seconds) async {
      video.position = Duration(milliseconds: (seconds * 1000).round());
      await frames(tester);
    }

    Future<void> pass() async {
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await frames(tester);
    }

    // The song plays from its start, and Cam records along with it.
    video.position = Duration.zero;
    await tester.tap(find.byKey(const Key('cam-along-toggle')));
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await at(10);
    await pass();
    expect(find.text('2 / 3'), findsOneWidget);
    // Marked on the song's progress bar at once, while still recording.
    expect(find.byKey(const Key('cam-along-phrase-marks')), findsOneWidget);
    await at(20);
    await pass();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));

    var event = library.byId(id)!;
    expect(event.phrases[song]!.passes, [
      const PhrasePass(Duration(seconds: 10), PassDirection.next, 1),
      const PhrasePass(Duration(seconds: 20), PassDirection.next, 2),
    ]);
    // The take keeps its own, and no file holds them: the photo, the song
    // and the take are all the capture has.
    final take = event.pages.last;
    expect(take.title, 'Take 10:00');
    // (The take's clock is the wall's: its two turns, a moment apart here,
    // are one pass, to where they went.)
    expect(event.phrases[take.id]!.passes.last.line, 2);
    expect(event.pages, hasLength(3));
    // Marked on the song's progress bar, with no count; the button that
    // clears them at the bar's right, on its line.
    final marks = find.byKey(const Key('cam-along-phrase-marks'));
    expect(marks, findsOneWidget);
    expect(find.textContaining('phrase pass'), findsNothing);
    final clear = find.byKey(const Key('cam-along-phrases-clear'));
    expect(
      find.byTooltip('Clear the phrase passes marked on the bar'),
      findsOneWidget,
    );
    expect(tester.getCenter(clear).dy, closeTo(tester.getCenter(marks).dy, 1));
    expect(
      tester.getTopLeft(clear).dx,
      greaterThanOrEqualTo(tester.getTopRight(marks).dx),
    );

    // Back at the start (the song repeating): the first line again; each
    // pass turns the tab as the song passes it.
    await at(1);
    expect(find.text('1 / 3'), findsOneWidget);
    for (final t in [2.5, 4, 5.5, 7, 8.5, 9.9]) {
      await at(t);
    }
    expect(find.text('1 / 3'), findsOneWidget);
    await at(10.5);
    expect(find.text('2 / 3'), findsOneWidget);
    // Passed by hand too, right after: the same pass, not one more; once.
    await at(11);
    await pass();
    expect(find.text('2 / 3'), findsOneWidget);
    await pass();
    expect(find.text('3 / 3'), findsOneWidget);

    // Off (kept on the device): the tab stays where the user leaves it.
    expect(find.text('Auto-pass'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cam-auto-pass')));
    await frames(tester);
    expect(
      find.byTooltip(
        'Auto-pass off: the tab turns only when you turn it, and no phrase '
        'passes are recorded',
      ),
      findsOneWidget,
    );
    await at(1);
    expect(find.text('3 / 3'), findsOneWidget);
    String? settings;
    await tester.runAsync(() async => settings = await library.readMeta('cam'));
    expect(jsonDecode(settings!), {'autoPass': false});

    // Forgotten: no marks, kept as cleared on purpose (an empty list, so
    // a take of it deleted later doesn't bring its passes back).
    await tester.tap(find.byKey(const Key('cam-along-phrases-clear')));
    await frames(tester);
    event = library.byId(id)!;
    expect(event.phrases[song]!.isEmpty, isTrue);
    expect((event.toJson()['phrases']! as Map)[song], isEmpty);
    expect(find.byKey(const Key('cam-along-phrases-clear')), findsNothing);
    expect(find.byKey(const Key('cam-along-phrase-marks')), findsNothing);
  });

  testWidgets('with Auto-pass off, recording along with a song notes no '
      'phrase passes, for the song or the take, and leaves the song\'s as '
      'they are; switched on while recording, the turns from then on are '
      'noted', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    late String song;
    const before = PhrasePass(Duration(seconds: 8), PassDirection.next, 1);
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
      song = event.pages.last.id;
      // The song has a pass from an earlier take; auto-pass is off.
      await library.setPhrases(
        id,
        song,
        PhraseTimes.none.add(before.at, before.direction, before.line),
      );
      await library.writeMeta('cam', '{"autoPass":false}');
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    const off =
        'Auto-pass off: the tab turns only when you turn it, and no phrase '
        'passes are recorded';
    expect(find.byTooltip(off), findsOneWidget);
    Future<void> at(num seconds) async {
      video.position = Duration(milliseconds: (seconds * 1000).round());
      await frames(tester);
    }

    Future<void> pass() async {
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await frames(tester);
    }

    // The song plays, and Cam records along with it: the tab turns by
    // hand only (not at the song's pass), and no turn is noted.
    video.position = Duration.zero;
    await tester.tap(find.byKey(const Key('cam-along-toggle')));
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await at(9);
    expect(find.text('1 / 3'), findsOneWidget);
    await at(10);
    await pass();
    expect(find.text('2 / 3'), findsOneWidget);
    await at(20);
    await pass();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));

    var event = library.byId(id)!;
    expect(event.phrases[song]!.passes, [before]);
    var take = event.pages.last;
    expect(take.title, 'Take 10:00');
    expect(event.phrases.containsKey(take.id), isFalse);
    expect(event.phrases.keys, [song]);
    // ("Saved Take 10:00" shows meanwhile, at the top.)
    Messenger.maybeOf(tester.element(find.byKey(const Key('cam-auto-pass'))))!
        .hide();
    await frames(tester);

    // Another take: two turns back with it off, then it's switched on
    // (the tab goes where the song's pass shows) and a turn then is noted.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await at(30);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await frames(tester);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cam-auto-pass')));
    await frames(tester);
    await at(31);
    expect(find.text('2 / 3'), findsOneWidget);
    await at(40);
    await pass();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));

    event = library.byId(id)!;
    expect(event.phrases[song]!.passes, [
      before,
      const PhrasePass(Duration(seconds: 40), PassDirection.next, 2),
    ]);
    take = event.pages.last;
    expect(take.title, 'Take 10:01');
    // The take's own: the two turns back made with it off are no passes;
    // the one auto-pass made once on and the one by hand are (within two
    // seconds on the take's clock, here: merged into one).
    expect(
      [
        for (final p in event.phrases[take.id]!.passes)
          (p.direction, p.line, p.count),
      ],
      [(PassDirection.next, 2, 2)],
    );
  });

  testWidgets('Phrase passes cleared while recording: the marks go at once, '
      'the take records on, and passes made after are noted and marked '
      'again', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    late String song;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
      song = event.pages.last.id;
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    Future<void> at(num seconds) async {
      video.position = Duration(milliseconds: (seconds * 1000).round());
      await frames(tester);
    }

    Future<void> pass() async {
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await frames(tester);
    }

    final marks = find.byKey(const Key('cam-along-phrase-marks'));
    final clear = find.byKey(const Key('cam-along-phrases-clear'));
    video.position = Duration.zero;
    // Rec starts the song too.
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await countedIn(tester);
    expect(marks, findsNothing);
    await at(10);
    await pass();
    // Marked as soon as it's passed.
    expect(marks, findsOneWidget);

    await tester.tap(clear);
    await frames(tester);
    expect(marks, findsNothing);
    expect(clear, findsNothing);
    // Still recording, the song still playing.
    expect(_camStop, findsOneWidget);
    expect(video.playing, hasLength(1));

    await at(20);
    await pass();
    expect(marks, findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    // Only the pass made after clearing is kept.
    expect(library.byId(id)!.phrases[song]!.passes, [
      const PhrasePass(Duration(seconds: 20), PassDirection.next, 2),
    ]);
  });

  testWidgets('Phrase passes are per file: two songs played along in one '
      'take each keep their own, at their own times, and auto-pass follows '
      'the one that plays', (tester) async {
    // Tall enough for the sidebar to list both songs under the frame.
    tester.view
      ..physicalSize = const Size(1200, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (library, id) = await capture(tester, tab: _tab);
    late String first, second;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff-a.m4a'),
          PageKind.audio,
          'm4a',
        ),
        Media(
          XFile.fromData(Uint8List.fromList([2]), name: 'riff-b.mp3'),
          PageKind.audio,
          'mp3',
        ),
      ]);
      (first, second) = (event.pages[1].id, event.pages[2].id);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    Future<void> at(num seconds) async {
      video.position = Duration(milliseconds: (seconds * 1000).round());
      await frames(tester);
    }

    Future<void> pass() async {
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await frames(tester);
    }

    // The first song plays, recording: a pass at 10 s; then the second, in
    // its place: a pass at 5 s.
    video.position = Duration.zero;
    await tester.tap(find.byKey(const Key('cam-along-toggle')));
    await frames(tester);
    await tester.tap(find.byTooltip('Rec (+ or .)'));
    await frames(tester);
    await at(10);
    await pass();
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('cam-along-$second')));
    await frames(tester);
    // Recording, it counts in before it plays.
    await countedIn(tester);
    await at(5);
    await pass();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));

    final event = library.byId(id)!;
    expect(event.phrases[first]!.passes, [
      const PhrasePass(Duration(seconds: 10), PassDirection.next, 1),
    ]);
    expect(event.phrases[second]!.passes, [
      const PhrasePass(Duration(seconds: 5), PassDirection.next, 2),
    ]);
    expect(find.byKey(const Key('cam-along-phrase-marks')), findsOneWidget);

    // The second plays on: its pass turns the tab, the first's doesn't.
    await at(1);
    expect(find.text('2 / 3'), findsOneWidget);
    for (final t in [2.5, 4, 5.5]) {
      await at(t);
    }
    expect(find.text('3 / 3'), findsOneWidget);
    for (final t in [7, 8.5, 10, 11.5]) {
      await at(t);
    }
    expect(find.text('3 / 3'), findsOneWidget);

    // The first again: its own pass, not the second's.
    await tester.tap(find.byKey(ValueKey('cam-along-$first')));
    await frames(tester);
    await at(1);
    expect(find.text('1 / 3'), findsOneWidget);
    for (final t in [2.5, 4, 5.5, 7, 8.5, 9.9]) {
      await at(t);
    }
    expect(find.text('1 / 3'), findsOneWidget);
    await at(10.5);
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('the text tab is listed first in the sidebar to follow; '
      'tapped, it shows in the pane on the left of the camera, and hides '
      'tapped again or closed; a PDF chosen takes its place', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    late String pdf;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'sheet.pdf'),
          PageKind.pdf,
          'pdf',
        ),
      ]);
      pdf = event.pages.last.id;
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
          pdfView: (_, _, page) =>
              SizedBox(key: ValueKey('fake-pdf-${page.id}')),
        ),
      ),
    );
    await frames(tester);
    final text = find.byKey(const Key('cam-along-text'));
    final pdfTile = find.byKey(ValueKey('cam-along-$pdf'));
    expect(text, findsOneWidget);
    expect(find.text('Text tab'), findsOneWidget);
    // First, above the PDFs.
    expect(tester.getTopLeft(text).dy, lessThan(tester.getTopLeft(pdfTile).dy));
    final pane = find.byKey(const Key('cam-pdf-pane'));
    final view = find.byKey(const Key('cam-text-view'));
    expect(pane, findsNothing);

    // Tapped: the text in the pane on the left, the row marked.
    await tester.tap(text);
    await tester.pump();
    expect(pane, findsOneWidget);
    expect(view, findsOneWidget);
    expect(
      find.descendant(
        of: view,
        matching: find.byWidgetPredicate(
          (w) => w is SelectableText && w.data == _tab,
        ),
      ),
      findsOneWidget,
    );
    expect(tester.widget<ListTile>(text).selected, isTrue);
    expect(
      tester.getTopLeft(pane).dx,
      lessThan(tester.getTopLeft(find.byKey(const Key('neckline'))).dx),
    );

    // It follows the capture's edits.
    await tester.runAsync(
      () => library.update(library.byId(id)!.copyWith(tabText: 'e|--3--|')),
    );
    await frames(tester);
    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && w.data == 'e|--3--|',
      ),
      findsOneWidget,
    );

    // A PDF chosen takes the pane; the text chosen again takes it back.
    await tester.tap(pdfTile);
    await tester.pump();
    expect(view, findsNothing);
    expect(find.byKey(ValueKey('fake-pdf-$pdf')), findsOneWidget);
    expect(tester.widget<ListTile>(text).selected, isFalse);
    await tester.tap(text);
    await tester.pump();
    expect(view, findsOneWidget);
    expect(find.byKey(ValueKey('fake-pdf-$pdf')), findsNothing);
    expect(tester.widget<ListTile>(pdfTile).selected, isFalse);

    // Tapped again: hidden; closed from the pane.
    await tester.tap(text);
    await tester.pump();
    expect(pane, findsNothing);
    await tester.tap(text);
    await tester.pump();
    await tester.tap(find.byKey(const Key('cam-pdf-close')));
    await tester.pump();
    expect(pane, findsNothing);

    // The text cleared: the row goes, the pane closes.
    await tester.tap(text);
    await tester.pump();
    await tester.runAsync(
      () => library.update(library.byId(id)!.copyWith(tabText: '')),
    );
    await frames(tester);
    expect(pane, findsNothing);
    expect(text, findsNothing);
  });

  testWidgets('with the text tab alone, Play along shows but the sidebar '
      'doesn\'t open by itself; opened, it lists the text', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.byKey(const Key('cam-along')), findsOneWidget);
    expect(find.byKey(const Key('cam-along-sidebar')), findsNothing);
    await tester.tap(find.byKey(const Key('cam-along')));
    await frames(tester);
    expect(find.byKey(const Key('cam-along-sidebar')), findsOneWidget);
    expect(find.byKey(const Key('cam-along-frame')), findsNothing);
    await tester.tap(find.byKey(const Key('cam-along-text')));
    await tester.pump();
    expect(find.byKey(const Key('cam-text-view')), findsOneWidget);
  });

  testWidgets('Cam\'s takes are the last thing in the sidebar, under '
      'Takes, the most recent first: an old take (named "Take 3", '
      'not marked) and a marked take renamed too; the file loaded first '
      'is a song, not a take', (tester) async {
    // Tall enough for the sidebar to list everything under the frame.
    tester.view
      ..physicalSize = const Size(1200, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (library, id) = await capture(tester, tab: _tab);
    final ids = <String, String>{};
    await tester.runAsync(() async {
      Media video(String name) => Media(
        XFile.fromData(Uint8List.fromList([1]), name: name),
        PageKind.video,
        'mp4',
      );
      Future<void> add(
        String key,
        Media media, {
        bool take = false,
        String? title,
      }) async {
        final event = await library.addMedia(library.byId(id)!, [
          media,
        ], take: take);
        ids[key] = event.pages.last.id;
        if (title != null) await library.renamePage(id, ids[key]!, title);
      }

      // A take first, then a song, a take, the PDF, an old take, a link
      // and a take renamed.
      await add('take1', video('take.mp4'), take: true, title: 'Take 1');
      await add(
        'song',
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
        title: 'Riff',
      );
      await add('take2', video('take.mp4'), take: true, title: 'Take 2');
      await add(
        'pdf',
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'sheet.pdf'),
          PageKind.pdf,
          'pdf',
        ),
        title: 'Sheet',
      );
      // Saved before takes were marked: named as Cam names them.
      await add('take3', video('take.mp4'), title: 'Take 3');
      final event = await library.addLink(
        library.byId(id)!,
        Uri.parse('https://example.com/backing'),
        title: 'Backing track',
      );
      ids['link'] = event.pages.last.id;
      await add('renamed', video('take.mp4'), take: true, title: 'Best one');
      // A video of the user's own, not a take.
      await add('lesson', video('lesson.mp4'), title: 'Lesson');
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
          linkFrame: (_) => const SizedBox(key: Key('fake-link-frame')),
          pdfView: (_, _, page) =>
              SizedBox(key: ValueKey('fake-pdf-${page.id}')),
        ),
      ),
    );
    await frames(tester);
    expect(find.byKey(const Key('cam-along-sidebar')), findsOneWidget);
    Finder row(String key) => find.byKey(ValueKey('cam-along-${ids[key]}'));
    double top(Finder f) => tester.getTopLeft(f).dy;
    final order = [
      find.byKey(const Key('cam-along-text')),
      row('song'),
      row('link'),
      row('lesson'),
      row('pdf'),
      // The most recent take first, under their day (all made today).
      find.text('Takes'),
      find.text('Today'),
      row('renamed'),
      row('take3'),
      row('take2'),
      row('take1'),
    ];
    for (final f in order) {
      expect(f, findsOneWidget);
    }
    for (var i = 1; i < order.length; i++) {
      expect(top(order[i - 1]), lessThan(top(order[i])), reason: '$i');
    }
    // The songs' heading over the songs, the PDF's under them.
    expect(top(alongHeading()), lessThan(top(row('song'))));
    expect(top(find.text('Follow a PDF')), greaterThan(top(row('lesson'))));
    // The song loaded first, not Take 1 (the capture's first file).
    expect(tester.widget<ListTile>(row('song')).selected, isTrue);
    expect(tester.widget<ListTile>(row('take1')).selected, isFalse);

    // A take plays along as the songs do.
    await tester.tap(row('take2'));
    await frames(tester);
    expect(tester.widget<ListTile>(row('take2')).selected, isTrue);
  });

  testWidgets('with only takes to play along, the most recent loads, '
      'listed first', (tester) async {
    // Tall enough for the sidebar to list its files under its tabs and
    // its frame.
    tester.view
      ..physicalSize = const Size(800, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (library, id) = await capture(tester, tab: _tab);
    late String take1, take2;
    await tester.runAsync(() async {
      for (final n in [1, 2]) {
        final event = await library.addMedia(library.byId(id)!, [
          Media(
            XFile.fromData(Uint8List.fromList([n]), name: 'take.mp4'),
            PageKind.video,
            'mp4',
          ),
        ], take: true);
        await library.renamePage(id, event.pages.last.id, 'Take $n');
        if (n == 1) {
          take1 = event.pages.last.id;
        } else {
          take2 = event.pages.last.id;
        }
      }
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    expect(find.text('Takes'), findsOneWidget);
    expect(alongHeading(), findsNothing);
    final first = find.byKey(ValueKey('cam-along-$take1'));
    final second = find.byKey(ValueKey('cam-along-$take2'));
    expect(tester.widget<ListTile>(second).selected, isTrue);
    expect(tester.widget<ListTile>(first).selected, isFalse);
    expect(tester.getTopLeft(second).dy, lessThan(tester.getTopLeft(first).dy));
  });

  group('take names and days', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final es = lookupAppLocalizations(const Locale('es'));
    String idAt(DateTime t) => t.microsecondsSinceEpoch.toRadixString(36);
    EventPage take(DateTime made, String title) => EventPage(
      id: idAt(made),
      kind: PageKind.video,
      extension: 'mp4',
      title: title,
      take: true,
    );

    test('a take is named by the time it started, hours and minutes, no '
        'more, whatever that day\'s takes are named', () {
      final started = DateTime(2026, 11, 16, 9, 5, 7);
      expect(takeName(l10n, started), 'Take 09:05');
      expect(takeName(es, started), 'Toma 09:05');
      expect(takeName(l10n, DateTime(2026, 11, 16, 14, 32, 59)), 'Take 14:32');
    });

    test('a page\'s time is in its ID; an ID that isn\'t a time has none', () {
      final made = DateTime(2026, 11, 14, 21, 30);
      expect(timeOfId(idAt(made)), made);
      expect(
        timeOfId(newId())!.difference(DateTime.now()).abs(),
        lessThan(const Duration(seconds: 5)),
      );
      expect(timeOfId('p1'), isNull);
      expect(timeOfId('not-an-id'), isNull);
    });

    test('takes in runs of the same day, the order kept', () {
      final a = take(DateTime(2026, 11, 16, 10), 'a');
      final b = take(DateTime(2026, 11, 16, 8), 'b');
      final c = take(DateTime(2026, 11, 14, 23, 59), 'c');
      const d = EventPage(id: 'p1', kind: PageKind.video, extension: 'mp4');
      expect(
        [
          for (final (day, run) in takesByDay([a, b, c, d]))
            (day, run.map((p) => p.id).join(' ')),
        ],
        [
          (DateTime(2026, 11, 16), '${a.id} ${b.id}'),
          (DateTime(2026, 11, 14), c.id),
          (null, d.id),
        ],
      );
    });

    testWidgets('a day is Today, Yesterday, else its date, with the year '
        'when it isn\'t this one', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      final now = DateTime(2026, 3, 1, 0, 30);
      String label(DateTime day) => dayLabel(context, l10n, day, now);
      expect(label(DateTime(2026, 3, 1)), 'Today');
      // The day before the 1st of March.
      expect(label(DateTime(2026, 2, 28)), 'Yesterday');
      expect(label(DateTime(2026, 2, 27)), 'Fri, Feb 27');
      expect(label(DateTime(2025, 12, 31)), 'Wed, Dec 31, 2025');
    });
  });

  group('isTake', () {
    EventPage video(String? title, {bool take = false}) => EventPage(
      id: 'p1',
      kind: PageKind.video,
      extension: 'mp4',
      title: title,
      take: take,
    );

    test('named by the time, in any language', () {
      expect(isTake(video('Take 14:32')), isTrue);
      expect(isTake(video('Take 9:05')), isTrue);
      expect(isTake(video('Toma 14:32:07')), isTrue);
      expect(isTake(video('Take 14:3')), isFalse);
      expect(isTake(video('Take 14:32 again')), isFalse);
    });

    test('a marked take is one, whatever its name', () {
      expect(isTake(video('Best one', take: true)), isTrue);
      expect(isTake(video(null, take: true)), isTrue);
    });

    test('an old take: a video named as Cam names them, in any language', () {
      expect(isTake(video('Take 3')), isTrue);
      expect(isTake(video('Toma 12')), isTrue);
      expect(isTake(video('Take')), isFalse);
      expect(isTake(video('Retake 3')), isFalse);
      expect(isTake(video('Take 3 again')), isFalse);
      expect(isTake(video('Lesson')), isFalse);
      expect(isTake(video(null)), isFalse);
      // Not a video: not a take.
      expect(
        isTake(
          const EventPage(
            id: 'p2',
            kind: PageKind.audio,
            extension: 'm4a',
            title: 'Take 3',
          ),
        ),
        isFalse,
      );
    });

    test('the mark is kept: renamed, edited, and through JSON (sync)', () {
      final take = video('Take 1', take: true);
      final renamed = take.copyWith(title: () => 'Best one');
      expect(renamed.take, isTrue);
      expect(take.copyWith(edit: () => null).take, isTrue);
      final json = jsonDecode(jsonEncode(renamed.toJson()));
      expect(json['take'], isTrue);
      expect(EventPage.fromJson(json).take, isTrue);
      // Not a take: no mark in its JSON.
      expect(video('Lesson').toJson().containsKey('take'), isFalse);
      expect(EventPage.fromJson(video('Lesson').toJson()).take, isFalse);
    });

    test('Keep\'s mark is kept: renamed, edited, and through JSON', () {
      final kept = video('Take 1', take: true).copyWith(kept: true);
      expect(kept.copyWith(title: () => 'Best one').kept, isTrue);
      expect(kept.copyWith(edit: () => null).kept, isTrue);
      final json = jsonDecode(jsonEncode(kept.toJson()));
      expect(json['kept'], isTrue);
      expect(EventPage.fromJson(json).kept, isTrue);
      expect(kept.copyWith(kept: false).toJson().containsKey('kept'), isFalse);
    });
  });

  /// Rec (or Stop), whatever its tooltip says.
  final rec = find.descendant(
    of: find.byKey(const Key('cam-rec')),
    matching: find.byType(IconButton),
  );

  testWidgets('each file in the sidebar has Delete at the right of its row, '
      'the text tab none; it asks first, as the list does: cancelled, the '
      'take stays; confirmed, it goes with its file, the player lets go of '
      'it and Play has no take', (tester) async {
    // Tall enough for the sidebar to list its files under its tabs and
    // its frame.
    tester.view
      ..physicalSize = const Size(800, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (library, id) = await capture(tester, tab: _tab);
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    await tester.tap(rec);
    await frames(tester);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    final take = library.byId(id)!.pages.last;
    expect(take.title, 'Take 10:00');

    // The take opens the sidebar, loaded in its frame; its row ends in
    // Delete.
    expect(find.byKey(const Key('cam-along-frame')), findsOneWidget);
    final row = find.byKey(ValueKey('cam-along-${take.id}'));
    final delete = find.byKey(ValueKey('cam-along-delete-${take.id}'));
    expect(find.descendant(of: row, matching: delete), findsOneWidget);
    expect(tester.widget<IconButton>(delete).tooltip, 'Delete Take 10:00');
    final title = find.descendant(of: row, matching: find.text('Take 10:00'));
    expect(
      tester.getTopLeft(delete).dx,
      greaterThan(tester.getTopRight(title).dx),
    );
    expect(
      tester.getTopRight(row).dx - tester.getTopRight(delete).dx,
      lessThanOrEqualTo(24),
    );
    // The text tab's row has none.
    expect(
      find.descendant(
        of: find.byKey(const Key('cam-along-text')),
        matching: find.byIcon(Icons.delete_outline),
      ),
      findsNothing,
    );

    // Cancelled: the take stays.
    await tester.tap(delete);
    await frames(tester);
    expect(find.text('Delete "Take 10:00"?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await frames(tester);
    expect(library.byId(id)!.pages.map((p) => p.id), contains(take.id));
    expect(find.byKey(const Key('cam-along-frame')), findsOneWidget);

    // Confirmed: it goes (to the trash, its file kept until purged); the
    // frame lets go of it, and Play has nothing to play back.
    await tester.tap(delete);
    await frames(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await frames(tester);
    expect(library.byId(id)!.pages.map((p) => p.id), isNot(contains(take.id)));
    expect(library.byId(id)!.deletedPages.map((p) => p.id), [take.id]);
    late bool kept;
    await tester.runAsync(() async => kept = await library.hasPage(id, take));
    expect(kept, isTrue);
    expect(row, findsNothing);
    expect(find.byKey(const Key('cam-along-frame')), findsNothing);
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: find.byKey(const Key('cam-play')),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('Cam keeps the last takes, picked on the sidebar\'s Takes '
      'heading (10 at first): as a take is saved, the older ones go to '
      'Deleted and Cam says so; a take kept (its row\'s Keep) never does, '
      'nor counts', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (library, id) = await capture(tester, tab: _tab);
    await tester.runAsync(() async {
      await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    Future<EventPage> record() async {
      await tester.tap(rec);
      await frames(tester);
      await tester.tap(_camStop);
      await until(tester, () => recReady(tester));
      return library.byId(id)!.pages.last;
    }

    final first = await record();
    expect(find.text('Take 10:00 added to the capture'), findsOneWidget);
    // The Takes heading says how many are kept: the last 10 at first.
    final menu = find.byKey(const Key('cam-along-keep-takes'));
    expect(
      find.descendant(of: menu, matching: find.text('Last 10')),
      findsOneWidget,
    );
    expect(KeepTakes.of(library).last, 10);
    await tester.tap(menu);
    await frames(tester);
    expect(find.text('Keep them all'), findsOneWidget);
    await tester.tap(find.text('Keep the last 3'));
    await frames(tester);
    expect(KeepTakes.of(library).last, 3);
    expect(
      find.descendant(of: menu, matching: find.text('Last 3')),
      findsOneWidget,
    );
    final saved = await tester.runAsync(
      () => library.readMeta(KeepTakes.metaName),
    );
    expect(jsonDecode(saved!), {'last': 3});

    // Keep, on the first take's row: kept, its bookmark filled.
    final keep = find.byKey(ValueKey('cam-along-keep-${first.id}'));
    expect(tester.widget<IconButton>(keep).tooltip, contains('Keep Take'));
    await tester.tap(keep);
    await frames(tester);
    expect(
      library.byId(id)!.pages.firstWhere((p) => p.id == first.id).kept,
      isTrue,
    );
    expect(
      find.descendant(of: keep, matching: find.byIcon(Icons.bookmark)),
      findsOneWidget,
    );

    // Three more: the last 3 and the kept one, so none goes yet.
    final second = await record();
    await record();
    await record();
    expect(library.byId(id)!.deletedPages, isEmpty);
    // A fourth: the second goes to Deleted, files and all; the kept one
    // stays.
    final fifth = await record();
    final event = library.byId(id)!;
    expect(event.deletedPages.map((p) => p.id), [second.id]);
    expect(event.pages.map((p) => p.id), contains(first.id));
    expect(event.pages.where((p) => p.take), hasLength(4));
    expect(event.pages.last.id, fifth.id);
    // Said once the messages before it have shown (they queue).
    final said = find.text(
      '${fifth.title} added to the capture; the older takes went to Deleted',
    );
    for (var i = 0; i < 20 && said.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 2));
    }
    expect(said, findsOneWidget);
  });

  testWidgets('a take\'s row in the sidebar has Edit (scissors) before '
      'Delete, a song\'s none; greyed while a take records; it pauses what '
      'plays along and opens the editor on that take in the camera\'s '
      'place, no screen over Cam; back, Cam is as it was', (tester) async {
    // Tall enough for the sidebar's whole list (the song, the takes).
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (library, id) = await capture(tester, tab: _tab);
    late EventPage song;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
      song = event.pages.last;
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    await tester.tap(rec);
    await frames(tester);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    final take = library.byId(id)!.pages.last;
    expect(take.title, 'Take 10:00');

    // The take's row: Edit, then Delete, at its right. The song's: Delete
    // only.
    final row = find.byKey(ValueKey('cam-along-${take.id}'));
    final edit = find.byKey(ValueKey('cam-along-edit-${take.id}'));
    final delete = find.byKey(ValueKey('cam-along-delete-${take.id}'));
    expect(find.descendant(of: row, matching: edit), findsOneWidget);
    expect(tester.widget<IconButton>(edit).tooltip, 'Edit Take 10:00');
    expect(
      find.descendant(of: edit, matching: find.byIcon(Icons.content_cut)),
      findsOneWidget,
    );
    expect(
      tester.getTopRight(edit).dx,
      lessThanOrEqualTo(tester.getTopLeft(delete).dx),
    );
    final title = find.descendant(of: row, matching: find.text('Take 10:00'));
    expect(
      tester.getTopLeft(edit).dx,
      greaterThan(tester.getTopRight(title).dx),
    );
    expect(find.byKey(ValueKey('cam-along-edit-${song.id}')), findsNothing);
    expect(find.byKey(ValueKey('cam-along-delete-${song.id}')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('cam-along-sidebar')),
        matching: find.byIcon(Icons.content_cut),
      ),
      findsOneWidget,
    );

    // Recording: greyed, as Delete.
    await tester.tap(rec);
    await frames(tester);
    expect(tester.widget<IconButton>(edit).onPressed, isNull);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(tester.widget<IconButton>(edit).onPressed, isNotNull);

    // The first take plays along, in the main row; Edit pauses it and
    // opens the editor on it in the camera's place: no screen over Cam.
    await tester.tap(title);
    await frames(tester);
    expect(video.playing, isNotEmpty);
    final mainRow = find.byKey(const Key('video-edit-main-row'));
    expect(
      find.descendant(of: mainRow, matching: find.text('Take 10:00')),
      findsOneWidget,
    );
    await tester.tap(edit);
    await frames(tester);
    expect(find.byType(VideoEditScreen), findsNothing);
    expect(find.byType(PlayAlongScreen), findsOneWidget);
    expect(find.byKey(const Key('video-edit-take-bar')), findsOneWidget);
    expect(find.byKey(const Key('video-edit-preview')), findsOneWidget);
    expect(find.byKey(const Key('cam-rec')), findsNothing);
    expect(find.byKey(const Key('preview')), findsNothing);
    expect(mainRow, findsNothing);
    final bar = tester.widget<AppBar>(find.byType(AppBar));
    expect((bar.title! as Text).data, 'Take 10:00');
    expect(video.playing, isEmpty);

    // Back: Cam, its camera as it was, the take still listed and still in
    // the main row, nothing playing.
    await tester.pageBack();
    await tester.pump();
    await frames(tester);
    expect(find.byType(VideoEditScreen), findsNothing);
    expect(find.byType(PlayAlongScreen), findsOneWidget);
    expect(find.byKey(const Key('cam-rec')), findsOneWidget);
    expect(find.byKey(const Key('preview')), findsOneWidget);
    expect(find.byKey(const Key('video-edit-take-bar')), findsNothing);
    expect(
      find.descendant(of: mainRow, matching: find.text('Take 10:00')),
      findsOneWidget,
    );
    expect(row, findsOneWidget);
    expect(video.playing, isEmpty);
    // The camera stayed open: it opened once.
    expect(camera.opened, hasLength(1));
  });

  testWidgets('the Text view\'s sidebar has a take\'s Edit too, and opens '
      'the editor on it; a capture shared to read has none', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    late EventPage take;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'take.mp4'),
          PageKind.video,
          'mp4',
        ),
      ]);
      // Named as Cam names its takes.
      final named = await library.update(
        event.copyWith(
          pages: [
            for (final p in event.pages)
              p.id == event.pages.last.id
                  ? p.copyWith(title: () => 'Take 3')
                  : p,
          ],
        ),
      );
      take = named.pages.last;
    });
    final event = library.byId(id)!;
    expect(PlayAlongSidebar.mayEdit(event, take), isTrue);
    expect(PlayAlongSidebar.mayEdit(event, event.pages.first), isFalse);
    expect(
      PlayAlongSidebar.mayEdit(event.copyWith(readOnly: true), take),
      isFalse,
    );

    await tester.pumpWidget(
      app(EventScreen(library: library, eventId: id, initialText: true)),
    );
    await frames(tester);
    final edit = find.byKey(ValueKey('cam-along-edit-${take.id}'));
    expect(
      find.descendant(
        of: find.byKey(ValueKey('cam-along-${take.id}')),
        matching: edit,
      ),
      findsOneWidget,
    );
    await tester.tap(edit);
    await frames(tester);
    expect(
      tester.widget<VideoEditScreen>(find.byType(VideoEditScreen)).page.id,
      take.id,
    );
    await tester.pageBack();
    await tester.pump();
    await frames(tester);
    expect(find.byType(VideoEditScreen), findsNothing);
    expect(edit, findsOneWidget);

    // Shared to read: the take is listed, without Edit.
    await tester.runAsync(
      () => library.update(
        library
            .byId(id)!
            .copyWith(sharedBy: 'owner@example.com', readOnly: true),
      ),
    );
    await frames(tester);
    expect(find.byKey(ValueKey('cam-along-${take.id}')), findsOneWidget);
    expect(edit, findsNothing);
  });

  testWidgets('deleting the song playing in the sidebar stops it and closes '
      'its frame; while a take records, Delete is greyed', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    late EventPage song;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
      song = event.pages.last;
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    final delete = find.byKey(ValueKey('cam-along-delete-${song.id}'));
    expect(tester.widget<IconButton>(delete).onPressed, isNotNull);

    // Recording: greyed.
    await tester.tap(rec);
    await frames(tester);
    expect(tester.widget<IconButton>(delete).onPressed, isNull);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(tester.widget<IconButton>(delete).onPressed, isNotNull);

    // A new take (.): still greyed after the old one is saved, while the
    // next starts.
    await tester.tap(rec);
    await frames(tester);
    final started = camera.starts;
    final hold = camera.startHold = Completer<void>();
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await until(tester, () => camera.starts > started && !camera.recording);
    await frames(tester);
    expect(tester.widget<IconButton>(delete).onPressed, isNull);
    camera.startHold = null;
    hold.complete();
    await until(tester, () => camera.recording);
    await frames(tester);
    expect(tester.widget<IconButton>(delete).onPressed, isNull);
    await tester.tap(_camStop);
    await until(tester, () => recReady(tester));
    expect(tester.widget<IconButton>(delete).onPressed, isNotNull);

    // Playing (Rec played it, once the take's count-in passed, the take
    // stopped meanwhile), with its mark left of Delete.
    await countedIn(tester);
    expect(video.playing, hasLength(1));
    final row = find.byKey(ValueKey('cam-along-${song.id}'));
    final mark = find.descendant(
      of: row,
      matching: find.byIcon(Icons.graphic_eq),
    );
    expect(mark, findsOneWidget);
    expect(
      tester.getTopRight(mark).dx,
      lessThanOrEqualTo(tester.getTopLeft(delete).dx),
    );

    await tester.tap(delete);
    await frames(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await frames(tester);
    expect(library.byId(id)!.pages.map((p) => p.id), isNot(contains(song.id)));
    expect(video.playing, isEmpty);
    expect(row, findsNothing);
    // The take is what's left to play: nothing loads by itself.
    expect(find.byKey(const Key('cam-along-frame')), findsNothing);
  });

  testWidgets('a followed PDF deleted from the sidebar stops being followed', (
    tester,
  ) async {
    final (library, id) = await capture(tester, tab: _tab);
    late String pdf;
    await tester.runAsync(() async {
      final event = await library.addMedia(library.byId(id)!, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'sheet.pdf'),
          PageKind.pdf,
          'pdf',
        ),
      ]);
      pdf = event.pages.last.id;
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
          pdfView: (_, _, page) =>
              SizedBox(key: ValueKey('fake-pdf-${page.id}')),
        ),
      ),
    );
    await frames(tester);
    await tester.tap(find.byKey(ValueKey('cam-along-$pdf')));
    await tester.pump();
    expect(find.byKey(const Key('cam-pdf-pane')), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('cam-along-delete-$pdf')));
    await frames(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await frames(tester);
    expect(library.byId(id)!.pages.map((p) => p.id), isNot(contains(pdf)));
    expect(find.byKey(const Key('cam-pdf-pane')), findsNothing);
    expect(find.byKey(ValueKey('cam-along-$pdf')), findsNothing);
  });

  testWidgets('on a capture shared with them, the sidebar lists the '
      'reader\'s own take (from before adding went to their copy) after the '
      'owner\'s files; only theirs has Delete, and it deletes it from their '
      'contribution', (tester) async {
    // Tall enough for the sidebar to list its files under its tabs and
    // its frame.
    tester.view
      ..physicalSize = const Size(800, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = Library(PlatformEventStore(), null, (_) async => null);
    late String id;
    late EventPage song, mine;
    await tester.runAsync(() async {
      await library.load();
      await library.writeMeta(BackingTrack.metaName, '{"countIn":false}');
      var event = await library.create([
        img.encodeJpg(img.Image(width: 8, height: 8)),
      ]);
      id = event.id;
      event = await library.addMedia(event, [
        Media(
          XFile.fromData(Uint8List.fromList([1]), name: 'riff.m4a'),
          PageKind.audio,
          'm4a',
        ),
      ]);
      song = event.pages.last;
      await library.applyRemote(
        library
            .byId(id)!
            .copyWith(
              tabText: _tab,
              sharedBy: 'owner@example.com',
              readOnly: true,
            ),
      );
      // The reader's own take: their contribution's (an older app's).
      final take = EventPage(
        id: newId(),
        kind: PageKind.video,
        extension: 'mp4',
      );
      await library.putPageStream(id, take, Stream.value([2]));
      event = (await library.patchContribution(id, (pages) => [take]))!;
      mine = event.myContribution!.pages.single;
    });
    final event = library.byId(id)!;
    expect(mayDeleteFile(event, song), isFalse);
    expect(mayDeleteFile(event, mine), isTrue);

    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    final songRow = find.byKey(ValueKey('cam-along-${song.id}'));
    final mineRow = find.byKey(ValueKey('cam-along-${mine.id}'));
    expect(songRow, findsOneWidget);
    expect(mineRow, findsOneWidget);
    expect(
      tester.getTopLeft(mineRow).dy,
      greaterThan(tester.getTopLeft(songRow).dy),
    );
    expect(find.byKey(ValueKey('cam-along-delete-${song.id}')), findsNothing);
    final delete = find.byKey(ValueKey('cam-along-delete-${mine.id}'));
    expect(find.descendant(of: mineRow, matching: delete), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    // Deleted, from their contribution and with its file; the owner's
    // files stay.
    late bool kept;
    await tester.runAsync(() async => kept = await library.hasPage(id, mine));
    expect(kept, isTrue);
    await tester.tap(delete);
    await frames(tester);
    expect(find.text('Delete "Video 1"?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await frames(tester);
    final now = library.byId(id)!;
    expect(now.myContribution!.pages, isEmpty);
    expect(now.pages.map((p) => p.id), contains(song.id));
    await tester.runAsync(() async => kept = await library.hasPage(id, mine));
    expect(kept, isFalse);
    expect(mineRow, findsNothing);
  });

  testWidgets('the sidebar\'s Delete asks with "Don\'t ask again", the '
      'list\'s confirm: ticked in the sidebar, neither the sidebar\'s next '
      'delete nor the list\'s asks', (tester) async {
    final (library, id) = await capture(tester, tab: _tab);
    final songs = <String>[];
    await tester.runAsync(() async {
      for (final riff in ['riff-a', 'riff-b', 'riff-c']) {
        final event = await library.addMedia(library.byId(id)!, [
          Media(
            XFile.fromData(Uint8List.fromList([1]), name: '$riff.m4a'),
            PageKind.audio,
            'm4a',
          ),
        ]);
        songs.add(event.pages.last.id);
      }
    });
    await tester.pumpWidget(
      app(
        PlayAlongScreen(
          library: library,
          eventId: id,
          cameras: () async => [_front],
          headTracking: (_, _) => null,
          takeRecorder: () => null,
        ),
      ),
    );
    await frames(tester);
    List<String> ids() => [for (final p in library.byId(id)!.pages) p.id];
    final dontAsk = find.byKey(const Key('dont-ask-again'));

    // The shared confirm, its box unticked; ticked and confirmed, the
    // song goes and a file's delete no longer asks.
    await tester.tap(find.byKey(ValueKey('cam-along-delete-${songs[0]}')));
    await frames(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(dontAsk).value, isFalse);
    await tester.tap(dontAsk);
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await frames(tester);
    expect(ids(), isNot(contains(songs[0])));
    expect(DeleteConfirms.of(library).asks(DeleteKind.file), isFalse);
    // A reader's own file still asks: another kind.
    expect(DeleteConfirms.of(library).asks(DeleteKind.contribution), isTrue);

    // The sidebar's next delete goes at once.
    await tester.tap(find.byKey(ValueKey('cam-along-delete-${songs[1]}')));
    await frames(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(ids(), isNot(contains(songs[1])));

    // And so does the capture's list's.
    await tester.pumpWidget(app(EventScreen(library: library, eventId: id)));
    await frames(tester);
    await tester.tap(find.byKey(ValueKey('delete-${songs[2]}')));
    await frames(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(ids(), isNot(contains(songs[2])));
  });

  testWidgets('a take that is its capture\'s only file deletes the capture '
      'from the sidebar, once confirmed, and Cam goes back to Home', (
    tester,
  ) async {
    late String id;
    late Library library;
    await tester.runAsync(() async {
      library = Library(PlatformEventStore(), null, (_) async => null);
      await library.load();
      final event = await library.addMedia(
        await library.create([img.encodeJpg(img.Image(width: 8, height: 8))]),
        [
          Media(
            XFile.fromData(Uint8List.fromList([1]), name: 'take.mp4'),
            PageKind.video,
            'mp4',
          ),
        ],
        take: true,
      );
      // The photo gone: the take is all that's left.
      id = (await library.deletePage(event, event.pages.first)).id;
    });
    expect(library.byId(id)!.pages.single.take, isTrue);
    final take = library.byId(id)!.pages.single;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlayAlongScreen(
                  library: library,
                  eventId: id,
                  cameras: () async => [_front],
                  headTracking: (_, _) => null,
                  takeRecorder: () => null,
                ),
              ),
            ),
            child: const Text('Home'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Home'));
    await frames(tester);
    final delete = find.byKey(ValueKey('cam-along-delete-${take.id}'));
    expect(delete, findsOneWidget);
    await tester.tap(delete);
    await frames(tester);
    expect(
      find.textContaining('is its only file, so the capture goes with it'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await frames(tester);
    expect(library.byId(id), isNull);
    expect(library.byIdAll(id)!.isTrashed, isTrue);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PlayAlongScreen), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });
}
