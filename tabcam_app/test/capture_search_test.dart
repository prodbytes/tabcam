import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tabcam_app/dictionary/cifraclub_search.dart';
import 'package:tabcam_app/dictionary/dictionary_sidebar.dart';
import 'package:tabcam_app/dictionary/youtube_search.dart';
import 'package:tabcam_app/library/event_store_memory.dart';
import 'package:tabcam_app/library/library.dart';
import 'package:tabcam_app/main.dart';

void main() {
  late YouTubeSearch youTube;
  late CifraClubSearch cifraClub;

  setUp(() {
    DictionaryState.instance.clear();
    youTube = YouTubeSearch.instance;
    cifraClub = CifraClubSearch.instance;
    // YouTube answers two made-up videos for what's searched; Cifra Club
    // nothing.
    YouTubeSearch.instance = YouTubeSearch(
      apiKey: 'test-key',
      client: MockClient((request) async {
        final q = request.url.queryParameters['q']!;
        return http.Response(
          jsonEncode({
            'items': [
              for (final i in [1, 2])
                {
                  'id': {'videoId': 'vid$i'},
                  'snippet': {'title': '$q, part $i', 'channelTitle': 'Ch'},
                },
            ],
          }),
          200,
        );
      }),
    );
    CifraClubSearch.instance = CifraClubSearch(
      client: MockClient(
        (_) async => http.Response(
          '(${jsonEncode({
            'response': {'numFound': 0, 'docs': []},
          })})',
          200,
        ),
      ),
    );
  });
  tearDown(() {
    YouTubeSearch.instance = youTube;
    CifraClubSearch.instance = cifraClub;
    DictionaryState.instance.clear();
  });

  testWidgets('Capture starts with a search: Search first in Add; a '
      'result\'s + is a new capture with its link, shown on Home', (
    tester,
  ) async {
    final library = Library(PlatformEventStore());
    await tester.runAsync(library.load);
    await tester.pumpWidget(TabCamApp(library: library));
    await tester.tap(find.text('Capture'));
    await tester.pumpAndSettle();

    // Search, first among Add's cards, above Document.
    final search = find.byKey(const Key('add-search'));
    expect(find.text('Search'), findsOneWidget);
    expect(
      tester.getTopLeft(search).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('add-document'))).dy),
    );
    await tester.tap(search);
    await tester.pumpAndSettle();

    // The dictionary's search, on its own screen, without its title row.
    expect(find.byKey(const Key('capture-search')), findsOneWidget);
    expect(find.text('Dictionary'), findsNothing);
    final query = find.byKey(const Key('dictionary-query'));
    await tester.enterText(query, 'made-up riff');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump();
    expect(find.text('made-up riff, part 1'), findsOneWidget);

    // Its + starts a new capture, named by the video.
    final add = find.byKey(const Key('dictionary-video-add-vid1'));
    expect(add, findsOneWidget);
    expect(find.byTooltip('New capture with this'), findsWidgets);
    await tester.runAsync(() async {
      await tester.tap(add);
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    final event = library.events.single;
    expect(event.title, 'made-up riff, part 1');
    final link = event.pages.single;
    expect(link.isLink, isTrue);
    expect(link.url, Uri.parse('https://www.youtube.com/watch?v=vid1'));
    // The search closed, back on Home, with the message.
    expect(find.byKey(const Key('capture-search')), findsNothing);
    expect(find.text('Saved "made-up riff, part 1" (1 link)'), findsOneWidget);
    // Nothing takes the + any more.
    expect(DictionaryState.instance.linker, isNull);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
  });
}
