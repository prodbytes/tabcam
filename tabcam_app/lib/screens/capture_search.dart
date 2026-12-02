import 'package:flutter/material.dart';

import '../dictionary/dictionary_sidebar.dart';
import '../l10n/language.dart';

/// The Capture tab's **Search**: the dictionary's search on a screen of its
/// own ([DictionarySidebar], the same field and results, with the same
/// search as the dictionary's sidebar), where a YouTube video's or a Cifra
/// Club song's + starts a new capture with it: the screen closes and
/// [onLink] makes the capture, as the Capture tab's Link does.
class CaptureSearchScreen extends StatefulWidget {
  const CaptureSearchScreen({super.key, required this.onLink});

  /// Makes a new capture of [url], named [title].
  final void Function(Uri url, String? title) onLink;

  @override
  State<CaptureSearchScreen> createState() => _CaptureSearchScreenState();
}

class _CaptureSearchScreenState extends State<CaptureSearchScreen>
    implements LinkAdder {
  /// A + pressed: the screen is closing, and a second + does nothing.
  bool _done = false;

  @override
  void initState() {
    super.initState();
    DictionaryState.instance.attachLinker(this);
  }

  @override
  void dispose() {
    DictionaryState.instance.detachLinker(this);
    super.dispose();
  }

  @override
  Future<void> addLink(Uri url, {String? title}) async {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pop();
    widget.onLink(url, title);
  }

  @override
  String addTooltip(AppLocalizations l10n) => l10n.dictionaryNewCapture;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.homeAddSearch)),
    body: DictionarySidebar(
      key: const Key('capture-search'),
      header: false,
      onClose: () => Navigator.of(context).maybePop(),
    ),
  );
}
