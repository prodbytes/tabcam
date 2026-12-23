import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../library/library.dart';
import '../library/capture_event.dart';
import '../l10n/language.dart';
import 'split_handle.dart';

/// A PDF's page: the document itself, its pages scrolling down, zoomable
/// (pinched, or with its **Zoom in** and **Zoom out** buttons,
/// [PdfZoomButtons]). It's read from the page's file (from memory on the
/// web).
///
/// **Two pages** (over the zoom buttons) shows the same document again
/// in a viewer beside the first, so two of its pages can be read at
/// once: each viewer scrolls and zooms by itself, with zoom buttons of
/// its own, and the second opens on the page after the one the first
/// shows. Between them a handle shares the width ([SplitHandle]; a
/// double tap puts it back in half). Not kept: a PDF opens in one
/// viewer.
class PdfPage extends StatefulWidget {
  const PdfPage({
    super.key,
    required this.library,
    required this.event,
    required this.page,
  });

  final Library library;
  final CaptureEvent event;
  final EventPage page;

  /// The least a viewer is narrowed to by the handle between the two.
  static const leastWidth = 120.0;

  /// The page a second viewer opens on, beside one showing page [showing]
  /// (null: not known) of [count]: the one after it, or the last page
  /// again.
  static int pageBeside(int? showing, int count) =>
      min((showing ?? 1) + 1, max(1, count));

  /// Tests put their own viewer in ([source] is the file's path, or its
  /// bytes), in place of [PdfViewer], which needs PDFium.
  @visibleForTesting
  static Widget Function(
    Object source,
    PdfViewerController controller,
    int initialPage,
  )?
  viewerBuilder;

  @override
  State<PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  final _controller = PdfViewerController();

  /// The viewer beside the first, while Two pages is on: its controller
  /// (a new one each time it's shown) and the page it opens on.
  PdfViewerController? _beside;
  var _besidePage = 1;

  /// The first viewer's share of the width while there are two.
  var _share = 0.5;

  /// The device's copy of the file, or its bytes where there's none.
  late final Future<Object> _source = () async {
    final PdfPage(:library, :event, :page) = widget;
    return await library.path(event, page) ??
        await library.original(event, page);
  }();

  /// Two pages on or off: on, the second viewer opens on the page after
  /// the one the first shows (the last page's, on the same one).
  void _setTwo(bool on) {
    if (on == (_beside != null)) return;
    setState(() {
      if (!on) {
        _beside = null;
        return;
      }
      final first = _controller;
      _besidePage = first.isReady
          ? PdfPage.pageBeside(first.pageNumber, first.pageCount)
          : 1;
      _beside = PdfViewerController();
    });
  }

  /// A viewer made narrower or wider (Two pages on or off, its handle
  /// dragged, the window, a sidebar beside it) keeps showing as much of
  /// the page's width as it did, from the same top left: its zoom follows
  /// its width, so a page that fitted still fits. One zoomed out as far
  /// as it goes is left to the viewer, which keeps it so.
  static void _followWidth(Size size, Size? old, PdfViewerController viewer) {
    if (old == null || old.width <= 0 || size.width == old.width) return;
    if (!viewer.isReady) return;
    final zoom = viewer.currentZoom;
    if (zoom <= viewer.minScale) return;
    final next = (zoom * size.width / old.width)
        .clamp(viewer.minScale, max(viewer.minScale, viewer.maxScale))
        .toDouble();
    final at = viewer.visibleRect.topLeft;
    viewer.value = Matrix4.identity()
      ..translateByDouble(-at.dx * next, -at.dy * next, 0, 1)
      ..scaleByDouble(next, next, next, 1);
  }

  Widget _viewer(Object source, PdfViewerController controller, int page) {
    if (PdfPage.viewerBuilder case final builder?) {
      return builder(source, controller, page);
    }
    const params = PdfViewerParams(onViewSizeChanged: _followWidth);
    return switch (source) {
      final String path => PdfViewer.file(
        path,
        controller: controller,
        params: params,
        initialPageNumber: page,
      ),
      _ => PdfViewer.data(
        source as Uint8List,
        sourceName: widget.page.fileName,
        controller: controller,
        params: params,
        initialPageNumber: page,
      ),
    };
  }

  /// A viewer with its zoom buttons over its bottom right; the one at the
  /// view's end ([last]) has Two pages over them.
  Widget _pane(
    Object source,
    PdfViewerController controller,
    int page, {
    required bool last,
  }) => Stack(
    children: [
      Positioned.fill(child: _viewer(source, controller, page)),
      Positioned(
        right: 8,
        bottom: 8,
        child: PdfZoomButtons(
          controller: controller,
          twoPages: _beside != null,
          onTwoPages: last ? _setTwo : null,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _source,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56),
                const SizedBox(height: 8),
                Text(context.l10n.textViewCantShowPdf),
              ],
            ),
          );
        }
        final source = snapshot.data;
        if (source == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return LayoutBuilder(
          builder: (context, box) {
            final beside = _beside;
            final width = box.maxWidth;
            // Two: what the handle leaves, shared as it was dragged, each
            // at least [PdfPage.leastWidth] where there's room for both.
            final room = max(0.0, width - SplitHandle.thickness);
            final least = min(PdfPage.leastWidth, room / 2);
            final first = beside == null
                ? width
                : (room * _share).clamp(least, room - least).toDouble();
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The same place and key with one viewer or two: turning
                // Two pages on or off leaves the first where it's read.
                SizedBox(
                  key: const Key('pdf-first'),
                  width: first,
                  child: _pane(source, _controller, 1, last: beside == null),
                ),
                if (beside != null) ...[
                  SplitHandle(
                    key: const Key('pdf-split'),
                    axis: Axis.horizontal,
                    onDrag: (delta) => setState(
                      () => _share = room <= 0
                          ? 0.5
                          : ((first + delta).clamp(least, room - least) / room),
                    ),
                    onReset: () => setState(() => _share = 0.5),
                  ),
                  Expanded(
                    key: const Key('pdf-beside'),
                    child: _pane(source, beside, _besidePage, last: true),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

/// **Zoom in** (+) and **Zoom out** (−), one over the other, over a PDF's
/// pages: each goes to the viewer's next zoom step, about the middle of
/// what shows. Nothing happens before the document is ready.
///
/// With [onTwoPages], **Two pages** over them (two columns, as the Text
/// view's Columns; a toggle, filled while [twoPages]): it asks for the
/// same document in a second viewer beside this one, or for one viewer
/// again ([PdfPage]).
class PdfZoomButtons extends StatelessWidget {
  const PdfZoomButtons({
    super.key,
    required this.controller,
    this.twoPages = false,
    this.onTwoPages,
  });

  final PdfViewerController controller;

  /// Whether the document shows in two viewers; [onTwoPages] asks for
  /// two, or for one (null: no Two pages button).
  final bool twoPages;
  final ValueChanged<bool>? onTwoPages;

  /// Two columns side by side, filled or outlined: Material's two
  /// stacked bars turned upright (its column icon has three).
  static Widget _columns({required bool filled}) => RotatedBox(
    quarterTurns: 1,
    child: Icon(filled ? Icons.view_agenda : Icons.view_agenda_outlined),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const compact = VisualDensity(horizontal: -2, vertical: -2);
    final onTwoPages = this.onTwoPages;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onTwoPages != null) ...[
          Semantics(
            toggled: twoPages,
            child: twoPages
                ? IconButton.filled(
                    key: const Key('pdf-two-pages'),
                    tooltip: l10n.pdfTwoPagesOn,
                    visualDensity: compact,
                    icon: _columns(filled: true),
                    onPressed: () => onTwoPages(false),
                  )
                : IconButton.filledTonal(
                    key: const Key('pdf-two-pages'),
                    tooltip: l10n.pdfTwoPagesTip,
                    visualDensity: compact,
                    icon: _columns(filled: false),
                    onPressed: () => onTwoPages(true),
                  ),
          ),
          const SizedBox(height: 4),
        ],
        IconButton.filledTonal(
          key: const Key('pdf-zoom-in'),
          tooltip: l10n.pdfZoomIn,
          visualDensity: compact,
          icon: const Icon(Icons.zoom_in),
          onPressed: () {
            if (controller.isReady) controller.zoomUp();
          },
        ),
        const SizedBox(height: 4),
        IconButton.filledTonal(
          key: const Key('pdf-zoom-out'),
          tooltip: l10n.pdfZoomOut,
          visualDensity: compact,
          icon: const Icon(Icons.zoom_out),
          onPressed: () {
            if (controller.isReady) controller.zoomDown();
          },
        ),
      ],
    );
  }
}
