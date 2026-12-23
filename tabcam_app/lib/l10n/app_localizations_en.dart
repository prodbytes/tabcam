// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Device\'s language';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountSignInIntro =>
      'Sign in to read tabs, share, and have your events backed up on every device you sign in on.';

  @override
  String get accountSignInPremium =>
      'Signed in, tabs.cam Premium reads your scans into text tabs, transcribed in the cloud as they sync, and records you playing along with Cam.';

  @override
  String get accountSignInWithGoogle => 'Sign in with Google';

  @override
  String accountRole(String role) {
    return 'Role: $role';
  }

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutNote =>
      'Signing out keeps your events on this device.';

  @override
  String get accountChecking => 'Checking…';

  @override
  String get accountRolePremium => 'Premium';

  @override
  String get accountRoleFree => 'Free';

  @override
  String get accountRoleFreeUnchecked => 'Free (couldn\'t check)';

  @override
  String get accountSyncOff => 'Not syncing';

  @override
  String get accountSyncing => 'Syncing…';

  @override
  String get accountSyncFailed => 'Sync failed';

  @override
  String accountSyncedAt(String time) {
    return 'Synced at $time';
  }

  @override
  String get accountSynced => 'Synced';

  @override
  String accountSyncUploaded(int count) {
    return '$count uploaded';
  }

  @override
  String accountSyncDownloaded(int count) {
    return '$count downloaded';
  }

  @override
  String accountSyncFailedHttp(String status) {
    return 'Sync failed (HTTP $status)';
  }

  @override
  String accountSyncFailedBecause(String reason) {
    return 'Sync failed: $reason';
  }

  @override
  String get accountSignInAgainToSync => 'Sign in again to sync';

  @override
  String accountSyncClockOff(int minutes) {
    return 'This device\'s clock is off by $minutes min: set it to the right time to sync';
  }

  @override
  String get accountSignInAgain => 'Sign in again';

  @override
  String get accountPremiumCheckFailed => 'Couldn\'t check Premium';

  @override
  String get accountPremiumCheckFailedNow =>
      'Couldn\'t check Premium right now';

  @override
  String get accountPremiumTitle => 'tabs.cam Premium';

  @override
  String get accountPremiumActive =>
      'Text tabs and Cam are yours: your scans are transcribed in the cloud as they sync, and the text tab appears on the event by itself.';

  @override
  String accountPremiumUntil(String date) {
    return 'Premium until $date.';
  }

  @override
  String accountPremiumOffer(String email) {
    return 'Read your scans into text tabs, transcribed automatically in the cloud, and record yourself playing along with Cam. \$10 a month or \$100 a year: subscribe with $email.';
  }

  @override
  String get accountPremiumUpgrade => 'Upgrade';

  @override
  String get accountPremiumVoucher => 'Redeem a voucher';

  @override
  String get accountPremiumCheckAgain => 'Check again';

  @override
  String get premiumSignInToSubscribe =>
      'Sign in, then subscribe to tabs.cam Premium from your profile.';

  @override
  String get premiumTextFeature =>
      'Text is part of tabs.cam Premium: your scans read into a text tab you can edit, copy, verify, download and play along with. With Premium they\'re transcribed in the cloud as they sync, more accurately than on the phone.';

  @override
  String get premiumCamFeature =>
      'Cam is part of tabs.cam Premium: record yourself playing along with the tab under the camera, one line at a time, turned by a key, a pedal or a nod of your head; play each take back with the tab turning as it did.';

  @override
  String get premiumSamplePreview => 'A preview with a sample tab';

  @override
  String get homePremiumBanner =>
      'Text tabs and Cam are tabs.cam Premium features.';

  @override
  String eventPremiumTool(String feature) {
    return '$feature: tabs.cam Premium';
  }

  @override
  String accountPremiumCouldntOpen(String url) {
    return 'Couldn\'t open $url';
  }

  @override
  String get accountPeopleCanEdit => 'Can edit';

  @override
  String get accountPeopleReadOnly => 'Can view and add';

  @override
  String get accountSignInToShare => 'Sign in to share';

  @override
  String get accountSignInAgainToShare => 'Sign in again to share';

  @override
  String accountShareFailedHttp(String status) {
    return 'Sharing failed (HTTP $status)';
  }

  @override
  String get accountShareLink => 'Link';

  @override
  String get accountShareLinkNeedsSync => 'Needs sign-in and cloud sync';

  @override
  String get accountShareLinkDetail =>
      'Opens this capture in tabs.cam, for you and the people it\'s shared with';

  @override
  String get accountSharePdf => 'PDF';

  @override
  String get accountSharePdfHidden =>
      'The text tab and links (the photos and scans are hidden)';

  @override
  String get accountSharePdfDetail =>
      'Every photo and scan in one PDF, plus the text tab and links';

  @override
  String get accountShareText => 'Text';

  @override
  String get accountShareTextDetail => 'The text tab and links, as plain text';

  @override
  String get accountShareTextNone =>
      'No text tab yet: it\'s read after each capture';

  @override
  String get accountShareFiles => 'Files';

  @override
  String get accountShareFilesHidden =>
      'A zip of the videos, recordings, PDFs, the text tab and links (the photos and scans are hidden)';

  @override
  String get accountShareFilesDetail =>
      'A zip of everything: photos, scans, videos, recordings, PDFs, the text tab and links';

  @override
  String accountShareFailed(String error) {
    return 'Couldn\'t share: $error';
  }

  @override
  String get accountExportLinks => 'Links';

  @override
  String get accountSignInNotSetUp => 'Sign-in isn\'t set up in this build.';

  @override
  String accountGoogleUnavailable(String reason) {
    return 'Google sign-in is unavailable: $reason';
  }

  @override
  String get eventCouldntAdd => 'Couldn\'t add';

  @override
  String eventSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files aren\'t',
      one: '1 file isn\'t',
    );
    return '$_temp0 a photo or video, so not added.';
  }

  @override
  String get eventAddedHidden => 'Added. Images are hidden on this capture.';

  @override
  String get eventUpgrade => 'Upgrade';

  @override
  String get eventNotNow => 'Not now';

  @override
  String get eventNothingToRead =>
      'Nothing to read: add a scan, a photo or a PDF.';

  @override
  String get eventReadingTab => 'Reading the tab…';

  @override
  String get eventInCloud =>
      'Transcribing in the cloud: about 1 to 3 minutes a page. The text appears here when it\'s done, even if you leave.';

  @override
  String get eventNoTab =>
      'No tab found in the pages. Try rescanning closer and flatter.';

  @override
  String get eventWriteTab => 'Write it yourself';

  @override
  String get eventCouldntSave => 'Couldn\'t save';

  @override
  String get eventReadAgain => 'Read again';

  @override
  String get eventRescanTitle => 'Rescan the pages?';

  @override
  String get eventRescanBody =>
      'Every photo and PDF is read again. A tab found replaces the current text, even if you edited it; if none is found, the text is kept.';

  @override
  String eventRescanned(String time) {
    return 'Rescanned in $time.';
  }

  @override
  String eventRescanKept(String time, String reason) {
    return 'Rescanned in $time. $reason The text was kept.';
  }

  @override
  String get eventReadFailed => 'Reading the tab failed.';

  @override
  String get eventReadUnsupported =>
      'Reading tabs needs the Android or iOS app, or tabs.cam Premium.';

  @override
  String get eventReadNeedsSignIn => 'Reading tabs needs you signed in.';

  @override
  String get eventSignIn => 'Sign in';

  @override
  String get eventNoTextYet => 'No text yet.';

  @override
  String get eventNotReadYet => 'Not read yet.';

  @override
  String get eventRead => 'Read';

  @override
  String get eventKeepOnePage =>
      'A shared capture keeps at least one file: only its owner deletes the capture.';

  @override
  String eventDeleteLastFile(String name) {
    return '\"$name\" is its only file, so the capture goes with it, to Deleted on the Profile tab: you can restore it there until you purge.';
  }

  @override
  String get eventRename => 'Rename';

  @override
  String get eventClone => 'Clone';

  @override
  String get eventShare => 'Share';

  @override
  String get eventFiles => 'Files';

  @override
  String eventFilePage(int number) {
    return 'Page $number';
  }

  @override
  String eventFileVideo(int number) {
    return 'Video $number';
  }

  @override
  String eventFilePdf(int number) {
    return 'PDF $number';
  }

  @override
  String eventFileRecording(int number) {
    return 'Recording $number';
  }

  @override
  String get eventText => 'Text';

  @override
  String get eventAdd => 'Add';

  @override
  String get eventRotate => 'Rotate';

  @override
  String get eventCouldntRotate => 'Couldn\'t rotate';

  @override
  String get eventDelete => 'Delete';

  @override
  String get eventDeleteFile => 'Delete file';

  @override
  String get eventDownload => 'Download';

  @override
  String get eventDownloadAll => 'Download all';

  @override
  String get eventCouldntDownload => 'Couldn\'t download';

  @override
  String get eventFileMore => 'More';

  @override
  String get eventCouldntDelete => 'Couldn\'t delete';

  @override
  String get eventReorder => 'Reorder';

  @override
  String get eventCouldntReorder => 'Couldn\'t reorder';

  @override
  String get eventViewOriginal => 'Original';

  @override
  String get eventViewScan => 'Scan';

  @override
  String get eventFilterTab => 'Tab';

  @override
  String get eventAddScan => 'Scan pages';

  @override
  String get eventAddScanDetail => 'More tab pages, with the camera';

  @override
  String get eventAddLibrary => 'Photos & videos';

  @override
  String get eventAddLibraryDetail => 'From your photo library';

  @override
  String get eventAddFiles => 'Files';

  @override
  String get eventAddFilesDetail => 'Image, video, audio and PDF files';

  @override
  String get eventAddLink => 'Link';

  @override
  String get eventAddLinkDetail => 'A lesson, a recording, the song online';

  @override
  String eventSharedBy(String owner, String access) {
    return 'Shared by $owner · $access';
  }

  @override
  String get eventReadOnly => 'Read only · What you add goes to your copy';

  @override
  String get eventByLink => 'Opened by its link · Read only';

  @override
  String linkTabImporting(String site) {
    return 'Importing the page from $site…';
  }

  @override
  String linkTabImported(String site) {
    return 'The page from $site was added as a PDF, to read its tab.';
  }

  @override
  String linkTabPremium(String site) {
    return 'Link added. On the web, importing the page from $site needs tabs.cam Premium.';
  }

  @override
  String linkTabFailed(String site) {
    return 'Link added. Couldn\'t import the page from $site.';
  }

  @override
  String get linkSignIn => 'Sign in';

  @override
  String get linkOpening => 'Opening the capture…';

  @override
  String get linkTryAgain => 'Try again';

  @override
  String get linkUnavailable =>
      'This capture can\'t be opened. The link may be wrong, its owner may have deleted it, or you may be offline.';

  @override
  String eventAddedToCopy(String title) {
    return 'Added to your copy, \"$title\"';
  }

  @override
  String eventEditOnCopy(String title) {
    return 'The editor opens on your copy, \"$title\"';
  }

  @override
  String eventCamOnCopy(String title) {
    return 'Cam records into your copy, \"$title\"';
  }

  @override
  String eventClonedAs(String title) {
    return 'Cloned as \"$title\"';
  }

  @override
  String eventCouldntClone(String error) {
    return 'Couldn\'t clone: $error';
  }

  @override
  String get eventName => 'Name';

  @override
  String get eventStudy => 'Study';

  @override
  String get eventStudyHelp => 'Optional: groups related captures';

  @override
  String get eventCancel => 'Cancel';

  @override
  String get eventSave => 'Save';

  @override
  String get eventGateReadTabTitle => 'Sign in to read tabs';

  @override
  String get eventGateReadTabDetail =>
      'Reading a tab into text needs you signed in.';

  @override
  String get eventGateShareTitle => 'Sign in to share';

  @override
  String get eventGateShareDetail => 'Sharing needs you signed in.';

  @override
  String eventGateBody(String detail) {
    return '$detail Signed out, you can still scan and add to your captures; they stay on this device.';
  }

  @override
  String get eventSignInGoogle => 'Sign in with Google';

  @override
  String get eventNoCamera => 'No camera found.';

  @override
  String get eventCameraNotAllowed =>
      'The camera isn\'t allowed: let tabs.cam use it in the browser\'s site settings.';

  @override
  String eventCameraFailed(String error) {
    return 'The camera failed: $error';
  }

  @override
  String eventCouldntTakePicture(String error) {
    return 'Couldn\'t take the picture: $error';
  }

  @override
  String eventDiscardPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return 'Discard $_temp0?';
  }

  @override
  String get eventKeepScanning => 'Keep scanning';

  @override
  String get eventDiscard => 'Discard';

  @override
  String get eventScanTitle => 'Scan';

  @override
  String eventPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get eventFlipCamera => 'Flip camera';

  @override
  String get eventCam => 'Cam';

  @override
  String get camRec => 'Rec';

  @override
  String get camStop => 'Stop';

  @override
  String get camRecKey => 'Rec (.)';

  @override
  String get camStopKey => 'Stop · new take (/ or ,) · redo (.)';

  @override
  String get camRedo => 'Redo';

  @override
  String get camRedoTip =>
      'Redo (.): throw this take away and record it again from the start, its 2 s count-in first';

  @override
  String get camNewTake => 'New take';

  @override
  String get camNewTakeTip =>
      'New take (/ or ,): keep this take and record the next from the start, its 2 s count-in first';

  @override
  String get camNewTakeIdleTip =>
      'New take (/ or ,): record a take with the song from its start, its 2 s count-in first';

  @override
  String get camMicChoose => 'Microphone';

  @override
  String get camMicLevel => 'Microphone level: tap to set the input volume';

  @override
  String get camMicGain => 'Input volume';

  @override
  String camMicGainDb(String db) {
    return '$db dB';
  }

  @override
  String get camMicGainReset => 'Reset';

  @override
  String get camMicHeading => 'Record from';

  @override
  String get camMicDefault => 'Default microphone';

  @override
  String get camMicBuiltIn => 'Phone microphone';

  @override
  String camMicUnnamed(int n) {
    return 'Microphone $n';
  }

  @override
  String camMicFailed(String name) {
    return 'Couldn\'t open $name: takes record from the default microphone.';
  }

  @override
  String get camPlay => 'Play';

  @override
  String get camHideTab => 'Hide tab';

  @override
  String get camShowTab => 'Show tab';

  @override
  String get camAutoPass => 'Auto-pass';

  @override
  String get camAutoPassOn =>
      'Auto-pass on: the tab turns by itself where you turned it along the song';

  @override
  String get camAutoPassOff =>
      'Auto-pass off: the tab turns only when you turn it, and no phrase passes are recorded';

  @override
  String get camPrevious => 'Previous phrase (↑)';

  @override
  String get camNext => 'Next phrase (↓)';

  @override
  String get camNoTab =>
      'No text tab yet: read the capture\'s tab to play along with it.';

  @override
  String camTake(String time) {
    return 'Take $time';
  }

  @override
  String camSaved(String name) {
    return '$name added to the capture';
  }

  @override
  String camCouldntRecord(String error) {
    return 'Couldn\'t record: $error';
  }

  @override
  String get camTakeDiscarded => 'Take thrown away: recording it again';

  @override
  String get camConvertingTake => 'Saving the take so every browser plays it…';

  @override
  String camTakeNotH264(String reason) {
    return 'The take was saved as the camera recorded it, which some browsers can\'t play: $reason';
  }

  @override
  String get camNoSound =>
      'No take without its sound: allow the microphone for this site, or connect one, and press Rec again.';

  @override
  String camTakeNoSound(String reason) {
    return 'The take was saved without its sound: $reason';
  }

  @override
  String camTakeSoundWarning(String reason) {
    return 'Check the take\'s sound: $reason';
  }

  @override
  String get camAlong => 'Play along with a file';

  @override
  String get camAlongHide => 'Hide the files to play along';

  @override
  String get camAlongTitle => 'Play along';

  @override
  String get camAlongTakes => 'Takes';

  @override
  String get camAlongToday => 'Today';

  @override
  String get camAlongYesterday => 'Yesterday';

  @override
  String get camAlongPdfs => 'Follow a PDF';

  @override
  String camAlongDelete(String name) {
    return 'Delete $name';
  }

  @override
  String camSavedPruned(String name) {
    return '$name added to the capture; the older takes went to Deleted';
  }

  @override
  String camAlongKeep(String name) {
    return 'Keep $name: it won\'t go to Deleted with the older takes';
  }

  @override
  String camAlongKept(String name) {
    return '$name kept: tap to let it go with the older takes';
  }

  @override
  String get camAlongKeepMenu =>
      'How many takes to keep: as new ones are saved, the older ones go to Deleted; the ones you keep stay';

  @override
  String camAlongKeepLast(int count) {
    return 'Keep the last $count';
  }

  @override
  String get camAlongKeepAll => 'Keep them all';

  @override
  String camAlongKeepLastShort(int count) {
    return 'Last $count';
  }

  @override
  String get camAlongKeepAllShort => 'All';

  @override
  String camAlongEdit(String name) {
    return 'Edit $name';
  }

  @override
  String get camAlongPdfShow => 'Show the PDF beside the camera';

  @override
  String get camAlongPdfHide => 'Hide the PDF';

  @override
  String get camAlongFollow => 'Follow a page or PDF';

  @override
  String get camAlongPageShow => 'Show the page beside it';

  @override
  String get camAlongPageHide => 'Hide the page';

  @override
  String get camAlongTextShow => 'Show the text beside it';

  @override
  String get camAlongTextHide => 'Hide the text';

  @override
  String get camAlongPlay => 'Play (space)';

  @override
  String get camAlongPause => 'Pause (space)';

  @override
  String get camAlongRestart => 'Back to the start (0)';

  @override
  String get camAlongBack => 'Back 10 seconds (←)';

  @override
  String get camAlongForward => 'Forward 10 seconds (→)';

  @override
  String get camAlongCountInOn =>
      'Count-in on: 2 seconds of silence before it plays';

  @override
  String get camAlongCountInOff => 'Count-in off: it plays right away';

  @override
  String get camAlongRepeatOn => 'Repeat on: it starts over at its end';

  @override
  String get camAlongRepeatOff => 'Repeat off';

  @override
  String camAlongSection(String start, String end) {
    return 'Section $start–$end';
  }

  @override
  String get camAlongSectionStart => 'Start the section here';

  @override
  String get camAlongSectionEnd => 'End the section here';

  @override
  String get camAlongSectionClear => 'Play all of it';

  @override
  String get camAlongPhrasesClear =>
      'Clear the phrase passes marked on the bar';

  @override
  String get camAlongSpeed => 'Speed: slower to the left, faster to the right';

  @override
  String get camAlongSpeedNormal => 'Normal speed (1×)';

  @override
  String get camAlongSlower => 'Slower (5 % less)';

  @override
  String get camAlongFaster => 'Faster (5 % more)';

  @override
  String get camAlongStop => 'Stop';

  @override
  String get camHeadsOn =>
      'Head gestures on: nod up or right for the next line, down or left for the one before';

  @override
  String get camHeadsOff => 'Head gestures off';

  @override
  String get camNotAllowed =>
      'The camera or microphone isn\'t allowed: let tabs.cam use them in the settings.';

  @override
  String get eventDone => 'Done';

  @override
  String get eventTakePicture => 'Take a picture';

  @override
  String get eventChoosePhotos => 'Choose photos instead';

  @override
  String get homeTabHome => 'Home';

  @override
  String get homeTabCapture => 'Capture';

  @override
  String get homeTabProfile => 'Profile';

  @override
  String homeSignedInAs(String identity) {
    return 'Signed in as $identity';
  }

  @override
  String get homeLinkNotHere => 'That capture isn\'t on this device.';

  @override
  String get homeLinkSignIn =>
      'Sign in (Profile) to open the capture in this link.';

  @override
  String get homeLinkNotShared =>
      'That capture isn\'t shared with you. Ask its owner to share it with your email address.';

  @override
  String homeSaved(String title, String contents) {
    return 'Saved \"$title\" ($contents)';
  }

  @override
  String get homeOpen => 'Open';

  @override
  String homeScanFailed(String error) {
    return 'Couldn\'t scan: $error';
  }

  @override
  String get scanCameraNotAllowed =>
      'the camera isn\'t allowed. Let tabs.cam use it in the settings.';

  @override
  String homeAddFailed(String error) {
    return 'Couldn\'t add: $error';
  }

  @override
  String homeSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files aren\'t a photo or video, so not added.',
      one: '1 file isn\'t a photo or video, so not added.',
    );
    return '$_temp0';
  }

  @override
  String homePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String homeVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String homeAudio(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String homePdfs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDFs',
      one: '1 PDF',
    );
    return '$_temp0';
  }

  @override
  String homeLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count links',
      one: '1 link',
    );
    return '$_temp0';
  }

  @override
  String get homeScan => 'Scan';

  @override
  String get homeScanDetail =>
      'With the camera: the page is found, straightened and cleaned up, and you can take several in a row.';

  @override
  String get homeAdd => 'Add';

  @override
  String get homeAddPhotos => 'Photos & videos';

  @override
  String get homeAddPhotosDetail => 'From your photo library';

  @override
  String get homeAddFiles => 'Files';

  @override
  String get homeAddFilesDetail => 'Image and video files';

  @override
  String get homeAddLink => 'Link';

  @override
  String get homeAddLinkDetail => 'A lesson, a backing track, a video';

  @override
  String get homeAddSearch => 'Search';

  @override
  String get homeAddSearchDetail => 'A song\'s videos, tabs and captures';

  @override
  String get homeNoSignIn =>
      'Sign-in isn\'t set up in this build: your events stay on this device.';

  @override
  String get homeAbout => 'About';

  @override
  String get homeDevelopmentBuild => '(development build)';

  @override
  String get homeAboutDetail =>
      'Scan guitar tabs, read them as text, and share them.';

  @override
  String get homeLicenses => 'Licenses';

  @override
  String get homeLibraryMine => 'My captures';

  @override
  String get homeLibraryMineEmpty =>
      'Nothing of your own yet: go to Capture to add some.';

  @override
  String get homeLibraryShared => 'Shared with me';

  @override
  String get homeSearch => 'Search captures';

  @override
  String get homeSearchClear => 'Clear search';

  @override
  String get homeSort => 'Sort by';

  @override
  String get homeSortLeastOpened => 'Least recently opened';

  @override
  String get homeSortRecentlyOpened => 'Recently opened';

  @override
  String get homeSortNewest => 'Newest first';

  @override
  String get homeSortOldest => 'Oldest first';

  @override
  String get homeSortTitle => 'Title';

  @override
  String get homeSortArtist => 'Artist';

  @override
  String homeSearchNone(String query) {
    return 'No captures match “$query”';
  }

  @override
  String get homeLibraryEmpty => 'No tabs yet';

  @override
  String get homeLibraryLoading => 'Loading your captures…';

  @override
  String get homeLibraryLoadFailed => 'Your captures couldn\'t be loaded';

  @override
  String get homeLibraryTryAgain => 'Try again';

  @override
  String get homeLibraryEmptyDetail =>
      'Go to Capture to scan a tab with the camera (the page is found, straightened and cleaned up for you), or to add photos, videos, files and links.';

  @override
  String homeLibraryRemoveTitle(String title) {
    return 'Remove \"$title\"?';
  }

  @override
  String homeLibraryRemoveBody(String owner) {
    return 'It goes from your library. $owner keeps it, and can share it with you again.';
  }

  @override
  String get homeLibraryCancel => 'Cancel';

  @override
  String get homeLibraryRemove => 'Remove';

  @override
  String homeLibraryRemoveFailed(String error) {
    return 'Couldn\'t remove: $error';
  }

  @override
  String homeLibraryDeleteTitle(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get homeLibraryDeleteBody =>
      'It goes to Deleted, on the Profile tab, with its files and text tab: you can restore it there until you purge.';

  @override
  String get homeLibraryDelete => 'Delete';

  @override
  String get homeLibraryImagesHidden => 'images hidden';

  @override
  String get homeLibraryText => 'text';

  @override
  String homeLibrarySharedBy(String owner) {
    return 'shared by $owner';
  }

  @override
  String get homeLibraryMore => 'More';

  @override
  String get homeLibraryRename => 'Rename';

  @override
  String get homeLibraryShare => 'Share';

  @override
  String get homeLibraryClone => 'Clone';

  @override
  String get homeMaintenanceDefault =>
      'Sorry, tabs.cam is down for maintenance. Please try again later.';

  @override
  String get textViewTabCopied => 'Tab copied';

  @override
  String get textViewPutCursorOnFret => 'Put the cursor on a fret number';

  @override
  String get textViewFixPremium => 'Fix is part of tabs.cam Premium';

  @override
  String get textViewUpgrade => 'Upgrade';

  @override
  String get textViewFixSignIn => 'Sign in again to use Fix';

  @override
  String get textViewFixUnavailable => 'Fix isn\'t available yet';

  @override
  String get textViewCheckFailed =>
      'Couldn\'t check online right now. Try again later.';

  @override
  String get textViewTextChanged => 'The text changed meanwhile: tap Fix again';

  @override
  String get textViewTabMatches => 'The tab matches the one found online';

  @override
  String get textViewTabNotFound => 'Couldn\'t find this song\'s tab online';

  @override
  String textViewApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrections applied',
      one: '1 correction applied',
    );
    return '$_temp0';
  }

  @override
  String get textViewCopy => 'Copy';

  @override
  String get textViewColumns => 'Columns';

  @override
  String get textViewColumnsTip =>
      'Columns: show the tab in two columns, split in half';

  @override
  String get textViewColumnsOn => 'Columns: back to one column, to edit';

  @override
  String get textViewNotesTip =>
      'Notes: show each fret\'s note, from the string\'s tuning';

  @override
  String get textViewNotesOn =>
      'Intervals: show each note\'s interval from its chord\'s root, in Roman numerals';

  @override
  String get textViewIntervalsOn => 'Intervals: back to the frets';

  @override
  String get textViewZoomReset => 'Back to the usual size';

  @override
  String get textViewFix => 'Fix';

  @override
  String get textViewRescan => 'Rescan';

  @override
  String get textViewRescanTip => 'Read the tab from the pages again';

  @override
  String get textViewRescanVerified =>
      'The text is verified: unmark Verified to rescan';

  @override
  String get textViewRescanning => 'Rescanning the pages…';

  @override
  String get textViewLookingOnline => 'Looking for the song\'s tab online…';

  @override
  String get textViewCorrect => 'Verified';

  @override
  String get textViewMarkedCorrect => 'Verified: the event opens on its text';

  @override
  String get textViewMarkCorrect => 'Mark the reading verified';

  @override
  String get textViewFretDown =>
      'Fret down (the selected notes, or the number under the cursor)';

  @override
  String get textViewFretUp =>
      'Fret up (the selected notes, or the number under the cursor)';

  @override
  String get textViewNoteUp =>
      'Note up a string (the selected notes, or the one under the cursor; cycles round)';

  @override
  String get textViewNoteDown =>
      'Note down a string (the selected notes, or the one under the cursor; cycles round)';

  @override
  String get textViewPutCursorOnNote =>
      'Put the cursor on a note on a string line';

  @override
  String get textViewNoStringFree =>
      'No other string has room for this note there';

  @override
  String get textViewBar =>
      'Bar line: a | across every string at the cursor, or on the selected lines';

  @override
  String get textViewSpacer =>
      'Spacer: a - on every line of the phrase at the cursor, or on the selected lines';

  @override
  String get textViewEndsLast =>
      'End together at the last end: each phrase\'s lines (or the selected ones) padded to the longest';

  @override
  String get textViewEndsFirst =>
      'End together at the first end: each phrase\'s lines (or the selected ones) cut to the shortest, notes kept';

  @override
  String get textViewPutCursorOnString => 'Put the cursor on a string line';

  @override
  String get textViewNoStaff => 'There are no strings to line up';

  @override
  String get textViewEndsAligned => 'Every string already ends together';

  @override
  String get textViewNewStaff =>
      'New phrase: six empty lines, e B G D A E, 80 characters wide';

  @override
  String get textViewOvertypeOn =>
      'Overtype: typing replaces characters, columns stay put';

  @override
  String get textViewOvertypeOff => 'Insert: typing pushes the line right';

  @override
  String get textViewVerticalOn =>
      'Vertical selection: a drag selects the same columns on every line';

  @override
  String get textViewVerticalOff =>
      'Line selection: a drag selects the text line by line';

  @override
  String textViewSelectAll(String shortcut) {
    return 'Select all ($shortcut)';
  }

  @override
  String textViewSelectPhrase(String shortcut) {
    return 'Select the phrase; again, the next one too ($shortcut)';
  }

  @override
  String get textViewSelectionCopied => 'Selection copied';

  @override
  String get textViewNoNotesSelected => 'There are no notes in the selection';

  @override
  String get textViewFretLimit =>
      'A selected note can\'t go further: frets go from 0 to 99';

  @override
  String get textViewNoRoomSelected =>
      'No string has room there for every selected note';

  @override
  String get textViewSelectStrings => 'The selection has no string lines';

  @override
  String get textViewNoPhrase => 'There\'s no phrase to select';

  @override
  String get textViewNoMorePhrases => 'No more phrases below';

  @override
  String get textViewNotation => 'Tab notation';

  @override
  String get textViewNotationShow => 'Show the tab notation';

  @override
  String get textViewNotationHide => 'Hide the tab notation';

  @override
  String get textViewNotationHammerOn => 'hammer-on';

  @override
  String get textViewNotationPullOff => 'pull-off';

  @override
  String get textViewNotationSlide => 'slide';

  @override
  String get textViewNotationBend => 'bend, release';

  @override
  String get textViewNotationVibrato => 'vibrato';

  @override
  String get textViewNotationMuted => 'ghost note / palm mute';

  @override
  String get textViewNotationSlur => 'slur';

  @override
  String get textViewNotationBendParens => 'bend';

  @override
  String get textViewNotationTip => 'Tip';

  @override
  String get textViewNotationHeading1 => 'title, heading 1';

  @override
  String get textViewNotationHeading2 => 'heading 2';

  @override
  String get textViewSongDialogTitle => 'Fix from the song\'s tab';

  @override
  String get textViewSongLabel => 'Song and artist';

  @override
  String get textViewSongHelper =>
      'Looked up on tab sites to correct the reading';

  @override
  String get textViewCancel => 'Cancel';

  @override
  String get textViewCheck => 'Check';

  @override
  String get textViewRemoved => 'removed';

  @override
  String get textViewPrevious => 'Previous';

  @override
  String get textViewNext => 'Next';

  @override
  String textViewPosition(int index, int total) {
    return '$index of $total';
  }

  @override
  String textViewLineColumn(int line, int column) {
    return 'Line $line, column $column';
  }

  @override
  String textViewLineStringColumn(int line, String string, int column) {
    return 'Line $line ($string), column $column';
  }

  @override
  String get textViewReject => 'Reject';

  @override
  String get textViewRejected => 'Rejected';

  @override
  String get textViewAccept => 'Accept';

  @override
  String get textViewAccepted => 'Accepted';

  @override
  String get textViewAll => 'All';

  @override
  String get textViewAcceptAll => 'Accept all';

  @override
  String get textViewRejectAll => 'Reject all';

  @override
  String get textViewAllMenu => 'All…';

  @override
  String textViewDoneCount(int decided, int total) {
    return 'Done ($decided/$total)';
  }

  @override
  String get textViewDone => 'Done';

  @override
  String get textViewNoTextTab => 'No text tab yet';

  @override
  String get textViewHiddenNotRead =>
      'The images are hidden, and the tab hasn\'t been read.';

  @override
  String get textViewHiddenStillRead =>
      'The images are hidden. They\'re still read: the text appears here.';

  @override
  String get textViewTextTab => 'Text tab';

  @override
  String get textViewOpen => 'Open';

  @override
  String textViewCouldNotOpen(String url) {
    return 'Couldn\'t open $url';
  }

  @override
  String get textViewLinkCopied => 'Link copied';

  @override
  String get textViewAddLink => 'Add a link';

  @override
  String get textViewLink => 'Link';

  @override
  String get textViewEnterAddress => 'Enter a web address (https://…)';

  @override
  String get textViewTitleOptional => 'Title (optional)';

  @override
  String get textViewTitleHint => 'Lesson, recording…';

  @override
  String get textViewAdd => 'Add';

  @override
  String get textViewCantPlay => 'This video can\'t be played here';

  @override
  String get textViewVideo => 'Video';

  @override
  String get textViewAudio => 'Recording';

  @override
  String get fileAudioInSidebar =>
      'It plays in the sidebar. Pick a page or PDF there to follow along.';

  @override
  String get textViewCantPlayAudio => 'This recording can\'t be played here';

  @override
  String get textViewPlay => 'Play';

  @override
  String get textViewPause => 'Pause';

  @override
  String get textViewCantShowPdf => 'This PDF can\'t be shown here';

  @override
  String get pdfZoomIn => 'Zoom in';

  @override
  String get pdfZoomOut => 'Zoom out';

  @override
  String get pdfTwoPagesTip => 'Two pages: show this PDF again beside itself';

  @override
  String get pdfTwoPagesOn => 'Two pages: back to one';

  @override
  String get homePrivacyPolicy => 'Privacy policy';

  @override
  String get deleteAccountDone => 'Your tabs.cam account was deleted.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountThisDeletes => 'This deletes:';

  @override
  String get deleteAccountEvents =>
      'All your events, in the cloud and on this device.';

  @override
  String get deleteAccountShares =>
      'Your shares: the people you shared captures with lose them.';

  @override
  String get deleteAccountSharedWithYou =>
      'The captures shared with you: they stop showing here.';

  @override
  String get deleteAccountCantUndo => 'It can\'t be undone.';

  @override
  String get deleteAccountGoogleKept => 'Your Google account isn\'t deleted.';

  @override
  String get deleteAccountPremiumWeb =>
      'A tabs.cam Premium subscription isn\'t cancelled: cancel it on Substack, where you subscribed.';

  @override
  String get deleteAccountOtherDevices =>
      'If tabs.cam is signed in on your other devices, sign out there first, so they don\'t upload their events again.';

  @override
  String get deleteAccountCancel => 'Cancel';

  @override
  String get deleteAccountButton => 'Delete account';

  @override
  String deleteAccountCouldnt(String error) {
    return 'Your account couldn\'t be deleted: $error';
  }

  @override
  String get deleteAccountDeleting => 'Deleting your account';

  @override
  String get deleteAccountDeleted => 'Account deleted';

  @override
  String get deleteAccountNotDeleted => 'Account not deleted';

  @override
  String get deleteAccountClose => 'Close';

  @override
  String get deleteAccountTryAgain => 'Try again';

  @override
  String get deleteAccountStepCloud => 'Deleting your files in the cloud…';

  @override
  String deleteAccountStepCloudCount(int done, int total) {
    return 'Deleting your files in the cloud ($done of $total)…';
  }

  @override
  String get deleteAccountStepShares => 'Deleting your shares…';

  @override
  String get deleteAccountStepDevice => 'Deleting your events on this device…';

  @override
  String deleteAccountStepDeviceCount(int done, int total) {
    return 'Deleting your events on this device ($done of $total)…';
  }

  @override
  String get deleteAccountStepSignOut => 'Signing out…';

  @override
  String get deleteAccountSignInAgain =>
      'Sign in again to delete your account.';

  @override
  String get deleteAccountSignedOutMeanwhile =>
      'You signed out before your account was deleted. Your files in the cloud were deleted; sign in and delete it again to finish.';

  @override
  String deleteAccountSharesFailed(String reason) {
    return 'Your files in the cloud were deleted, but not your shares: $reason. Delete your account again to finish.';
  }

  @override
  String get deleteAccountSignInAgainShort => 'sign in again';

  @override
  String deleteAccountSharesFailedBecause(String error) {
    return 'Your files in the cloud were deleted, but not your shares ($error). Delete your account again to finish.';
  }

  @override
  String deleteAccountLeftHere(String error) {
    return 'Your account was deleted and you were signed out, but some events on this device couldn\'t be deleted ($error): delete them from Home.';
  }

  @override
  String deleteAccountSomeFiles(int failed, int total) {
    return '$failed of $total files in the cloud couldn\'t be deleted. Nothing else was deleted, and you are still signed in: try again.';
  }

  @override
  String get deleteAccountKeptAppearing =>
      'Files kept appearing in your cloud folder while it was being emptied. Nothing else was deleted: try again.';

  @override
  String deleteAccountFilesHttp(int status) {
    return 'Your files in the cloud couldn\'t be deleted (HTTP $status). Nothing else was deleted: try again.';
  }

  @override
  String deleteAccountFilesCognito(String type) {
    return 'Your files in the cloud couldn\'t be deleted ($type). Nothing was deleted: try again.';
  }

  @override
  String deleteAccountFilesError(String error) {
    return 'Your files in the cloud couldn\'t be deleted ($error). Nothing else was deleted: try again.';
  }

  @override
  String get accountPremiumNeedsGoogle => 'Premium needs Google sign-in';

  @override
  String get accountSignInWithApple => 'Sign in with Apple';

  @override
  String get accountAppleSignInFailed => 'Sign in with Apple failed';

  @override
  String get accountAppleSignInExpired =>
      'Your Apple sign-in expired: sign in again.';

  @override
  String get accountSessionEnded =>
      'You were signed out (a week without using tabs.cam, or your sign-in ended elsewhere): sign in again.';

  @override
  String get accountAppleUnavailable =>
      'Sign in with Apple isn\'t available on this device.';

  @override
  String accountPrivateEmail(String provider) {
    return '$provider ID (private email)';
  }

  @override
  String get profileLinkedAccounts => 'Linked accounts';

  @override
  String get profileLinkedIntro =>
      'Any of these accounts reaches the same captures, and the profile has all their roles.';

  @override
  String get profileOwner => 'Owner';

  @override
  String get profileThisAccount => 'This account';

  @override
  String get profileUnlink => 'Unlink';

  @override
  String get profileLinkAnother => 'Link another account';

  @override
  String get profileGetCode => 'Get a link code';

  @override
  String get profileCodeHow =>
      'Within 10 minutes, sign in with the other account and enter this code under Linked accounts.';

  @override
  String get profileCopyCode => 'Copy the code';

  @override
  String get profileHaveCode =>
      'Have a code from your other account? Enter it to link this account to it.';

  @override
  String get profileCodeLabel => 'Link code';

  @override
  String get profileLinkThis => 'Link this account';

  @override
  String get profileLinkThisNote =>
      'This account then uses the other account\'s profile and captures.';

  @override
  String get profileCodeWrong => 'That code is wrong, already used or expired.';

  @override
  String get profileCantLink =>
      'This account can\'t be linked: it has captures in the cloud of its own, or other accounts linked to it.';

  @override
  String get profileTooManyTries =>
      'Too many tries: wait a minute and try again.';

  @override
  String profileLinkFailed(String error) {
    return 'Couldn\'t link: $error';
  }

  @override
  String profileLinked(String profileId) {
    return 'Linked: this account now uses the profile $profileId';
  }

  @override
  String profileId(String profileId) {
    return 'Profile: $profileId';
  }

  @override
  String profileRoles(String roles) {
    return 'Roles: $roles';
  }

  @override
  String get profileNotOwner =>
      'Only the profile\'s owner can delete it. To leave it, unlink this account under Linked accounts.';

  @override
  String accountSignedInWith(String provider) {
    return 'Signed in with $provider';
  }

  @override
  String get accountDeleteNote =>
      'Deletes your events in the cloud and on this device, and your shares.';

  @override
  String get homeAddDocument => 'Document';

  @override
  String get homeAddDocumentDetail => 'PDF files';

  @override
  String get eventAddDocument => 'Document';

  @override
  String get eventAddDocumentDetail => 'PDF files';

  @override
  String get eventRenameFile => 'Rename file';

  @override
  String get eventFileDetails => 'Details';

  @override
  String get eventLinkCopied => 'Link copied';

  @override
  String get textViewFixLinedUp =>
      'Tab lined up: every string\'s bars and end match';

  @override
  String get textViewFixAlreadyLinedUp => 'The tab\'s strings already line up';

  @override
  String get textViewFixLinedUpPremium =>
      'Tab lined up. Checking it against the song online is part of tabs.cam Premium.';

  @override
  String get welcomeBody =>
      'Scan guitar tabs, read them as text, and share them. Sign in to start: your captures are kept on every device you sign in on.';

  @override
  String get dropFilesToAdd => 'Drop files to add';

  @override
  String get deleteAccountAppleCanceled =>
      'Your files in the cloud were deleted, but not your account: Apple\'s confirmation was canceled. Delete your account again to finish.';

  @override
  String get deleteAccountAppleOtherId =>
      'That\'s another Apple ID: confirm with the Apple ID you signed in with.';

  @override
  String get eventYourFiles => 'Your files';

  @override
  String eventYourFilesDetail(String owner) {
    return 'Only you and $owner see these';
  }

  @override
  String eventFilesFrom(String person) {
    return 'From $person';
  }

  @override
  String get eventSomeone => 'someone';

  @override
  String get eventPublishHint => 'Only you see these until you publish them';

  @override
  String get eventPublish => 'Publish: everyone sees it';

  @override
  String get eventUnpublish => 'Published: tap to take it back';

  @override
  String get eventPublished => 'Published';

  @override
  String eventPublishedSnack(String name) {
    return '$name published: everyone sees it now';
  }

  @override
  String get eventCouldntPublish => 'Couldn\'t publish';

  @override
  String get emailSignInButton => 'Sign in with email';

  @override
  String get emailSignInTitle => 'Sign in with email';

  @override
  String get emailSignInIntro =>
      'Type your email address: we\'ll send you a code to sign in with. No password.';

  @override
  String get emailSignInAddress => 'Email address';

  @override
  String get emailSignInSend => 'Send code';

  @override
  String emailSignInSent(String email) {
    return 'We sent a code to $email. Type it here, or tap the link in the email.';
  }

  @override
  String get emailSignInCode => 'Code';

  @override
  String get emailSignInVerify => 'Sign in';

  @override
  String get emailSignInResend => 'Send a new code';

  @override
  String get emailSignInOther => 'Use another address';

  @override
  String get emailSignInBadAddress => 'That isn\'t an email address.';

  @override
  String get emailSignInBadCode =>
      'That code isn\'t right, or it expired: check it, or send a new one.';

  @override
  String get emailSignInTooMany =>
      'Too many tries: wait a few minutes and try again.';

  @override
  String emailSignInFailed(String error) {
    return 'Couldn\'t sign in: $error';
  }

  @override
  String get emailSignInExpired => 'Your email sign-in expired: sign in again.';

  @override
  String get emailSignInUnavailable =>
      'Sign in with email isn\'t set up in this build.';

  @override
  String get ownTabsNote =>
      'tabs.cam is for musicians practicing with their own tabs. Only add what you have the right to use: tabs you wrote, your teacher\'s, ones you bought, or ones free to share.';

  @override
  String get installTitle => 'Get the phone app';

  @override
  String get installIntro =>
      'tabs.cam isn\'t in the app stores yet. Install it on your phone from GitHub:';

  @override
  String get installIphone => 'iPhone';

  @override
  String get installAndroid => 'Android';

  @override
  String get installIphoneTitle => 'Install on iPhone';

  @override
  String get installIphoneSteps =>
      'An iPhone only installs apps from the App Store or signed by an Apple developer, and the release on GitHub isn\'t signed. Build it on a Mac with Xcode and Flutter instead, signed with your own Apple account (a free one works):\n\n1. Get tabs.cam\'s code from GitHub and set your Apple team, as the guide says.\n2. Connect the iPhone to the Mac by USB and turn on Developer Mode on it (Settings → Privacy & Security → Developer Mode).\n3. Build and install the release with the guide\'s command. It installs over tabs.cam and keeps your events.\n4. The first time, trust the developer on the iPhone: Settings → General → VPN & Device Management.\n\nWith a free Apple account, the app stops opening after 7 days: install it again.';

  @override
  String get installAndroidTitle => 'Install on Android';

  @override
  String get installAndroidSteps =>
      '1. On the phone, open tabs.cam\'s latest release on GitHub (the button below).\n2. Under Assets, tap the file ending in -android.apk to download it.\n3. Open the downloaded file. The first time, Android asks you to allow your browser to install apps: allow it (Settings → Apps → Special app access → Install unknown apps).\n4. Tap Install, or Update if tabs.cam is already installed. Updating keeps your events.\n\nGoogle sign-in doesn\'t work in these builds yet.';

  @override
  String get installOpenRelease => 'Open the release on GitHub';

  @override
  String get installOpenGuide => 'Open the guide on GitHub';

  @override
  String get dictionary => 'Dictionary';

  @override
  String get dictionaryHint => 'Type anything';

  @override
  String get dictionaryChord => 'Chord';

  @override
  String get dictionaryScale => 'Scale';

  @override
  String dictionaryWriteChord(String frets) {
    return 'Write $frets in the text';
  }

  @override
  String dictionaryWriteScale(String scale) {
    return 'Write $scale in the text';
  }

  @override
  String dictionaryPin(String name) {
    return 'Pin $name to this capture';
  }

  @override
  String dictionaryUnpin(String name) {
    return 'Unpin $name';
  }

  @override
  String get dictionaryPinned => 'Pinned';

  @override
  String dictionaryLookUp(String name) {
    return 'Look up $name';
  }

  @override
  String get dictionaryWriteBusy => 'The text can\'t be changed right now';

  @override
  String get dictionaryNoVoicings => 'No way to play it within four frets.';

  @override
  String dictionaryAlsoWritten(String forms) {
    return 'Also written $forms';
  }

  @override
  String get dictionaryHalfDiminished => 'half-diminished';

  @override
  String get dictionaryMajorSeventh => 'major seventh';

  @override
  String get dictionaryMinorMajorSeventh => 'minor major seventh';

  @override
  String get dictionaryDiminished => 'diminished';

  @override
  String get dictionaryDiminishedSeventh => 'diminished seventh';

  @override
  String get dictionaryAugmented => 'augmented';

  @override
  String get dictionarySymbols => 'Chord symbols';

  @override
  String get dictionarySymbolsTyping =>
      'To type them: on a phone, hold o for ø and º; on a Mac, ⌥O types ø, ⌥J ∆ and ⌥0 º. Or write the letters (m7b5, maj7 or ^7, dim or o, aug) or the name (half diminished).';

  @override
  String dictionaryYouTube(String query) {
    return 'Not a chord or a scale: “$query” on YouTube and Cifra Club.';
  }

  @override
  String get dictionarySearchYouTube => 'Search YouTube';

  @override
  String get dictionaryYouTubeSearching => 'Searching YouTube…';

  @override
  String get dictionaryYouTubeNone => 'YouTube found no videos.';

  @override
  String get dictionaryYouTubeFailed => 'Couldn\'t load YouTube\'s results.';

  @override
  String get dictionaryYouTubeOpen => 'Open on YouTube';

  @override
  String get dictionaryAddLink => 'Add to the capture';

  @override
  String get dictionaryNewCapture => 'New capture with this';

  @override
  String get dictionaryLinkAdded => 'Link added to the capture';

  @override
  String get dictionaryLinkThere => 'That link is already in the capture';

  @override
  String get dictionaryCifraClub => 'Tabs on Cifra Club';

  @override
  String get dictionaryCifraClubSearching => 'Searching Cifra Club…';

  @override
  String get dictionaryCifraClubNone => 'Cifra Club found no tabs.';

  @override
  String get dictionaryCifraClubFailed =>
      'Couldn\'t load Cifra Club\'s results.';

  @override
  String get dictionaryCifraClubOpen => 'Open on Cifra Club';

  @override
  String dictionaryFret(int fret) {
    return '${fret}fr';
  }

  @override
  String get dictionaryScaleMajor => 'major';

  @override
  String get dictionaryScaleMinor => 'minor';

  @override
  String get dictionaryScaleHarmonicMinor => 'harmonic minor';

  @override
  String get dictionaryScaleMelodicMinor => 'melodic minor';

  @override
  String get dictionaryScaleMajorPentatonic => 'major pentatonic';

  @override
  String get dictionaryScaleMinorPentatonic => 'minor pentatonic';

  @override
  String get dictionaryScaleBlues => 'blues';

  @override
  String get dictionaryScaleMajorBlues => 'major blues';

  @override
  String get dictionaryScaleDorian => 'dorian';

  @override
  String get dictionaryScalePhrygian => 'phrygian';

  @override
  String get dictionaryScaleLydian => 'lydian';

  @override
  String get dictionaryScaleMixolydian => 'mixolydian';

  @override
  String get dictionaryScaleLocrian => 'locrian';

  @override
  String get dictionaryScalePhrygianDominant => 'phrygian dominant';

  @override
  String get dictionaryScaleLydianDominant => 'lydian dominant';

  @override
  String get dictionaryScaleHarmonicMajor => 'harmonic major';

  @override
  String get dictionaryScaleDoubleHarmonic => 'double harmonic';

  @override
  String get dictionaryScaleWholeTone => 'whole tone';

  @override
  String get dictionaryScaleDiminished => 'diminished';

  @override
  String get dictionaryScaleDominantDiminished => 'dominant diminished';

  @override
  String get dictionaryScaleChromatic => 'chromatic';

  @override
  String get videoEditTool => 'Edit';

  @override
  String get videoEditNotHere => 'Videos can\'t be edited here';

  @override
  String videoEditKeep(String start, String end) {
    return 'Keep $start–$end';
  }

  @override
  String get videoEditTrimStart => 'Start here';

  @override
  String get videoEditTrimEnd => 'End here';

  @override
  String get videoEditSpaceKey => 'space';

  @override
  String get videoEditToStart => 'To the start (Home)';

  @override
  String get videoEditToEnd => 'To the end (End)';

  @override
  String get videoEditPickTrack => 'Pick a track';

  @override
  String get videoEditChangeTrack => 'Change';

  @override
  String get videoEditTrackFile => 'A sound file…';

  @override
  String get videoEditTrackWith => 'The track starts with the video';

  @override
  String videoEditTrackAfter(String time) {
    return 'The track starts $time after the video';
  }

  @override
  String videoEditTrackBefore(String time) {
    return 'The track starts $time before the video';
  }

  @override
  String get dictionaryHide => 'Hide the dictionary';

  @override
  String get dictionaryToBottom => 'Show the dictionary at the bottom';

  @override
  String get dictionaryToSide => 'Show the dictionary at the side';

  @override
  String get videoEditTrackBar =>
      'Along the video: drag it to move it, its ends to trim it';

  @override
  String videoEditCutStartAt(String time) {
    return 'Start $time';
  }

  @override
  String videoEditCutEndAt(String time) {
    return 'End $time';
  }

  @override
  String get videoEditStartEarlier => 'Start 0.05 s earlier';

  @override
  String get videoEditStartLater => 'Start 0.05 s later';

  @override
  String get videoEditEndEarlier => 'End 0.05 s earlier';

  @override
  String get videoEditEndLater => 'End 0.05 s later';

  @override
  String get videoEditTrackEarlier => '0.05 s earlier';

  @override
  String get videoEditTrackLater => '0.05 s later';

  @override
  String videoEditTrackVolumeLevel(int percent) {
    return '$percent%';
  }

  @override
  String videoEditTrackUsed(String start, String end) {
    return 'Using $start–$end of the track';
  }

  @override
  String get videoEditPickSong => 'Pick a song';

  @override
  String get videoEditSongWith => 'The song starts with the video';

  @override
  String videoEditSongAfter(String time) {
    return 'The song starts $time after the video';
  }

  @override
  String videoEditSongBefore(String time) {
    return 'The song starts $time before the video';
  }

  @override
  String get videoEditSongLined => 'Lined up as it played while you recorded';

  @override
  String get videoEditSongLinedSound => 'Lined up by its sound in the take';

  @override
  String get videoEditCutToSong => 'Cut to the song';

  @override
  String get videoEditCutToSongTip =>
      'Keep the take from where the song starts to where it stops';

  @override
  String videoEditSongLinedLater(String time) {
    return 'Lined up as recorded, moved $time later';
  }

  @override
  String videoEditSongLinedEarlier(String time) {
    return 'Lined up as recorded, moved $time earlier';
  }

  @override
  String videoEditSongUsed(String start, String end) {
    return 'Using $start–$end of the song';
  }

  @override
  String get videoEditLaneTake => 'Take';

  @override
  String get videoEditLaneSong => 'Song';

  @override
  String get videoEditLaneVideo => 'Video sound';

  @override
  String get videoEditLaneTrack => 'Track';

  @override
  String get videoEditAddSong => 'Add a song';

  @override
  String get videoEditAddTrack => 'Add a track';

  @override
  String get videoEditRemoveSong => 'Remove';

  @override
  String videoEditLaneVolume(String lane) {
    return 'Volume ($lane)';
  }

  @override
  String videoEditLaneMute(String lane) {
    return 'Mute ($lane)';
  }

  @override
  String videoEditLaneUnmute(String lane) {
    return 'Unmute ($lane)';
  }

  @override
  String get videoEditTakeBar =>
      'The whole video, the part kept bright: drag its ends to trim it, and both sounds with it';

  @override
  String get videoEditKeptStart => 'Start of the part kept';

  @override
  String get videoEditKeptEnd => 'End of the part kept';

  @override
  String get videoEditRuler =>
      'Where the preview is: tap or drag to go elsewhere';

  @override
  String get videoEditAbout => 'About the edit';

  @override
  String get eventPlayLink => 'Play in a new tab';

  @override
  String get eventPlayFile => 'Open to play along';

  @override
  String get videoEditKept =>
      'Your edit is kept as you make it and plays with the video; Download makes a file of it.';

  @override
  String get videoEditReset => 'Reset';

  @override
  String get videoEditDownload => 'Download';

  @override
  String get videoEditDownloadMore => 'More downloads';

  @override
  String videoEditDownloadVideo(String format) {
    return 'The video ($format)';
  }

  @override
  String videoEditDownloadSilent(String format) {
    return 'The video without sound ($format)';
  }

  @override
  String videoEditDownloadSound(String format) {
    return 'The sound only ($format)';
  }

  @override
  String get videoEditDownloadParts => 'The separate files (ZIP)';

  @override
  String get videoEditDownloading => 'Making the file…';

  @override
  String get videoEditCouldntDownload => 'Couldn\'t make the file';

  @override
  String get videoEditOnTheVideo => 'On the video';

  @override
  String get videoEditLayerTab => 'Tab';

  @override
  String get videoEditLayerTabAbout =>
      'The tab along the bottom, as it showed while recording';

  @override
  String get videoEditTabInPicture => 'This take has the tab in its picture';

  @override
  String get videoEditTabNotKept =>
      'This take is from an earlier version: its tab can\'t be drawn over it';

  @override
  String get videoEditLayerTitle => 'Title';

  @override
  String get videoEditTitleEdit => 'Edit the title';

  @override
  String get videoEditTitleAbout => 'Top left · the first and last 15 s';

  @override
  String get videoEditTitleLine1 => 'First line';

  @override
  String get videoEditTitleLine2 => 'Second line';

  @override
  String get videoEditTitleCapture => 'Use the capture\'s name';

  @override
  String get videoEditTitleOff => 'No title';

  @override
  String get videoEditLayerWatermark => 'Watermark';

  @override
  String videoEditWatermarkAbout(String text) {
    return '“$text”, small, at the bottom right';
  }

  @override
  String get videoEditWatermarkLocked => 'Premium removes the watermark';

  @override
  String get videoEditFades => 'Fades';

  @override
  String get videoEditFadesAbout =>
      'The video from and to black, both sounds with it';

  @override
  String get videoEditMaster => 'Master';

  @override
  String get videoEditMasterAbout => 'Both sounds together, up to 200%';

  @override
  String get videoEditFadeIn => 'Fade in';

  @override
  String get videoEditFadeOut => 'Fade out';

  @override
  String videoEditFadeSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get videoEditFadesOff => 'No fades';

  @override
  String get videoEditTabStyle => 'Tab style';

  @override
  String get videoEditTabStyleAbout => 'How the tab looks over the video';

  @override
  String get videoEditTabStyleEdit => 'Change how the tab looks';

  @override
  String get videoEditTabSize => 'Size';

  @override
  String get videoEditTabBackground => 'Background';

  @override
  String get videoEditTabColors => 'Colours';

  @override
  String videoEditTabPercent(int percent) {
    return '$percent%';
  }

  @override
  String get videoEditTabColorsDark => 'White on black';

  @override
  String get videoEditTabColorsGold => 'Gold on black';

  @override
  String get videoEditTabColorsPrimary => 'Amber on black';

  @override
  String get videoEditTabColorsSecondary => 'Sand on black';

  @override
  String get videoEditTabAlign => 'Alignment';

  @override
  String get videoEditTabAlignLeft => 'Left';

  @override
  String get videoEditTabAlignCenter => 'Centre';

  @override
  String get videoEditTabAlignRight => 'Right';

  @override
  String get videoEditTabStyleReset => 'Default style';

  @override
  String get videoEditPictureSmaller => 'Smaller tab';

  @override
  String get videoEditPictureLarger => 'Larger tab';

  @override
  String get videoEditPictureResize => 'Drag up or down to resize the tab';

  @override
  String get videoEditPictureHideTab => 'Hide the tab';

  @override
  String get videoEditPictureHideTitle => 'Hide the title';

  @override
  String get videoEditPictureHideWatermark => 'Hide the watermark';

  @override
  String get metronome => 'Metronome';

  @override
  String get metronomeHide => 'Hide the metronome';

  @override
  String get metronomeSlower => 'Slower';

  @override
  String get metronomeFaster => 'Faster';

  @override
  String get metronomeTimeSignature => 'Time signature';

  @override
  String get metronomeEighths =>
      'Each click is an eighth note; the first of each group is accented.';

  @override
  String get metronomeStart => 'Start';

  @override
  String get metronomeStop => 'Stop';

  @override
  String metronomeFailed(String error) {
    return 'The metronome can\'t play here: $error';
  }

  @override
  String get deleteDontAskAgain => 'Don\'t ask again';

  @override
  String get deleteAskTitle => 'Ask before deleting';

  @override
  String get deleteAskOn =>
      'Deleting a capture or a file asks first, on this device.';

  @override
  String get deleteAskOff =>
      'Some deletes happen at once, without asking. Turn it on to be asked again.';

  @override
  String get trashTitle => 'Deleted';

  @override
  String get trashEmpty =>
      'Nothing deleted. What you delete waits here until you purge it.';

  @override
  String trashSummary(String items) {
    return '$items, kept until you purge them.';
  }

  @override
  String trashCaptures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count captures',
      one: '1 capture',
    );
    return '$_temp0';
  }

  @override
  String trashFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get trashShow => 'Show';

  @override
  String get trashPurge => 'Purge';

  @override
  String get trashPurgeTitle => 'Purge everything deleted?';

  @override
  String get trashPurgeBody =>
      'The deleted captures and files are deleted for good, on every device and in the cloud. This can\'t be undone.';

  @override
  String get trashPurged => 'Purged';

  @override
  String trashCouldntPurge(String error) {
    return 'Couldn\'t purge: $error';
  }

  @override
  String get trashRestore => 'Restore';

  @override
  String trashRestored(String name) {
    return 'Restored \"$name\"';
  }

  @override
  String get trashCapturesHeading => 'Captures';

  @override
  String trashFilesOf(String title) {
    return 'Files deleted from \"$title\"';
  }

  @override
  String trashDeletedOn(String date) {
    return 'Deleted $date';
  }

  @override
  String deletedItem(String name) {
    return 'Deleted \"$name\": restore it from Profile until you purge';
  }

  @override
  String get deleteUndo => 'Undo';

  @override
  String get camNotReadable =>
      'The camera won\'t start: another app may be using it (Teams, Zoom, the Camera app). Close it and try again, or flip to another camera.';

  @override
  String get camTryAgain => 'Try again';

  @override
  String get videoEditLaneChannels => 'Channels';

  @override
  String get videoEditChannelsStereo => 'Stereo';

  @override
  String get videoEditChannelsStereoTip => 'As recorded';

  @override
  String get videoEditChannelsLeft => 'Left';

  @override
  String get videoEditChannelsLeftTip => 'The left channel on both sides';

  @override
  String get videoEditChannelsRight => 'Right';

  @override
  String get videoEditChannelsRightTip => 'The right channel on both sides';

  @override
  String get videoEditChannelsMono => 'Mono';

  @override
  String get videoEditChannelsMonoTip => 'Both channels mixed, on both sides';

  @override
  String get videoEditLaneBalance => 'Balance';

  @override
  String get videoEditBalanceCentre => 'Centre';

  @override
  String get videoEditStereoPreviewNote =>
      'Download has the channels and balance; the preview plays the sound as recorded.';

  @override
  String get videoEditStemsSplit => 'Split into instruments';

  @override
  String get videoEditStemsTip =>
      'A rough split for now: the bass under 200 Hz, the drums over 4 kHz, the voice in the middle of the mix, the rest at its sides.';

  @override
  String get videoEditStemVocals => 'Vocals';

  @override
  String get videoEditStemDrums => 'Drums';

  @override
  String get videoEditStemBass => 'Bass';

  @override
  String get videoEditStemOther => 'Other';

  @override
  String get videoEditStemsPreviewNote =>
      'Download has the instruments\' levels; the preview plays the sound as recorded.';

  @override
  String videoEditBalanceLeft(int percent) {
    return 'L $percent';
  }

  @override
  String videoEditBalanceRight(int percent) {
    return 'R $percent';
  }

  @override
  String get keysHelp => 'Keyboard shortcuts';

  @override
  String get keysHelpTooltip => 'Keyboard shortcuts (H)';

  @override
  String get keysTab => 'Turning the tab';

  @override
  String get keysNextPhrase => 'Next phrase (a page-turner pedal too)';

  @override
  String get keysPreviousPhrase =>
      'Previous phrase (← too, with nothing playing along)';

  @override
  String get keysTakes => 'Takes';

  @override
  String get keysRetake =>
      'Start a take with the song from its start; recording, throw the take away and record it again';

  @override
  String get keysCut =>
      'Start a take with the song from its start; recording, save the take and start the next, the song from its start again';

  @override
  String get keysPlayAlongCam =>
      'Playing along (while the sidebar shows; ↑ and ↓ then turn the tab)';

  @override
  String get keysPlayAlongPlayer => 'Playing along (while the sidebar shows)';

  @override
  String get keysPlayPause => 'Play or pause the song';

  @override
  String get keysRestart => 'Back to the start, with the count-in';

  @override
  String get keysSkip => '10 seconds back or on';

  @override
  String get keysPreview => 'Preview';

  @override
  String get keysPlayPausePreview => 'Play or pause the preview';

  @override
  String get keysToStart =>
      'To the start of the kept part (again: of the video)';

  @override
  String get keysToEnd => 'To the end of the kept part (again: of the video)';

  @override
  String get keysStepTenth => 'A tenth of a second back or on';

  @override
  String get keysStepSecond => 'A second back or on';

  @override
  String get keysGeneral => 'Everywhere';

  @override
  String get keysShowHelp => 'Show or hide these shortcuts';

  @override
  String get keysInFields => 'Typing in a field, the keys type as usual.';

  @override
  String get keySpace => 'Space';

  @override
  String get keyAnyKey => 'Any key';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyPageUp => 'Page Up';

  @override
  String get keyHome => 'Home';

  @override
  String get keyEnd => 'End';

  @override
  String get keyShift => 'Shift';

  @override
  String get keysTextView => 'In the Text view';

  @override
  String get keysSelectAll => 'Select all the text';

  @override
  String get keysSelectPhrase =>
      'Select the phrase at the cursor; again, the next one too';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keysController => 'Game controller';

  @override
  String get buttonCross => 'Cross';

  @override
  String get buttonCircle => 'Circle';

  @override
  String get buttonSquare => 'Square';

  @override
  String get buttonTriangle => 'Triangle';

  @override
  String get buttonDpad => 'D-pad';

  @override
  String get videoEditDelay => 'Delay';

  @override
  String get videoEditDelayHint =>
      'To correct a Bluetooth speaker\'s or headphones\' delay, a millisecond at a time.';

  @override
  String videoEditDelayEarlier(int ms) {
    return '$ms ms earlier';
  }

  @override
  String videoEditDelayLater(int ms) {
    return '$ms ms later';
  }

  @override
  String get videoEditDelayType => 'Type the delay';

  @override
  String get videoEditDelayTitle => 'Song delay';

  @override
  String get videoEditDelayHelp => 'Milliseconds: + later, − earlier';

  @override
  String get videoEditDelaySet => 'Set';

  @override
  String get videoEditAutoAlign => 'Auto-align';

  @override
  String get videoEditAutoAlignTip =>
      'Find where the song lines up with the take: by their sounds, or with headphones by a recording of the part you play, or by the rhythm';

  @override
  String get videoEditAutoAlignTrackTip =>
      'Find where the track lines up with the video, by their sounds, or by the rhythm';

  @override
  String videoEditAlignListening(int done, int total) {
    return 'Listening… $done of $total';
  }

  @override
  String get videoEditAlignedSync =>
      'Found by its sound in the take, and lined up there';

  @override
  String videoEditAlignedLater(int ms) {
    return 'Lined up by the sound: moved $ms ms later';
  }

  @override
  String videoEditAlignedEarlier(int ms) {
    return 'Lined up by the sound: moved $ms ms earlier';
  }

  @override
  String get videoEditAlignedSame =>
      'Lined up by the sound: it was there already';

  @override
  String videoEditAlignedRoughLater(int ms, int spread) {
    return 'Lined up by the sound, roughly: moved $ms ms later; its parts disagree by $spread ms';
  }

  @override
  String videoEditAlignedRoughEarlier(int ms, int spread) {
    return 'Lined up by the sound, roughly: moved $ms ms earlier; its parts disagree by $spread ms';
  }

  @override
  String videoEditAlignedRhythmLater(int ms) {
    return 'Lined up by the rhythm: moved $ms ms later (it could be a beat off)';
  }

  @override
  String videoEditAlignedRhythmEarlier(int ms) {
    return 'Lined up by the rhythm: moved $ms ms earlier (it could be a beat off)';
  }

  @override
  String get videoEditAlignedRhythmSame =>
      'Lined up by the rhythm: it was there already (it could be a beat off)';

  @override
  String videoEditAlignedGuideLater(String guide, int ms) {
    return 'Lined up by your playing, against “$guide”: moved $ms ms later';
  }

  @override
  String videoEditAlignedGuideEarlier(String guide, int ms) {
    return 'Lined up by your playing, against “$guide”: moved $ms ms earlier';
  }

  @override
  String videoEditAlignedGuideSame(String guide) {
    return 'Lined up by your playing, against “$guide”: it was there already';
  }

  @override
  String get videoEditAlignNotFound =>
      'The song wasn\'t found in the take\'s sound, nor by the rhythm: zoom in and drag it under the take, or nudge it by ear';

  @override
  String get videoEditAlignNotFoundTrack =>
      'The track wasn\'t found in the video\'s sound, nor by the rhythm: zoom in and drag it, or nudge it by ear';

  @override
  String get videoEditAlignUnread => 'The sounds couldn\'t be read here';

  @override
  String videoEditSongOut(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'speaker': 'the speaker',
      'wired': 'wired headphones',
      'bluetooth': 'Bluetooth',
      'usb': 'a USB device',
      'airplay': 'AirPlay',
      'other': 'another output',
    });
    return 'Played through $_temp0';
  }

  @override
  String videoEditSongOutLatency(int ms) {
    return '; the device reported $ms ms';
  }

  @override
  String get videoEditSongOutChanged => '; the output changed during the take';

  @override
  String videoEditOutName(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'wired': 'these headphones',
      'bluetooth': 'this Bluetooth device',
      'usb': 'this USB device',
      'other': 'this output',
    });
    return '$_temp0';
  }

  @override
  String videoEditSongDelayRemember(String delay, String output) {
    return 'Remember $delay for $output';
  }

  @override
  String videoEditSongDelayForget(String output) {
    return 'Forget the delay for $output';
  }

  @override
  String videoEditSongDelayKept(String output) {
    return 'Kept for $output: its takes open with it';
  }

  @override
  String get downloadSettings => 'Download settings';

  @override
  String get downloadSettingsHide => 'Hide the download settings';

  @override
  String get sidebarPlayAlong => 'Play along';

  @override
  String get sidebarDownload => 'Download';

  @override
  String get sidebarHide => 'Hide the sidebar';

  @override
  String get downloadTabCam =>
      'A take\'s download is set while it\'s edited: what\'s on the video, how it sounds and its song.';

  @override
  String get videoEditMore => 'More';

  @override
  String get videoEditMainAdd => 'Play along with a song…';

  @override
  String get videoEditMainPlay => 'Play the song';

  @override
  String get videoEditMainPause => 'Pause the song';

  @override
  String get videoEditMainBar =>
      'The song playing along: tap or drag it to go there';

  @override
  String get videoEditRecBar =>
      'The take recording: where the song plays in it';

  @override
  String get videoEditRecTake => 'The take: where it played along the song';

  @override
  String get videoEditRecUnplaced => 'The take: not along this song';

  @override
  String get videoEditRecPlay => 'Play the take';

  @override
  String get videoEditRecStop => 'Stop the take';

  @override
  String get videoEditRecEdit => 'Edit the take';

  @override
  String get videoEditRecOver => 'Rec over this';

  @override
  String get shareWhoCanOpen => 'Who can open it';

  @override
  String get sharePublic => 'Public';

  @override
  String get sharePublicDetail =>
      'Anyone can find it, in tabs.cam\'s dictionary and on search engines, and open it. Make public only what you have the right to share.';

  @override
  String get shareUnlisted => 'Unlisted';

  @override
  String get shareUnlistedDetail => 'Anyone with the link can open it.';

  @override
  String get sharePrivate => 'Private';

  @override
  String get sharePrivateDetail => 'Only you can open it, even with the link.';

  @override
  String get shareDone => 'Done';

  @override
  String get linkPrivate =>
      'This capture is private: only its owner can open it.';

  @override
  String get dictionaryPublic => 'Public on tabs.cam';

  @override
  String get dictionaryPublicOpen => 'Open in tabs.cam';

  @override
  String get dictionaryMine => 'My captures';

  @override
  String get dictionaryMineOpen => 'Open the capture';
}
