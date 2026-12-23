import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/gestures.dart' show kDoubleTapMinTime;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart' show PdfViewerController;
import 'package:tabcam_app/capture/media.dart';
import 'package:tabcam_app/cloud/cloud_sync.dart';
import 'package:tabcam_app/l10n/app_localizations_en.dart';
import 'package:tabcam_app/library/capture_event.dart';
import 'package:tabcam_app/library/event_store_memory.dart';
import 'package:tabcam_app/library/library.dart';
import 'package:tabcam_app/screens/audio_page.dart';
import 'package:tabcam_app/screens/home_screen.dart';
import 'package:tabcam_app/screens/link_page.dart';
import 'package:tabcam_app/screens/pdf_page.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fakes.dart';

final _event = CaptureEvent(
  id: 'e1',
  title: 'Riff',
  created: DateTime(2026, 10, 11),
  pages: [
    const EventPage(id: 'p1', extension: 'jpg'),
    const EventPage(id: 'p2', kind: PageKind.audio, extension: 'mp3'),
    const EventPage(id: 'p3', kind: PageKind.pdf, extension: 'pdf'),
    EventPage.link(id: 'p4', url: Uri.parse('https://example.com/lesson')),
  ],
);

void main() {
  test('recordings and PDFs are picked as pages; other files are not', () {
    expect(Media.of(XFile('a/riff.MP3'))!.kind, PageKind.audio);
    expect(Media.of(XFile('a/riff.m4a'))!.kind, PageKind.audio);
    expect(Media.of(XFile('a/tab.pdf'))!.kind, PageKind.pdf);
    final byMime = Media.of(XFile('a/blob', mimeType: 'application/pdf'))!;
    expect((byMime.kind, byMime.extension), (PageKind.pdf, 'pdf'));
    expect(Media.of(XFile('a/notes.txt')), isNull);
    expect(Media.extensions, containsAll(['jpg', 'mp4', 'mp3', 'pdf']));
  });

  test('recordings and PDFs keep their kind, and their MIME type', () {
    for (final page in _event.pages.where((p) => p.hasFile)) {
      final back = EventPage.fromJson(page.toJson());
      expect((back.kind, back.extension), (page.kind, page.extension));
    }
    expect(_event.pages[1].mimeType, 'audio/mpeg');
    expect(CloudSync.contentTypeOf(_event.pages[2]), 'application/pdf');
    // A kind from a newer app shows as an image, as before kinds.
    final unknown = EventPage.fromJson({'id': 'x', 'kind': 'hologram'});
    expect(unknown.kind, PageKind.image);
  });

  test('an event counts its recordings and PDFs', () {
    expect(
      contentsOf(_event, AppLocalizationsEn()),
      '1 page, 1 recording, 1 PDF, 1 link',
    );
  });

  testWidgets('a recording shows a play button', (tester) async {
    final library = Library(PlatformEventStore(), null, (_) async => null);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AudioPage(
            library: library,
            event: _event,
            page: _event.pages[1],
          ),
        ),
      ),
    );
    expect(find.text('Recording'), findsOneWidget);
    expect(find.byTooltip('Play'), findsOneWidget);
  });

  testWidgets('a PDF that can\'t be read says so', (tester) async {
    // The store has no file for it.
    final library = Library(PlatformEventStore(), null, (_) async => null);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PdfPage(library: library, event: _event, page: _event.pages[2]),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('This PDF can\'t be shown here'), findsOneWidget);
    // No document, no zoom buttons.
    expect(find.byType(PdfZoomButtons), findsNothing);
  });

  testWidgets('a PDF has Zoom in and Zoom out, harmless before it\'s ready', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PdfZoomButtons(controller: PdfViewerController())),
      ),
    );
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
    // Above Zoom out.
    expect(
      tester.getCenter(find.byKey(const Key('pdf-zoom-in'))).dy,
      lessThan(tester.getCenter(find.byKey(const Key('pdf-zoom-out'))).dy),
    );
    await tester.tap(find.byKey(const Key('pdf-zoom-in')));
    await tester.tap(find.byKey(const Key('pdf-zoom-out')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a PDF\'s Two pages button, over the zoom buttons, asks for '
      'two viewers, or for one again', (tester) async {
    final asked = <bool>[];
    Widget buttons({required bool two}) => MaterialApp(
      home: Scaffold(
        body: PdfZoomButtons(
          controller: PdfViewerController(),
          twoPages: two,
          onTwoPages: asked.add,
        ),
      ),
    );
    await tester.pumpWidget(buttons(two: false));
    final button = find.byKey(const Key('pdf-two-pages'));
    expect(
      tester.widget<IconButton>(button).tooltip,
      'Two pages: show this PDF again beside itself',
    );
    expect(
      tester.getCenter(button).dy,
      lessThan(tester.getCenter(find.byKey(const Key('pdf-zoom-in'))).dy),
    );
    await tester.tap(button);
    await tester.pumpWidget(buttons(two: true));
    expect(tester.widget<IconButton>(button).tooltip, 'Two pages: back to one');
    await tester.tap(button);
    expect(asked, [true, false]);
    // The second viewer opens on the next page; on the last, the same.
    expect(PdfPage.pageBeside(1, 5), 2);
    expect(PdfPage.pageBeside(5, 5), 5);
    expect(PdfPage.pageBeside(null, 3), 2);
    expect(PdfPage.pageBeside(1, 1), 1);
  });

  testWidgets('Two pages shows the PDF again beside itself, each viewer '
      'with its zoom buttons, a handle between them; off, one viewer, the '
      'first where it was', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewers = <(PdfViewerController, int)>[];
    PdfPage.viewerBuilder = (source, controller, page) {
      if (!viewers.any((v) => v.$1 == controller)) {
        viewers.add((controller, page));
      }
      return _Viewer(key: ValueKey(controller));
    };
    addTearDown(() => PdfPage.viewerBuilder = null);
    final library = Library(PlatformEventStore(), null, (_) async => null);
    late CaptureEvent event;
    const page = EventPage(id: 'p1', kind: PageKind.pdf, extension: 'pdf');
    await tester.runAsync(() async {
      await library.load();
      event = await library.create(const []);
      await library.putPageStream(
        event.id,
        page,
        Stream.value(Uint8List.fromList([1, 2, 3])),
      );
      event = await library.update(event.copyWith(pages: [page]));
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PdfPage(library: library, event: event, page: page),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    // One viewer, as wide as the view, Two pages over its zoom buttons.
    final first = find.byKey(const Key('pdf-first'));
    final two = find.byKey(const Key('pdf-two-pages'));
    expect(find.byType(_Viewer), findsOneWidget);
    expect(tester.getSize(first).width, 800);
    expect(find.byKey(const Key('pdf-split')), findsNothing);
    final state = tester.state(find.byType(_Viewer));

    // On: the same document again in a second viewer, half the width
    // each but for the handle; each has its zoom buttons, and Two pages
    // is the second's, at the view's end.
    await tester.tap(two);
    await tester.pump();
    final beside = find.byKey(const Key('pdf-beside'));
    final handle = find.byKey(const Key('pdf-split'));
    expect(find.byType(_Viewer), findsNWidgets(2));
    expect(viewers, hasLength(2));
    expect(tester.getSize(first).width, 394);
    expect(tester.getSize(beside).width, 394);
    expect(find.byKey(const Key('pdf-zoom-in')), findsNWidgets(2));
    expect(two, findsOneWidget);
    expect(tester.getCenter(two).dx, greaterThan(tester.getCenter(handle).dx));
    expect(tester.widget<IconButton>(two).tooltip, 'Two pages: back to one');
    // The first viewer is the one that was there.
    expect(tester.state(find.byType(_Viewer).first), same(state));

    // The handle shares the width: dragged right, the first is wider,
    // the second never under 120 px; a double tap, half each again.
    await tester.drag(handle, const Offset(100, 0));
    await tester.pump();
    // (A drag loses its first pixels to the touch slop.)
    expect(tester.getSize(first).width, inInclusiveRange(470, 494));
    await tester.drag(handle, const Offset(600, 0));
    await tester.pump();
    expect(tester.getSize(beside).width, 120);
    await tester.tap(handle);
    await tester.pump(kDoubleTapMinTime);
    await tester.tap(handle);
    await tester.pumpAndSettle();
    expect(tester.getSize(first).width, 394);

    // Off: one viewer again, the first, as wide as the view.
    await tester.tap(two);
    await tester.pump();
    expect(find.byType(_Viewer), findsOneWidget);
    expect(tester.getSize(first).width, 800);
    expect(tester.state(find.byType(_Viewer)), same(state));
    expect(
      tester.widget<IconButton>(two).tooltip,
      'Two pages: show this PDF again beside itself',
    );
    // On again: a viewer of its own again.
    await tester.tap(two);
    await tester.pump();
    expect(viewers, hasLength(3));
  });

  Future<void> tapOpen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LinkPage(page: _event.pages[3])),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('Open opens a link outside the app: a new tab, or the browser', (
    tester,
  ) async {
    final launcher = FakeLauncher();
    UrlLauncherPlatform.instance = launcher;
    await tapOpen(tester);
    final (url, options) = launcher.launched.single;
    expect(url, 'https://example.com/lesson');
    expect(options.mode, PreferredLaunchMode.externalApplication);
    expect(options.webOnlyWindowName, '_blank');
    expect(find.textContaining('Couldn\'t open'), findsNothing);
  });

  testWidgets('a link that can\'t open says so', (tester) async {
    UrlLauncherPlatform.instance = FakeLauncher(opens: false);
    await tapOpen(tester);
    expect(find.textContaining('Couldn\'t open'), findsOneWidget);
  });
}

/// In a PDF viewer's place: PDFium isn't there under test.
class _Viewer extends StatefulWidget {
  const _Viewer({super.key});

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.white);
}
