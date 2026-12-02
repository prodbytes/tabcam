import '../l10n/app_localizations.dart';
import 'capture_event.dart';

/// Whether [page] is one of Cam's takes: marked so when Cam saved it
/// ([EventPage.take]; renamed, it still is), or, saved before takes were
/// marked, a video named as Cam names them, in any of the app's languages
/// ("Take 2", "Toma 2").
bool isTake(EventPage page) =>
    page.take || (page.isVideo && _takeNames.hasMatch(page.title ?? ''));

/// The names Cam gives its takes ([AppLocalizations.camTake]), in all the
/// app's languages: by the time ("Take 14:32", "Take 14:32:07"), and as
/// they were named before, by number ("Take 3").
final _takeNames = () {
  const n = '7654321';
  final names = {
    for (final locale in AppLocalizations.supportedLocales)
      lookupAppLocalizations(locale)
          .camTake(n)
          .split(n)
          .map(RegExp.escape)
          .join(r'(?:\d+|\d{1,2}:\d{2}(?::\d{2})?)'),
  };
  return RegExp('^(?:${names.join('|')})\$');
}();
