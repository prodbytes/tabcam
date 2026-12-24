# Navigation

As in Presence: a **bottom navigation bar** flips between full-screen
tabs, and a compact **app bar** on top names the open one
([lib/screens/home_screen.dart](../tabcam_app/lib/screens/home_screen.dart)).

- **Bottom navigation bar** (a Material `NavigationBar`): one destination
  per tab, an icon over its label, in order:
  - **Home**: the events ([library](library.md)).
  - **Capture**: makes a new event (below).
  - **Profile**: the account ([sign-in and cloud sync](cloud-sync.md#signing-in))
    and About. Signed in with a Google photo, its icon is that photo
    (24 dp), ringed in the accent color while open, with the tooltip
    "Signed in as <name> · <email>"; otherwise a person icon.
  - The open tab is marked by color only: its icon filled and its label
    bold, both in the theme's primary (amber); the others outlined, in
    the secondary text color; no pill behind the icon. Flat, 64 dp, every
    label shown, a hairline above it (the theme's `navigationBarTheme`).
  - Signed in only (signed out, there's only the welcome, below); tabs
    keep their state (the list's scroll) while another is open.
- **App bar**: the open tab's name on the left, bold (22 sp, weight 700):
  "tabs.cam" on Home, "Capture", "Profile". On Home only, at its right,
  **Dictionary** (a book icon) and **Metronome** (a stopwatch icon), as
  on every file viewer: they open the [dictionary](dictionary.md)'s and
  the [metronome](metronome.md)'s sidebars beside the captures (below).
  Two icons leave the title its room on any phone, so Home has no
  **More** menu. Capture and Profile have no buttons: what was there
  (Import photos, About, the cloud button) is on the tabs.
- **The sidebars on Home**: open, they're at the right of the captures
  (the dictionary's, or its panel turned under them, left of the
  metronome's), between the app bar (and the Premium banner, across the
  top) and the navigation bar, which they never cover. They're the same
  sidebars as everywhere, app-wide: open on Home, they're open in the
  capture opened from it, at the same widths, and the other way round.
  On Capture and Profile they don't show (those tabs span the screen)
  but stay open, to show again back on Home; the metronome stops there,
  as when leaving any screen that has it, and when a screen without it
  opens over Home (a capture link loading, or unavailable).
- An event opens over the tabs as its own screen ([event screen](event-screen.md)),
  with a back button. A file's screen, the video editor and Cam open
  over it the same way, but a take's Edit in Cam opens no screen: the
  take takes the camera's place in Cam's own view, whose back button
  then puts the camera back, and only then closes Cam
  ([Cam](cam.md#editing-a-take-from-the-sidebar)). Nor does the video
  editor's **Rec over this** (its controls' Rec): the camera takes the video's place in the
  editor's own view, the video playing along, and its back button puts
  the edit back, and only then closes the editor
  ([video edit](video-edit.md#rec-over-this)).
- Messages show at the top, just under the app bar, covering neither the
  app bar's buttons nor the bottom navigation bar, which stay where they
  are ([messages](messages.md)).

## Signed out: the welcome

In a build with sign-in, a user who isn't signed in sees only the
**welcome** ([lib/screens/welcome_screen.dart](../tabcam_app/lib/screens/welcome_screen.dart)):
tabs.cam's name, what it does and that signing in starts it ("your
captures are kept on every device you sign in on"), the sign-in buttons
(Google's, and Apple's where it's offered), a sign-in error under them,
a progress line while a saved session is restored at launch, and
**Privacy policy**. No tabs, no Capture, no Profile: tabs.cam's features
are for signed-in users, except a capture's link with its key: it opens
that capture, read only, instead of the welcome, with **Sign in** to go to
the welcome ([opening a link](sharing.md#opening-a-link)), and without
the tools (Dictionary, Metronome, the keyboard shortcuts' help), which
are signed-in users' too. Signing in opens
Home (where a capture's link, opened signed out, then opens); signing out
goes back to the welcome.

### The one-click sign-in, top right

Signed out, every screen offers a sign-in in one click at its top right
([lib/screens/quick_sign_in.dart](../tabcam_app/lib/screens/quick_sign_in.dart)):
the welcome (where an app bar's last button would be, above its own
buttons), and a capture or a file opened by its link (the last button of
the app bar, also while the capture opens or when it can't). One tap
signs in where the user is; signed in, it's gone. It signs in with one
provider: on the web Google's own button (Google's popup), on Android
Google's (the "Sign in with Google" sheet), on iOS Sign in with Apple
(Google where Apple isn't offered); with email alone there's none (a
code to type isn't one click), and the other ways in stay on the welcome.
On a phone (under 600 dp) it's the icon alone (Google's logo on the web,
the sign-in icon on Android, Apple's logo on iOS), its name as a tooltip.

On the web, Google's **One Tap** (FedCM; the browser shows it at the top
right on computers, as a sheet at the bottom on phones) is offered too:
at launch (not when a [session](sessions.md) is restored), and again each
time the user is signed out (signing out, a session ending), once the
sign-out is done: Google then asks before signing anyone in, so it never
signs the user straight back in. Closing it is no error; the browser
waits a while before showing it again (FedCM's cooldown), and the button
stays.
Captures already on the device stay there, and are the user's once they
sign in. A build without sign-in set up has no welcome: the app is as it
was, on the device only.

## Coming back where the user was

A reload (the web) or a restart (the apps) opens where the user was:
the tab, and the capture that was open over it, on its Text view or its
list of files, and the file (and the video editor over it) or
[Cam](cam.md) open over that, if one was
([lib/screens/place.dart](../tabcam_app/lib/screens/place.dart)). Each
move updates the place: switching tabs, opening or closing a capture
(Clone's copy, opened in the original's place, too), switching Files
and Text, opening or closing a file (and Rotate, which gives the file a
new ID), opening or closing the video editor over it, opening or
closing Cam. A capture opened over another from the
[dictionary's search](dictionary.md#my-captures) is the place while
it's open; closed, the place is the one under it again. Signed in, the
user stays signed in through it ([sessions](sessions.md)).

**Cam after a reload**: the capture opens on its view, then Cam over it,
as soon as the service says the user has Premium (until it answers, Cam
would open as its preview, so it waits, 30 s at most). Without Premium,
with no answer in time (signed out, say), on a capture the user can't
add to, or if the user moved on meanwhile (a file opened, the capture
closed), Cam doesn't open and the place forgets it. A build without the
service opens it at once. The camera opens as when Cam's button is
pressed: the browser asks for it again only if it doesn't remember it
was allowed. What was going on in Cam (the phrase, a take, the song
playing along, a take edited in Cam's view) isn't kept: Cam opens on
the camera, as it does from the capture (a take's edit is kept with
the take as it's made, [video edit](video-edit.md#in-cam)). Its
preview (no Premium) isn't kept either.

- **The apps** keep it on the device (the library's `place` meta file,
  not synced), saved half a second after each move.
- **The web** keeps it in the page's address, at once
  (`history.replaceState`, adding no history entry; the library there
  is only in memory, so the device can't keep it). Its parameters:
  `tab` (`capture` or `profile`; none on Home), `open` (the capture's
  ID), `view` (`text` or `files`), `file` (the file's ID), `edit` (`1`
  with the video editor open over the file) and `cam` (`1` with Cam
  open), as in
  `https://tabs.cam/app/?open=<capture>&view=text&cam=1`. Only the
  query changes: the site's base (`/app/`, on prod, RC and the local
  site), its other parameters and Flutter's fragment stay. A capture's
  link's `c`, `k`, `f` and `e` ([sharing](sharing.md#opening-a-link)) stay
  only while it's the link the page opened at and no capture has opened
  yet (a link still waiting, or one opened read only); then they leave
  the address for good, so its key isn't left there. A sign-in email's
  `signin-code` (used once, at launch) leaves at the first move. The
  browser's back button closes what's open (Flutter's own history
  handling, which first shows the page's first history entry's address
  again, the link it opened at say): the place is written over that at
  once, so neither a link's key nor an older place comes back, and Back
  over a screen the place doesn't follow leaves it as it was (Back over
  Cam closes it, and `cam` leaves the address; with a take edited in
  Cam's view, Back first puts the camera back, Cam staying open; with
  the camera on from the video editor's Rec over this, Back first puts
  the edit back, the place unchanged). The
  same address in another tab of the same browser (signed in as the
  same user) opens the same place.

At launch the place waits for the library and, signed in, for the first
sync pass (on the web, a reload brings the user's captures down again):
the capture opens as soon as it's there. If a pass that works doesn't
bring it (deleted since, or not the user's), Home stays, on the tab,
with no message, and the place forgets it; a pass that fails (offline)
keeps it waiting for the next. If the user moves on meanwhile (another
tab, a new capture, a screen opened over Home), it doesn't open over
that, and the place forgets it too. A capture's link opening at launch
wins over it.

## Capture

- **Scan**, a large button: the camera, through the
  [document camera](scanning.md) (it finds, straightens and cleans the
  page, several in a row; on the web, tabs.cam's camera screen), with a
  line saying so. Document opens the file chooser for PDFs, Photos &
  videos the photo album, Files the file chooser, Link the link dialog.
- **Add**, each a card:
  - **Search**, first ("A song's videos, tabs and captures"): a capture
    started from a search. It opens the [dictionary](dictionary.md)'s
    search on a screen of its own, titled "Search" (the same field,
    focused, and the same results: the user's own captures, tabs.cam's
    public ones, YouTube's videos and Cifra Club's tabs, or a chord or a
    scale; with the same search as the dictionary's sidebar, and no
    title row of its own: Back closes it). Each YouTube video and Cifra
    Club song has the **+** ("New capture with this"): it closes the
    screen and makes a new capture of that link, as **Link** does with
    the result's address and title (a Cifra Club page is imported beside
    it as a PDF to read). A capture found among the user's opens over the
    search, a public one as its link does
    ([`CaptureSearchScreen`](../tabcam_app/lib/screens/capture_search.dart));
  - **Document**: PDF files (the file chooser offering only
    `.pdf`); each PDF is a page the event screen shows as the document;
  - **Photos & videos**: from the photo library;
  - **Files**: image and video files;
  - **Link** ("A lesson, a backing track, a video"): an address and an
    optional title, which then also names the event
    ([adding](scanning.md#adding-to-an-event) has the details).
- Under them, the note on whose tabs go in tabs.cam (`OwnTabsNote`, only
  here, where tabs are added; not on Home): "tabs.cam is for musicians practicing with their own tabs. Only add what you have the right to use: tabs you wrote, your teacher's, ones you bought, or ones free to share."

Each makes a new event. Its title: a search's result, the video's
title or the song's "title – artist"; an upload (Document, Photos &
videos, Files, or files dropped on Capture), the name of the first file
picked that has a real one, without its extension (`Lesson 3 - alternate
picking.mp4` is "Lesson 3 - alternate picking"; a zip's own name, not its
files'); a Link, its title; else (a Scan, or only made-up names)
`Tab YYYY-MM-DD HH:MM`. A made-up name is a picker's or a camera's
(`MediaPick.madeUpName`): `image_picker_…` (photos from the iOS photo
library), `IMG_1234`, `VID_20261030_101500`, `VID-…-WA0001`, `PXL_…`,
`Screenshot … at …`, a date and time, digits, a UUID. A video from the
photo library keeps its name on Android, iOS and the web, so a lesson's
names its capture. It goes to **Home**, where it's first in the list (unless **Sort by** puts it elsewhere), scrolled to
and outlined for 3 seconds, with a message at the top, "Saved "<title>" (2 pages)"
(or "1 video, 1 link", ...), and **Open**, which goes by itself after 6
seconds ([messages](messages.md)). Cancelling does nothing;
picked files that aren't photos or videos are left out, with a message
saying how many.

**Dragging files** (from the desktop or a file manager) onto the Capture
tab makes a new event of them, as **Files** does: while they're over it,
it's outlined with "Drop files to add"; dropped folders are left out
with the others. On the web, macOS, Windows, Linux and Android
(`desktop_drop`; [FileDropArea](../tabcam_app/lib/screens/file_drop_area.dart)),
not iOS.

## Profile

The account, up to 560 dp wide: signed out, **Sign in** with what it's
for and the sign-in button; signed in, who (and, with Premium set up,
their [profile](profiles.md#in-the-app): "Profile: huge_wavy_darter",
its roles, and **Linked accounts**; without profiles, the role, "Role:
Premium" or "Role: Free"), the sync status, **Sync now**
and **Sign out** ([sign-in and cloud sync](cloud-sync.md#signing-in)),
and with Premium set up the **tabs.cam Premium** card
([cloud OCR](cloud-ocr.md)), then **Delete account**, which asks first
and deletes the account in the cloud and on the device
([cloud sync](cloud-sync.md#deleting-the-account)); opening the tab checks
again whether the user is premium (the offer is the same in the store
apps, [cloud OCR](cloud-ocr.md#in-the-store-apps)). The same panel opens
in a sheet from Home's Premium banner's **Upgrade**. In
a build without sign-in, a line says so. Then **Language**
([localization](localization.md)): the device's language (the default),
English, Español or Português; the app changes at once. Then **Ask
before deleting**, a switch kept on the device: on (the default), every
delete of a capture or a file asks first; off once a confirm's **Don't
ask again** was ticked, and turned on, they all ask again (it only
turns them on; [delete confirmations](delete-confirms.md)). Delete account asks
whatever it says. Then **Deleted**: what's in the trash, with **Show**
(to restore) and **Purge** (deletes it for good, after asking;
[Deleted and Purge](trash.md)). Then **About**: the app's name
and version (X.Y.Z, or "(development build)"), what it does,
**Privacy policy** (opens https://tabs.cam/privacy in the browser,
[privacy](privacy.md)) and **Licenses**.
Last, until tabs.cam is in the app stores, **Get the phone app**: "tabs.cam
isn't in the app stores yet", and **iPhone** and **Android** links, each
opening a sheet with how to install it from GitHub
([release](release.md#installing-a-release)):

- **Android**: on the phone, open the latest release, download its
  `-android.apk`, allow the browser to install apps the first time, and
  Install (or Update, keeping the events); Google sign-in doesn't work in
  these builds yet. **Open the release on GitHub** opens
  https://github.com/prodbytes/tabcam/releases/latest.
- **iPhone**: the release's iOS app is unsigned, so it's built on a Mac
  with Xcode and Flutter and signed with the user's own Apple account
  (Developer Mode on, trusting the developer the first time; a free
  account's build stops opening after 7 days). **Open the guide on
  GitHub** opens the README's iOS steps.

Only on the web and desktop: the store apps leave it out (the same
binaries go to the stores, which don't allow pointing to other installs).
[install_links.dart](../tabcam_app/lib/screens/install_links.dart).
