import 'dart:math';

import '../capture/take_log.dart';
import '../processing/page_filter.dart';
import '../recognition/tab_doubts.dart';
import 'dictionary_pin.dart';
import 'json_extra.dart';
import 'page_edit.dart';
import 'phrase_times.dart';

export 'page_edit.dart';
export 'phrase_times.dart';

/// What a page is: a picture of the tab, a video (someone playing it, a
/// lesson), a recording, a PDF (the tab as a document), or a link (a lesson
/// online, a recording, the song's page).
enum PageKind { image, video, audio, pdf, link }

/// One page of an event: an image's, video's, recording's or PDF's file is
/// kept by the store as `<id>.<extension>`; a link has no file, only its
/// [url]. Keys a newer app wrote that this one doesn't know are kept in
/// [extra], and written back.
class EventPage {
  const EventPage({
    required this.id,
    this.filter = PageFilter.tab,
    this.kind = PageKind.image,
    this.extension = 'img',
    this.url,
    this.title,
    this.from,
    this.edit,
    this.take = false,
    this.kept = false,
    this.takeLog,
    this.source,
    this.render,
    this.extra = const {},
  });

  /// A link page to [url] (checked with [checkUrl]), with an optional
  /// [title].
  EventPage.link({
    required this.id,
    required Uri url,
    String? title,
    this.from,
    this.extra = const {},
  }) : filter = PageFilter.original,
       kind = PageKind.link,
       extension = 'url',
       url = checkUrl(url),
       title = (title?.trim().isEmpty ?? true) ? null : title!.trim(),
       edit = null,
       take = false,
       kept = false,
       takeLog = null,
       source = null,
       render = null;

  final String id;

  /// How an image page is shown; videos are always shown as they are.
  final PageFilter filter;
  final PageKind kind;

  /// The file's extension, lower case (`jpg`, `mp4`, ...). Scanned pages
  /// from before videos were added are `img`.
  final String extension;

  /// A link's address: http or https only.
  final Uri? url;

  /// The page's name, as the user gave it (any kind: a link, a file, a
  /// photo); null shows its kind and number, or a link's address.
  final String? title;

  /// For a page the owner published from someone's [Contribution]: the ID
  /// of the page it's a copy of there.
  final String? from;

  /// A video's edit (trim, sound), played as it says; its file stays as it
  /// is. Null: none.
  final PageEdit? edit;

  /// Whether it's one of Cam's takes, as Cam marks the takes it saves:
  /// kept when it's renamed, edited, copied or published (see `isTake` for
  /// takes saved before they were marked).
  final bool take;

  /// For a take: the user keeps it (the sidebar's Keep), so it's never
  /// among the older takes that go to Deleted as new ones are saved
  /// (`Library.pruneTakes`). Kept when it's renamed, edited or copied.
  final bool kept;

  /// For a take: what Cam noted while it recorded (the tab's turns, the
  /// lag), written once when it's saved ([TakeLog]); kept when it's
  /// renamed, edited, published or cloned (a clone's naming the copy's
  /// pages). Null for a take saved before takes had one, and for any
  /// other page.
  final TakeLog? takeLog;

  /// For a clone's page whose file is still the original's (copy on
  /// write): the capture and page whose file it shows, so its file is
  /// neither copied nor kept twice, on the device or in the cloud. Page
  /// files never change once written, so the original's stays as it was;
  /// it's copied into the clone only when it has to be (the original's
  /// goes, or the clone gets a link of its own), and a change that makes a
  /// new file (Rotate, an edited video) makes it the clone's own. Null: the
  /// page's file is its own (or it's a link).
  final FileOrigin? source;

  /// For a video: the copy kept of the last video the editor's Download
  /// made of it ([PageRender]), a file of the event's own beside the
  /// page's, which plays in its place while the edit is still the one it
  /// was made from. Null: none.
  final PageRender? render;

  /// The keys of its JSON this version doesn't know (a newer app's, see
  /// `unknownKeys`), kept wherever the page is rebuilt (renamed, edited,
  /// copied, published, replaced) and written back as they came, after
  /// the known ones, which win.
  final Map<String, Object?> extra;

  /// The keys [toJson] writes, and [EventPage.fromJson] reads (and
  /// checks): never taken from [extra], even when this page has none.
  static const Set<String> knownKeys = {
    'id',
    'filter',
    'kind',
    'extension',
    'url',
    'title',
    'from',
    'edit',
    'take',
    'kept',
    'takeLog',
    'source',
    'render',
  };

  bool get isVideo => kind == PageKind.video;
  bool get isImage => kind == PageKind.image;
  bool get isAudio => kind == PageKind.audio;
  bool get isPdf => kind == PageKind.pdf;
  bool get isLink => kind == PageKind.link;

  /// Whether it has a file (all but links).
  bool get hasFile => !isLink;

  /// Whether its file is kept with its own event (not a link, nor a
  /// clone's page still showing the original's file, [source]): what
  /// cloud sync sends and brings, and deleting it deletes.
  bool get hasOwnFile => hasFile && source == null;

  /// The MIME type of its file, by its extension.
  String get mimeType => switch (extension) {
    'img' || 'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'webp' => 'image/webp',
    'heic' || 'heif' => 'image/heic',
    'gif' => 'image/gif',
    'mp4' || 'm4v' => 'video/mp4',
    'mov' => 'video/quicktime',
    'webm' => 'video/webm',
    '3gp' => 'video/3gpp',
    'mp3' => 'audio/mpeg',
    'm4a' => 'audio/mp4',
    'aac' => 'audio/aac',
    'wav' => 'audio/wav',
    'ogg' || 'oga' => 'audio/ogg',
    'opus' => 'audio/opus',
    'flac' => 'audio/flac',
    'pdf' => 'application/pdf',
    _ => 'application/octet-stream',
  };

  /// The page's file name in its event's folder.
  String get fileName => '$id.$extension';

  /// The files kept for it, each named as a page's ([fileName]): its own,
  /// then its [render]'s.
  Iterable<EventPage> get files sync* {
    yield this;
    if (render case final render?) yield render.file;
  }

  EventPage copyWith({
    PageFilter? filter,
    String? Function()? title,
    PageEdit? Function()? edit,
    TakeLog? takeLog,
    bool? kept,
    FileOrigin? Function()? source,
    PageRender? Function()? render,
    Map<String, Object?>? extra,
  }) => EventPage(
    id: id,
    filter: filter ?? this.filter,
    kind: kind,
    extension: extension,
    url: url,
    title: title == null ? this.title : title(),
    from: from,
    edit: edit == null ? this.edit : edit(),
    take: take,
    kept: kept ?? this.kept,
    takeLog: takeLog ?? this.takeLog,
    source: source == null ? this.source : source(),
    render: render == null ? this.render : render(),
    extra: extra ?? this.extra,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'filter': filter.name,
    'kind': kind.name,
    'extension': extension,
    if (url != null) 'url': url.toString(),
    if (title != null) 'title': title,
    if (from != null) 'from': from,
    if (edit != null) 'edit': edit!.toJson(),
    if (take) 'take': true,
    if (kept) 'kept': true,
    if (takeLog != null) 'takeLog': takeLog!.toJson(),
    if (source != null) 'source': source!.toJson(),
    if (render != null) 'render': render!.toJson(),
    for (final MapEntry(:key, :value) in extraEntries(extra, knownKeys))
      key: value,
  };

  factory EventPage.fromJson(Map<String, Object?> json) {
    final id = checkId(json['id'] as String);
    final from = switch (json['from']) {
      final String f => checkId(f),
      _ => null,
    };
    final extra = unknownKeys(json, knownKeys);
    // Events also come from the cloud: a link is checked again here.
    if (json['kind'] == 'link') {
      return EventPage.link(
        id: id,
        url: Uri.parse(json['url'] as String),
        title: json['title'] as String?,
        from: from,
        extra: extra,
      );
    }
    return EventPage(
      id: id,
      filter: PageFilter.byName(json['filter'] as String?),
      // Unknown kinds (from a newer app) show as images, as before kinds.
      kind: switch (json['kind']) {
        'video' => PageKind.video,
        'audio' => PageKind.audio,
        'pdf' => PageKind.pdf,
        _ => PageKind.image,
      },
      extension: checkExtension(json['extension'] as String? ?? 'img'),
      // The name the user gave the file: kept, on the device and coming
      // down from the cloud, as a link's is.
      title: json['title'] as String?,
      from: from,
      edit: json['kind'] == 'video' ? PageEdit.fromJson(json['edit']) : null,
      take: json['take'] == true,
      kept: json['kept'] == true,
      takeLog: TakeLog.fromJson(json['takeLog']),
      source: FileOrigin.fromJson(json['source']),
      render: json['kind'] == 'video'
          ? PageRender.fromJson(json['render'])
          : null,
      extra: extra,
    );
  }
}

/// The copy kept of the last video the editor's Download made of a video
/// page (the video as edited, its sound in it): file `<id>.<extension>`
/// in the page's event's folder, kept and synced as page files are. It
/// was made from the page's [edit] as it was then, its title showing
/// [title] (the lines drawn, joined by a line break; empty: none), so it
/// plays in the page's place only while those are still the same
/// (`currentRender`).
class PageRender {
  const PageRender({
    required this.id,
    required this.extension,
    this.edit,
    this.title = '',
  });

  final String id;

  /// `mp4` or `webm`, as Download made it.
  final String extension;

  /// The page's edit it was made from (null: none, the video as it is).
  final PageEdit? edit;

  /// The title it shows, its lines joined by `\n` ('': none).
  final String title;

  /// Its file, named as a page's is (the store keeps files by page).
  EventPage get file =>
      EventPage(id: id, kind: PageKind.video, extension: extension);

  Map<String, Object?> toJson() => {
    'id': id,
    'extension': extension,
    if (edit != null) 'edit': edit!.toJson(),
    if (title.isNotEmpty) 'title': title,
  };

  /// Null for anything but a well-formed render (its ID and extension
  /// name a file).
  static PageRender? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final extension = json['extension'];
    final title = json['title'];
    if (id is! String || extension is! String) return null;
    try {
      return PageRender(
        id: checkId(id),
        extension: checkExtension(extension),
        edit: PageEdit.fromJson(json['edit']),
        title: title is String ? title : '',
      );
    } on FormatException {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is PageRender &&
      other.id == id &&
      other.extension == extension &&
      other.edit == edit &&
      other.title == title;

  @override
  int get hashCode => Object.hash(id, extension, edit, title);
}

/// Where a clone's page finds its file while it's still the original's
/// ([EventPage.source]): page [pageId] of capture [eventId] (the user's
/// own, or one shared with them), its file `<pageId>.<extension>` in that
/// capture's folder.
class FileOrigin {
  const FileOrigin(this.eventId, this.pageId);

  final String eventId;
  final String pageId;

  Map<String, Object?> toJson() => {'event': eventId, 'page': pageId};

  /// Null for anything but a well-formed source (IDs name files).
  static FileOrigin? fromJson(Object? json) {
    if (json is! Map) return null;
    final event = json['event'];
    final page = json['page'];
    if (event is! String || page is! String) return null;
    try {
      return FileOrigin(checkId(event), checkId(page));
    } on FormatException {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is FileOrigin && other.eventId == eventId && other.pageId == pageId;

  @override
  int get hashCode => Object.hash(eventId, pageId);
}

/// Someone a capture is shared with, as recorded on the event when its
/// owner shares it (the share API keeps the grants that count).
class EventShare {
  const EventShare(this.email, {this.readOnly = false});

  final String email;
  final bool readOnly;

  Map<String, Object?> toJson() => {
    'email': email,
    'role': readOnly ? 'read' : 'edit',
  };

  factory EventShare.fromJson(Map<String, Object?> json) =>
      EventShare(json['email'] as String, readOnly: json['role'] == 'read');

  @override
  bool operator ==(Object other) =>
      other is EventShare && other.email == email && other.readOnly == readOnly;

  @override
  int get hashCode => Object.hash(email, readOnly);
}

/// What one person a capture is shared with to read added to it: their
/// own files and links, which only they and the capture's owner see, kept
/// in a folder of their own beside the capture's
/// (`<owner>/contrib/<capture id>/<their identity>/`). The owner publishes
/// one by copying it into the capture's pages: then everyone sees it.
class Contribution {
  const Contribution({
    this.by,
    required this.updated,
    this.pages = const [],
    this.email,
    this.phrases = const {},
  });

  /// Whose it is: their Cognito identity (their folder's name). Null for
  /// the user's own until it first syncs.
  final String? by;

  /// When it last changed, on any of its person's devices.
  final DateTime updated;
  final List<EventPage> pages;

  /// Who they are, as the share API knows them (on the owner's devices,
  /// once known); never in the cloud copy.
  final String? email;

  /// Their own [PhraseTimes] for the capture's songs (theirs and the
  /// owner's), by page ID: what they passed in Cam, which the owner's
  /// capture can't keep for them.
  final Map<String, PhraseTimes> phrases;

  Contribution copyWith({
    String? by,
    DateTime? updated,
    List<EventPage>? pages,
    String? email,
    Map<String, PhraseTimes>? phrases,
  }) => Contribution(
    by: by ?? this.by,
    updated: updated ?? this.updated,
    pages: pages ?? this.pages,
    email: email ?? this.email,
    phrases: phrases ?? this.phrases,
  );

  /// As saved: on the device with [by] and [email]; the cloud copy
  /// ([local] false, `contrib.json`) leaves them out (its folder says
  /// whose it is).
  Map<String, Object?> toJson({bool local = true}) => {
    'updated': updated.toUtc().toIso8601String(),
    'pages': [for (final p in pages) p.toJson()],
    if (phrases.isNotEmpty) 'phrases': PhraseTimes.mapToJson(phrases),
    if (local && by != null) 'by': by,
    if (local && email != null) 'email': email,
  };

  factory Contribution.fromJson(Map<String, Object?> json) => Contribution(
    by: json['by'] as String?,
    updated: DateTime.parse(json['updated'] as String).toLocal(),
    pages: [
      for (final p in json['pages'] as List? ?? const [])
        EventPage.fromJson((p as Map).cast<String, Object?>()),
    ],
    email: json['email'] as String?,
    phrases: PhraseTimes.mapFromJson(json['phrases'], checkId),
  );
}

/// An event: what the user captured of a tab (scanned pages, photos,
/// videos, links), what it's called, and the text tab read from it (if it
/// was read).
class CaptureEvent {
  CaptureEvent({
    required this.id,
    required this.title,
    required this.created,
    DateTime? updated,
    this.artist = '',
    this.study = '',
    this.pages = const [],
    this.tabText,
    this.tabTextAuto = false,
    this.tabTextCorrect = false,
    this.tabTextDoubts = const [],
    this.hideImages = false,
    this.deleted,
    this.owner,
    this.shares = const [],
    this.sharedBy,
    this.readOnly = false,
    this.linkKey,
    this.visibility,
    this.contributions = const [],
    this.phrases = const {},
    this.clonedFrom,
    this.clonedPages = const {},
    this.trashed,
    this.deletedPages = const [],
    this.pins = const [],
  }) : updated = updated ?? created;

  /// What's left of [event] once deleted: a tombstone, so the deletion
  /// reaches the user's other devices through cloud sync.
  CaptureEvent.tombstone(CaptureEvent event, DateTime when)
    : this(
        id: event.id,
        title: '',
        created: event.created,
        updated: when,
        deleted: when,
        owner: event.owner,
        sharedBy: event.sharedBy,
        readOnly: event.readOnly,
      );

  final String id;
  final String title;
  final String artist;

  /// The study it's in, a group of related captures the user named
  /// ("Jazz chords"); empty for none. Home filters by it.
  final String study;
  final DateTime created;

  /// When it last changed on any device (cloud sync keeps the latest).
  final DateTime updated;
  final List<EventPage> pages;

  /// The tab as plain text, read from the pages, as the user last edited
  /// it.
  final String? tabText;

  /// Whether [tabText] is as an automatic read left it (on the device, or
  /// in the cloud), not edited since: a new read may replace it then, and
  /// never text the user edited.
  final bool tabTextAuto;

  /// The user marked [tabText] as a correct reading: the event then opens
  /// on its Text view, and no read replaces it.
  final bool tabTextCorrect;

  /// The notes of [tabText] the read wasn't sure of (likely wrong), shown
  /// in red; those the user changed since drop out (standingDoubts).
  final List<TabDoubt> tabTextDoubts;

  /// Whether its owner hid the photos and scans: it then shows only the
  /// text tab and the other pages (videos and links), to everyone it's
  /// shared with too, and exports leave the images out. The images are
  /// kept (they're still read) and come back when shown again.
  final bool hideImages;

  /// The pages it shows and exports: all of them, or, with [hideImages],
  /// the videos and links.
  List<EventPage> get visiblePages => hideImages
      ? [
          for (final p in pages)
            if (!p.isImage) p,
        ]
      : pages;

  /// When it was deleted for good (purged), for a tombstone: not shown, no
  /// pages.
  final DateTime? deleted;
  bool get isDeleted => deleted != null;

  /// When the user deleted it, while it's in the trash: hidden, its pages
  /// and their files all kept (on the device and in the cloud), until it's
  /// restored or the user purges the trash ([Library.purge]). Synced.
  final DateTime? trashed;
  bool get isTrashed => trashed != null;

  /// The files the user deleted from it (or replaced: an older version, a
  /// turned image's original), latest last: no longer shown, their files
  /// kept until they're restored ([Library.restorePage]) or the trash is
  /// purged ([Library.purge]). Synced (on the owner's devices; someone
  /// it's shared with never sees them).
  final List<EventPage> deletedPages;

  /// The Cognito identity ID it syncs with, once it has synced (null
  /// before). Saved in the cloud too, but there the folder it's in says
  /// whose it is.
  final String? owner;

  /// Who the owner shared it with, as last recorded by the owner's app.
  final List<EventShare> shares;

  /// For an event someone shared with the user: their email (its [owner]
  /// is then their identity). Null for the user's own. Kept on the device
  /// only, like [readOnly].
  final String? sharedBy;
  bool get isShared => sharedBy != null;

  /// Read only: the user sees the owner's files and can't change them.
  /// Every capture shared with the user is (only its owner changes it);
  /// what they add goes to their own copy instead
  /// ([Library.copyToAdd]).
  final bool readOnly;

  /// For a clone: the ID of the capture it's a copy of. Adding to a
  /// capture shared with the user adds to their copy of it, the newest
  /// one, made the first time ([Library.copyToAdd]).
  final String? clonedFrom;

  /// On a clone ([clonedFrom]): the pages of the original it has taken,
  /// by their ID there, each to its own page's ID ('' for one taken before
  /// this was kept, whose page isn't known). Made by the clone, and grown
  /// as the user's copy of a capture shared with them catches up with it
  /// ([Library.copyToAdd]): a page the original has and this doesn't name
  /// is new to the copy; one it names stays as the user left it (deleted
  /// from the copy, it stays deleted). Synced, in event.json.
  final Map<String, String> clonedPages;

  /// What people added ([Contribution]), before what a reader adds went
  /// to their own copy instead: on the owner's devices, everyone's who
  /// did; on a reader's, their own (one at most), which also keeps their
  /// phrase passes. Kept on the device
  /// (each syncs with its own folder), never in the capture's event.json.
  final List<Contribution> contributions;

  /// When the tab turned while each of its songs (a recording or video,
  /// by page ID) played in Cam ([PhraseTimes]): kept in event.json with
  /// the rest, no file of its own, so no list shows it.
  final Map<String, PhraseTimes> phrases;

  /// The chords' voicings and scales the user pinned in the dictionary
  /// for it, oldest first: shown at the end of the dictionary while the
  /// capture is open. Kept in event.json with the rest (no file of its
  /// own, so no list shows it), synced, shared with it and kept by a
  /// clone.
  final List<DictionaryPin> pins;

  /// The user's own contribution, on a capture shared with them.
  Contribution? get myContribution =>
      isShared ? contributions.firstOrNull : null;

  /// Whether [page] (a contribution's) is published: copied into the
  /// capture's own pages.
  bool isPublished(EventPage page) => publishedCopy(page) != null;

  /// The capture's copy of [page], a contribution's, once published.
  EventPage? publishedCopy(EventPage page) =>
      pages.where((p) => p.from == page.id).firstOrNull;

  /// Every page it shows a file of: its own and the contributions'.
  Iterable<EventPage> get allPages sync* {
    yield* pages;
    for (final c in contributions) {
      yield* c.pages;
    }
  }

  /// Every page whose file is kept with the event: [allPages] and the
  /// deleted ones still in the trash ([deletedPages]).
  Iterable<EventPage> get storedPages sync* {
    yield* allPages;
    yield* deletedPages;
  }

  /// Every file kept with the event, each named as a page's: those of
  /// [storedPages] and their kept renders ([EventPage.files]).
  Iterable<EventPage> get storedFiles => storedPages.expand((p) => p.files);

  /// The key in the capture's link (`https://tabs.cam/s/<key>`), made the
  /// first time its owner copies the link: with it, anyone holding the link may
  /// see the capture, read only, signed in or not ([CaptureLink]). Synced,
  /// so every device of the owner's copies the same link.
  final String? linkKey;

  /// Who may open the capture by its link, as its owner chose in Share;
  /// null until they choose ([shownVisibility]). Synced, so every device
  /// of the owner's shows the same; the share API keeps what counts.
  final CaptureVisibility? visibility;

  /// [visibility], or what it is until the owner chooses: unlisted once
  /// the capture has its link key (anyone holding the link opens it, as
  /// before there was a choice), else private.
  CaptureVisibility get shownVisibility =>
      visibility ??
      (linkKey != null
          ? CaptureVisibility.unlisted
          : CaptureVisibility.private);

  /// A file name for exports: the title, safe for any file system.
  String get fileName {
    final name = [
      title,
      if (artist.isNotEmpty) artist,
    ].join(' - ').replaceAll(RegExp(r'[^A-Za-z0-9 ._-]'), '').trim();
    return name.isEmpty ? 'tab' : name;
  }

  CaptureEvent copyWith({
    String? title,
    String? artist,
    String? study,
    List<EventPage>? pages,
    String? tabText,
    bool? tabTextAuto,
    bool? tabTextCorrect,
    List<TabDoubt>? tabTextDoubts,
    bool? hideImages,
    DateTime? updated,
    String? owner,
    List<EventShare>? shares,
    String? sharedBy,
    bool? readOnly,
    String? linkKey,
    CaptureVisibility? visibility,
    List<Contribution>? contributions,
    Map<String, PhraseTimes>? phrases,
    String? clonedFrom,
    Map<String, String>? clonedPages,
    DateTime? Function()? trashed,
    List<EventPage>? deletedPages,
    List<DictionaryPin>? pins,
  }) => CaptureEvent(
    id: id,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    study: study ?? this.study,
    created: created,
    updated: updated ?? this.updated,
    pages: pages ?? this.pages,
    tabText: tabText ?? this.tabText,
    tabTextAuto: tabTextAuto ?? this.tabTextAuto,
    tabTextCorrect: tabTextCorrect ?? this.tabTextCorrect,
    tabTextDoubts: tabTextDoubts ?? this.tabTextDoubts,
    hideImages: hideImages ?? this.hideImages,
    deleted: deleted,
    owner: owner ?? this.owner,
    shares: shares ?? this.shares,
    sharedBy: sharedBy ?? this.sharedBy,
    readOnly: readOnly ?? this.readOnly,
    linkKey: linkKey ?? this.linkKey,
    visibility: visibility ?? this.visibility,
    contributions: contributions ?? this.contributions,
    phrases: phrases ?? this.phrases,
    clonedFrom: clonedFrom ?? this.clonedFrom,
    clonedPages: clonedPages ?? this.clonedPages,
    trashed: trashed == null ? this.trashed : trashed(),
    deletedPages: deletedPages ?? this.deletedPages,
    pins: pins ?? this.pins,
  );

  /// The event as saved: with its [owner] and [shares]; on the device
  /// also how it's shared with the user, which the cloud copy ([local]
  /// false) leaves out.
  Map<String, Object?> toJson({bool local = true}) => {
    'id': id,
    'title': title,
    'artist': artist,
    if (study.isNotEmpty) 'study': study,
    'created': created.toUtc().toIso8601String(),
    'updated': updated.toUtc().toIso8601String(),
    'pages': [for (final p in pages) p.toJson()],
    if (tabText != null) 'tabText': tabText,
    if (tabTextAuto) 'tabTextAuto': true,
    if (tabTextCorrect) 'tabTextCorrect': true,
    if (tabTextDoubts.isNotEmpty)
      'tabTextDoubts': [for (final d in tabTextDoubts) d.toJson()],
    if (hideImages) 'hideImages': true,
    if (deleted != null) 'deleted': deleted!.toUtc().toIso8601String(),
    if (owner != null) 'owner': owner,
    if (shares.isNotEmpty) 'shares': [for (final s in shares) s.toJson()],
    if (linkKey != null) 'linkKey': linkKey,
    if (visibility != null) 'visibility': visibility!.name,
    if (phrases.isNotEmpty) 'phrases': PhraseTimes.mapToJson(phrases),
    if (clonedFrom != null) 'clonedFrom': clonedFrom,
    if (clonedPages.isNotEmpty) 'clonedPages': clonedPages,
    if (trashed != null) 'trashed': trashed!.toUtc().toIso8601String(),
    if (deletedPages.isNotEmpty)
      'deletedPages': [for (final p in deletedPages) p.toJson()],
    if (pins.isNotEmpty) 'pins': [for (final p in pins) p.toJson()],
    if (local && sharedBy != null) 'sharedBy': sharedBy,
    if (local && readOnly) 'readOnly': true,
    if (local && contributions.isNotEmpty)
      'contributions': [for (final c in contributions) c.toJson()],
  };

  factory CaptureEvent.fromJson(Map<String, Object?> json) {
    DateTime? time(String key) => switch (json[key]) {
      final String t => DateTime.parse(t).toLocal(),
      _ => null,
    };
    return CaptureEvent(
      id: checkId(json['id'] as String),
      title: json['title'] as String? ?? '',
      artist: json['artist'] as String? ?? '',
      study: (json['study'] as String? ?? '').trim(),
      created: time('created')!,
      updated: time('updated'),
      pages: [
        for (final p in json['pages'] as List? ?? const [])
          EventPage.fromJson((p as Map).cast<String, Object?>()),
      ],
      tabText: json['tabText'] as String?,
      tabTextAuto: json['tabTextAuto'] == true,
      tabTextCorrect: json['tabTextCorrect'] == true,
      tabTextDoubts: [
        for (final d in json['tabTextDoubts'] as List? ?? const [])
          ?TabDoubt.fromJson(d),
      ],
      hideImages: json['hideImages'] == true,
      deleted: time('deleted'),
      owner: json['owner'] as String?,
      shares: [
        for (final s in json['shares'] as List? ?? const [])
          EventShare.fromJson((s as Map).cast<String, Object?>()),
      ],
      sharedBy: json['sharedBy'] as String?,
      readOnly: json['readOnly'] == true,
      linkKey: switch (json['linkKey']) {
        final String k when isLinkKey(k) => k,
        _ => null,
      },
      visibility: switch (json['visibility']) {
        final String v => CaptureVisibility.values.asNameMap()[v],
        _ => null,
      },
      contributions: [
        for (final c in json['contributions'] as List? ?? const [])
          Contribution.fromJson((c as Map).cast<String, Object?>()),
      ],
      phrases: PhraseTimes.mapFromJson(json['phrases'], checkId),
      trashed: time('trashed'),
      deletedPages: [
        for (final p in json['deletedPages'] as List? ?? const [])
          EventPage.fromJson((p as Map).cast<String, Object?>()),
      ],
      pins: DictionaryPin.listFromJson(json['pins']),
      clonedFrom: switch (json['clonedFrom']) {
        final String id when _id.hasMatch(id) => id,
        _ => null,
      },
      clonedPages: switch (json['clonedPages']) {
        final Map<Object?, Object?> taken => {
          for (final MapEntry(:key, :value) in taken.entries)
            if (key is String &&
                _id.hasMatch(key) &&
                value is String &&
                (value.isEmpty || _id.hasMatch(value)))
              key: value,
        },
        _ => const {},
      },
    );
  }

  /// Whether any of its pages still shows another capture's file
  /// ([EventPage.source]).
  bool get sharesFiles => pages.any((p) => p.source != null);

  /// The event with each page's file its own ([EventPage.source] dropped):
  /// how a capture of someone else's is taken (shared with the user, or
  /// opened by its link). A source there would name a capture on the
  /// user's device, not the owner's: honoured, it would show (and a clone
  /// shared would send) the user's own file, so it never is.
  ///
  /// Its [deletedPages] go too: they're its owner's trash, which someone
  /// it's shared with never sees (nor downloads).
  CaptureEvent withOwnFiles() => sharesFiles || deletedPages.isNotEmpty
      ? copyWith(
          pages: [
            for (final p in pages)
              p.source == null ? p : p.copyWith(source: () => null),
          ],
          deletedPages: const [],
        )
      : this;
}

/// Who may open a capture by its link ([CaptureEvent.visibility]), as on
/// YouTube.
enum CaptureVisibility {
  /// Anyone: it's also found by tabs.cam's search (the dictionary's) and
  /// by search engines.
  public,

  /// Anyone holding its link.
  unlisted,

  /// Only its owner: the link opens it for nobody else, and nobody it was
  /// shared with (by the link or by email) sees it any more.
  private,
}

final RegExp _linkKey = RegExp(r'^[A-Za-z0-9_-]{12,64}$');

/// Whether [key] is a link key ([CaptureEvent.linkKey]): what the share
/// API takes. Keys made before short links are 32 characters long.
bool isLinkKey(String key) => _linkKey.hasMatch(key);

/// How long a link key made now is ([newLinkKey]).
const linkKeyLength = 12;

/// Whether [key] is as short as the keys made now: an older (longer) one
/// is replaced the next time its owner copies the link.
bool isShortLinkKey(String key) =>
    key.length == linkKeyLength && isLinkKey(key);

const _base62 =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

/// A new link key: 12 random letters and digits (about 71 bits), short
/// enough for a short link (`https://tabs.cam/s/<key>`), too many to guess
/// (the share API lets a few guesses a second through).
String newLinkKey() {
  final random = Random.secure();
  return String.fromCharCodes([
    for (var i = 0; i < linkKeyLength; i++)
      _base62.codeUnitAt(random.nextInt(_base62.length)),
  ]);
}

final RegExp _id = RegExp(r'^[a-z0-9]{1,32}$');

/// [id] if it's a valid event or page ID; IDs name files, so anything else
/// (a path, say) is refused.
String checkId(String id) {
  if (!_id.hasMatch(id)) throw FormatException('Bad ID', id);
  return id;
}

/// [url] if it's an http or https address with a host; anything else
/// (`javascript:`, `file:`, `intent:`...) is refused, since links open in
/// the browser.
Uri checkUrl(Uri url) {
  if (!(url.isScheme('http') || url.isScheme('https')) || url.host.isEmpty) {
    throw FormatException('Not a web link', url.toString());
  }
  return url;
}

/// The link the user typed or pasted, or null if it isn't one: trimmed,
/// `https://` added when there's no scheme (`youtu.be/abc`).
Uri? parseLink(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) return null;
  final withScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:').hasMatch(trimmed)
      ? trimmed
      : 'https://$trimmed';
  final url = Uri.tryParse(withScheme);
  if (url == null) return null;
  try {
    checkUrl(url);
  } on FormatException {
    return null;
  }
  // A host needs a dot (example.com), or it's a typo.
  return url.host.contains('.') || url.host == 'localhost' ? url : null;
}

final RegExp _extension = RegExp(r'^[a-z0-9]{1,5}$');

/// [extension] if it's a plain file extension; it names files, so anything
/// else is refused.
String checkExtension(String extension) {
  if (!_extension.hasMatch(extension)) {
    throw FormatException('Bad extension', extension);
  }
  return extension;
}

var _lastId = 0;

/// When the item with [id] was made, by the device's clock: the
/// microseconds a [newId] holds; null for an ID that isn't one (not base
/// 36, or not a time from 2020 to a day from now).
DateTime? timeOfId(String id) {
  final us = int.tryParse(id, radix: 36);
  if (us == null) return null;
  final earliest = DateTime.utc(2020).microsecondsSinceEpoch;
  final latest = DateTime.now()
      .add(const Duration(days: 1))
      .microsecondsSinceEpoch;
  if (us < earliest || us > latest) return null;
  return DateTime.fromMicrosecondsSinceEpoch(us);
}

/// A new ID: the time in microseconds, base 36, unique within this run.
String newId() {
  var now = DateTime.now().microsecondsSinceEpoch;
  if (now <= _lastId) now = _lastId + 1;
  _lastId = now;
  return now.toRadixString(36);
}
