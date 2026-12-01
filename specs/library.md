# Library

The **Home** tab ([navigation](navigation.md)), titled **tabs.cam**.

Home, like the whole app, is for signed-in users: signed out, the app is
the [welcome](navigation.md#signed-out-the-welcome) alone.

- **Events** show as a grid of cards, in the order **Sort by** says
  (below; the last opened first until another is chosen). Each card has a
  **preview** (below), the title, and a line with the artist
  (if set), the page count ("images hidden" when they are), the video,
  recording, PDF and link counts (if any), "text"
  once the tab has been read, and "shared by <email>" for a capture
  someone [shared](shared-captures.md) with the user (whose menu has
  **Remove** instead of Delete, and no Rename when shared to read). Tapping a
  card opens the [event screen](event-screen.md); its ⋮ menu has **Rename**,
  **Share** ([sharing](sharing.md)), **Clone** (below) and **Delete** (after a confirmation,
  which says the pages and text tab go too, and has **Don't ask again**:
  ticked, a capture's delete no longer asks on this device, see
  [delete confirmations](delete-confirms.md)). Long-pressing a card renames
  it (on one too narrow for its ⋮, below, it opens the ⋮'s menu). On a phone (narrower than 600 dp) the card's text is a point
  smaller, its ⋮ 20 dp instead of 24, and the preview's icon 40 dp
  instead of 48 (its badge 14 instead of 16).
- **Previews**: a card shows, in order of preference, the first image
  page's thumbnail (with its [filter](page-filters.md); never when the
  images are [hidden](hidden-images.md)); else the first PDF's first page,
  rendered; else the text tab's first lines (up to 24), small, monospaced
  and unwrapped, cut at the card's edges; else, for a video, a play badge
  on black (no frame is taken from the video); else the first link's
  title (if it has one) and host; else a music note for recordings, or a
  document icon. While a PDF renders, or if it can't be, the card shows
  what it would without it (the text, or a PDF icon). A preview other
  than an image or a lone video has a small round badge in its bottom
  right corner for what else the capture holds: a PDF, else a video
  (play), a recording (music note) or a link. Rendered PDF pages (480
  pixels wide) are kept in memory, the 48 most recently shown, so
  scrolling back doesn't render them again; a failed render is tried
  again the next time the card is built (its file may not have synced
  down yet).
- **Search**: a field above the cards, "Search captures" (a magnifier;
  an ✕, "Clear search", once something is typed), keeps only the
  captures that match as the user types ([lib/library/search.dart](../tabcam_app/lib/library/search.dart)):
  every word typed must be somewhere in the title, the artist, the
  [study](studies.md), the text
  tab, the files' names, the links (title and address) or who shared it,
  case and accents aside ("cancion" finds "Canción"). The sections stay,
  each only with its matches (a section with none is left out). Nothing
  matching: a search icon, "No captures match "<search>"", and **Clear
  search**. A new capture clears the search, so it shows. Not shown on an
  empty library. The [dictionary's search](dictionary.md#my-captures)
  finds the same captures by the same rule, from every screen, and
  opens the one tapped.
- **Sort by**: a button (the sort icon) at the search field's right, its
  tooltip "Sort by: <order>", opens a menu headed "Sort by" with the
  orders, the one in use ticked
  ([lib/library/library_order.dart](../tabcam_app/lib/library/library_order.dart)):
  - **Recently opened** (the default): the last opened first, so what
    the user is working on stays at the top; one never opened counts as
    opened when it was made, and one just opened goes first.
  - **Least recently opened**: the captures never opened on this device
    first, newest first among them, then the opened ones from the one
    opened longest ago, so what hasn't been played for a while comes up;
    one just opened goes last.
  - **Newest first** and **Oldest first**: when each was made.
  - **Title**: alphabetically, A to Z, case and accents aside.
  - **Artist**: A to Z, the same artist's by title, those without an
    artist last.

  Ties keep the newest first. The order applies in each section (My
  captures, Shared with me) and with a search or study chosen. A
  capture counts as opened whenever it's opened on this device: from
  its card, a link, or a reload or restart that opens it where the user
  was. The order chosen and the times opened are kept on the device (the
  `libraryorder` meta file in the apps, the browser's storage on the
  web), not synced: each device has its own. Opened times of captures
  gone for good are dropped when it's next saved.

  The file is `{"v": 2, "sort": "title", "opened": {"<event id>": <ms>}}`.
  It has `sort` only once the user has picked an order from the menu
  (the default too, picked there, is then kept), so a device that never
  picked one follows the default, whatever it is. Files from before
  2026-12-01 (no `v`) always had `sort`, chosen or not, and the default
  then was Least recently opened: that order in such a file counts as
  never chosen, so those devices get Recently opened (someone who had
  picked Least recently opened on purpose picks it again); any other
  order in one was chosen, and stays.
- **Studies**: once any of the user's captures is in a
  [study](studies.md), a row of study chips under the search; choosing
  one shows only its captures, choosing it again all of them. None
  until a study is set.
- **Sections**: once something is shared with the user, Home has two
  headed sections, **My captures** (the user's own, or "Nothing of your
  own yet: go to Capture to add some." when there are none) and below it
  **Shared with me** (captures [shared](shared-captures.md) with the
  user), each in the order chosen. With nothing shared, the grid has no
  headings.
- **Loading**: signed in, with nothing on the device yet, until the
  first [sync](cloud-sync.md) pass since signing in ends: a spinner and
  "Loading your captures…" (not "No tabs yet": the captures may just not
  have come down). The captures show as soon as that pass lists them,
  their files after ([listed first](cloud-sync.md#listed-first-files-after)).
  If that pass fails with nothing here: "Your captures couldn't be
  loaded", why, and **Try again** (another pass). Signed out, the app is
  only the welcome and sign-in ([navigation](navigation.md)).
- **Empty**: a music icon, "No tabs yet", and a line pointing to
  Capture (to scan, or add photos, videos, files and links).
- **Whose tabs**: Home has no note on whose tabs go in tabs.cam; it's on
  [Capture](navigation.md#capture), where tabs are added.
- New events come from the [Capture](navigation.md#capture) tab: each
  lands where the order puts it (at the top for Recently opened, Least
  recently opened and Newest first: it's new and never opened, and the
  list scrolls up to it), outlined in the theme's primary color for 3
  seconds, and a message confirms it
  ("Saved "Tab 2026-10-10 14:05" (2 pages)") with **Open**, for 6
  seconds. Events
  synced from other devices appear in the list as they come down.
- **Dictionary and Metronome**: Home's app bar has both buttons
  ([navigation](navigation.md)), and their sidebars open at the right of
  the captures, which stay usable beside them (the search, the cards).
  Squeezed by them on a phone, nothing overflows: a card narrower than
  84 px (room for its ⋮ and a little of the title) drops its ⋮ until
  there's room again, and a long-press on it opens that menu instead of
  renaming, so Rename, Share, Clone and Delete (or Remove) stay in reach,
  read-only shared captures included; the empty,
  loading and couldn't-load messages scroll where they don't fit.
- **Theme**: Material 3, dark, from an amber seed color (`#E0A030`).

## Events

An **event** (`CaptureEvent` in the code; called a scan before it could
hold more than scanned pages) has an ID, a title, an artist (optional), a [study](studies.md)
(optional), when it was created,
when it last changed (`updated`: every change the user makes sets it;
older events count their creation), its pages, and the text tab once read.
Once it has synced it also has an `owner`, the Cognito identity it syncs
with, and one shared with the user has `sharedBy` (the owner's email) and
`readOnly` (all kept on the device only). Once its link has been copied
it has a `linkKey` ([sharing](sharing.md)), synced, and once its owner
chooses who can open it, a `visibility` (`public`, `unlisted` or
`private`; [who can open it](sharing.md#who-can-open-it)), synced; a
clone has neither, and has `clonedFrom` (the ID of the capture it's a copy of), synced, and `clonedPages`, which page of the original each of its pages is (the original's page ID to the clone's; `''` for one taken before this was kept, whose page isn't known), synced. The chords' voicings and scales pinned in the [dictionary](dictionary.md#pinned) for it are its `pins` (oldest first, at most 48; each `{"query", "frets"}`), in event.json with the rest, so synced, shared with it and kept by a clone; the user never sees them as a file. A page has an ID, a kind (**image**,
**video**, **audio**, **pdf** or **link**), its file's extension, and a
[filter](page-filters.md) (used for images only). A video Cam recorded is
marked `take` ([Cam](cam.md)), kept when it's renamed, edited, cloned or
published, and synced with the page; it also has its
[log](cam.md#what-a-take-keeps) (`takeLog`: the tab's turns and the
lag, written once), kept the same way (a clone's naming the copy's
files), but not when the page's file is replaced by another (it tells
of the file recorded). A clone's page whose file is still the
original's has `source` (`{event, page}`: the capture and page whose
file it shows; see Clone, below). A video can have a `render`: the
file the editor's last Download made of it, kept beside its own and
played in its place while it's still the edit's ([the kept
download](video-edit.md#the-kept-download)); a clone's pages have none.
A link has no file
(its extension is `url`): it has its address (`url`, `http` or `https`
only, checked again whenever an event is loaded, since events also come
from the cloud) and an optional `title`. A new event is titled `Tab YYYY-MM-DD HH:MM` (its local time).

**Rename** (a card's menu or long-press, or the event screen's title or
pencil) asks for a **Name**, prefilled with the title and selected so
typing replaces it, and, on the user's own events, an optional
**Study** below it ([studies](studies.md)). Saving an empty Study leaves
the event in none. Whatever the user types becomes the title, as typed
(no song or artist format), and the artist is cleared so nothing shows
beside it. Saving an empty name keeps the title. Exports are named from
the new title ([sharing](sharing.md)).

**Clone** (a card's menu, or the event screen's app bar, which then opens
the copy) makes a copy that is a new event of the user's own: titled
"<title> (copy)", with the same artist, study, text tab and pages (each a
new page, links copied as they are; on a capture shared with the user,
their own phrase passes where they have some), created now, `clonedFrom`
the original, and never synced or shared yet. So it can be changed, or
shared with other people, apart from the original. A message says
"Cloned as "<title> (copy)"". Each page is copied whole, as its JSON
has it (its name, filter, edit, take log, and any key a newer app keeps
with a page), but for its ID, its file (the original's, below) and the
original's kept render (a file of the original's folder); the pages an
edit or a take log name, and the songs phrase passes belong to, are the
clone's.

**Copy on write**: a clone doesn't copy the files. Each page shows the
original's file (`source`; a clone of a clone, the first original's),
which is kept once, on the device and in the cloud (the clone's folder
has no file of it). Page files never change once written, so the copy
still shows the file as it was when cloned. A page gets a file of its own
only when it has to:

- a change that makes a new file (Rotate, an edited video put in its
  place) makes a new page with its own file, as on any capture; the
  original's file stays. A rename, a filter, a video's edit or a
  reorder change only the copy's `event.json`;
- before the original's file is deleted (the owner purges the file or
  the capture, or a shared capture stops being shared with the user, or
  the user leaves it or purges their own original), each copy still
  showing it gets a copy of its own, on the device, which then syncs up
  like any change. A file that never came to the device can't be copied:
  that page then has no file;
- before the copy gets a link ([Share](sharing.md)), its files all
  become its own: the link's holders read only its folder.

**Adding to a capture shared with the user** (Add, dropped files, a tab
site's print, Cam's takes, a file's edit view) adds to their own copy of
it (`Library.copyToAdd`): their newest capture `clonedFrom` it, or a new
clone, made then. Only the owner changes a shared capture
([shared captures](shared-captures.md)).

<a id="catching-up"></a>**The copy catches up** with the shared capture
each time it's used so (`Library._caughtUp`; until 2026-11-22 it stayed
as it was made, so what the owner added later never reached it, nor did
the phrase passes the owner recorded after it was made, and Cam's
auto-pass had none to turn the tab by):

- each of the original's files the copy has never taken (not in its
  `clonedPages`) is added at its end, as a clone adds it: the
  original's file (copy on write), its take log naming the copy's songs;
- each song it took gets the original's [phrase
  passes](cam.md#phrase-passes) (the owner's, or the user's own on the
  shared capture) where the copy has none of its own: passes the user
  recorded in their copy stay theirs, and a song whose passes they
  cleared there (Clear keeps an empty list) gets none back;
- each take it took gets the song the owner's device found in its sound
  (its log's `sync`), where the copy's log has none;
- what the user did to their copy stays: a file they deleted there isn't
  taken again, nor is one they changed (rotated, say).

Nothing new: the copy isn't saved (it doesn't sync for nothing). A copy
made before `clonedPages` was kept knows the pages still showing the
original's files; any other page of the original made before the copy
(page IDs hold the time they were made) is taken as there when it was
made, and the record is kept from then on.

**Delete** puts an event in the trash (`trashed`): hidden, its pages and
files kept until it's restored or the user purges the trash
([Deleted and Purge](trash.md)). Deleting a file moves it to the event's
`deletedPages`, file and all. **Purge** deletes them for good: an event
that has synced leaves a **tombstone** (its ID, `updated` and `deleted`
times, no pages), hidden from the list, so the deletion reaches the
user's other devices; one that never synced is gone at once.

**Rotate** stores the turned image as a new page (a new ID, same filter)
in the old one's place, and keeps the old one in `deletedPages` (until
purged): page files never change once written, which is what lets cloud
sync compare pages by name.

A video's **edit** ([video edit](video-edit.md): the part kept, its own
sound's level, a song from the capture's files mixed with it, where it
plays and its level, what's drawn over it: a take's tab, the title,
the watermark, and its fades in and out) is kept on its page
(`edit`, in the details), not in its file, which stays as it is; it
changes and syncs as a page's name does.

IDs are the creation time in microseconds, base 36. IDs and extensions
(1–5 lower-case letters or digits) name files, so anything else (a path,
say) is refused when loading. Events saved before videos were added load as
image pages with the extension `img`. A kind this version doesn't know (from a newer app,
through the cloud) loads as an image page.

**Fields a newer app wrote are kept.** A page's details, and a video's
`edit`, keep the keys this version doesn't know (a newer app's, such as a
newer editor's settings, or, in an app from before take logs, a take's
log) and write them back as they
came, so renaming, editing, rotating, replacing, publishing or cloning a
page here doesn't drop them (a clone copies them as they are, changing
nothing in them). The keys this version knows are always read and
checked as before (IDs, links, extensions) and are never taken from the
kept ones: when both have one, the known value wins. Only plain JSON is
kept, at most 32 levels deep; anything else is left out. A take's
[log](cam.md#what-a-take-keeps) is kept whole: written back as it came,
nested fields and values this version can't read included.

## Storage

- **Android and iOS**: files in the app's documents folder, one folder per
  event: `scans/<event id>/scan.json` (the details; the names are from
  before events were called scans, so existing libraries still load) and
  `<page id>.<extension>` per page: the image as scanned, or the photo or
  video as picked (copied file to file, never read whole into memory).
  Cloud sync's state is `cloudsync.json`, beside `scans/`, as is every
  other meta (below); pages it
  downloads are written to `<page>.part` and renamed when complete. `scan.json` is written beside and renamed
  over, so a crash never leaves half a file. An event whose `scan.json`
  can't be read is skipped, not fatal.
- **Web**: in memory; events last until the tab is closed (signed in, a
  reload brings them down again with [cloud sync](cloud-sync.md)). The
  device settings alone are kept in the browser's localStorage (below).

Filtered pages are rendered on demand and cached in memory.

### Device settings

The library also keeps small JSON documents of the app's own, its
**metas** (`readMeta`/`writeMeta`), each by a name listed in
[lib/library/meta_names.dart](../tabcam_app/lib/library/meta_names.dart)
(`MetaNames`). The device settings, none of them synced, are:

| Meta | What |
|---|---|
| `cam` | Cam's Auto-pass ([Cam](cam.md)) |
| `playalong` | the play-along player's count-in ([Cam](cam.md)) |
| `deleteconfirms` | the deletes that no longer ask ([delete confirmations](delete-confirms.md)) |
| `sidebars` | the sidebars' widths and the dictionary's turn ([dictionary](dictionary.md)) |
| `place` | where the user was (the apps; the web keeps it in the page's address, [navigation](navigation.md)) |
| `language` | the language picked ([localization](localization.md)) |
| `metronome` | the metronome's tempo and time signature ([metronome](metronome.md)) |
| `libraryorder` | Home's order, once chosen, and when each capture was last opened here (Sort by, above) |
| `outdelays` | the song's delay kept per audio output, by its route and the fingerprint of its name (`{"v": 1, "ms": {"bluetooth\|3f9a1c07": 170}}`, −500 to 2500 ms, `OutDelays`): a take through headphones whose song wasn't found in its sound opens with it ([video edit](video-edit.md#the-songs-delay)) |

Two more metas are cloud state, not settings: `cloudsync` (what has
synced) and `cloudocr` (what cloud OCR has filled).

- **Android, iOS and the desktop**: each meta is a file, `<name>.json`
  beside `scans/`, written beside and renamed over. Its name names the
  file, so it must pass `checkId` (lowercase letters and digits, 32 at
  most); the store refuses any other, and the web's store refuses the
  same names, so a bad one fails in tests. (The count-in's meta was
  `play-along` until 2026-11-11, so it was never kept on the apps.)
- **Web**: the device settings are kept in the browser's localStorage,
  under `tabcam.meta.<name>`, so they last reloads and closing the tab;
  the other metas, like the captures and their files, stay in memory
  (cloud sync's state describes the captures here, which a reload
  loses). Where the browser refuses storage (a private window, storage
  disabled, over quota), they're kept in memory, silently, until the tab
  is reloaded. Only the user's library keeps them there: a capture opened
  by its link ([sharing](sharing.md)) has a library of its own
  (`PlatformEventStore.memoryOnly`) whose settings stay in memory, as on
  the apps, so changing one there (the count-in, say) neither reads nor
  changes the device's, and goes with the screen.
- **Signing out** keeps the device settings, on every platform: they're
  the device's, not the account's. **Deleting the account** empties
  `cloudsync` and `cloudocr` ([cloud sync](cloud-sync.md#deleting-the-account))
  and keeps the settings.
- Tests (`test/meta_names_test.dart`): every name passes `checkId`, the
  classes' names are the ones listed, `lib/` names its metas only
  through `MetaNames` (`outdelays` among the settings,
  `test/out_delays_test.dart`: kept and read back, zeros left out,
  clamped, read leniently); the apps' store keeps each and a new store reads
  it back; the web's store keeps the settings, and nothing else, in a
  fake localStorage that a new store reads back, keeps them in memory
  when the storage throws, and refuses a bad name; a memory-only store
  (a link's) neither reads nor writes the device's settings
  (`test/public_capture_test.dart` checks the link's screen uses one).

