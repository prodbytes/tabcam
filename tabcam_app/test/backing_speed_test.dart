import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabcam_app/capture/backing_track.dart';
import 'package:tabcam_app/capture/media.dart';
import 'package:tabcam_app/capture/play_along_sidebar.dart';
import 'package:tabcam_app/l10n/app_localizations.dart';
import 'package:tabcam_app/library/capture_event.dart';
import 'package:tabcam_app/library/event_store_memory.dart';
import 'package:tabcam_app/library/library.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'mini_player_test.dart' show FakeVideoPlatform;

void main() {
  late FakeVideoPlatform video;
  setUp(() => VideoPlayerPlatform.instance = video = FakeVideoPlatform());

  /// A track with a capture's two recordings, the first loaded, paused.
  Future<(BackingTrack, CaptureEvent)> loaded(WidgetTester tester) async {
    final library = Library(PlatformEventStore(), null, (_) async => null);
    late CaptureEvent event;
    await tester.runAsync(() async {
      await library.load();
      event = await library.create(const []);
      event = await library.addMedia(event, [
        for (final name in ['riff.m4a', 'lick.m4a'])
          Media(
            XFile.fromData(Uint8List.fromList([1]), name: name),
            PageKind.audio,
            'm4a',
          ),
      ]);
    });
    final track = BackingTrack(
      library,
      open: (_, _, page) async {
        final media = VideoPlayerController.networkUrl(
          Uri.parse('https://example.com/${page.fileName}'),
        );
        await media.initialize();
        return media;
      },
    );
    // Play plays at once (the count-in has tests of its own).
    await tester.runAsync(() => track.setCountIn(false));
    await tester.runAsync(
      () => track.choose(event, event.pages.first, play: false),
    );
    await tester.pump();
    return (track, event);
  }

  testWidgets('the speed reaches the player, is kept within its bounds '
      'and for the next file', (tester) async {
    final (track, event) = await loaded(tester);
    expect(track.speed, 1);
    expect(video.speeds, isEmpty);

    await tester.runAsync(() => track.setSpeed(0.75));
    expect(track.speed, 0.75);
    // The player applies a speed once it plays (iOS would start playing).
    await tester.runAsync(() => track.toggle());
    expect(video.speeds.values.last, 0.75);

    await tester.runAsync(() => track.setSpeed(0.1));
    expect(track.speed, BackingTrack.minSpeed);
    await tester.runAsync(() => track.setSpeed(3));
    expect(track.speed, BackingTrack.maxSpeed);

    // The next file plays at the same speed.
    await tester.runAsync(() => track.setSpeed(0.5));
    video.speeds.clear();
    await tester.runAsync(() => track.choose(event, event.pages.last));
    expect(track.speed, 0.5);
    expect(video.speeds.values.last, 0.5);
    track.dispose();
  });

  testWidgets('the sidebar shows the speed on the line with the name and '
      'the time: − and + step it by 5 %, and a tap on the speed goes back '
      'to 1×', (tester) async {
    final (track, event) = await loaded(tester);
    final calls = <double>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Row(
            children: [
              const Expanded(child: SizedBox()),
              PlayAlongSidebar(
                library: track.library,
                eventId: event.id,
                track: track,
                linkFrame: (_) => const SizedBox(),
                onChoose: (_) {},
                onToggle: () {},
                onStop: () {},
                onSkip: (_) {},
                onRepeat: () {},
                onSection: (_, _) {},
                onSectionHere: ({required bool end}) {},
                onSectionClear: () {},
                onSpeed: (speed) {
                  calls.add(speed);
                  track.setSpeed(speed);
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('cam-along-speed')), findsOneWidget);
    expect(find.text('1×'), findsOneWidget);
    // On the line with the file's name and where it plays now, with no
    // slider.
    final speed = tester.getCenter(find.byKey(const Key('cam-along-speed')));
    final playhead = tester.getCenter(
      find.byKey(const Key('cam-along-playhead')),
    );
    expect(speed.dy, closeTo(playhead.dy, 1));
    expect(speed.dx, greaterThan(playhead.dx));
    expect(find.byKey(const Key('cam-along-speed-slider')), findsNothing);
    expect(find.byKey(const Key('cam-along-speed-reset')), findsNothing);

    await tester.runAsync(() => track.setSpeed(0.75));
    await tester.pump();
    expect(find.text('0.75×'), findsOneWidget);
    await tester.runAsync(() => track.setSpeed(1));
    await tester.pump();

    // − and + step it by 5 %, landing on whole steps.
    final slower = find.byKey(const Key('cam-along-speed-slower'));
    final faster = find.byKey(const Key('cam-along-speed-faster'));
    calls.clear();
    await tester.tap(slower);
    await tester.pump();
    expect(calls, [closeTo(0.95, 0.001)]);
    expect(find.text('0.95×'), findsOneWidget);
    await tester.tap(slower);
    await tester.pump();
    await tester.tap(slower);
    await tester.pump();
    expect(find.text('0.85×'), findsOneWidget);
    await tester.tap(faster);
    await tester.pump();
    expect(find.text('0.9×'), findsOneWidget);

    // A tap on the speed goes back to normal; at 1× it does nothing.
    calls.clear();
    await tester.tap(find.byKey(const Key('cam-along-speed-label')));
    await tester.pump();
    expect(calls, [1]);
    expect(find.text('1×'), findsOneWidget);
    calls.clear();
    await tester.tap(find.byKey(const Key('cam-along-speed-label')));
    await tester.pump();
    expect(calls, isEmpty);

    // At the ends, − and + do nothing.
    await tester.runAsync(() => track.setSpeed(BackingTrack.maxSpeed));
    await tester.pump();
    expect(find.text('1.5×'), findsOneWidget);
    await tester.tap(faster);
    await tester.pump();
    expect(calls, isEmpty);
    await tester.runAsync(() => track.setSpeed(BackingTrack.minSpeed));
    await tester.pump();
    expect(find.text('0.25×'), findsOneWidget);
    await tester.tap(slower);
    await tester.pump();
    expect(calls, isEmpty);
    track.dispose();
  });
}
