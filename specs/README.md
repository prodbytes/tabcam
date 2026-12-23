# tabs.cam — software specification

The current specification of the product, one file per feature. Update the
feature files a request changes, and add a file when a request adds a
feature. [requests.md](requests.md) holds the history of requests that shaped
it.

## Product

tabs.cam is a camera app for guitar tabs, in the style of document camera
apps (Adobe Scan, CamScanner), made for tablature. Point the phone at a tab
and it finds the page, straightens it and cleans it up. tabs.cam can then
read the tab into editable plain text and share it as a read-only link
(and download a zip of its files). Signed out, the app is a welcome and the
sign-in buttons only, with a one-click sign-in at the top right of every
screen (and Google's One Tap on the web); everything else is for
signed-in users (with Google, or with Apple on iOS). Signing in
also syncs the user's events with the cloud, so they're on every device
the user signs in on. With tabs.cam Premium, scans are also transcribed in
the cloud as they sync.

**Who it's for**: musicians practicing with their own tabs (tabs they
wrote, their teacher's lesson sheets, books and printouts they bought,
tabs free to share). tabs.cam comes with no songs, tabs, sheet music or
lyrics and fetches none: everything in it is what its users capture or
add, in their own accounts, and they must have the right to use it. The
app says so where content is added ([library](library.md),
[Capture](navigation.md#capture)), and so do the store listings and
review notes ([app stores](app-stores.md)).

## Features

**App**

- [Navigation](navigation.md): as Presence's, a bottom navigation bar
  with Home (the events), Capture (Scan with the camera; Add a
  document (PDF), photos & videos, files or a link) and Profile (the account, the language, Ask before deleting, Deleted (the trash: restore or purge), About, and how to install the phone app from GitHub).
- [Messages](messages.md): the app's short messages ("Link copied",
  "Saved … (Open)") show at the top, under the status bar, 42%
  transparent, over the page without moving it or covering the bottom
  navigation bar; one at a time, each gone after a few seconds.
- [Library](library.md): the Home tab, a grid of events (the last opened first, or as Sort by says: alphabetically, say),
  in My captures and Shared with me sections once something is shared, with Rename, Share, Clone (copy on write: the original's files until they change) and Delete; how events are stored.
- [Deleted and Purge](trash.md): nothing is deleted at once: deleted
  captures and files (and the files Rotate or an edit replaced) are
  hidden and kept, on the device and in the cloud, to restore from
  Profile's **Deleted**, until **Purge** there deletes them for good.
- [Delete confirmations](delete-confirms.md): deleting a capture or a
  file asks first, with **Don't ask again** (per kind of delete, kept on
  the device); Profile's **Ask before deleting** brings them back.
  Deleting the account always asks.
- [Scanning](scanning.md): the system document camera (edge detection,
  straightening, several pages), and adding pages, photos, videos, files
  and links.
- [Tab site links](tab-site-links.md): in the web app and on desktops
  (not the store apps), a link to a known tab site
  (Ultimate Guitar, Songsterr, Cifra Club, LaCuerda...) is also imported
  as a PDF print of its page, read for tab; fetched on the device (on the
  web, by the cloud, for Premium only).
- [Studies](studies.md): an optional study per capture, to group related
  ones, set from the open capture's rename dialog; Home's study chips
  (only once one is set) show one study's captures.
- [Event screen](event-screen.md): one event's files (images, videos,
  recordings, PDFs and links) as a list with previews, Files, Text and
  Add and Cam (the list reorders in place by drag handles), plus Rename,
  Clone and one Share; a tap opens a file alone, with
  its view (Original or Scan), Rotate, Edit, Rename and Delete (those
  four shown to the owner only, never to readers), the play-along
  sidebar beside an image or a PDF, and a recording playing in it with
  the capture's pages and PDFs to follow beside. Text and Cam are
  Premium's: locked, each opens as a preview under the Premium card.
- [Cam](cam.md): record yourself playing along with the tab: the camera,
  the tab under it one neckline (staff) at a time, any key (↓) to the
  next and Backspace / ↑ (← with nothing playing along) to the one before, or a strong nod up / right and
  down / left (Android, iOS); Rec (or the 1 key) adds each take, named by the time it started ("Take 14:32") and listed under its day, to the
  capture, a green / yellow / red level meter beside it (web, Android) that, tapped, sets the input volume, the / key saving it and starting a new one, the . key throwing it away and starting it again, Play plays it back with the tab turning as it did; Play
  along plays one of the capture's recordings, videos or links in a
  frame above the camera, the space bar pausing and playing it (its
  pause, while a take records, stopping the take too), 0
  going back to its start (its section's, count-in included) and ← / → skipping in it (0, space and, outside Cam, 1 work in every screen with the sidebar showing),
  play waiting a 2-second count-in (shown in amber on the progress
  bar's line, with a button to turn it off), and again each time it
  starts over, always while a take records; turns
  of the tab while recording along with a song, with **Auto-pass** on,
  are kept as that file's
  own phrase passes (marked on its player, merged within two seconds at their
  average time), and **Auto-pass** turns the tab there the next time
  through.
- [Dictionary](dictionary.md): a book icon at the top of every file
  viewer, the video editor, Cam and Home (signed in; a capture's link
  opened signed out has no tools) opens a search in a sidebar on
  the right: a chord shows
  its notes and voicings as chord diagrams, a scale its notes on the
  fretboard (both worked out on the device); anything else is searched
  among the user's own captures (on the device, first), tabs.cam's
  public captures, on YouTube and on Cifra Club. Its Rotate button makes it a panel under the screen, the
  necks lying down. A voicing's or a scale's pin pins it to the capture
  open (kept in its event.json, so synced and shared with it), and
  what's pinned shows at the dictionary's end. Every sidebar (the dictionary, the metronome, the
  play-along player and the video editor's, whose tabs are Play along
  and Download) is resizable by dragging its edge, the width kept on
  the device.
- [Metronome](metronome.md): a stopwatch icon beside the dictionary's
  (signed in) opens a metronome in a sidebar: 80 BPM in 4/4 by default, the tempo set
  with −, + and a slider (30–250), the common time signatures (2/4 to
  12/8), a light per beat, Start / Stop; clicks made on the device (Web
  Audio on the web, a looping WAV on the phones), accented on the bar.
- [Keyboard shortcuts](keyboard-shortcuts.md): a keyboard button in the
  app bar of Cam, a capture's and a file's screens and the video editor
  (on the web, computers and tablets), or the **H** key, opens an overlay
  listing that screen's keys. A game controller's buttons press them
  too (✕ Space, ○ 0, □ ., △ /, R1 ←, R2 →, the D-pad the arrows).
- [Video edit](video-edit.md): basic edits of a video from its file
  screen, in a fixed frame like a small video editor's: the viewer on
  top, the editor's sidebar at the right (its Download tab: the master,
  what's drawn on the video, the fades, the song's details; in Cam's
  view beside its Play along tab), shown and hidden by a tune button in
  the app bar (a phone opens it hidden); and docked at
  the bottom, the same dock as under Cam's camera, the controls (Cam's
  six: Rec, which records over the video, Play, Tab…) and the editor's
  line (the time, To the start, To the end, Start here, End here; the
  space bar, Home, End and the arrows) right
  over the rows, on one time axis (a click on it moves the playhead,
  and it plays from there, anywhere in the video), two sound lanes
  mixed: the video opens as its only row, the Take row (the video,
  trimmed by its grips, its own sound's volume and Mute; its name, or
  the Download settings, add a song), and a Song row comes under it
  once there's a song (one of the capture's recordings, videos or takes,
  or a sound file, added to them, placed along the video, or a take's
  own lined up, with its own
  volume and Mute; both sounds drawn in their rows, a zoom to match
  them by eye, the song's delay to the millisecond, and Auto-align,
  which lines the song up with the take by their sounds, or by the
  rhythm with headphones); on the video, a take's tab drawn over it (the Tab
  chip), a title (the capture's name, or typed) fading in at the top
  left, a small watermark that only Premium removes, and fades in from
  and out to black, both sounds with them (3 s each by default, adjustable). The edit is kept with the video (older apps still
  read its sound) and played as it says, no file made; Download makes
  one on the device: the video or the video without sound (MP4), the
  sound only (M4A; WebM and WAV where a browser can't make those), or
  the separate files (a zip of the video without sound and each sound
  lane as a file of its own).
- [Instruments (stem separation)](stems.md): in the video editor, each
  sound lane can be split into its instruments (Vocals, Drums, Bass,
  Other), each with a level and a Mute of its own, from the lane's
  volume popup; a rough split for now (a crossover at 200 Hz and 4 kHz,
  the middle band split by its place in the mix), on the device, which
  Download applies (the preview plays the lane whole).
- [Hidden images](hidden-images.md): the owner hides a capture's photos
  and scans, for everyone; it then shows only the text tab, videos and
  links, and exports leave the images out.
- [Page filters](page-filters.md): Original, and Tab (black ink on white,
  by adaptive thresholding), the default.
- [Tab recognition](tab-recognition.md): every capture read by itself
  into plain-text tab with the page's chords, lyrics and section names
  (Premium's cloud; on-device OCR in builds without the service; nothing
  without Premium), for text tabs
  and typeset tab staves, never over the user's edits or a reading marked
  correct; the Text view, a tab editor (Copy, Rescan and Verified
  in the app bar, the editing tools on their own line, a column ruler over the text; overtype first, then vertical selection (a drag selects a block of columns), Select all (⌘A) and Select phrase (⌘L, again the next one too), − and + on a fret, ++ and −− moving a note across strings, | a bar line and = a spacer dash down the phrase, |> and <| ending every phrase's lines together at the last or the first end, New phrase an empty six-line phrase; with notes selected, the tools and Copy work on them alone; then Notes, Zoom out, the zoom and Zoom in on the same line) where a reading is marked
  verified (the event then opens on it).
- [Auto-correct](autocorrect.md): Fix, **hidden for now** (on only in a
  build with `TABCAM_FIX=true`): lines the tab up, and for Premium Claude
  finds the song's tab online (tab sites first) and proposes corrections,
  which the user accepts or rejects note by note.
- [Sharing](sharing.md): Share copies the capture's link, and for its
  owner shows who can open it, as on YouTube: Public (also found by the
  dictionary's search and search engines), Unlisted (anyone with the
  link) or Private (only the owner); opening a capture's link.
- [Sign-in and cloud sync](cloud-sync.md): optional Google sign-in (and
  Sign in with Apple on iOS) from the Profile tab; signed-in users' events sync both ways with
  their own folder in S3 (Cognito identity pool credentials, no server),
  deletions included; Delete account deletes it all.
- [Sign-in sessions](sessions.md): tabs.cam's own session (the share API's
  refresh token and KMS-signed ID tokens) keeps the user signed in until
  they sign out or leave it unused for a week (90 days at most), whatever
  the provider's hour-long token does.
- [Caching users' files](cdn.md): every object says how to cache it
  (pages a year, JSON revalidated); reads go through the site's
  CloudFront, signed per folder by the share API, and a device cache keeps
  them as the same headers say (files on phones, IndexedDB on the web).
- [Profiles](profiles.md): as in Presence, a user's data belongs to a
  profile (`huge_wavy_darter`), made at their first sign-in; Google and
  Apple accounts link to it with a code (or by the same verified address),
  reach the same captures, and give it all their roles.
- [Encryption at rest](encryption.md): each profile has an RSA key pair
  (its private key wrapped by one KMS key); each capture its own AES-256
  key, wrapped with the profile's public key; the API unwraps it for the
  owner, the people it's shared with and its link's holders.
- [Shared captures](shared-captures.md): a capture is shared by its
  link, read only: only its owner changes it (those shared by email to
  edit before are read only too). What someone it's shared with adds goes
  to their own copy of it, a clone whose files stay the owner's until
  they change (copy on write). A share API (Lambda, DynamoDB, an HTTP API
  with Google and Apple JWT authorizers) keeps the grants and hands out
  read-only credentials for just that capture's folder.
- [Contributions](contributions.md): what readers added to a shared
  capture before adding went to their own copy: files of their own that
  only they and the owner see; the owner publishes the ones they like
  into the capture, for everyone.
- [tabs.cam Premium: Text, Cam and cloud OCR](cloud-ocr.md): Text and
  Cam are Premium's (locked, they open as previews under the Premium
  card, with the offer); premium users' pages
  transcribed in AWS Lambda as they sync (Tesseract, PaddleOCR and
  RapidOCR per string line, voted), the text tab filled in by itself;
  premium is rbacr's `tabcam/premium` role (Substack subscription or
  voucher); the offer, Home's banner and the card on every platform, the
  store apps included.
- [Localization](localization.md): the app in English, Spanish and
  Portuguese, the device's language by default or one picked on the
  Profile tab.
- [App icon](app-icon.md): a scanned tab page with a staff and fret
  numbers, in camera corners; how the platform icons are generated.
- [Platforms](platforms.md): Android, iOS and the web, and what each can do.
- [Index page](index-page.md): the site's front page at
  https://tabs.cam/: a header with the way into the app, and the three
  key features (scan, record, share and play along), each a picture with
  its text in a box over it; for visitors not signed in, as anyone
  signed in goes straight on to the app.
- [Privacy](privacy.md): the privacy policy at
  https://tabs.cam/privacy (linked from the index page and About),
  what it says and what it's based on; the iOS privacy manifest and
  export compliance declaration.
- [Maintenance mode](maintenance-mode.md): administrators switch it on
  with `scripts/maintenance.sh`; the apps then show only a sorry message.

**Development and operations**

- [Development environment](dev-environment.md): devbox, the dev
  container, `devbox services up` and the health monitor, the run scripts.
- [Release builds](release.md): versions, tags and the Release workflow.
- [App stores](app-stores.md): publishing to Google Play and the App
  Store under personal accounts: the status of each step, the Android
  upload key and App Bundle, the store listings in `tabcam_store/` and
  their upload to App Store Connect with fastlane, TestFlight.
- [Deploy](deploy.md): the web app at https://tabs.cam and the
  release candidate at https://rc.tabs.cam (the old names,
  tabcam.nu01.com and rc.tabcam.nu01.com, redirect).
