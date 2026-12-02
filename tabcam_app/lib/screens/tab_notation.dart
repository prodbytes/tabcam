import 'package:flutter/material.dart';

import '../l10n/language.dart';
import 'mono_font.dart';

/// A quick sheet of tab notation, at the bottom of the Text view's
/// play-along sidebar: how a hammer-on, a pull-off, a slur, a slide, a bend
/// and its release (b and r, or the pitch in parentheses: parentheses are
/// bends), vibrato and an x (a ghost note or palm mute) are written, each
/// as it looks in the tab (in the tab's font) beside the technique's name;
/// then, under a small "Tip", how the text's headings are written: `#` a
/// title or heading 1, `##` a heading 2 (a `#` line is also where Columns
/// starts its second column).
/// Folded at first: only its heading, "Tab notation" with an up arrow, at
/// the sidebar's bottom; tapped, the sheet opens under it (a down arrow
/// folds it again). Not kept: each Text view opens it folded. For the
/// sidebar's dark background.
class NotationSheet extends StatefulWidget {
  const NotationSheet({super.key});

  @override
  State<NotationSheet> createState() => _NotationSheetState();
}

class _NotationSheetState extends State<NotationSheet> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      ('5h7', l10n.textViewNotationHammerOn),
      ('7p5', l10n.textViewNotationPullOff),
      ('5_7', l10n.textViewNotationSlur),
      ('5/7 7\\5', l10n.textViewNotationSlide),
      ('7b9 r7', l10n.textViewNotationBend),
      ('7(9)', l10n.textViewNotationBendParens),
      ('7~', l10n.textViewNotationVibrato),
      ('x', l10n.textViewNotationMuted),
    ];
    final tips = [
      ('#', l10n.textViewNotationHeading1),
      ('##', l10n.textViewNotationHeading2),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The heading, the whole width: tapped, the sheet opens (or folds).
        Tooltip(
          message: _open
              ? l10n.textViewNotationHide
              : l10n.textViewNotationShow,
          child: Semantics(
            expanded: _open,
            child: InkWell(
              key: const Key('text-notation-toggle'),
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.textViewNotation,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Icon(
                      _open
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_up,
                      size: 18,
                      color: Colors.white54,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_open) _sheet(rows, tips, l10n.textViewNotationTip),
      ],
    );
  }

  /// The techniques, each [rows]' symbol beside its name, then [tips]
  /// the same way under the small [tip] heading.
  Widget _sheet(
    List<(String, String)> rows,
    List<(String, String)> tips,
    String tip,
  ) => Padding(
    key: const Key('text-notation'),
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (symbol, meaning) in rows) _row(symbol, meaning),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            tip,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ),
        for (final (symbol, meaning) in tips) _row(symbol, meaning),
      ],
    ),
  );

  /// One row: [symbol] in the tab's font beside [meaning].
  Widget _row(String symbol, String meaning) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        SizedBox(
          width: 64,
          child: Text(
            symbol,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: monoFont,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            meaning,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ),
      ],
    ),
  );
}
