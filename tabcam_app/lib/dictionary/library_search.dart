/// The dictionary's search of the user's own library: the captures on the
/// device (theirs and those shared with them) that match what's typed,
/// which the sidebar shows first, over tabs.cam's public captures,
/// YouTube's videos and Cifra Club's tabs. On the device alone: nothing is
/// asked of anyone, so they show as it's typed.
library;

import '../library/capture_event.dart';
import '../library/search.dart';
import 'public_search.dart';

/// How many of the user's captures a search shows.
const libraryResults = 5;

/// The captures among [events] (the library's, newest first) that [query]
/// finds as Home's search does ([matchesSearch]: every word somewhere in
/// the title, artist, study, text tab, file names, links or who shared
/// it), [count] at most, the likeliest first: those with every word in
/// their title or artist, then the others; of each, the user's own before
/// those shared with them, newest first. Not [except] (the capture open:
/// it's there already), and none for less than two letters or digits
/// ([PublicSearch.searches]).
List<CaptureEvent> findCaptures(
  Iterable<CaptureEvent> events,
  String query, {
  String? except,
  int count = libraryResults,
}) {
  if (!PublicSearch.searches(query)) return const [];
  final words = fold(query)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  // By title or artist, then by the rest; each, own then shared.
  final found = List.generate(4, (_) => <CaptureEvent>[]);
  for (final event in events) {
    if (event.id == except || !matchesSearch(event, query)) continue;
    final named = fold('${event.title}\n${event.artist}');
    final byName = words.every(named.contains);
    found[(byName ? 0 : 2) + (event.isShared ? 1 : 0)].add(event);
  }
  return found.expand((e) => e).take(count).toList();
}
