# Tab recognition

Every capture's tab is read **by itself** into its text tab, shown in the
[event screen](event-screen.md)'s **Text** view. Text tabs are [tabs.cam
Premium](cloud-ocr.md)'s: in a build with Premium set up, a user without
it gets no reading, and Text opens as a preview under the Premium card
([in the app](cloud-ocr.md#in-the-app)). With Premium the cloud
transcribes the pages as they sync; in a build without the service, ML
Kit text recognition (Latin script) reads them on the device, Android
and iOS only (below).

## Reading by itself

`AutoReader` ([lib/recognition/auto_reader.dart](../tabcam_app/lib/recognition/auto_reader.dart))
watches the library and reads only the tabs not read yet: when the user
adds or changes the image or PDF pages of an event **without a text tab**
(a new capture, pages added to one with none, rotated, deleted or
reordered), that event is read, one event at a time ([PDFs](#pdfs)
below). An event that has a text tab (from a read, on the device or in
the cloud, or written by the user; a blank one counts as none) isn't
read again by itself when its pages change: only when the user asks
(**Read again** below). Pages changed while it was read are read again;
a read writes only the text, onto the event as it is then
(`Library.patch`), so pages added meanwhile aren't lost. Other changes
(the title, the view, the text) don't read, nor do events another device
changed (that device reads them), nor the events there were at launch.

- **Read again**: the Text view's **Read again** or **Read** (shown
  when there's no tab yet) reads the event now
  (`readSoon(id, again: true)`), replacing the text an earlier read left;
  with Premium the cloud reads every page again.
- **Rescan** (the Text view's, below) reads every page again
  (`readSoon(id, replace: true)`): a tab found replaces any text, the
  user's edits too, but never one marked correct; none found, or a
  failure, keeps the text as it was.
- **A text the user edited is never replaced** otherwise, nor one marked
  correct, not even by Read again or Rescan (the reader and the cloud's
  collection both keep it: `AutoReader._write`, `CloudOcr`). A read fills an empty text tab (or a blank one: only spaces and line breaks), or replaces one
  an earlier read left (`tabTextAuto`, synced: set by a read on the
  device or in the cloud, cleared by an edit).
- **Signed out** (in a build with sign-in): it waits, and reads when the
  user signs in ([signed out](cloud-sync.md#signed-out)).
- **Without Premium** (in a build with Premium set up): nothing is read,
  on the device either; the reading waits (`ReadState.needsPremium`) and
  starts, in the cloud, once the user has Premium (the reader watches
  `CloudOcr`).
- **Premium**: the pages go to the cloud transcription; the text comes
  with sync. Reading ends once it does (any library change, sync's too,
  that brings the event a text tab), or when the cloud's results are
  collected (`CloudOcr.collected`: a tab, or "No tab found").
- **Given up**: a read still on the device, or still waiting on the
  cloud, after `cloudReadTimeout` (three times the OCR worker's Lambda
  timeout, `Timeout: 900` in `tabcam_infra/ocr.yaml`: 45 minutes) fails
  ("Reading the tab failed.", with Read again). The timer is the
  reader's, so it runs while the user is away from the capture; a text
  that comes later still fills in, and then the failure is gone.
- **Gone**: a deleted event's reading state is dropped.
- **Neither** (the web without Premium): it says it can't read here.

The Text view says how it stands when there's no text yet: "Reading the
tab…" (with a spinner); "Transcribing in the cloud: about 1 to 3 minutes
a page. The text appears here when it's done, even if you leave."; "No tab found in the pages. Try rescanning closer and
flatter." or "Reading the tab failed.", with **Read again**; "Reading
tabs needs you signed in.", with **Sign in**; "Reading tabs needs the
Android or iOS app, or tabs.cam Premium."; "Nothing to read: add a scan or
a photo."; or, for an event never read (from before), "Not read yet."
with **Read**. Its log lines start with `TabCam: read tab:`.

### Writing the tab from scratch

When there's no tab and none is on its way (none found, the read
failed, nothing to read, reading not possible here, signed out, or not
read yet; not while "Reading the tab…" or "Transcribing in the cloud"),
the message has **Write it yourself** (a pencil, below Read again or
Sign in). It saves the capture's text as one blank phrase in standard
tuning, its six strings named, `e|` to `E|`, 24 dashes each between
bars, as the user's own text (`tabTextAuto` false: no later read
replaces it, though Rescan still can), and opens the Text view on it,
the cursor on the first string past its name, ready to type
(`blankTab` in `tab_editing.dart`, `TabTextView.writing`). A capture
shared to read has no Write it yourself, and neither has the locked
preview a user without Premium sees in its place (`premiumLocked`).

## On the device

Each page (as scanned, not filtered) is turned upright, scaled to at most
2400 px and made grayscale. Staff lines are found in that image, and OCR
runs on the same image (through a temporary file, deleted after), so their
coordinates agree. Each photo is read on its own, a file of its own; the
texts of the files with tab are joined as [several files](#several-files)
says (one file's alone, two or more each after a divider with its
name). With nothing found, the Text view says so; with a result, it's saved on the
event (and shows in the Text view, if it's open).

## Text tabs

Tabs printed from websites, where OCR reads whole lines (`e|--0--3--|`).
A line is tab when, after an optional string name and bar line, at least 4
characters remain, 80% of them are tab characters (digits, `-`, `|`, `h`,
`p`, `b`, `r`, `s`, `x`, `/`, `\`, `~`, brackets, `.`, `*`, `:`, spaces)
and 30% are dashes. Before the check, OCR's usual misreadings are fixed:
long dashes, `_` and `=` become `-`; `O`/`o` become `0`; `l`, `I`, `!`
become `1`; `S` becomes `5`.

Consecutive tab lines are a staff; other lines (titles, chord names,
lyrics, "Chorus") end it. So does a tab line that starts the next staff
right under it (a page printed from a tab site): one further below than
the staff's strings are apart (more than 1.6 times their median gap: a
blank line, where OCR or the PDF says where lines are), or one with the
staff's first string's name once the staff has four, six or seven lines
(`e|` after `e B G D A E`; a staff naming both its high and low string
`E` stays one). Staves of fewer than four lines are dropped.
The lines are named `e B G D A E` (six lines) or `G D A E` (four, bass),
or kept unnamed for other counts, and every line of a staff ends at the
same column, so the strings line up and a chord's notes sit in one
column:

- **On a grid**, when OCR says where each character is (ML Kit's symbol
  boxes; an element without them has its box shared evenly between its
  characters): each character after the string name and bar goes at the
  column its x implies, measured from the staff's start (the median of
  where its lines' bodies start) in the staff's character pitch (the
  median gap between neighbouring characters). The dashes OCR dropped or
  doubled don't shift the notes after them; the gaps are dashes, a note
  never overwrites another (it takes the next free column), and every
  line is padded with dashes to the longest.
- **Otherwise** (no character positions), each line as read: spaces
  become dashes and the lines are padded with dashes to one length.

## Notations around the tab

The page's other notations are kept with the tab, where they are on the
page: titles, section names, chord names, lyrics. OCR's lines are taken
top to bottom. A line of text is kept when it has a letter and isn't
noise: a web address, a page number ("2", "Page 1/2", "1 of 3"), a
garbled tab line (30% or more dashes) or mostly stray marks (more than
20% characters other than letters, digits, spaces and `# / ( ) ' , . ! ?
: ; & + -`). On text tabs each word goes at the tab's column its position
implies (on the staff's grid, or measured from the tab lines' starts and
letter width), so chord
names stay over the notes they're played on; without positions the line
is kept as read.

Joined: a blank line between two staves and after a staff, none before a
staff (a chord line or a section name sits right above it):

```
Verse
   Am      G
e|-0-------3-|
B|-1-------0-|
...

la la la
```

A page with text but no tab still has no tab (no text tab is made). The
[cloud](cloud-ocr.md#transcription) keeps the same notations.

## Typeset tabs

Books and Guitar Pro printouts: fret numbers sit on drawn staff lines, and
OCR finds only the numbers.

- **Staff lines**: a row of pixels is part of a line when at least 45% of
  it is ink (staff lines cross most of the page, broken only by the
  numbers on them; a row through text is mostly paper). Adjacent rows
  make one line. Lines with about the same gap (within 30%, at most a
  tenth of the page height) form a group; groups of six (guitar) or four
  (bass) are staves. Five-line groups (standard notation) are ignored.
- **Frets**: each OCR word that's a fret (one or two digits, or `x` for a
  mute, after fixing `O`→0, `l`/`I`/`|`/`!`→1, `X`→x) is placed on its
  staff's nearest line, if it's within half a line gap of the staff.
- **Layout**: frets less than half a digit height apart in x form a
  column (a chord). Columns are written left to right, padded to their
  widest fret, with 1–8 dashes before each, by the distance from the
  previous column. Each staff becomes a block like:

  ```
  e|-----3--|
  B|-----1--|
  G|-----0--|
  D|---0----|
  A|-2------|
  E|3-------|
  ```

- **Notations**: OCR's text lines off the staves (more than half a line
  gap away), not made of frets only, and not noise (as above), go between
  the staves by their height on the page, as read.

Text tabs are tried first; typeset layout runs when no text tab is found.

## PDFs

A PDF page (Capture → Document, or Files) is read like a photo, into the
text tab ([lib/recognition/pdf_reader.dart](../tabcam_app/lib/recognition/pdf_reader.dart)):

1. **Its text**, where it has one (a tab printed from a website, a
   typeset book): each page's text and every character's box, from PDFium
   (`pdfrx`, on every platform, the web too), become lines with their
   words and positions ([lib/recognition/pdf_lines.dart](../tabcam_app/lib/recognition/pdf_lines.dart)),
   laid out as a text tab is ([text tabs](#text-tabs), with its
   [notations](#notations-around-the-tab): chord names at their columns,
   lyrics, titles).
2. **A scanned PDF**, with no tab in its text: its pages rendered at
   2400 px (the longer side), on white, and read by the device's OCR
   (Android and iOS; the web has none).

The event's files are read in their order, each on its own (a photo by
OCR, a PDF by its text, else OCR), and their texts joined as
[several files](#several-files) says. A PDF is one file, however many
pages it has: its pages' tabs are joined by a blank line, with no
divider between them. On the web, a
PDF's text is read though photos can't be; a scanned PDF there says that
reading it needs the Android or iOS app, or tabs.cam Premium (not "no tab
found").

With **tabs.cam Premium**, PDFs are read as if their pages were
photographed, everywhere: an event of PDFs only first tries their text on
the device (exact, at once); a scanned PDF, or an event with photos, goes
to the [cloud](cloud-ocr.md#transcription), which renders each PDF page
and reads it as it reads a photo. "Nothing to read" now asks for
a scan, a photo or a PDF.

## Several files

When a capture's text tab is read from **two or more files** (photos,
PDFs) that have tab, each file's part starts with a **divider**, a line
with the file's name, the first file's too; the parts are joined by a
blank line, as before ([lib/recognition/file_dividers.dart](../tabcam_app/lib/recognition/file_dividers.dart),
`joinFileTexts`):

```
―― sheet-1.pdf ―――――――――――――――――――――――――
e|---0---3---|
B|-1---1-----|

―― Page 2 ――――――――――――――――――――――――――――――
G|-2---2b4r2-|
D|-----------|
```

- **The form** (`fileDivider`): two `―` (U+2015, the horizontal bar,
  which Roboto Mono draws), a space, the name, a space, and `―` to 40
  characters in all (two at least, after a long name). It's drawn with
  that bar, not dashes, so nothing reads it as tab.
- **The name** is the file's in the capture's list (`fileLabel`, moved to
  [lib/library/file_label.dart](../tabcam_app/lib/library/file_label.dart)):
  its title if the user named it, else its kind and number ("Page 2",
  "PDF 1"), in the app's language. On one line (line breaks and control
  characters become spaces, runs of spaces one), cut to 60 characters
  ending in `…`; other characters are kept as named. It's text written
  when the tab is read: renaming the file later doesn't change it, and
  nor does reordering, deleting or adding files, though an unnamed
  file's "Page 2" is its place in the list: a text already read isn't
  read again when the pages change ([by itself](#reading-by-itself)), so
  after a reorder its "Page 1" may head what the list now calls "Page 2",
  and a deleted file's part stays. Read again or Rescan writes the names
  as the list has them then. (The [cloud's
  transcription](cloud-ocr.md#in-the-app) collects again when the pages
  change, so its auto text follows them.)
- **Only with two or more**: a text from one file, or from several of
  which only one had tab, has no divider. Texts read before this
  (2026-11-11) have none until read again.
- **Every path**: the device's reading (each photo now read on its own,
  each PDF), Read again and Rescan, Premium's PDFs read here, and the
  [cloud's transcription](cloud-ocr.md#in-the-app), whose per-file
  results the app joins on the device (the server's untouched).
- **Read as text, never as tab** (`isFileDivider`): the string lines'
  test (`isTabLine`, so a name with dashes, `a---b.pdf`, isn't a staff),
  and with it the editing tools (overtype's backspace, the spacer, the
  bar, the lines ending together, the new phrase) and Fix's lining up
  (`reformatTab`); [Cam's necklines](cam.md) (a divider ends a staff like
  a blank line, heads none and is no neckline of its own, so Cam's and
  auto-pass's neckline numbers count staves only); the
  [cloud's auto-correct](autocorrect.md) (its string lines take dashes,
  bars and notes only: a `―` line is text). The red doubts and
  auto-correct's corrections are by line in the whole text: the cloud's
  doubts are moved down past each divider. The file list's text entry
  (images hidden) shows the first line past the dividers. Copy, sharing,
  the download (`<title> tab.txt`) and the card's preview keep the text
  as it is, dividers and all.

## Troubleshooting log

Reading logs each step, in lines starting `TabCam: read tab:` (on
Android: `devbox run android-log`; on the web: the browser's console):
the event's pages and whether the user is signed in; which reading it
takes (cloud for Premium, with the premium status, else on the device and
whether the platform can); per page, the bytes, the prepared image's size
and the drawn staves found, what OCR found (blocks, lines, frets, the
first five lines) and whether it read a text tab, a typeset tab or
neither, with the time taken. A failure is logged with its stack trace as
well as shown. Tokens are never logged.

## Text view

Tabs show in **Roboto Mono**, a fixed-width font shipped with the app
(SIL Open Font License, [assets/fonts/](../tabcam_app/assets/fonts/RobotoMono-OFL.txt);
[`monoFont`](../tabcam_app/lib/screens/mono_font.dart)), so a staff's
strings of the same length end together everywhere, the web included
(it has no system monospace font to use: before, it fell back to a
proportional one and the strings came out ragged). The Text view's tab is
15 px, the review's lines 17 px; the cards' and the list's previews use the
same font.

The event screen's Text view ([lib/screens/tab_text_view.dart](../tabcam_app/lib/screens/tab_text_view.dart)):
the read tab, unwrapped (long lines scroll sideways; the text is at
least the view's width, and at most 1600 px times the [zoom](#zoom)
or the view's, if wider), in a
text editor to fix what OCR got wrong. Edits are saved a second after the
last one, and on leaving, and make the text the user's (no read replaces
it). A read that ends while the view shows fills it in, unless the user
has started editing. Read only for an event shared read only (no editing
tools, no Fix). Sharing is the event screen's **Share** in the app bar.

<a id="column-ruler"></a>**Column ruler**: over the editor's text, a
line numbering its columns, counted from 1: every fifth column numbered,
the number's last figure on its column, a dot on each of the others
(`····5···10···15···20`, [`columnRuler`](../tabcam_app/lib/screens/tab_editing.dart)).
It's in the text's own font, size and letter spacing (the field's:
the theme's bodyLarge under Roboto Mono) and starts at the text's left
margin, so each figure or dot stands over its column; it runs across
the text's whole width, a thin line under it. It scrolls sideways with
the text and zooms with it, and stays at the top as the text scrolls
down. The cursor's column (the character it's before, which overtype
would replace; counted on the cursor's line) is marked, on the primary
container colour; with a selection, none is. To look at: screen readers
skip it, and a tap on it keeps the cursor in the text. Only in the
editor: not in Columns, which is for reading, nor in Fix's review
([lib/screens/tab_text_view.dart](../tabcam_app/lib/screens/tab_text_view.dart),
`_ColumnRuler`).

<a id="zoom"></a>**Notes and the zoom**: round tonal buttons on the
line of buttons above the text, right after the editing tools, side by
side as one group (on a phone, where the tools' last line leaves no
room, on a line of their own; in a view squeezed beside a sidebar,
folded one under another); alone on that line while the text is to
read (Columns or Notes on), and not in Fix's review
([lib/screens/text_zoom.dart](../tabcam_app/lib/screens/text_zoom.dart),
`TextViewControls`). Not in the app bar, which has no room left for
them beside the title. Without the app bar's buttons (the locked
preview) they're on the line's right, before Columns. The line takes at
most half the view's height, and scrolls past it:

- <a id="notes"></a>**Notes** (a note, first): each tap goes on
  to the next way of showing the tab, **frets → notes → intervals →
  frets** (tooltips "Notes: show each fret's note, from the string's
  tuning", then "Intervals: show each note's interval from its chord's
  root, in Roman numerals", then "Intervals: back to the frets"). Notes
  and intervals are filled; the intervals' button shows `IV` instead of
  the note. Both are to read, as Columns shows the tab (the editing
  tools hide, the text can be selected, not edited; pending edits are
  saved first).
  - **Notes**: each fret number is replaced by the note it sounds, in
    sharps (`C`, `C#` … `B`) ([`tabNotes`](../tabcam_app/lib/screens/tab_notes.dart)).
  - <a id="intervals"></a>**Intervals**: each fret number is replaced by
    its note's interval from its chord's root, in Roman numerals so they
    aren't mistaken for frets: `I`, `bII`, `II`, `bIII`, `III`, `IV`,
    `#IV`, `V`, `bVI`, `VI`, `bVII`, `VII` (flats but for the tritone).
    A chord is the notes of a phrase played together (in the same
    columns, on two strings or more), and its root is the note on its
    lowest string: in a B major chord (x24442), the B on the fifth
    string's second fret is `I`, the F#s `V`, the D# `III`. A note
    played alone counts from the last chord's root, which carries on
    from phrase to phrase; before the tab's first chord, from the tab's
    first note (an arpeggio picked from its root reads `I`, `V`, `I`,
    `III`…) ([`tabIntervals`](../tabcam_app/lib/screens/tab_notes.dart)).

  Each string line is tuned by its name at its start (`e|`, `D|`,
  `Eb|`, `F#|`), else by its place in its phrase in standard tuning,
  the high E on top (four lines: a bass's G D A E; five, with a low B;
  seven, a seven-string's low B under the six); more than seven unnamed
  lines stay as they are. The layout stays as close as it can: a name
  narrower than its fret is followed by dashes (`12` on the high E:
  `E-`); a wider one takes the dashes after it (`2`: `F#`), but leaves
  one before a note that follows, so two names don't run together
  (`III-IV`, not `IIIIV`). Where that leaves too little room, the whole
  phrase grows there, every string line by the same dashes, so its
  columns stay lined up. Only between the line's name and its last bar:
  techniques (`h`, `p`, `b`, `r`, `/`, `~`) stay, as does a repeat
  count after the closing bar (`|x3`); a number over 36 isn't a fret.
  The red notes stay red, on their names. With Columns on too, the
  names are what's split. Not kept: the view opens on the frets.
- **Zoom out** (−) and **Zoom in** (+), in that order: the text's size,
  15 px usually, times 50%, 75%, 100%, 125%, 150%, 200%, 250% or 300%,
  one step each, each off at its end. The zoom shows between them,
  `100%` too, so the buttons keep their places as it changes; zoomed,
  tapped ("Back to the usual size"), it's 100% again. A button's zoom
  keeps the top left of what shows where it is, as a text editor's zoom
  does, so the line being read stays in view from its start.
- **A pinch** (two fingers, or a trackpad's), and **Ctrl / ⌘ + the
  wheel**, zoom too, anywhere from 50% to 300%, about where they are
  (in Columns, sideways only in the column they're over), and with
  Ctrl / ⌘ held the wheel doesn't scroll the text (nor the browser zoom
  the page).

The zoom is the text's size, not a picture of it: the editor still
edits, the cursor and the red notes stay where they are in the text, and
the widest lines don't wrap (the editor's 1600 px grow with it). None
is kept: the view opens at 100%, Notes off. There's no Drag to move
(removed 2026-12-16): a drag edits or selects the text, the wheel and
scroll bars move it.

**Doubtful notes in red**: the notes the [cloud](cloud-ocr.md#doubtful-notes)
read with little confidence, likely wrong, are in red, bold, on a light
red background, with no line explaining them (red is clear enough; the
explanation was dropped 2026-10-21). They're kept on the event and sync with it
(`tabTextDoubts`: `[[line, column, note]]`), and a clone keeps them. A
note is red only while it's still where it was read and the same, a whole
note (not part of a longer one): once the user changes it, it's black, and
saving drops it; moving it (inserting before it on its line) does too.
**Tapping** a red note, or right beside it (the cursor landing in it, or
one character to its left or right on its line), clears its mark at once:
the user has checked it. It's dropped from `tabTextDoubts` and saved (the
text's pending edits first), so it's black on every device; not on a
capture shared to read, whose text can't be changed. Marking the text
**Verified** clears them all, for good: the user has checked every note,
so they're dropped from `tabTextDoubts` and saved with the mark, and
unmarking it doesn't bring them back (a text marked Verified shows none
in any case, one verified before this, or on an older app, too); a **Rescan**
that finds a tab replaces them with the text, and the new reading
brings its own. A read on
the device, and a handwritten page the cloud's
[vision model](cloud-ocr.md#handwriting-read-by-a-vision-model) read,
say nothing of how sure they are: their text has none
([lib/recognition/tab_doubts.dart](../tabcam_app/lib/recognition/tab_doubts.dart)).

Above the text, **the editing tools**, on a line of their own
([editing tools](#editing-tools)). **In the app bar**, right of the
title, four buttons (one more in a build that shows Fix): labelled
compact buttons (Columns an icon alone, so it comes first, not
between labelled ones), or on a screen narrower than
900 px (a tablet held upright, a phone) icons with their tooltips
(Columns its two-column icon and Verified a check, filled and in the
primary colour while on); narrower than 600 px the event screen's other buttons
go in a menu too ([event screen](event-screen.md)). In this order:

- **Columns**: a toggle, an icon of two columns side by side alone even
  on a wide screen (Material's two stacked bars, `view_agenda`, turned
  upright: its column icon has three; a round button, tonal and the
  icon outlined while off, filled while on, so the app bar keeps the
  title's room; tooltips "Columns: show the tab in two columns, split
  in half" and "Columns: back to one column, to edit") showing the tab split in half, the first half on the left
  and the second on the right, side by side with a thin line between
  them, to read a long tab without scrolling down as far
  ([`splitInHalf`](../tabcam_app/lib/screens/tab_editing.dart)). A
  line starting with `#` (spaces before it allowed) is the user's
  break: the second column starts at it (of several, the one nearest
  the middle; one among the first three lines with text, the tab's
  heading, isn't a break, so the first title stays in the first column
  and the second title starts the second). Without
  one, the break is at the line nearest the middle that doesn't cut a
  phrase: after a blank line where there is one, else between two
  lines that aren't both string lines, and only failing both at the
  middle line; the blank lines at the break are dropped. The line
  between the columns is a handle (a grip on it, the resize cursor
  over it; `SplitHandle`): dragged sideways it gives one column more
  of the width and the other less, each keeping 80 px at least, and a
  double tap puts it back in the middle. It stays over the view as the
  columns scroll; not kept, so Columns opens split in the middle again.
  The columns scroll down together; each one's long lines scroll
  sideways on its own. The red
  notes stay red. It's for reading: while it's on the editing tools
  hide, the text can be selected but not edited, and the dictionary's
  **+** says the text can't be changed now; the edits pending are saved
  when it's turned on. Off during Fix's review. Not remembered: the
  view opens in one column. Also on an event shared read only.
- **Copy**: the text, to the clipboard ("Tab copied"); with notes
  selected ([selecting](#selecting)), just them ("Selection copied"), a
  vertical selection a line of it per line.
- **Fix**, hidden for now (shown only in a build with `TABCAM_FIX=true`,
  see [auto-correct](autocorrect.md#hidden-for-now)): lines the tab up (each staff's strings named, bars lined up,
  every string ending together), for everyone; then, with Premium,
  [auto-correct](autocorrect.md): the song's tab found online proposes
  corrections, which the user reviews per note.
- **Rescan**: replaces the text with a new reading of every photo and
  PDF in the capture. **Off while the text is Verified**, so a checked
  tab isn't read over: its tooltip then says "The text is verified:
  unmark Verified to rescan". It asks "Rescan the pages?" ("Every photo
  and PDF is read again. A tab found replaces the current text, even if
  you edited it; if none is found, the text is kept.", **Cancel** /
  **Rescan**), then reads every page again
  (`readSoon(id, replace: true)`, which reads again too; with Premium,
  in the cloud). The text stays until the read ends: meanwhile the Text
  view spins (a progress bar, "Rescanning the pages…" and after it a
  timer counting from the confirming tap, m:ss, h:mm:ss from an hour,
  in figures of one width), and the text, Fix, Rescan and Verified
  wait. Only once a tab is found does it replace the text, as a read of
  its own (`tabTextAuto`), clearing the old doubts. If the read finds no
  tab, fails, or can't run (signed out, no OCR here), nothing changes.
  **When it ends**, either way, a soft **ding** plays
  ([the ding](#the-ding)) and a message says how long it took:
  "Rescanned in 0:42." when a tab replaced the text, else "Rescanned in
  0:42." followed by why and "The text was kept.". Shown only when the
  event has photos or PDFs to read and the app can read them, and not
  on an event shared read only.

  <a id="the-ding"></a>**The ding** (`lib/sound/`): about 0.7 s, a
  bell-like E6 (1318.5 Hz) with its octave and a fainter partial at 2.76
  times, each dying away, at most 0.3 of full scale; made in the app
  (`dingSamples`, `dingWav`: a 16-bit mono WAV at 44.1 kHz), so it's the
  same everywhere and ships with no sound file. Android plays it as a
  notification sound (`MediaPlayer`, `USAGE_NOTIFICATION_EVENT`): at the
  notification volume, quiet on silent, vibrate or Do Not Disturb, and
  taking no audio focus. iOS plays it as a system sound
  (`AudioServicesPlaySystemSound`): quiet with the ring / silent switch
  on silent, the app's audio session untouched. Both through the method
  channel `tabcam/sound` (method `ding`, the WAV's bytes; the native
  side writes it to its cache or temporary folder). The web plays it
  through Web Audio: the dialog's Rescan tap wakes the page's
  `AudioContext` (Safari plays sound only from a tap's handler), the
  ding plays when the read ends, and the context sleeps again after it;
  if the browser won't wake it, nothing plays rather than a late ding.
- **Verified**: a toggle marking the reading correct once the user has
  checked it: tonal like Copy while off, filled and ticked while on;
  tapping it again unmarks it. Saved at once. Marking it clears the red
  notes for good ([doubtful notes](#text-view)). The mark is kept on the
  event and syncs with it (`tabTextCorrect`), and a clone keeps it. The
  event still opens on its list of files (Text shows the tab). No read, on the device
  or in the [cloud](cloud-ocr.md), replaces a text tab marked correct. On
  an event shared read only the mark is shown (when set) but can't be
  changed.

<a id="editing-tools"></a>**Editing tools**, on their own line above
the text, round outlined icon buttons, all the same size (none while
Fix's review shows, or on a capture shared read only). They keep their
full size: where the line is too narrow for them they go on to a second
line rather than shrink. On a screen narrower than 600 px they sit
closer (4 px apart) and each one's tap area is its 40 px button (a tool
written as text, `++` or `|>`, fits its text in an icon's 24 px box), so
on a 390 px phone the first eight fit on the first line and the last
five go on a second. The locked preview keeps
Copy and Verified on this line, on its right, scaled down and greyed
under the Premium card
([lib/screens/tab_editing.dart](../tabcam_app/lib/screens/tab_editing.dart)):

- **Overtype**, first, set apart from the edits: a toggle (off by
  default, so typing inserts; filled while on, outlined while off; tap
  to switch to overtype), its keyboard icon's tooltip saying which
  mode. On, typing
  replaces the characters after the cursor on its line instead of
  pushing them right, and backspace on a line of a phrase leaves a
  dash, so the columns stay lined up. Enter still breaks the line.
- **Vertical selection** (a selection-rectangle icon), beside it, set
  apart from the edits too: a toggle (off by default, not remembered;
  filled while on), its tooltip saying which: "Vertical selection: a
  drag selects the same columns on every line" or "Line selection: a
  drag selects the text line by line". See [selecting](#selecting).
- **Select all** (a select-all icon; tooltip "Select all (⌘A)", Ctrl+A
  off Apple's systems): the whole text; with vertical selection on, as
  a block of every line and column.
- **Select phrase** (a lines icon; tooltip "Select the phrase; again,
  the next one too (⌘L)", Ctrl+L off Apple's systems): with nothing
  selected, the phrase the cursor is on (or else the next one below
  it, or failing that the last one above); with a selection, the
  phrases it reaches, whole; when it's just them already, the next
  phrase below too, each press adding one ("No more phrases below" at
  the last; "There's no phrase to select" in a text with none). Whole
  lines, first to last; with vertical selection on, as a block.
  Both selections put the focus in the text, so the selection shows and
  the keys go there.
- **−** and **+**: the fret number under the cursor (or just before it),
  one or two digits, goes down or up by one (15 + → 16, 5 + → 6), from 0
  to 99. Going from 9 to 10 takes the dash after it, from 10 to 9 leaves
  one, so the notes after it keep their columns. The cursor stays on the
  number, for the next press. With no number there, it says to put the
  cursor on one. With notes selected, every fret number the selection
  takes on its string lines (whole or in part; not "Verse 2" or a
  "Capo 3" line) goes up or down together, the selection kept for the
  next press; when one would go below 0 or past 99, none does ("A
  selected note can't go further: frets go from 0 to 99"), so a riff
  keeps its shape; with none, "There are no notes in the selection".
- **++** and **−−**: the note under the cursor (or just before it) moves
  to the string above (++) or below (−−), in the same column, cycling
  within its staff (the string lines next to each other): up from the
  first string is the last, down from the last the first. A string whose
  spot holds another note is skipped. Dashes fill the room it leaves, a
  string line too short to reach the column is lengthened with dashes,
  and the cursor follows the note. With no note there it says to put the
  cursor on one; with no other string free there, it says so. With
  notes selected, every note the selection takes on its lines of dashes
  moves a string together: all lifted first, so they don't block each
  other (two notes in one column swap strings), then each put down, a
  string holding a note that isn't moving skipped. When one has no
  string with room, none moves ("No string has room there for every
  selected note"). A vertical selection follows them: its columns, on
  the lines they went to, for the next press; a line selection stays.
- **|**: a bar line across the staff at the cursor's column. A `|` goes
  into every string of the staff the cursor is on, at that column,
  pushing the rest of each string right by one, so the columns stay
  lined up. A string too short to reach the column is lengthened with
  dashes and the new bar becomes its closing bar. The cursor ends just
  after the new bar. With the cursor off the strings, it says to put it
  on a string line. With a selection, on its string lines alone (not
  the phrase's others), at its first column (a vertical selection's
  left edge, or where the selected text starts): to put back a bar some
  lines lost. The selection moves right with what it had.
- **=**: a spacer, a dash down the phrase at the cursor's column. A `-`
  goes into every line of the phrase the cursor is on, at that column,
  pushing the rest of each line right by one, so the columns stay lined
  up; each press adds one more. A line that ends before the column (or
  the cursor in its closing bar) gets its dash at its end, before its
  closing bar, and none goes into a line's name or opening bar (`e|`).
  The cursor ends just after the new dash, still before the note it was
  before. With the cursor off the lines, it says to put it on one. With
  a selection, on its lines alone, at its first column, as | does: to
  push a few lines that were read a column short back in line. With no
  line of a phrase in the selection, "The selection has no string
  lines".
- **|>**: every phrase's lines end together, at the last end. In each
  phrase of the text, every line is padded with dashes to the longest
  one, before its closing bar, and every line gets the phrase's closing
  bar (the longest run of `|` ending one of them), so the bars at the
  end line up; trailing spaces go. The cursor stays where it was on its
  line. When they already end together it says so; with no phrase, that
  there are no strings to line up.
- **<|**: every phrase's lines end together, at the first end. In each
  phrase, every line is cut to the shortest one (the dashes before its
  closing bar go), and every line gets the phrase's closing bar, as with
  |>. A note is never cut: where one stands past that end, the lines end
  together one dash after the last note (right after it when its line
  had no dash there). The cursor stays where it was on its line, or goes
  to the new end when what it was on was cut. The same messages as |>.
- With a selection, **|>** and **<|** end only its lines together: each
  phrase's lines among them, the rest of the text as it was (Select
  phrase, then |>, lines up that phrase alone). The selection stays.
- **New phrase** (a list-add icon, last): an empty six-line phrase in
  standard tuning, `e B G D A E`, each line its string's name, a bar,
  dashes and a closing bar, 80 characters in all. It goes under the
  cursor's line, or under its whole phrase when the cursor is on one,
  with a blank line between it and the text around it, and the cursor
  ends on the new first line, after its bar. With a selection, under the
  phrase of its last line.
- Here a phrase is the lines of a staff next to each other: a line with
  three dashes or more, or a string's name and a bar (`B|-5|`, too short
  for three dashes).

<a id="selecting"></a>**Selecting**
([`TextBlock`](../tabcam_app/lib/screens/tab_editing.dart),
`selectionSpans`): with notes selected, the editing tools above, and
Copy, work on them alone; with just the cursor, as above, at the
cursor. A selection made as in any text (a drag, Shift and the arrows,
a double click; a long press and the handles on a phone) is a **line
selection**: from where it starts to where it ends, the lines between
whole. It counts while the text has the focus, where it shows (a
selection left behind in a text that lost the focus doesn't).

With **Vertical selection** on, the same gestures select a **block**:
the selection's start and end are opposite corners, and on every line
from the first to the last the block takes the same columns, between
the two (at least one column: a drag straight down takes the column
right of where it started). The block is drawn in the selection's
colour, the red notes in it keeping their red, and the field's own
selection is hidden. It stays drawn when the text loses the focus, and
the tools still work on it then. A tap (just the cursor) ends it.
Turning the toggle on makes what's selected a block; off, the field's
selection (from the block's first corner to its last) shows again.

- **Typing over a block** (a key, a paste, Backspace or Delete) goes on
  each of its lines, in place of its columns: with Overtype on, the
  columns stay put (what's typed is padded with dashes on a line of a
  phrase, spaces elsewhere, or takes the dashes after it; Backspace
  leaves dashes); off, the rest of each line closes up or moves right.
  A paste of several lines puts one on each line of the block, in
  order; one line goes on all of them. The cursor ends after what went
  on the first line.
- **⌘C** and **⌘X** (Ctrl off Apple's systems), and the field's menu's
  Copy and Cut on a phone, copy the block a line of it per line (Cut
  then clears it, as Backspace); the menu's Select all selects a block
  of everything.

**Keys** in the text (on any keyboard, the web too): **⌘A** (Ctrl+A off
Apple's systems) is Select all and **⌘L** (Ctrl+L) Select phrase, the
buttons' work; with Shift, Alt or the other modifier held, they're the
field's or the browser's. The view takes them before the field does (on
the web the field leaves ⌘A, ⌘C and ⌘X to the browser, which would
select or copy the text from the block's first corner to its last).
The [keyboard shortcuts](keyboard-shortcuts.md) overlay lists ⌘A and
⌘L.
- The keyboard offers no suggestions or autocorrection, and dashes and
  quotes aren't made "smart".
- The arrow keys move the cursor as in any editor, and pressing a tool
  (or Copy, Rescan, Verified) keeps the keyboard focus, and the cursor,
  in the text: the whole line of buttons is part of the text field's
  tap region (`TextFieldTapRegion`), so on a computer, where a click
  outside the field unfocuses it, the next keys still go to the text.

**From the dictionary**: with the [dictionary](dictionary.md#writing-in-the-text)
open beside the text, a chord's or a scale's **+** writes it in the
text as tab, at the cursor's phrase or in a new phrase under it.

**Following a PDF**: the play-along sidebar beside the text
([Cam](cam.md#playing-along-with-a-file)) lists the capture's PDFs under
**Follow a PDF**, exactly as [Cam's](cam.md#following-a-pdf) does: a tap
opens the PDF in a pane on the left of the text, with the draggable
separator, its name and ✕; tapped again, or ✕, hides it. It's how the
reading is checked against the page (the Review button, which showed
the scanned photos and PDFs beside the text, was dropped 2026-10-29).
The sidebar, and ♫, are there whenever the capture has a PDF, playable
files or not; the capture's photos aren't listed.

**Notation sheet**: when the capture has recordings, videos, links or
PDFs, the play-along sidebar beside the text
ends, under the mini player and the list of files, in a quick sheet of
how techniques are written in tab. It starts folded: only its heading,
"Tab notation" with a small up arrow (tooltip "Show the tab notation"),
along the sidebar's bottom edge; a tap anywhere on it opens the sheet
under it, the arrow turned down ("Hide the tab notation"), and a tap
again folds it. Not kept: each Text view opens it folded. Open, it
shows each symbol in the tab's font beside the technique's name only, with no explanation: `5h7` hammer-on, `7p5`
pull-off, `5_7` slur, `5/7 7\5` slide, `7b9 r7` bend, release, `7(9)`
bend (in tab, parentheses are for bends: no ghost notes in them), `7~`
vibrato and `x` ghost note / palm mute; then, under a small **Tip**
(Spanish "Consejo", Portuguese "Dica"), how the text's headings are
written: `#` title, heading 1 and `##` heading 2 (a `#` line is also
where Columns, above, starts its second column). Spanish and Portuguese keep the
English names guitarists use (hammer-on, pull-off, slide, bend, release),
with "ligado" for the slur and "nota fantasma" for the ghost note
(`NotationSheet`, [lib/screens/tab_notation.dart](../tabcam_app/lib/screens/tab_notation.dart)).
Open, it takes at most 30% of the sidebar's height: taller, as in a phone's
narrow sidebar where its lines wrap, it scrolls, so the player above
keeps room for its buttons.
It's the Text view's only: Cam's and a PDF's sidebars have none.
