import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:tabcam_app/cloud/share_api.dart';
import 'package:tabcam_app/dictionary/cifraclub_search.dart';
import 'package:tabcam_app/dictionary/dictionary_sidebar.dart';
import 'package:tabcam_app/dictionary/library_search.dart';
import 'package:tabcam_app/dictionary/public_search.dart';
import 'package:tabcam_app/export/incoming_links.dart';
import 'package:tabcam_app/library/capture_event.dart';
import 'package:tabcam_app/library/event_store_memory.dart';
import 'package:tabcam_app/library/library.dart';
import 'package:tabcam_app/main.dart';
import 'package:tabcam_app/l10n/app_localizations.dart';
import 'package:tabcam_app/screens/event_screen.dart';
import 'package:tabcam_app/screens/page_image.dart';
import 'package:tabcam_app/screens/place.dart';
import 'package:tabcam_app/screens/sidebar_widths.dart';

/// A capture of a made-up riff, made on [day] of a made-up month.
CaptureEvent _capture(
  String id,
  String title, {
  String artist = '',
  String? tabText,
  String? sharedBy,
  int day = 1,
}) => CaptureEvent(
  id: id,
  title: title,
  artist: artist,
  created: DateTime(2026, 11, day),
  tabText: tabText,
  sharedBy: sharedBy,
);

/// Home, to the dictionary: its [library], and what it was asked to open.
class _Opener implements CaptureOpener {
  _Opener(this.library);

  @override
  final Library library;
  final opened = <String>[];

  @override
  void openCapture(CaptureEvent event) => opened.add(event.id);
}

void main() {
  group('findCaptures', () {
    List<String> ids(Iterable<CaptureEvent> found) => [
      for (final e in found) e.id,
    ];

    test('finds what Home\'s search finds: every word, anywhere, whatever '
        'the case and accents', () {
      final events = [
        _capture('a', 'Canción del río', artist: 'The Made-Ups'),
        _capture('b', 'Slow blues lick'),
        _capture('c', 'Warm-up', tabText: 'Blues in E\ne|--3--5--|'),
      ];
      expect(ids(findCaptures(events, 'cancion RIO')), ['a']);
      expect(ids(findCaptures(events, 'made-ups')), ['a']);
      expect(ids(findCaptures(events, 'blues')), ['b', 'c']);
      expect(findCaptures(events, 'tango'), isEmpty);
    });

    test('nothing for less than two letters or digits', () {
      final events = [_capture('a', 'Riff in E')];
      expect(findCaptures(events, ''), isEmpty);
      expect(findCaptures(events, 'e'), isEmpty);
      expect(findCaptures(events, ' r! '), isEmpty);
      expect(ids(findCaptures(events, 'ri')), ['a']);
    });

    test('by title or artist first, then by the rest; the user\'s own '
        'before those shared with them; each as the library has them', () {
      final events = [
        _capture('text', 'Warm-up', tabText: 'a waltz in three'),
        _capture('shared', 'Waltz for two', sharedBy: 'ana@example.com'),
        _capture('sharedtext', 'Study', sharedBy: 'waltz@example.com'),
        _capture('own', 'Made-up waltz'),
        _capture('artist', 'Riff', artist: 'The Waltzers'),
      ];
      expect(ids(findCaptures(events, 'waltz')), [
        'own',
        'artist',
        'shared',
        'text',
        'sharedtext',
      ]);
      // A word in the title and another in the text: found, but not by
      // its name.
      expect(ids(findCaptures(events, 'waltz three')), ['text']);
    });

    test('five at most, and never the capture open', () {
      final events = [
        for (var i = 0; i < 8; i++) _capture('r$i', 'Made-up riff $i'),
      ];
      expect(ids(findCaptures(events, 'riff')), ['r0', 'r1', 'r2', 'r3', 'r4']);
      expect(ids(findCaptures(events, 'riff', except: 'r1')), [
        'r0',
        'r2',
        'r3',
        'r4',
        'r5',
      ]);
      expect(ids(findCaptures(events, 'riff', count: 2)), ['r0', 'r1']);
    });
  });

  group('in the sidebar', () {
    final dictionary = DictionaryState.instance;
    late CifraClubSearch cifraClub;
    late PublicSearch tabsCam;

    /// What tabs.cam's search answers: public captures, by ID and title.
    late Map<String, String> public;
    late List<Uri> askedPublic;

    setUp(() {
      dictionary.clear();
      SidebarWidths.instance.clear();
      IncomingLinks.instance.take();
      cifraClub = CifraClubSearch.instance;
      // Cifra Club finds nothing.
      CifraClubSearch.instance = CifraClubSearch(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'response': {'numFound': 0, 'docs': <Object>[]},
            }),
            200,
          ),
        ),
      );
      tabsCam = PublicSearch.instance;
      public = {};
      askedPublic = [];
      PublicSearch.instance = PublicSearch(
        api: ShareApi(
          baseUrl: Uri.parse('https://share.example'),
          client: MockClient((request) async {
            askedPublic.add(request.url);
            return http.Response(
              jsonEncode({
                'captures': [
                  for (final MapEntry(:key, :value) in public.entries)
                    {
                      'captureId': key,
                      'key': 'Ab3dEf9hJk2L',
                      'title': value,
                      'artist': 'Someone else',
                    },
                ],
              }),
              200,
            );
          }),
        ),
      );
    });

    tearDown(() {
      CifraClubSearch.instance = cifraClub;
      PublicSearch.instance = tabsCam;
      dictionary.clear();
      SidebarWidths.instance.clear();
      IncomingLinks.instance.take();
    });

    /// Home, with the user's captures of made-up riffs: [titles], oldest
    /// first, and [shared] ones (shared with them by a friend). Returns
    /// the library.
    Future<Library> home(
      WidgetTester tester, {
      List<String> titles = const ['Riff in E', 'Slow blues lick'],
      List<String> shared = const [],
      Size size = const Size(1200, 800),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final library = Library(PlatformEventStore());
      await library.load();
      for (final title in titles) {
        final event = await library.create(const []);
        await library.update(event.copyWith(title: title));
      }
      for (final title in shared) {
        final event = await library.create(const []);
        await library.update(
          event.copyWith(
            title: title,
            sharedBy: 'friend@example.com',
            readOnly: true,
          ),
        );
      }
      await tester.pumpWidget(TabCamApp(library: library));
      await tester.pumpAndSettle();
      return library;
    }

    String idOf(Library library, String title) =>
        library.events.singleWhere((e) => e.title == title).id;

    final button = find.byKey(const Key('dictionary'));
    final query = find.byKey(const Key('dictionary-query'));
    final mine = find.byKey(const Key('dictionary-mine'));
    final publicFound = find.byKey(const Key('dictionary-public'));
    final youTube = find.byKey(const Key('dictionary-youtube'));
    final cifra = find.byKey(const Key('dictionary-cifraclub'));
    Finder found(String id) => find.byKey(Key('dictionary-mine-$id'));
    Finder inSidebar(String text) =>
        find.descendant(of: mine, matching: find.text(text));

    /// The searches' wait, and their answers.
    Future<void> searched(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }

    testWidgets('the user\'s captures that match show first, as it\'s typed, '
        'over YouTube\'s and Cifra Club\'s; a tap opens the capture', (
      tester,
    ) async {
      final library = await home(
        tester,
        titles: ['Riff in E', 'Slow blues lick', 'Made-up blues in A'],
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(mine, findsNothing);

      // At once: they're on the device, nothing is asked.
      await tester.enterText(query, 'blues');
      await tester.pump();
      expect(mine, findsOneWidget);
      expect(inSidebar('My captures'), findsOneWidget);
      expect(askedPublic, isEmpty);
      // The newest first; not the one that doesn't match.
      final lick = found(idOf(library, 'Slow blues lick'));
      final inA = found(idOf(library, 'Made-up blues in A'));
      expect(lick, findsOneWidget);
      expect(inA, findsOneWidget);
      expect(found(idOf(library, 'Riff in E')), findsNothing);
      expect(tester.getTopLeft(inA).dy, lessThan(tester.getTopLeft(lick).dy));
      // Over YouTube's sentence and Cifra Club's tabs.
      expect(
        tester.getTopLeft(youTube).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(mine).dy),
      );
      expect(
        tester.getTopLeft(cifra).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(youTube).dy),
      );
      await searched(tester);
      expect(askedPublic, hasLength(1));
      expect(mine, findsOneWidget);

      // A chord or a scale isn't searched; nor is a letter alone.
      await tester.enterText(query, 'E blues');
      await tester.pump();
      expect(mine, findsNothing);
      await tester.enterText(query, 'q');
      await tester.pump();
      expect(mine, findsNothing);
      // Nothing of the user's matches: no heading.
      await tester.enterText(query, 'made-up waltz');
      await tester.pump();
      expect(mine, findsNothing);
      expect(youTube, findsOneWidget);

      // A tap opens the capture, the dictionary still beside it.
      await tester.enterText(query, 'slow lick');
      await tester.pump();
      await tester.tap(lick);
      await tester.pumpAndSettle();
      final screen = tester.widget<EventScreen>(find.byType(EventScreen));
      expect(screen.eventId, idOf(library, 'Slow blues lick'));
      expect(find.byKey(const Key('dictionary-sidebar')), findsOneWidget);
    });

    testWidgets('a capture found is found again as the library changes; '
        'one shared with the user says who shared it, after the user\'s '
        'own', (tester) async {
      final library = await home(
        tester,
        titles: ['Riff in E'],
        shared: ['Borrowed riff'],
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(query, 'riff');
      await tester.pump();
      final own = found(idOf(library, 'Riff in E'));
      final borrowed = found(idOf(library, 'Borrowed riff'));
      expect(
        tester.getTopLeft(own).dy,
        lessThan(tester.getTopLeft(borrowed).dy),
      );
      expect(inSidebar('shared by friend@example.com'), findsOneWidget);
      expect(
        find.descendant(
          of: borrowed,
          matching: find.byIcon(Icons.people_outline),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: own,
          matching: find.byIcon(Icons.description_outlined),
        ),
        findsOneWidget,
      );

      // Renamed meanwhile (here, or by cloud sync): no longer found.
      await tester.runAsync(
        () => library.update(
          library.byId(idOf(library, 'Riff in E'))!.copyWith(title: 'Lick'),
        ),
      );
      await tester.pump();
      expect(found(idOf(library, 'Lick')), findsNothing);
      expect(borrowed, findsOneWidget);
      // And one made meanwhile is.
      late CaptureEvent made;
      await tester.runAsync(() async {
        made = await library.create(const [], title: 'Another riff');
      });
      await tester.pump();
      expect(found(made.id), findsOneWidget);
    });

    testWidgets('on a capture, the one open isn\'t offered, the others are', (
      tester,
    ) async {
      final library = await home(
        tester,
        titles: ['Made-up blues in A', 'Slow blues lick'],
      );
      final open = idOf(library, 'Slow blues lick');
      final other = idOf(library, 'Made-up blues in A');
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(query, 'blues');
      await tester.pump();
      expect(found(open), findsOneWidget);
      await tester.tap(found(open));
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen), findsOneWidget);
      // The same search, beside the capture: without it.
      expect(found(open), findsNothing);
      expect(found(other), findsOneWidget);
      // The other opens over it; back, the first is the one open again.
      await tester.tap(found(other));
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen, skipOffstage: false), findsNWidgets(2));
      expect(
        tester.widget<EventScreen>(find.byType(EventScreen)).eventId,
        other,
      );
      expect(PlaceMemory.of(library).place.eventId, other);
      expect(found(open), findsOneWidget);
      expect(found(other), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.widget<EventScreen>(find.byType(EventScreen)).eventId,
        open,
      );
      // And the place a reload returns to.
      expect(PlaceMemory.of(library).place.eventId, open);
      expect(found(open), findsNothing);
      expect(found(other), findsOneWidget);
      // Back to Home: no capture is open.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen), findsNothing);
      expect(PlaceMemory.of(library).place.eventId, isNull);
      expect(found(open), findsOneWidget);
    });

    testWidgets('tabs.cam\'s public captures come under the user\'s, over '
        'YouTube\'s; one in the user\'s library isn\'t listed twice', (
      tester,
    ) async {
      final library = await home(tester, titles: ['Made-up riff']);
      final own = idOf(library, 'Made-up riff');
      public = {
        // The user's own, made public: among theirs alone.
        own: 'Made-up riff',
        'riff1': 'Riff of someone\'s',
        for (var i = 2; i < 8; i++) 'riff$i': 'Riff $i',
      };
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(query, 'riff');
      await tester.pump();
      expect(found(own), findsOneWidget);
      expect(publicFound, findsNothing);
      await searched(tester);
      expect(askedPublic.single.queryParameters['q'], 'riff');
      expect(publicFound, findsOneWidget);
      expect(
        tester.getTopLeft(publicFound).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(mine).dy),
      );
      expect(
        tester.getTopLeft(youTube).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(publicFound).dy),
      );
      // Five of the others', the user's own not among them.
      expect(find.byKey(Key('dictionary-public-$own')), findsNothing);
      for (var i = 1; i <= 5; i++) {
        expect(find.byKey(Key('dictionary-public-riff$i')), findsOneWidget);
      }
      expect(find.byKey(const Key('dictionary-public-riff6')), findsNothing);
      expect(
        find.descendant(of: publicFound, matching: find.text('Made-up riff')),
        findsNothing,
      );
    });

    testWidgets('a capture found shows its first image, unless its images '
        'are hidden; without Home, none of the user\'s is found', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final library = Library(PlatformEventStore(), null, (_) async => null);
      late String shown;
      late String hidden;
      await tester.runAsync(() async {
        await library.load();
        final picture = img.encodeJpg(img.Image(width: 8, height: 4));
        final a = await library.create([picture], title: 'Made-up riff');
        shown = a.id;
        final b = await library.create([picture], title: 'Hidden riff');
        await library.update(b.copyWith(hideImages: true));
        hidden = b.id;
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            appBar: AppBar(actions: const [DictionaryButton()]),
            body: const DictionaryBeside(child: SizedBox.expand()),
          ),
        ),
      );
      await tester.tap(button);
      await tester.pump();
      await tester.enterText(query, 'riff');
      await tester.pump();
      // No Home under it: nothing of the user's to find.
      expect(mine, findsNothing);

      final opener = _Opener(library);
      dictionary.attachOpener(opener);
      await tester.pump();
      await tester.pump();
      expect(found(shown), findsOneWidget);
      expect(
        find.descendant(of: found(shown), matching: find.byType(PageImage)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: found(hidden), matching: find.byType(PageImage)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: found(hidden),
          matching: find.byIcon(Icons.description_outlined),
        ),
        findsOneWidget,
      );
      await tester.tap(found(hidden));
      await tester.pump();
      expect(opener.opened, [hidden]);

      dictionary.detachOpener(opener);
      await tester.pump();
      await tester.pump();
      expect(mine, findsNothing);
    });

    testWidgets('fits a phone, and the panel under the screen', (tester) async {
      final library = await home(
        tester,
        titles: ['A made-up riff with quite a long title to cut at the edge'],
        shared: ['Borrowed riff'],
        size: const Size(360, 640),
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(query, 'riff');
      await tester.pump();
      expect(found(idOf(library, 'Borrowed riff')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('dictionary-rotate')));
      await tester.pumpAndSettle();
      expect(mine, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
