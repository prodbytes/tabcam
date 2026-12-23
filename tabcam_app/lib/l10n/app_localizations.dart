import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// Profile: the language setting's title
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Profile: follow the device's language
  ///
  /// In en, this message translates to:
  /// **'Device\'s language'**
  String get languageSystem;

  /// Account: signed-out title
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// Account: why to sign in
  ///
  /// In en, this message translates to:
  /// **'Sign in to read tabs, share, and have your events backed up on every device you sign in on.'**
  String get accountSignInIntro;

  /// Account: Premium note when signed out
  ///
  /// In en, this message translates to:
  /// **'Signed in, tabs.cam Premium reads your scans into text tabs, transcribed in the cloud as they sync, and records you playing along with Cam.'**
  String get accountSignInPremium;

  /// Account: sign-in button
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get accountSignInWithGoogle;

  /// Account: the user's role line
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String accountRole(String role);

  /// Account: sync button
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get accountSyncNow;

  /// Account: sign-out button
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// Account: note under Sign out
  ///
  /// In en, this message translates to:
  /// **'Signing out keeps your events on this device.'**
  String get accountSignOutNote;

  /// Account: Premium status being checked
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get accountChecking;

  /// Account: Premium role name
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get accountRolePremium;

  /// Account: Free role name
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get accountRoleFree;

  /// Account: Free role when the check failed
  ///
  /// In en, this message translates to:
  /// **'Free (couldn\'t check)'**
  String get accountRoleFreeUnchecked;

  /// Account: sync status, signed out
  ///
  /// In en, this message translates to:
  /// **'Not syncing'**
  String get accountSyncOff;

  /// Account: sync status, in progress
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get accountSyncing;

  /// Account: sync status, failed
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get accountSyncFailed;

  /// Account: sync status with the time (HH:MM)
  ///
  /// In en, this message translates to:
  /// **'Synced at {time}'**
  String accountSyncedAt(String time);

  /// Account: sync status, done
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get accountSynced;

  /// Sync summary: events uploaded
  ///
  /// In en, this message translates to:
  /// **'{count} uploaded'**
  String accountSyncUploaded(int count);

  /// Sync summary: events downloaded
  ///
  /// In en, this message translates to:
  /// **'{count} downloaded'**
  String accountSyncDownloaded(int count);

  /// Sync error with the HTTP status
  ///
  /// In en, this message translates to:
  /// **'Sync failed (HTTP {status})'**
  String accountSyncFailedHttp(String status);

  /// Sync error with its technical reason
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {reason}'**
  String accountSyncFailedBecause(String reason);

  /// Sync error: session expired
  ///
  /// In en, this message translates to:
  /// **'Sign in again to sync'**
  String get accountSignInAgainToSync;

  /// Sync error: device clock skewed
  ///
  /// In en, this message translates to:
  /// **'This device\'s clock is off by {minutes} min: set it to the right time to sync'**
  String accountSyncClockOff(int minutes);

  /// Premium check error: session expired
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get accountSignInAgain;

  /// Premium check error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check Premium'**
  String get accountPremiumCheckFailed;

  /// Premium check error: service unavailable
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check Premium right now'**
  String get accountPremiumCheckFailedNow;

  /// Premium card title (product name)
  ///
  /// In en, this message translates to:
  /// **'tabs.cam Premium'**
  String get accountPremiumTitle;

  /// Premium card: what Premium does, for premium users
  ///
  /// In en, this message translates to:
  /// **'Text tabs and Cam are yours: your scans are transcribed in the cloud as they sync, and the text tab appears on the event by itself.'**
  String get accountPremiumActive;

  /// Premium card: expiry date (YYYY-MM-DD)
  ///
  /// In en, this message translates to:
  /// **'Premium until {date}.'**
  String accountPremiumUntil(String date);

  /// Premium card: the upgrade offer
  ///
  /// In en, this message translates to:
  /// **'Read your scans into text tabs, transcribed automatically in the cloud, and record yourself playing along with Cam. \$10 a month or \$100 a year: subscribe with {email}.'**
  String accountPremiumOffer(String email);

  /// Premium card: upgrade button
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get accountPremiumUpgrade;

  /// Premium card: voucher button
  ///
  /// In en, this message translates to:
  /// **'Redeem a voucher'**
  String get accountPremiumVoucher;

  /// Premium card: re-check button
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get accountPremiumCheckAgain;

  /// Premium card over a locked feature, signed out (a capture opened by its link)
  ///
  /// In en, this message translates to:
  /// **'Sign in, then subscribe to tabs.cam Premium from your profile.'**
  String get premiumSignInToSubscribe;

  /// Premium card over the locked Text view: what the feature is
  ///
  /// In en, this message translates to:
  /// **'Text is part of tabs.cam Premium: your scans read into a text tab you can edit, copy, verify, download and play along with. With Premium they\'re transcribed in the cloud as they sync, more accurately than on the phone.'**
  String get premiumTextFeature;

  /// Premium card over the locked Cam: what the feature is
  ///
  /// In en, this message translates to:
  /// **'Cam is part of tabs.cam Premium: record yourself playing along with the tab under the camera, one line at a time, turned by a key, a pedal or a nod of your head; play each take back with the tab turning as it did.'**
  String get premiumCamFeature;

  /// Locked Text view preview: caption over the made-up sample tab
  ///
  /// In en, this message translates to:
  /// **'A preview with a sample tab'**
  String get premiumSamplePreview;

  /// Home: banner for signed-in users without Premium
  ///
  /// In en, this message translates to:
  /// **'Text tabs and Cam are tabs.cam Premium features.'**
  String get homePremiumBanner;

  /// Event: tooltip of the locked Text or Cam tool
  ///
  /// In en, this message translates to:
  /// **'{feature}: tabs.cam Premium'**
  String eventPremiumTool(String feature);

  /// Snackbar: a link didn't open
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {url}'**
  String accountPremiumCouldntOpen(String url);

  /// Share role: edit
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get accountPeopleCanEdit;

  /// Share role: read only
  ///
  /// In en, this message translates to:
  /// **'Can view and add'**
  String get accountPeopleReadOnly;

  /// Share error: signed out
  ///
  /// In en, this message translates to:
  /// **'Sign in to share'**
  String get accountSignInToShare;

  /// Share error: session expired
  ///
  /// In en, this message translates to:
  /// **'Sign in again to share'**
  String get accountSignInAgainToShare;

  /// Share API error with HTTP status
  ///
  /// In en, this message translates to:
  /// **'Sharing failed (HTTP {status})'**
  String accountShareFailedHttp(String status);

  /// Share sheet: link option
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get accountShareLink;

  /// Share sheet: link unavailable
  ///
  /// In en, this message translates to:
  /// **'Needs sign-in and cloud sync'**
  String get accountShareLinkNeedsSync;

  /// Share sheet: link option description
  ///
  /// In en, this message translates to:
  /// **'Opens this capture in tabs.cam, for you and the people it\'s shared with'**
  String get accountShareLinkDetail;

  /// Share sheet: PDF option
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get accountSharePdf;

  /// Share sheet: PDF with images hidden
  ///
  /// In en, this message translates to:
  /// **'The text tab and links (the photos and scans are hidden)'**
  String get accountSharePdfHidden;

  /// Share sheet: PDF option description
  ///
  /// In en, this message translates to:
  /// **'Every photo and scan in one PDF, plus the text tab and links'**
  String get accountSharePdfDetail;

  /// Share sheet: text option
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get accountShareText;

  /// Share sheet: text option description
  ///
  /// In en, this message translates to:
  /// **'The text tab and links, as plain text'**
  String get accountShareTextDetail;

  /// Share sheet: text unavailable
  ///
  /// In en, this message translates to:
  /// **'No text tab yet: it\'s read after each capture'**
  String get accountShareTextNone;

  /// Share sheet: files option
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get accountShareFiles;

  /// Share sheet: files with images hidden
  ///
  /// In en, this message translates to:
  /// **'A zip of the videos, recordings, PDFs, the text tab and links (the photos and scans are hidden)'**
  String get accountShareFilesHidden;

  /// Share sheet: files option description
  ///
  /// In en, this message translates to:
  /// **'A zip of everything: photos, scans, videos, recordings, PDFs, the text tab and links'**
  String get accountShareFilesDetail;

  /// Snackbar: sharing failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share: {error}'**
  String accountShareFailed(String error);

  /// Exported PDF: heading of the links page
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get accountExportLinks;

  /// Account: sign-in not configured
  ///
  /// In en, this message translates to:
  /// **'Sign-in isn\'t set up in this build.'**
  String get accountSignInNotSetUp;

  /// Account: Google sign-in failed to start
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is unavailable: {reason}'**
  String accountGoogleUnavailable(String reason);

  /// Event: Add failed (before ': error')
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add'**
  String get eventCouldntAdd;

  /// Event: snackbar, picked files that aren't media
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file isn\'t} other{{count} files aren\'t}} a photo or video, so not added.'**
  String eventSkippedFiles(int count);

  /// Event: snackbar after adding to a capture with hidden images
  ///
  /// In en, this message translates to:
  /// **'Added. Images are hidden on this capture.'**
  String get eventAddedHidden;

  /// Home: the Premium banner's button (opens the account sheet)
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get eventUpgrade;

  /// Premium: closes the banner or the locked feature's card
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get eventNotNow;

  /// Event Text view: no images
  ///
  /// In en, this message translates to:
  /// **'Nothing to read: add a scan, a photo or a PDF.'**
  String get eventNothingToRead;

  /// Event Text view: reading
  ///
  /// In en, this message translates to:
  /// **'Reading the tab…'**
  String get eventReadingTab;

  /// Event Text view: transcribing in the cloud
  ///
  /// In en, this message translates to:
  /// **'Transcribing in the cloud: about 1 to 3 minutes a page. The text appears here when it\'s done, even if you leave.'**
  String get eventInCloud;

  /// Event Text view: no tab found
  ///
  /// In en, this message translates to:
  /// **'No tab found in the pages. Try rescanning closer and flatter.'**
  String get eventNoTab;

  /// Event Text view, when there's no tab (none found, the read failed, nothing to read): button that starts the text with a blank phrase to write the tab in
  ///
  /// In en, this message translates to:
  /// **'Write it yourself'**
  String get eventWriteTab;

  /// Event: Write it yourself couldn't save the blank text
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save'**
  String get eventCouldntSave;

  /// Event Text view: button to read again
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get eventReadAgain;

  /// Event: asked when tapping Rescan on the Text view
  ///
  /// In en, this message translates to:
  /// **'Rescan the pages?'**
  String get eventRescanTitle;

  /// Event: what Rescan does
  ///
  /// In en, this message translates to:
  /// **'Every photo and PDF is read again. A tab found replaces the current text, even if you edited it; if none is found, the text is kept.'**
  String get eventRescanBody;

  /// Event: Rescan's read is done and a tab found replaced the text: how long it took (minutes:seconds)
  ///
  /// In en, this message translates to:
  /// **'Rescanned in {time}.'**
  String eventRescanned(String time);

  /// Event: Rescan's read is done but found no tab, or failed: how long it took (minutes:seconds), why, and that the text is as it was
  ///
  /// In en, this message translates to:
  /// **'Rescanned in {time}. {reason} The text was kept.'**
  String eventRescanKept(String time, String reason);

  /// Event Text view: reading failed
  ///
  /// In en, this message translates to:
  /// **'Reading the tab failed.'**
  String get eventReadFailed;

  /// Event Text view: reading not available here
  ///
  /// In en, this message translates to:
  /// **'Reading tabs needs the Android or iOS app, or tabs.cam Premium.'**
  String get eventReadUnsupported;

  /// Event Text view: must sign in to read
  ///
  /// In en, this message translates to:
  /// **'Reading tabs needs you signed in.'**
  String get eventReadNeedsSignIn;

  /// Event Text view: sign-in button
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get eventSignIn;

  /// Event Text view: no reader
  ///
  /// In en, this message translates to:
  /// **'No text yet.'**
  String get eventNoTextYet;

  /// Event Text view: not read yet
  ///
  /// In en, this message translates to:
  /// **'Not read yet.'**
  String get eventNotReadYet;

  /// Event Text view: button to read the tab
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get eventRead;

  /// Event: snackbar on deleting the last file of a capture shared with the user
  ///
  /// In en, this message translates to:
  /// **'A shared capture keeps at least one file: only its owner deletes the capture.'**
  String get eventKeepOnePage;

  /// Delete confirmation body: the file deleted is the capture's last, so the capture is deleted with it
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is its only file, so the capture goes with it, to Deleted on the Profile tab: you can restore it there until you purge.'**
  String eventDeleteLastFile(String name);

  /// Event app bar tooltip, rename dialog title, and the file screen tool (beside Delete) that renames the file
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get eventRename;

  /// Event app bar tooltip
  ///
  /// In en, this message translates to:
  /// **'Clone'**
  String get eventClone;

  /// Event app bar tooltip
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get eventShare;

  /// Event tool: the list of the capture's files
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get eventFiles;

  /// Event file list: a photo or scan, numbered among the capture's pages
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String eventFilePage(int number);

  /// Event file list: a video, numbered among the capture's videos
  ///
  /// In en, this message translates to:
  /// **'Video {number}'**
  String eventFileVideo(int number);

  /// Event file list: a PDF, numbered among the capture's PDFs
  ///
  /// In en, this message translates to:
  /// **'PDF {number}'**
  String eventFilePdf(int number);

  /// Event file list: a recording, numbered among the capture's recordings
  ///
  /// In en, this message translates to:
  /// **'Recording {number}'**
  String eventFileRecording(int number);

  /// Event tool: show the text tab
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get eventText;

  /// Event tool: add pages
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get eventAdd;

  /// Event tool: rotate the page
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get eventRotate;

  /// Event: rotate failed (before ': error')
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rotate'**
  String get eventCouldntRotate;

  /// Event tool: delete the page
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get eventDelete;

  /// Capture screen: a file's delete button in the list
  ///
  /// In en, this message translates to:
  /// **'Delete file'**
  String get eventDeleteFile;

  /// Capture screen: download one file
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get eventDownload;

  /// Capture screen: download every file as a zip
  ///
  /// In en, this message translates to:
  /// **'Download all'**
  String get eventDownloadAll;

  /// Capture screen: a download failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download'**
  String get eventCouldntDownload;

  /// Capture screen: a file's menu (rename, download, delete) on a narrow phone
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get eventFileMore;

  /// Capture screen: deleting a file failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete'**
  String get eventCouldntDelete;

  /// Event file list: a file's drag handle, to change the files' order
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get eventReorder;

  /// Event: reorder failed (before ': error')
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reorder'**
  String get eventCouldntReorder;

  /// Event view tool / page filter: photos as taken
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get eventViewOriginal;

  /// Event view tool: processed (black and white) pages
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get eventViewScan;

  /// Page filter name: black ink on white
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get eventFilterTab;

  /// Add sheet: scan with the camera
  ///
  /// In en, this message translates to:
  /// **'Scan pages'**
  String get eventAddScan;

  /// Add sheet: scan detail
  ///
  /// In en, this message translates to:
  /// **'More tab pages, with the camera'**
  String get eventAddScanDetail;

  /// Add sheet: from the photo library
  ///
  /// In en, this message translates to:
  /// **'Photos & videos'**
  String get eventAddLibrary;

  /// Add sheet: photo library detail
  ///
  /// In en, this message translates to:
  /// **'From your photo library'**
  String get eventAddLibraryDetail;

  /// Add sheet: from files
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get eventAddFiles;

  /// Add sheet: files detail
  ///
  /// In en, this message translates to:
  /// **'Image, video, audio and PDF files'**
  String get eventAddFilesDetail;

  /// Add sheet: a link
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get eventAddLink;

  /// Add sheet: link detail
  ///
  /// In en, this message translates to:
  /// **'A lesson, a recording, the song online'**
  String get eventAddLinkDetail;

  /// Event banner: who shared it, and the access (eventReadOnly)
  ///
  /// In en, this message translates to:
  /// **'Shared by {owner} · {access}'**
  String eventSharedBy(String owner, String access);

  /// Event banner: shared captures are read only; adding a file makes the user's own copy of it
  ///
  /// In en, this message translates to:
  /// **'Read only · What you add goes to your copy'**
  String get eventReadOnly;

  /// Banner on a capture opened by its link by someone it isn't shared with
  ///
  /// In en, this message translates to:
  /// **'Opened by its link · Read only'**
  String get eventByLink;

  /// While a tab site's link is imported as a PDF of its page
  ///
  /// In en, this message translates to:
  /// **'Importing the page from {site}…'**
  String linkTabImporting(String site);

  /// A tab site's page was imported as a PDF beside its link
  ///
  /// In en, this message translates to:
  /// **'The page from {site} was added as a PDF, to read its tab.'**
  String linkTabImported(String site);

  /// On the web without Premium, a tab site's page isn't imported
  ///
  /// In en, this message translates to:
  /// **'Link added. On the web, importing the page from {site} needs tabs.cam Premium.'**
  String linkTabPremium(String site);

  /// A tab site's page couldn't be fetched or had no tab text
  ///
  /// In en, this message translates to:
  /// **'Link added. Couldn\'t import the page from {site}.'**
  String linkTabFailed(String site);

  /// Button: leave a capture opened by its link, to sign in
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get linkSignIn;

  /// While a capture opened by its link loads
  ///
  /// In en, this message translates to:
  /// **'Opening the capture…'**
  String get linkOpening;

  /// Button: open the capture's link again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get linkTryAgain;

  /// A capture's link that didn't open
  ///
  /// In en, this message translates to:
  /// **'This capture can\'t be opened. The link may be wrong, its owner may have deleted it, or you may be offline.'**
  String get linkUnavailable;

  /// Message after adding files to a capture shared with the user: they went to the user's own copy, which opens
  ///
  /// In en, this message translates to:
  /// **'Added to your copy, \"{title}\"'**
  String eventAddedToCopy(String title);

  /// Message when a link to a file's edit view opens on a capture shared with the user: the editor opens on the user's own copy, where the edit is kept
  ///
  /// In en, this message translates to:
  /// **'The editor opens on your copy, \"{title}\"'**
  String eventEditOnCopy(String title);

  /// Message when Cam opens on a capture shared with the user: it opens on the user's own copy, where its takes go
  ///
  /// In en, this message translates to:
  /// **'Cam records into your copy, \"{title}\"'**
  String eventCamOnCopy(String title);

  /// Snackbar after cloning an event
  ///
  /// In en, this message translates to:
  /// **'Cloned as \"{title}\"'**
  String eventClonedAs(String title);

  /// Snackbar when cloning fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clone: {error}'**
  String eventCouldntClone(String error);

  /// Rename dialog: the capture's name field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get eventName;

  /// Rename dialog: the optional field for the study (a group of related captures, such as 'Jazz chords') the capture is in; Home filters by it
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get eventStudy;

  /// Rename dialog: the line under the Study field
  ///
  /// In en, this message translates to:
  /// **'Optional: groups related captures'**
  String get eventStudyHelp;

  /// Rename dialog button; camera close tooltip
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get eventCancel;

  /// Rename dialog button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventSave;

  /// Sign-in sheet title, reading tabs
  ///
  /// In en, this message translates to:
  /// **'Sign in to read tabs'**
  String get eventGateReadTabTitle;

  /// Sign-in sheet, reading tabs
  ///
  /// In en, this message translates to:
  /// **'Reading a tab into text needs you signed in.'**
  String get eventGateReadTabDetail;

  /// Sign-in sheet title, sharing
  ///
  /// In en, this message translates to:
  /// **'Sign in to share'**
  String get eventGateShareTitle;

  /// Sign-in sheet, sharing
  ///
  /// In en, this message translates to:
  /// **'Sharing needs you signed in.'**
  String get eventGateShareDetail;

  /// Sign-in sheet body; detail is eventGate...Detail
  ///
  /// In en, this message translates to:
  /// **'{detail} Signed out, you can still scan and add to your captures; they stay on this device.'**
  String eventGateBody(String detail);

  /// Sign-in sheet button
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get eventSignInGoogle;

  /// Camera screen: no camera
  ///
  /// In en, this message translates to:
  /// **'No camera found.'**
  String get eventNoCamera;

  /// Camera screen: permission denied
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t allowed: let tabs.cam use it in the browser\'s site settings.'**
  String get eventCameraNotAllowed;

  /// Camera screen: camera error
  ///
  /// In en, this message translates to:
  /// **'The camera failed: {error}'**
  String eventCameraFailed(String error);

  /// Camera screen: snackbar, shot failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t take the picture: {error}'**
  String eventCouldntTakePicture(String error);

  /// Camera screen: close with pages taken
  ///
  /// In en, this message translates to:
  /// **'Discard {count, plural, =1{1 page} other{{count} pages}}?'**
  String eventDiscardPages(int count);

  /// Camera screen: discard dialog, keep
  ///
  /// In en, this message translates to:
  /// **'Keep scanning'**
  String get eventKeepScanning;

  /// Camera screen: discard dialog, discard
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get eventDiscard;

  /// Camera screen title with no pages yet
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get eventScanTitle;

  /// Camera screen title: pages taken
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String eventPageCount(int count);

  /// Camera screen tooltip
  ///
  /// In en, this message translates to:
  /// **'Flip camera'**
  String get eventFlipCamera;

  /// Capture screen tool: record yourself playing along with the tab
  ///
  /// In en, this message translates to:
  /// **'Cam'**
  String get eventCam;

  /// Cam: start recording
  ///
  /// In en, this message translates to:
  /// **'Rec'**
  String get camRec;

  /// Cam: stop recording or playing
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get camStop;

  /// Cam: the Rec button's tooltip; the 1 key does it too
  ///
  /// In en, this message translates to:
  /// **'Rec (.)'**
  String get camRecKey;

  /// Cam: the Stop button's tooltip while recording; the 1 key does it too, the / key saves the take and starts a new one, and the . key throws the take away and starts it again
  ///
  /// In en, this message translates to:
  /// **'Stop · new take (/ or ,) · redo (.)'**
  String get camStopKey;

  /// Cam: the Redo button's label (the . key): the take recording thrown away, recorded again from the start
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get camRedo;

  /// Cam: Redo's tooltip
  ///
  /// In en, this message translates to:
  /// **'Redo (.): throw this take away and record it again from the start, its 2 s count-in first'**
  String get camRedoTip;

  /// Cam: the New take button's label (the / and , keys): the take kept, the next recorded from the start
  ///
  /// In en, this message translates to:
  /// **'New take'**
  String get camNewTake;

  /// Cam: New take's tooltip while a take records
  ///
  /// In en, this message translates to:
  /// **'New take (/ or ,): keep this take and record the next from the start, its 2 s count-in first'**
  String get camNewTakeTip;

  /// Cam: New take's tooltip while no take records
  ///
  /// In en, this message translates to:
  /// **'New take (/ or ,): record a take with the song from its start, its 2 s count-in first'**
  String get camNewTakeIdleTip;

  /// Cam: the tooltip of the arrow beside Rec, which opens a menu to choose the microphone takes record from
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get camMicChoose;

  /// Cam: the tooltip of the level meter beside Rec, which shows how loud the microphone is (green, yellow, red); tapped, it opens the input volume menu
  ///
  /// In en, this message translates to:
  /// **'Microphone level: tap to set the input volume'**
  String get camMicLevel;

  /// Cam: the heading of the menu that opens when the level meter beside Rec is tapped; its slider sets how loud the microphone records the takes
  ///
  /// In en, this message translates to:
  /// **'Input volume'**
  String get camMicGain;

  /// Cam: the input volume in its menu, in decibels; db is signed, such as +6, 0 or −6
  ///
  /// In en, this message translates to:
  /// **'{db} dB'**
  String camMicGainDb(String db);

  /// Cam: the button in the input volume menu that puts the volume back to 0 dB, as the microphone gives it
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get camMicGainReset;

  /// Cam: the heading of Rec's menu, over the list of microphones
  ///
  /// In en, this message translates to:
  /// **'Record from'**
  String get camMicHeading;

  /// Cam: Rec's menu, the system's default microphone
  ///
  /// In en, this message translates to:
  /// **'Default microphone'**
  String get camMicDefault;

  /// Cam (Android): Rec's menu, the phone's own microphone
  ///
  /// In en, this message translates to:
  /// **'Phone microphone'**
  String get camMicBuiltIn;

  /// Cam: Rec's menu, a microphone the system gives no name
  ///
  /// In en, this message translates to:
  /// **'Microphone {n}'**
  String camMicUnnamed(int n);

  /// Cam: the microphone chosen in Rec's menu didn't open
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {name}: takes record from the default microphone.'**
  String camMicFailed(String name);

  /// Cam: play the last take back
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get camPlay;

  /// Cam: hides the text tab along the bottom of the screen (it still turns and is still in takes)
  ///
  /// In en, this message translates to:
  /// **'Hide tab'**
  String get camHideTab;

  /// Cam: shows the hidden text tab along the bottom of the screen again
  ///
  /// In en, this message translates to:
  /// **'Show tab'**
  String get camShowTab;

  /// Cam: label of the button beside Hide tab that switches auto-pass on and off (the tab turns by itself where it turned before while the same song played)
  ///
  /// In en, this message translates to:
  /// **'Auto-pass'**
  String get camAutoPass;

  /// Cam: auto-pass button tooltip while it's on
  ///
  /// In en, this message translates to:
  /// **'Auto-pass on: the tab turns by itself where you turned it along the song'**
  String get camAutoPassOn;

  /// Cam: auto-pass button tooltip while it's off
  ///
  /// In en, this message translates to:
  /// **'Auto-pass off: the tab turns only when you turn it, and no phrase passes are recorded'**
  String get camAutoPassOff;

  /// Cam: previous neckline tooltip
  ///
  /// In en, this message translates to:
  /// **'Previous phrase (↑)'**
  String get camPrevious;

  /// Cam: next neckline tooltip
  ///
  /// In en, this message translates to:
  /// **'Next phrase (↓)'**
  String get camNext;

  /// Cam: the capture has no text tab
  ///
  /// In en, this message translates to:
  /// **'No text tab yet: read the capture\'s tab to play along with it.'**
  String get camNoTab;

  /// Cam: a take's name, by the time it started (hours and minutes, 24-hour, such as 14:32; with the seconds should another take that day have that name); the sidebar lists takes under their day, so the date isn't in it
  ///
  /// In en, this message translates to:
  /// **'Take {time}'**
  String camTake(String time);

  /// Cam: a take was saved
  ///
  /// In en, this message translates to:
  /// **'{name} added to the capture'**
  String camSaved(String name);

  /// Cam: recording failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t record: {error}'**
  String camCouldntRecord(String error);

  /// Cam: the . key threw the take being recorded away (it isn't saved) and a new one starts
  ///
  /// In en, this message translates to:
  /// **'Take thrown away: recording it again'**
  String get camTakeDiscarded;

  /// Cam (iOS): the take, recorded in HEVC, is being made H.264 as it's saved
  ///
  /// In en, this message translates to:
  /// **'Saving the take so every browser plays it…'**
  String get camConvertingTake;

  /// Cam (iOS): making the HEVC take H.264 failed, and why; the take is kept as recorded
  ///
  /// In en, this message translates to:
  /// **'The take was saved as the camera recorded it, which some browsers can\'t play: {reason}'**
  String camTakeNotH264(String reason);

  /// Cam (web): no microphone (refused or missing), so no take is recorded
  ///
  /// In en, this message translates to:
  /// **'No take without its sound: allow the microphone for this site, or connect one, and press Rec again.'**
  String get camNoSound;

  /// Cam (Android): the take's sound, recorded apart from the camera, couldn't be put into the take, and why
  ///
  /// In en, this message translates to:
  /// **'The take was saved without its sound: {reason}'**
  String camTakeNoSound(String reason);

  /// Cam (Android): the take was saved with its sound, but something went wrong with it (it stopped early, or it's all silence), and what
  ///
  /// In en, this message translates to:
  /// **'Check the take\'s sound: {reason}'**
  String camTakeSoundWarning(String reason);

  /// Cam app bar: shows the sidebar of recordings, videos and links to play along with
  ///
  /// In en, this message translates to:
  /// **'Play along with a file'**
  String get camAlong;

  /// Cam app bar: hides that sidebar
  ///
  /// In en, this message translates to:
  /// **'Hide the files to play along'**
  String get camAlongHide;

  /// Cam sidebar heading
  ///
  /// In en, this message translates to:
  /// **'Play along'**
  String get camAlongTitle;

  /// Cam sidebar heading over Cam's takes, listed last; tapping one plays it along
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get camAlongTakes;

  /// Cam sidebar: the heading, under Takes, over the takes recorded today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get camAlongToday;

  /// Cam sidebar: the heading, under Takes, over the takes recorded yesterday (older days show their date)
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get camAlongYesterday;

  /// Cam sidebar heading over the capture's PDFs; tapping one shows it beside the camera
  ///
  /// In en, this message translates to:
  /// **'Follow a PDF'**
  String get camAlongPdfs;

  /// Play-along sidebar: tooltip of the Delete button at the right of a file's row; it asks first, as the capture's list does
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String camAlongDelete(String name);

  /// Cam: a take was saved, and the takes older than the last ones kept went to Deleted
  ///
  /// In en, this message translates to:
  /// **'{name} added to the capture; the older takes went to Deleted'**
  String camSavedPruned(String name);

  /// Play-along sidebar: tooltip of a take's Keep button, not kept yet
  ///
  /// In en, this message translates to:
  /// **'Keep {name}: it won\'t go to Deleted with the older takes'**
  String camAlongKeep(String name);

  /// Play-along sidebar: tooltip of a take's Keep button, kept
  ///
  /// In en, this message translates to:
  /// **'{name} kept: tap to let it go with the older takes'**
  String camAlongKept(String name);

  /// Play-along sidebar: tooltip of the menu on the Takes heading
  ///
  /// In en, this message translates to:
  /// **'How many takes to keep: as new ones are saved, the older ones go to Deleted; the ones you keep stay'**
  String get camAlongKeepMenu;

  /// Play-along sidebar: an item of the Takes heading's menu
  ///
  /// In en, this message translates to:
  /// **'Keep the last {count}'**
  String camAlongKeepLast(int count);

  /// Play-along sidebar: the Takes heading's menu item that keeps every take
  ///
  /// In en, this message translates to:
  /// **'Keep them all'**
  String get camAlongKeepAll;

  /// Play-along sidebar: the Takes heading's menu button, the last takes kept
  ///
  /// In en, this message translates to:
  /// **'Last {count}'**
  String camAlongKeepLastShort(int count);

  /// Play-along sidebar: the Takes heading's menu button, every take kept
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get camAlongKeepAllShort;

  /// Play-along sidebar: tooltip of the Edit button (scissors) on a take's row, before Delete; it opens the video editor on that take
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String camAlongEdit(String name);

  /// Cam sidebar: tooltip of a PDF not showing
  ///
  /// In en, this message translates to:
  /// **'Show the PDF beside the camera'**
  String get camAlongPdfShow;

  /// Cam: tooltip of the PDF showing, and of its Close
  ///
  /// In en, this message translates to:
  /// **'Hide the PDF'**
  String get camAlongPdfHide;

  /// Sidebar heading over the capture's images and PDFs (a recording's file screen); tapping one shows it beside
  ///
  /// In en, this message translates to:
  /// **'Follow a page or PDF'**
  String get camAlongFollow;

  /// Sidebar: tooltip of an image not showing
  ///
  /// In en, this message translates to:
  /// **'Show the page beside it'**
  String get camAlongPageShow;

  /// Sidebar: tooltip of the image showing, and of its Close
  ///
  /// In en, this message translates to:
  /// **'Hide the page'**
  String get camAlongPageHide;

  /// Play-along sidebar: tapping the text tab row shows the capture's text in a pane beside the camera or file
  ///
  /// In en, this message translates to:
  /// **'Show the text beside it'**
  String get camAlongTextShow;

  /// Play-along sidebar and the text's pane: hides the text shown beside the camera or file
  ///
  /// In en, this message translates to:
  /// **'Hide the text'**
  String get camAlongTextHide;

  /// Cam backing track: play; the space bar does it too
  ///
  /// In en, this message translates to:
  /// **'Play (space)'**
  String get camAlongPlay;

  /// Cam backing track: pause; the space bar does it too
  ///
  /// In en, this message translates to:
  /// **'Pause (space)'**
  String get camAlongPause;

  /// Play-along sidebar: the file playing along goes back to its start (its section's when it has one), counting in again if it was playing; the 0 key does it too.
  ///
  /// In en, this message translates to:
  /// **'Back to the start (0)'**
  String get camAlongRestart;

  /// Cam: the file playing along goes 10 seconds back («).
  ///
  /// In en, this message translates to:
  /// **'Back 10 seconds (←)'**
  String get camAlongBack;

  /// Cam: the file playing along goes 10 seconds forward (»).
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds (→)'**
  String get camAlongForward;

  /// Tooltip of the play-along player's count-in button while it's on: a press on play waits 2 seconds before playing (time to get from the keyboard to the instrument).
  ///
  /// In en, this message translates to:
  /// **'Count-in on: 2 seconds of silence before it plays'**
  String get camAlongCountInOn;

  /// Tooltip of the play-along player's count-in button while it's off.
  ///
  /// In en, this message translates to:
  /// **'Count-in off: it plays right away'**
  String get camAlongCountInOff;

  /// Cam: the file playing along repeats; tapping turns it off.
  ///
  /// In en, this message translates to:
  /// **'Repeat on: it starts over at its end'**
  String get camAlongRepeatOn;

  /// Cam: the file playing along stops at its end; tapping turns repeat on.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get camAlongRepeatOff;

  /// Cam: the part of the file playing along that repeats, from start to end (times like 0:12).
  ///
  /// In en, this message translates to:
  /// **'Section {start}–{end}'**
  String camAlongSection(String start, String end);

  /// Cam: sets the repeated section's start where it plays now.
  ///
  /// In en, this message translates to:
  /// **'Start the section here'**
  String get camAlongSectionStart;

  /// Cam: sets the repeated section's end where it plays now.
  ///
  /// In en, this message translates to:
  /// **'End the section here'**
  String get camAlongSectionEnd;

  /// Cam: drops the section; the whole file plays again.
  ///
  /// In en, this message translates to:
  /// **'Play all of it'**
  String get camAlongSectionClear;

  /// Cam's player: the button at the right of the progress bar that forgets the song's phrase passes (the timing marks on the bar), so auto-pass no longer turns the tab along it
  ///
  /// In en, this message translates to:
  /// **'Clear the phrase passes marked on the bar'**
  String get camAlongPhrasesClear;

  /// Cam: the slider that slows down (or speeds up) the file playing along; the pitch stays.
  ///
  /// In en, this message translates to:
  /// **'Speed: slower to the left, faster to the right'**
  String get camAlongSpeed;

  /// Cam: the speed shown beside the slider (0.75×) and the reset button after it; tapping either goes back to normal speed.
  ///
  /// In en, this message translates to:
  /// **'Normal speed (1×)'**
  String get camAlongSpeedNormal;

  /// Cam: the − button left of the speed slider
  ///
  /// In en, this message translates to:
  /// **'Slower (5 % less)'**
  String get camAlongSlower;

  /// Cam: the + button right of the speed slider
  ///
  /// In en, this message translates to:
  /// **'Faster (5 % more)'**
  String get camAlongFaster;

  /// Cam: stops the file playing along, back at its start.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get camAlongStop;

  /// Cam: head gestures toggle, on
  ///
  /// In en, this message translates to:
  /// **'Head gestures on: nod up or right for the next line, down or left for the one before'**
  String get camHeadsOn;

  /// Cam: head gestures toggle, off
  ///
  /// In en, this message translates to:
  /// **'Head gestures off'**
  String get camHeadsOff;

  /// Cam: permission denied
  ///
  /// In en, this message translates to:
  /// **'The camera or microphone isn\'t allowed: let tabs.cam use them in the settings.'**
  String get camNotAllowed;

  /// Camera screen: finish
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get eventDone;

  /// Camera screen: shutter
  ///
  /// In en, this message translates to:
  /// **'Take a picture'**
  String get eventTakePicture;

  /// Camera screen: no camera, pick photos
  ///
  /// In en, this message translates to:
  /// **'Choose photos instead'**
  String get eventChoosePhotos;

  /// Bottom navigation: the Home tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTabHome;

  /// Bottom navigation: the Capture tab
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get homeTabCapture;

  /// Bottom navigation: the Profile tab
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeTabProfile;

  /// Profile tab's tooltip when signed in
  ///
  /// In en, this message translates to:
  /// **'Signed in as {identity}'**
  String homeSignedInAs(String identity);

  /// Message: a link's capture isn't on this device
  ///
  /// In en, this message translates to:
  /// **'That capture isn\'t on this device.'**
  String get homeLinkNotHere;

  /// Message: sign in to open a linked capture
  ///
  /// In en, this message translates to:
  /// **'Sign in (Profile) to open the capture in this link.'**
  String get homeLinkSignIn;

  /// Message: a linked capture isn't shared with the user
  ///
  /// In en, this message translates to:
  /// **'That capture isn\'t shared with you. Ask its owner to share it with your email address.'**
  String get homeLinkNotShared;

  /// Message after a capture: its title and what it holds (homePages etc.)
  ///
  /// In en, this message translates to:
  /// **'Saved \"{title}\" ({contents})'**
  String homeSaved(String title, String contents);

  /// Action on the saved message: open the event
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpen;

  /// Message: scanning failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t scan: {error}'**
  String homeScanFailed(String error);

  /// Scan: the camera permission was refused (follows "Couldn't scan:")
  ///
  /// In en, this message translates to:
  /// **'the camera isn\'t allowed. Let tabs.cam use it in the settings.'**
  String get scanCameraNotAllowed;

  /// Message: adding media or a link failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add: {error}'**
  String homeAddFailed(String error);

  /// Message: files picked that aren't photos or videos
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file isn\'t a photo or video, so not added.} other{{count} files aren\'t a photo or video, so not added.}}'**
  String homeSkipped(int count);

  /// An event's page count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String homePages(int count);

  /// An event's video count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video} other{{count} videos}}'**
  String homeVideos(int count);

  /// An event's audio recording count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording} other{{count} recordings}}'**
  String homeAudio(int count);

  /// An event's PDF count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 PDF} other{{count} PDFs}}'**
  String homePdfs(int count);

  /// An event's link count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 link} other{{count} links}}'**
  String homeLinks(int count);

  /// Capture tab: the Scan button
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get homeScan;

  /// Capture tab: what Scan does
  ///
  /// In en, this message translates to:
  /// **'With the camera: the page is found, straightened and cleaned up, and you can take several in a row.'**
  String get homeScanDetail;

  /// Capture tab: the uploads section's title
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeAdd;

  /// Capture tab: add from the photo library
  ///
  /// In en, this message translates to:
  /// **'Photos & videos'**
  String get homeAddPhotos;

  /// Capture tab: Photos & videos' detail
  ///
  /// In en, this message translates to:
  /// **'From your photo library'**
  String get homeAddPhotosDetail;

  /// Capture tab: add files
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get homeAddFiles;

  /// Capture tab: Files' detail
  ///
  /// In en, this message translates to:
  /// **'Image and video files'**
  String get homeAddFilesDetail;

  /// Capture tab: add a link
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get homeAddLink;

  /// Capture tab: Link's detail
  ///
  /// In en, this message translates to:
  /// **'A lesson, a backing track, a video'**
  String get homeAddLinkDetail;

  /// Capture tab: start a capture from a search (the dictionary's: a song's videos, tabs and public captures); also the search screen's title
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeAddSearch;

  /// Capture tab: Search's detail
  ///
  /// In en, this message translates to:
  /// **'A song\'s videos, tabs and captures'**
  String get homeAddSearchDetail;

  /// Profile tab in a build without sign-in
  ///
  /// In en, this message translates to:
  /// **'Sign-in isn\'t set up in this build: your events stay on this device.'**
  String get homeNoSignIn;

  /// Profile tab: the About section's title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get homeAbout;

  /// About: in place of the version in a development build
  ///
  /// In en, this message translates to:
  /// **'(development build)'**
  String get homeDevelopmentBuild;

  /// About: what the app does
  ///
  /// In en, this message translates to:
  /// **'Scan guitar tabs, read them as text, and share them.'**
  String get homeAboutDetail;

  /// About: the button to the licenses
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get homeLicenses;

  /// Home: the user's own events' section
  ///
  /// In en, this message translates to:
  /// **'My captures'**
  String get homeLibraryMine;

  /// Home: no events of the user's own
  ///
  /// In en, this message translates to:
  /// **'Nothing of your own yet: go to Capture to add some.'**
  String get homeLibraryMineEmpty;

  /// Home: the section of events shared with the user
  ///
  /// In en, this message translates to:
  /// **'Shared with me'**
  String get homeLibraryShared;

  /// Home: the search field's hint
  ///
  /// In en, this message translates to:
  /// **'Search captures'**
  String get homeSearch;

  /// Home: the button that empties the search
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get homeSearchClear;

  /// Home: the button (and its menu's heading) that picks the captures' order
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get homeSort;

  /// Home's order: the captures not opened for longest first
  ///
  /// In en, this message translates to:
  /// **'Least recently opened'**
  String get homeSortLeastOpened;

  /// Home's order: the last opened first (the default)
  ///
  /// In en, this message translates to:
  /// **'Recently opened'**
  String get homeSortRecentlyOpened;

  /// Home's order: the newest captures first
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get homeSortNewest;

  /// Home's order: the oldest captures first
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get homeSortOldest;

  /// Home's order: by title, A to Z
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get homeSortTitle;

  /// Home's order: by artist, A to Z
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get homeSortArtist;

  /// Home: no event matches the search
  ///
  /// In en, this message translates to:
  /// **'No captures match “{query}”'**
  String homeSearchNone(String query);

  /// Home with no events: the title
  ///
  /// In en, this message translates to:
  /// **'No tabs yet'**
  String get homeLibraryEmpty;

  /// Home: signed in, the first sync is bringing the captures
  ///
  /// In en, this message translates to:
  /// **'Loading your captures…'**
  String get homeLibraryLoading;

  /// Home: nothing here and the first sync failed
  ///
  /// In en, this message translates to:
  /// **'Your captures couldn\'t be loaded'**
  String get homeLibraryLoadFailed;

  /// Home: retry loading the captures
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get homeLibraryTryAgain;

  /// Home with no events: what to do
  ///
  /// In en, this message translates to:
  /// **'Go to Capture to scan a tab with the camera (the page is found, straightened and cleaned up for you), or to add photos, videos, files and links.'**
  String get homeLibraryEmptyDetail;

  /// Dialog: remove an event shared with the user
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\"?'**
  String homeLibraryRemoveTitle(String title);

  /// Dialog: what removing a shared event does
  ///
  /// In en, this message translates to:
  /// **'It goes from your library. {owner} keeps it, and can share it with you again.'**
  String homeLibraryRemoveBody(String owner);

  /// Dialog button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get homeLibraryCancel;

  /// Button / menu item: remove a shared event
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get homeLibraryRemove;

  /// Message: removing a shared event failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove: {error}'**
  String homeLibraryRemoveFailed(String error);

  /// Dialog: delete an event
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String homeLibraryDeleteTitle(String title);

  /// Dialog: what deleting an event does
  ///
  /// In en, this message translates to:
  /// **'It goes to Deleted, on the Profile tab, with its files and text tab: you can restore it there until you purge.'**
  String get homeLibraryDeleteBody;

  /// Button / menu item: delete an event
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get homeLibraryDelete;

  /// Event card: its images are hidden
  ///
  /// In en, this message translates to:
  /// **'images hidden'**
  String get homeLibraryImagesHidden;

  /// Event card: it has a text tab
  ///
  /// In en, this message translates to:
  /// **'text'**
  String get homeLibraryText;

  /// Event card: who shared it
  ///
  /// In en, this message translates to:
  /// **'shared by {owner}'**
  String homeLibrarySharedBy(String owner);

  /// Event card: the menu's tooltip
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeLibraryMore;

  /// Event card menu item
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get homeLibraryRename;

  /// Event card menu item
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get homeLibraryShare;

  /// Event card menu item
  ///
  /// In en, this message translates to:
  /// **'Clone'**
  String get homeLibraryClone;

  /// Maintenance screen's default message
  ///
  /// In en, this message translates to:
  /// **'Sorry, tabs.cam is down for maintenance. Please try again later.'**
  String get homeMaintenanceDefault;

  /// Snackbar after copying the text tab
  ///
  /// In en, this message translates to:
  /// **'Tab copied'**
  String get textViewTabCopied;

  /// Snackbar when fret up/down has no number under the cursor
  ///
  /// In en, this message translates to:
  /// **'Put the cursor on a fret number'**
  String get textViewPutCursorOnFret;

  /// Snackbar when Fix needs Premium
  ///
  /// In en, this message translates to:
  /// **'Fix is part of tabs.cam Premium'**
  String get textViewFixPremium;

  /// Snackbar action to upgrade to Premium
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get textViewUpgrade;

  /// Snackbar when Fix needs a new sign-in
  ///
  /// In en, this message translates to:
  /// **'Sign in again to use Fix'**
  String get textViewFixSignIn;

  /// Snackbar when the Fix service is not available
  ///
  /// In en, this message translates to:
  /// **'Fix isn\'t available yet'**
  String get textViewFixUnavailable;

  /// Snackbar when the Fix lookup fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check online right now. Try again later.'**
  String get textViewCheckFailed;

  /// Snackbar when the text was edited during Fix
  ///
  /// In en, this message translates to:
  /// **'The text changed meanwhile: tap Fix again'**
  String get textViewTextChanged;

  /// Snackbar when Fix finds no corrections
  ///
  /// In en, this message translates to:
  /// **'The tab matches the one found online'**
  String get textViewTabMatches;

  /// Snackbar when Fix finds no tab for the song
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find this song\'s tab online'**
  String get textViewTabNotFound;

  /// Snackbar after the review, with the number of accepted corrections
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 correction applied} other{{count} corrections applied}}'**
  String textViewApplied(int count);

  /// Button copying the text tab
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get textViewCopy;

  /// Name of the Columns toggle, splitting the Text view in two columns, the tab's first half on the left and the second on the right
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get textViewColumns;

  /// Tooltip of the Columns button while off
  ///
  /// In en, this message translates to:
  /// **'Columns: show the tab in two columns, split in half'**
  String get textViewColumnsTip;

  /// Tooltip of the Columns button while on
  ///
  /// In en, this message translates to:
  /// **'Columns: back to one column, to edit'**
  String get textViewColumnsOn;

  /// Text view: tooltip of Notes, off
  ///
  /// In en, this message translates to:
  /// **'Notes: show each fret\'s note, from the string\'s tuning'**
  String get textViewNotesTip;

  /// Text view: tooltip of Notes while it shows the notes' names; a tap goes on to their intervals (I, bIII, V…) from each chord's root
  ///
  /// In en, this message translates to:
  /// **'Intervals: show each note\'s interval from its chord\'s root, in Roman numerals'**
  String get textViewNotesOn;

  /// Text view: tooltip of Notes while it shows the notes' intervals; a tap goes back to the frets
  ///
  /// In en, this message translates to:
  /// **'Intervals: back to the frets'**
  String get textViewIntervalsOn;

  /// Text view: tooltip of the zoom's percentage between Zoom in and Zoom out (shown once zoomed); tapped, the text goes back to 100%
  ///
  /// In en, this message translates to:
  /// **'Back to the usual size'**
  String get textViewZoomReset;

  /// Button that corrects the tab from the song's tab online
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get textViewFix;

  /// Button reading the tab from the pages again
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get textViewRescan;

  /// Tooltip of the Rescan button
  ///
  /// In en, this message translates to:
  /// **'Read the tab from the pages again'**
  String get textViewRescanTip;

  /// Tooltip of the Rescan button, off while the text is marked Verified
  ///
  /// In en, this message translates to:
  /// **'The text is verified: unmark Verified to rescan'**
  String get textViewRescanVerified;

  /// Text view: shown while Rescan reads the pages
  ///
  /// In en, this message translates to:
  /// **'Rescanning the pages…'**
  String get textViewRescanning;

  /// Progress text while Fix runs
  ///
  /// In en, this message translates to:
  /// **'Looking for the song\'s tab online…'**
  String get textViewLookingOnline;

  /// Toggle marking the text tab correct
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get textViewCorrect;

  /// Tooltip of the Correct toggle while on
  ///
  /// In en, this message translates to:
  /// **'Verified: the event opens on its text'**
  String get textViewMarkedCorrect;

  /// Tooltip of the Correct toggle while off
  ///
  /// In en, this message translates to:
  /// **'Mark the reading verified'**
  String get textViewMarkCorrect;

  /// Tooltip of the − button
  ///
  /// In en, this message translates to:
  /// **'Fret down (the selected notes, or the number under the cursor)'**
  String get textViewFretDown;

  /// Tooltip of the + button
  ///
  /// In en, this message translates to:
  /// **'Fret up (the selected notes, or the number under the cursor)'**
  String get textViewFretUp;

  /// Tooltip of ++: the note under the cursor to the string above
  ///
  /// In en, this message translates to:
  /// **'Note up a string (the selected notes, or the one under the cursor; cycles round)'**
  String get textViewNoteUp;

  /// Tooltip of −−: the note under the cursor to the string below
  ///
  /// In en, this message translates to:
  /// **'Note down a string (the selected notes, or the one under the cursor; cycles round)'**
  String get textViewNoteDown;

  /// Snackbar when ++ or −− finds no note under the cursor
  ///
  /// In en, this message translates to:
  /// **'Put the cursor on a note on a string line'**
  String get textViewPutCursorOnNote;

  /// Snackbar when ++ or −− finds no string with room for the note
  ///
  /// In en, this message translates to:
  /// **'No other string has room for this note there'**
  String get textViewNoStringFree;

  /// Tooltip of |: a bar line across the staff at the cursor
  ///
  /// In en, this message translates to:
  /// **'Bar line: a | across every string at the cursor, or on the selected lines'**
  String get textViewBar;

  /// Tooltip of =: a dash down the cursor's phrase (staff), at its column
  ///
  /// In en, this message translates to:
  /// **'Spacer: a - on every line of the phrase at the cursor, or on the selected lines'**
  String get textViewSpacer;

  /// Tooltip of |>: pads every line (string) of each phrase (staff) to the longest
  ///
  /// In en, this message translates to:
  /// **'End together at the last end: each phrase\'s lines (or the selected ones) padded to the longest'**
  String get textViewEndsLast;

  /// Tooltip of <|: cuts every line (string) of each phrase (staff) to the shortest, never cutting a note
  ///
  /// In en, this message translates to:
  /// **'End together at the first end: each phrase\'s lines (or the selected ones) cut to the shortest, notes kept'**
  String get textViewEndsFirst;

  /// Snackbar when | or = finds the cursor off the strings
  ///
  /// In en, this message translates to:
  /// **'Put the cursor on a string line'**
  String get textViewPutCursorOnString;

  /// Snackbar when |> or <| finds no phrase (staff) in the text
  ///
  /// In en, this message translates to:
  /// **'There are no strings to line up'**
  String get textViewNoStaff;

  /// Snackbar when |> or <| finds nothing to change
  ///
  /// In en, this message translates to:
  /// **'Every string already ends together'**
  String get textViewEndsAligned;

  /// Tooltip of New phrase (a list-add icon): adds an empty six-line phrase (staff) under the cursor
  ///
  /// In en, this message translates to:
  /// **'New phrase: six empty lines, e B G D A E, 80 characters wide'**
  String get textViewNewStaff;

  /// Tooltip of Overtype while on
  ///
  /// In en, this message translates to:
  /// **'Overtype: typing replaces characters, columns stay put'**
  String get textViewOvertypeOn;

  /// Tooltip of Overtype while off
  ///
  /// In en, this message translates to:
  /// **'Insert: typing pushes the line right'**
  String get textViewOvertypeOff;

  /// Tooltip of the vertical selection toggle while on
  ///
  /// In en, this message translates to:
  /// **'Vertical selection: a drag selects the same columns on every line'**
  String get textViewVerticalOn;

  /// Tooltip of the vertical selection toggle while off
  ///
  /// In en, this message translates to:
  /// **'Line selection: a drag selects the text line by line'**
  String get textViewVerticalOff;

  /// Tooltip of Select all; shortcut is the key, ⌘A or Ctrl+A
  ///
  /// In en, this message translates to:
  /// **'Select all ({shortcut})'**
  String textViewSelectAll(String shortcut);

  /// Tooltip of Select phrase (a phrase is a staff); shortcut is the key, ⌘L or Ctrl+L
  ///
  /// In en, this message translates to:
  /// **'Select the phrase; again, the next one too ({shortcut})'**
  String textViewSelectPhrase(String shortcut);

  /// Message after Copy with text selected
  ///
  /// In en, this message translates to:
  /// **'Selection copied'**
  String get textViewSelectionCopied;

  /// Message when + − ++ or −− find no fret number on the selected string lines
  ///
  /// In en, this message translates to:
  /// **'There are no notes in the selection'**
  String get textViewNoNotesSelected;

  /// Message when + or − would take a selected note below 0 or past 99 (nothing changes)
  ///
  /// In en, this message translates to:
  /// **'A selected note can\'t go further: frets go from 0 to 99'**
  String get textViewFretLimit;

  /// Message when ++ or −− can't move every selected note (nothing moves)
  ///
  /// In en, this message translates to:
  /// **'No string has room there for every selected note'**
  String get textViewNoRoomSelected;

  /// Message when | or = find no line of a phrase in the selection
  ///
  /// In en, this message translates to:
  /// **'The selection has no string lines'**
  String get textViewSelectStrings;

  /// Message when Select phrase finds no phrase (staff) in the text
  ///
  /// In en, this message translates to:
  /// **'There\'s no phrase to select'**
  String get textViewNoPhrase;

  /// Message when Select phrase, pressed again, finds no next phrase
  ///
  /// In en, this message translates to:
  /// **'No more phrases below'**
  String get textViewNoMorePhrases;

  /// Text view sidebar: the notation sheet's heading
  ///
  /// In en, this message translates to:
  /// **'Tab notation'**
  String get textViewNotation;

  /// Text view sidebar: tooltip of the folded notation sheet's heading, which opens it
  ///
  /// In en, this message translates to:
  /// **'Show the tab notation'**
  String get textViewNotationShow;

  /// Text view sidebar: tooltip of the open notation sheet's heading, which folds it
  ///
  /// In en, this message translates to:
  /// **'Hide the tab notation'**
  String get textViewNotationHide;

  /// Notation sheet: 5h7
  ///
  /// In en, this message translates to:
  /// **'hammer-on'**
  String get textViewNotationHammerOn;

  /// Notation sheet: 7p5
  ///
  /// In en, this message translates to:
  /// **'pull-off'**
  String get textViewNotationPullOff;

  /// Notation sheet: 5/7 7\5
  ///
  /// In en, this message translates to:
  /// **'slide'**
  String get textViewNotationSlide;

  /// Notation sheet: 7b9 r7
  ///
  /// In en, this message translates to:
  /// **'bend, release'**
  String get textViewNotationBend;

  /// Notation sheet: 7~
  ///
  /// In en, this message translates to:
  /// **'vibrato'**
  String get textViewNotationVibrato;

  /// Notation sheet: x
  ///
  /// In en, this message translates to:
  /// **'ghost note / palm mute'**
  String get textViewNotationMuted;

  /// Notation sheet: 5_7
  ///
  /// In en, this message translates to:
  /// **'slur'**
  String get textViewNotationSlur;

  /// Notation sheet: 7(9)
  ///
  /// In en, this message translates to:
  /// **'bend'**
  String get textViewNotationBendParens;

  /// Notation sheet: the small heading over the heading rows
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get textViewNotationTip;

  /// Notation sheet: # Title
  ///
  /// In en, this message translates to:
  /// **'title, heading 1'**
  String get textViewNotationHeading1;

  /// Notation sheet: ## Verse
  ///
  /// In en, this message translates to:
  /// **'heading 2'**
  String get textViewNotationHeading2;

  /// Title of the dialog asking which song the tab is
  ///
  /// In en, this message translates to:
  /// **'Fix from the song\'s tab'**
  String get textViewSongDialogTitle;

  /// Label of the song field in the Fix dialog
  ///
  /// In en, this message translates to:
  /// **'Song and artist'**
  String get textViewSongLabel;

  /// Helper text of the song field in the Fix dialog
  ///
  /// In en, this message translates to:
  /// **'Looked up on tab sites to correct the reading'**
  String get textViewSongHelper;

  /// Dialog cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get textViewCancel;

  /// Fix dialog button that starts the lookup
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get textViewCheck;

  /// Shown as the new value of a correction that deletes text
  ///
  /// In en, this message translates to:
  /// **'removed'**
  String get textViewRemoved;

  /// Tooltip: previous correction
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get textViewPrevious;

  /// Tooltip: next correction
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get textViewNext;

  /// Which correction is shown, of how many
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String textViewPosition(int index, int total);

  /// Where a correction is, for a line without a string name
  ///
  /// In en, this message translates to:
  /// **'Line {line}, column {column}'**
  String textViewLineColumn(int line, int column);

  /// Where a correction is, with the line's string name (e, B, G…)
  ///
  /// In en, this message translates to:
  /// **'Line {line} ({string}), column {column}'**
  String textViewLineStringColumn(int line, String string, int column);

  /// Button rejecting a correction
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get textViewReject;

  /// Reject button once the correction is rejected
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get textViewRejected;

  /// Button accepting a correction
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get textViewAccept;

  /// Accept button once the correction is accepted
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get textViewAccepted;

  /// Tooltip of the menu for all corrections
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get textViewAll;

  /// Menu item accepting all corrections
  ///
  /// In en, this message translates to:
  /// **'Accept all'**
  String get textViewAcceptAll;

  /// Menu item rejecting all corrections
  ///
  /// In en, this message translates to:
  /// **'Reject all'**
  String get textViewRejectAll;

  /// Menu button for all corrections
  ///
  /// In en, this message translates to:
  /// **'All…'**
  String get textViewAllMenu;

  /// Button ending the review, with how many are decided
  ///
  /// In en, this message translates to:
  /// **'Done ({decided}/{total})'**
  String textViewDoneCount(int decided, int total);

  /// Button ending the review once all are decided
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get textViewDone;

  /// Text page title before the tab is read
  ///
  /// In en, this message translates to:
  /// **'No text tab yet'**
  String get textViewNoTextTab;

  /// Text page, read-only event, before the tab is read
  ///
  /// In en, this message translates to:
  /// **'The images are hidden, and the tab hasn\'t been read.'**
  String get textViewHiddenNotRead;

  /// Text page before the tab is read
  ///
  /// In en, this message translates to:
  /// **'The images are hidden. They\'re still read: the text appears here.'**
  String get textViewHiddenStillRead;

  /// Title of the text tab page
  ///
  /// In en, this message translates to:
  /// **'Text tab'**
  String get textViewTextTab;

  /// Button opening the text tab or a link
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get textViewOpen;

  /// Snackbar when a link can't be opened
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {url}'**
  String textViewCouldNotOpen(String url);

  /// Snackbar after copying a link
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get textViewLinkCopied;

  /// Title of the add link dialog
  ///
  /// In en, this message translates to:
  /// **'Add a link'**
  String get textViewAddLink;

  /// Label of the link address field
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get textViewLink;

  /// Error under the link field
  ///
  /// In en, this message translates to:
  /// **'Enter a web address (https://…)'**
  String get textViewEnterAddress;

  /// Label of the link title field
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get textViewTitleOptional;

  /// Hint of the link title field
  ///
  /// In en, this message translates to:
  /// **'Lesson, recording…'**
  String get textViewTitleHint;

  /// Add link dialog button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get textViewAdd;

  /// Video page when the video can't play
  ///
  /// In en, this message translates to:
  /// **'This video can\'t be played here'**
  String get textViewCantPlay;

  /// Video page label before playing
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get textViewVideo;

  /// Audio page label
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get textViewAudio;

  /// A recording's file screen, beside the play-along sidebar it plays in
  ///
  /// In en, this message translates to:
  /// **'It plays in the sidebar. Pick a page or PDF there to follow along.'**
  String get fileAudioInSidebar;

  /// Audio page when the recording can't play
  ///
  /// In en, this message translates to:
  /// **'This recording can\'t be played here'**
  String get textViewCantPlayAudio;

  /// Video and audio pages: play button
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get textViewPlay;

  /// Video and audio pages: pause button
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get textViewPause;

  /// PDF page when the PDF can't be shown
  ///
  /// In en, this message translates to:
  /// **'This PDF can\'t be shown here'**
  String get textViewCantShowPdf;

  /// A PDF's view (file screen, Cam's PDF pane) and the Text view: the button that makes the page (or the text) bigger.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get pdfZoomIn;

  /// A PDF's view (file screen, Cam's PDF pane) and the Text view: the button that makes the page (or the text) smaller.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get pdfZoomOut;

  /// A PDF's view: tooltip of the Two pages button (two columns, over the zoom buttons) while off: it shows the same PDF in a second viewer beside the first, so two of its pages can be read at once
  ///
  /// In en, this message translates to:
  /// **'Two pages: show this PDF again beside itself'**
  String get pdfTwoPagesTip;

  /// A PDF's view: tooltip of the Two pages button while on: it goes back to one viewer
  ///
  /// In en, this message translates to:
  /// **'Two pages: back to one'**
  String get pdfTwoPagesOn;

  /// Profile, About: opens the privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get homePrivacyPolicy;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your tabs.cam account was deleted.'**
  String get deleteAccountDone;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'This deletes:'**
  String get deleteAccountThisDeletes;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'All your events, in the cloud and on this device.'**
  String get deleteAccountEvents;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your shares: the people you shared captures with lose them.'**
  String get deleteAccountShares;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'The captures shared with you: they stop showing here.'**
  String get deleteAccountSharedWithYou;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'It can\'t be undone.'**
  String get deleteAccountCantUndo;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your Google account isn\'t deleted.'**
  String get deleteAccountGoogleKept;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'A tabs.cam Premium subscription isn\'t cancelled: cancel it on Substack, where you subscribed.'**
  String get deleteAccountPremiumWeb;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'If tabs.cam is signed in on your other devices, sign out there first, so they don\'t upload their events again.'**
  String get deleteAccountOtherDevices;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get deleteAccountCancel;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountButton;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your account couldn\'t be deleted: {error}'**
  String deleteAccountCouldnt(String error);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Deleting your account'**
  String get deleteAccountDeleting;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get deleteAccountDeleted;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Account not deleted'**
  String get deleteAccountNotDeleted;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get deleteAccountClose;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get deleteAccountTryAgain;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Deleting your files in the cloud…'**
  String get deleteAccountStepCloud;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Deleting your files in the cloud ({done} of {total})…'**
  String deleteAccountStepCloudCount(int done, int total);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Deleting your shares…'**
  String get deleteAccountStepShares;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Deleting your events on this device…'**
  String get deleteAccountStepDevice;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Deleting your events on this device ({done} of {total})…'**
  String deleteAccountStepDeviceCount(int done, int total);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Signing out…'**
  String get deleteAccountStepSignOut;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Sign in again to delete your account.'**
  String get deleteAccountSignInAgain;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'You signed out before your account was deleted. Your files in the cloud were deleted; sign in and delete it again to finish.'**
  String get deleteAccountSignedOutMeanwhile;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your files in the cloud were deleted, but not your shares: {reason}. Delete your account again to finish.'**
  String deleteAccountSharesFailed(String reason);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'sign in again'**
  String get deleteAccountSignInAgainShort;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your files in the cloud were deleted, but not your shares ({error}). Delete your account again to finish.'**
  String deleteAccountSharesFailedBecause(String error);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted and you were signed out, but some events on this device couldn\'t be deleted ({error}): delete them from Home.'**
  String deleteAccountLeftHere(String error);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'{failed} of {total} files in the cloud couldn\'t be deleted. Nothing else was deleted, and you are still signed in: try again.'**
  String deleteAccountSomeFiles(int failed, int total);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Files kept appearing in your cloud folder while it was being emptied. Nothing else was deleted: try again.'**
  String get deleteAccountKeptAppearing;

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your files in the cloud couldn\'t be deleted (HTTP {status}). Nothing else was deleted: try again.'**
  String deleteAccountFilesHttp(int status);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your files in the cloud couldn\'t be deleted ({type}). Nothing was deleted: try again.'**
  String deleteAccountFilesCognito(String type);

  /// Deleting the account (Profile > Delete account)
  ///
  /// In en, this message translates to:
  /// **'Your files in the cloud couldn\'t be deleted ({error}). Nothing else was deleted: try again.'**
  String deleteAccountFilesError(String error);

  /// Profile: Premium can't be checked for an Apple sign-in
  ///
  /// In en, this message translates to:
  /// **'Premium needs Google sign-in'**
  String get accountPremiumNeedsGoogle;

  /// Sign-in button for Apple (Apple's own wording)
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get accountSignInWithApple;

  /// Error after a failed Apple sign-in
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple failed'**
  String get accountAppleSignInFailed;

  /// Error when the Apple sign-in expires
  ///
  /// In en, this message translates to:
  /// **'Your Apple sign-in expired: sign in again.'**
  String get accountAppleSignInExpired;

  /// Account sheet: the tabs.cam session ended (unused for a week, 90 days old, or ended by the account's deletion or unlinking)
  ///
  /// In en, this message translates to:
  /// **'You were signed out (a week without using tabs.cam, or your sign-in ended elsewhere): sign in again.'**
  String get accountSessionEnded;

  /// Why Apple sign-in can't be offered
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple isn\'t available on this device.'**
  String get accountAppleUnavailable;

  /// Profile: the name shown for an account with a hidden email address
  ///
  /// In en, this message translates to:
  /// **'{provider} ID (private email)'**
  String accountPrivateEmail(String provider);

  /// Profile: the linked accounts sheet's title and button
  ///
  /// In en, this message translates to:
  /// **'Linked accounts'**
  String get profileLinkedAccounts;

  /// Linked accounts: what linking does
  ///
  /// In en, this message translates to:
  /// **'Any of these accounts reaches the same captures, and the profile has all their roles.'**
  String get profileLinkedIntro;

  /// Linked accounts: the profile's owner
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get profileOwner;

  /// Linked accounts: the sign-in in use
  ///
  /// In en, this message translates to:
  /// **'This account'**
  String get profileThisAccount;

  /// Linked accounts: unlink an account
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get profileUnlink;

  /// Linked accounts: section title
  ///
  /// In en, this message translates to:
  /// **'Link another account'**
  String get profileLinkAnother;

  /// Linked accounts: make a link code
  ///
  /// In en, this message translates to:
  /// **'Get a link code'**
  String get profileGetCode;

  /// Linked accounts: how to use the code
  ///
  /// In en, this message translates to:
  /// **'Within 10 minutes, sign in with the other account and enter this code under Linked accounts.'**
  String get profileCodeHow;

  /// Linked accounts: copy the link code
  ///
  /// In en, this message translates to:
  /// **'Copy the code'**
  String get profileCopyCode;

  /// Linked accounts: entering a code
  ///
  /// In en, this message translates to:
  /// **'Have a code from your other account? Enter it to link this account to it.'**
  String get profileHaveCode;

  /// Linked accounts: the code field
  ///
  /// In en, this message translates to:
  /// **'Link code'**
  String get profileCodeLabel;

  /// Linked accounts: join the code's profile
  ///
  /// In en, this message translates to:
  /// **'Link this account'**
  String get profileLinkThis;

  /// Linked accounts: what joining does
  ///
  /// In en, this message translates to:
  /// **'This account then uses the other account\'s profile and captures.'**
  String get profileLinkThisNote;

  /// Linked accounts: a bad code
  ///
  /// In en, this message translates to:
  /// **'That code is wrong, already used or expired.'**
  String get profileCodeWrong;

  /// Linked accounts: linking refused
  ///
  /// In en, this message translates to:
  /// **'This account can\'t be linked: it has captures in the cloud of its own, or other accounts linked to it.'**
  String get profileCantLink;

  /// Linked accounts: throttled
  ///
  /// In en, this message translates to:
  /// **'Too many tries: wait a minute and try again.'**
  String get profileTooManyTries;

  /// Linked accounts: another error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t link: {error}'**
  String profileLinkFailed(String error);

  /// Linked accounts: joined a profile
  ///
  /// In en, this message translates to:
  /// **'Linked: this account now uses the profile {profileId}'**
  String profileLinked(String profileId);

  /// Profile tab: the profile's ID
  ///
  /// In en, this message translates to:
  /// **'Profile: {profileId}'**
  String profileId(String profileId);

  /// Profile tab: every linked account's roles
  ///
  /// In en, this message translates to:
  /// **'Roles: {roles}'**
  String profileRoles(String roles);

  /// Profile tab: a linked (not owner) account can't delete
  ///
  /// In en, this message translates to:
  /// **'Only the profile\'s owner can delete it. To leave it, unlink this account under Linked accounts.'**
  String get profileNotOwner;

  /// Profile tab: the sign-in's provider
  ///
  /// In en, this message translates to:
  /// **'Signed in with {provider}'**
  String accountSignedInWith(String provider);

  /// Profile tab: under Delete account
  ///
  /// In en, this message translates to:
  /// **'Deletes your events in the cloud and on this device, and your shares.'**
  String get accountDeleteNote;

  /// Capture tab: add PDF documents (first in Add)
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get homeAddDocument;

  /// Capture tab: what Document adds
  ///
  /// In en, this message translates to:
  /// **'PDF files'**
  String get homeAddDocumentDetail;

  /// Event, Add: PDF documents (right after Scan pages)
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get eventAddDocument;

  /// Event, Add: what Document adds
  ///
  /// In en, this message translates to:
  /// **'PDF files'**
  String get eventAddDocumentDetail;

  /// A capture's file (photo, PDF, link, ...): rename it
  ///
  /// In en, this message translates to:
  /// **'Rename file'**
  String get eventRenameFile;

  /// A link in a capture's list: show it on its own screen (title, address, Copy, Delete); a tap on the row opens the link in the browser
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get eventFileDetails;

  /// Share: the capture's link was copied to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get eventLinkCopied;

  /// Fix: the strings were lined up
  ///
  /// In en, this message translates to:
  /// **'Tab lined up: every string\'s bars and end match'**
  String get textViewFixLinedUp;

  /// Fix: nothing to line up
  ///
  /// In en, this message translates to:
  /// **'The tab\'s strings already line up'**
  String get textViewFixAlreadyLinedUp;

  /// Fix without Premium: lined up; the online check is Premium's
  ///
  /// In en, this message translates to:
  /// **'Tab lined up. Checking it against the song online is part of tabs.cam Premium.'**
  String get textViewFixLinedUpPremium;

  /// Welcome screen (signed out): what tabs.cam does, and to sign in
  ///
  /// In en, this message translates to:
  /// **'Scan guitar tabs, read them as text, and share them. Sign in to start: your captures are kept on every device you sign in on.'**
  String get welcomeBody;

  /// Capture and a capture's screen: shown while files are dragged over them
  ///
  /// In en, this message translates to:
  /// **'Drop files to add'**
  String get dropFilesToAdd;

  /// Deleting the account (Profile > Delete account), signed in with Apple: the user canceled Apple's sheet
  ///
  /// In en, this message translates to:
  /// **'Your files in the cloud were deleted, but not your account: Apple\'s confirmation was canceled. Delete your account again to finish.'**
  String get deleteAccountAppleCanceled;

  /// Deleting the account, signed in with Apple: Apple's sheet confirmed with another Apple ID
  ///
  /// In en, this message translates to:
  /// **'That\'s another Apple ID: confirm with the Apple ID you signed in with.'**
  String get deleteAccountAppleOtherId;

  /// Event screen, a capture shared with the user to read: the heading of what they added
  ///
  /// In en, this message translates to:
  /// **'Your files'**
  String get eventYourFiles;

  /// Event screen: under eventYourFiles, who sees the reader's own files
  ///
  /// In en, this message translates to:
  /// **'Only you and {owner} see these'**
  String eventYourFilesDetail(String owner);

  /// Event screen, the owner's capture: the heading of what one person added
  ///
  /// In en, this message translates to:
  /// **'From {person}'**
  String eventFilesFrom(String person);

  /// Event screen: eventFilesFrom's person, when their address isn't known yet
  ///
  /// In en, this message translates to:
  /// **'someone'**
  String get eventSomeone;

  /// Event screen, the owner's capture: under eventFilesFrom
  ///
  /// In en, this message translates to:
  /// **'Only you see these until you publish them'**
  String get eventPublishHint;

  /// Event screen: tooltip of the button that publishes someone's file into the capture
  ///
  /// In en, this message translates to:
  /// **'Publish: everyone sees it'**
  String get eventPublish;

  /// Event screen: tooltip of a published file's button, which takes it back out of the capture
  ///
  /// In en, this message translates to:
  /// **'Published: tap to take it back'**
  String get eventUnpublish;

  /// Event screen: under a person's file that's published into the capture
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get eventPublished;

  /// Event screen: a person's file was published
  ///
  /// In en, this message translates to:
  /// **'{name} published: everyone sees it now'**
  String eventPublishedSnack(String name);

  /// Event screen: publishing (or taking back) a person's file failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t publish'**
  String get eventCouldntPublish;

  /// Button: sign in with a code emailed to the address.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get emailSignInButton;

  /// Email sign-in dialog's title.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get emailSignInTitle;

  /// Email sign-in: asking for the address.
  ///
  /// In en, this message translates to:
  /// **'Type your email address: we\'ll send you a code to sign in with. No password.'**
  String get emailSignInIntro;

  /// Email sign-in: the address field.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailSignInAddress;

  /// Email sign-in: sends the code.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get emailSignInSend;

  /// Email sign-in: the code was sent.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}. Type it here, or tap the link in the email.'**
  String emailSignInSent(String email);

  /// Email sign-in: the code field.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get emailSignInCode;

  /// Email sign-in: signs in with the code.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get emailSignInVerify;

  /// Email sign-in: sends another code to the same address.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get emailSignInResend;

  /// Email sign-in: back to the address.
  ///
  /// In en, this message translates to:
  /// **'Use another address'**
  String get emailSignInOther;

  /// Email sign-in: the address isn't valid.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t an email address.'**
  String get emailSignInBadAddress;

  /// Email sign-in: wrong or expired code.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t right, or it expired: check it, or send a new one.'**
  String get emailSignInBadCode;

  /// Email sign-in: rate limited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries: wait a few minutes and try again.'**
  String get emailSignInTooMany;

  /// Email sign-in: another error.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in: {error}'**
  String emailSignInFailed(String error);

  /// Email sign-in: the session ended.
  ///
  /// In en, this message translates to:
  /// **'Your email sign-in expired: sign in again.'**
  String get emailSignInExpired;

  /// Email sign-in: not configured.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email isn\'t set up in this build.'**
  String get emailSignInUnavailable;

  /// Home and Capture: who the app is for, and that users must have the right to the tabs they add
  ///
  /// In en, this message translates to:
  /// **'tabs.cam is for musicians practicing with their own tabs. Only add what you have the right to use: tabs you wrote, your teacher\'s, ones you bought, or ones free to share.'**
  String get ownTabsNote;

  /// Profile, last section: title of the phone install links
  ///
  /// In en, this message translates to:
  /// **'Get the phone app'**
  String get installTitle;

  /// Profile, phone app section: intro before the iPhone and Android links
  ///
  /// In en, this message translates to:
  /// **'tabs.cam isn\'t in the app stores yet. Install it on your phone from GitHub:'**
  String get installIntro;

  /// Profile, phone app section: link to the iPhone install steps
  ///
  /// In en, this message translates to:
  /// **'iPhone'**
  String get installIphone;

  /// Profile, phone app section: link to the Android install steps
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get installAndroid;

  /// iPhone install steps: title
  ///
  /// In en, this message translates to:
  /// **'Install on iPhone'**
  String get installIphoneTitle;

  /// iPhone install steps: how to build and install the app from GitHub
  ///
  /// In en, this message translates to:
  /// **'An iPhone only installs apps from the App Store or signed by an Apple developer, and the release on GitHub isn\'t signed. Build it on a Mac with Xcode and Flutter instead, signed with your own Apple account (a free one works):\n\n1. Get tabs.cam\'s code from GitHub and set your Apple team, as the guide says.\n2. Connect the iPhone to the Mac by USB and turn on Developer Mode on it (Settings → Privacy & Security → Developer Mode).\n3. Build and install the release with the guide\'s command. It installs over tabs.cam and keeps your events.\n4. The first time, trust the developer on the iPhone: Settings → General → VPN & Device Management.\n\nWith a free Apple account, the app stops opening after 7 days: install it again.'**
  String get installIphoneSteps;

  /// Android install steps: title
  ///
  /// In en, this message translates to:
  /// **'Install on Android'**
  String get installAndroidTitle;

  /// Android install steps: how to download and install the APK from GitHub
  ///
  /// In en, this message translates to:
  /// **'1. On the phone, open tabs.cam\'s latest release on GitHub (the button below).\n2. Under Assets, tap the file ending in -android.apk to download it.\n3. Open the downloaded file. The first time, Android asks you to allow your browser to install apps: allow it (Settings → Apps → Special app access → Install unknown apps).\n4. Tap Install, or Update if tabs.cam is already installed. Updating keeps your events.\n\nGoogle sign-in doesn\'t work in these builds yet.'**
  String get installAndroidSteps;

  /// Android install steps: button that opens the latest GitHub release
  ///
  /// In en, this message translates to:
  /// **'Open the release on GitHub'**
  String get installOpenRelease;

  /// iPhone install steps: button that opens the install guide on GitHub
  ///
  /// In en, this message translates to:
  /// **'Open the guide on GitHub'**
  String get installOpenGuide;

  /// App bar: the chord and scale dictionary button
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get dictionary;

  /// Dictionary: the search field's hint (a chord, a scale or anything else, searched on YouTube and Cifra Club)
  ///
  /// In en, this message translates to:
  /// **'Type anything'**
  String get dictionaryHint;

  /// Dictionary: a chord result's kind
  ///
  /// In en, this message translates to:
  /// **'Chord'**
  String get dictionaryChord;

  /// Dictionary: a scale result's kind
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get dictionaryScale;

  /// Dictionary: tooltip of the + under a chord's voicing, which writes it into the Text view's tab; frets is the voicing as x32010
  ///
  /// In en, this message translates to:
  /// **'Write {frets} in the text'**
  String dictionaryWriteChord(String frets);

  /// Dictionary: tooltip of the + beside a scale's name, which writes it into the Text view's tab; scale is its name, as A Minor pentatonic
  ///
  /// In en, this message translates to:
  /// **'Write {scale} in the text'**
  String dictionaryWriteScale(String scale);

  /// Dictionary: tooltip of the pin beside a chord's voicing's + (under its diagram) or a scale's (beside its name), which keeps it at the end of the dictionary while this capture is open; name is the chord and its frets, as C x32010, or the scale's name, as A minor pentatonic
  ///
  /// In en, this message translates to:
  /// **'Pin {name} to this capture'**
  String dictionaryPin(String name);

  /// Dictionary: tooltip of the pin of a chord's voicing or a scale already pinned to the capture, which unpins it; name as in dictionaryPin
  ///
  /// In en, this message translates to:
  /// **'Unpin {name}'**
  String dictionaryUnpin(String name);

  /// Dictionary: heading of its last section, the chords' voicings and scales pinned to the capture open
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get dictionaryPinned;

  /// Dictionary: tooltip of a pinned chord's or scale's name, which looks it up (shows it at the top, as if typed); name as C or A minor pentatonic
  ///
  /// In en, this message translates to:
  /// **'Look up {name}'**
  String dictionaryLookUp(String name);

  /// Dictionary: message when + is pressed while the Text view is rescanning or reviewing Fix
  ///
  /// In en, this message translates to:
  /// **'The text can\'t be changed right now'**
  String get dictionaryWriteBusy;

  /// Dictionary: a chord with no voicing found
  ///
  /// In en, this message translates to:
  /// **'No way to play it within four frets.'**
  String get dictionaryNoVoicings;

  /// Dictionary: a chord's other symbols, under its degrees (Bø, Bø7)
  ///
  /// In en, this message translates to:
  /// **'Also written {forms}'**
  String dictionaryAlsoWritten(String forms);

  /// Dictionary: the m7b5 chord in words, written ø (the cut circle)
  ///
  /// In en, this message translates to:
  /// **'half-diminished'**
  String get dictionaryHalfDiminished;

  /// Dictionary: the maj7 chord in words, written Δ (the triangle)
  ///
  /// In en, this message translates to:
  /// **'major seventh'**
  String get dictionaryMajorSeventh;

  /// Dictionary: the m(maj7) chord in words
  ///
  /// In en, this message translates to:
  /// **'minor major seventh'**
  String get dictionaryMinorMajorSeventh;

  /// Dictionary: the dim chord in words, written °
  ///
  /// In en, this message translates to:
  /// **'diminished'**
  String get dictionaryDiminished;

  /// Dictionary: the dim7 chord in words, written °7
  ///
  /// In en, this message translates to:
  /// **'diminished seventh'**
  String get dictionaryDiminishedSeventh;

  /// Dictionary: the aug chord in words, written +
  ///
  /// In en, this message translates to:
  /// **'augmented'**
  String get dictionaryAugmented;

  /// Dictionary: the heading of the symbols key under the examples
  ///
  /// In en, this message translates to:
  /// **'Chord symbols'**
  String get dictionarySymbols;

  /// Dictionary: how to type the chord symbols, under the symbols key
  ///
  /// In en, this message translates to:
  /// **'To type them: on a phone, hold o for ø and º; on a Mac, ⌥O types ø, ⌥J ∆ and ⌥0 º. Or write the letters (m7b5, maj7 or ^7, dim or o, aug) or the name (half diminished).'**
  String get dictionarySymbolsTyping;

  /// Dictionary: the query is neither
  ///
  /// In en, this message translates to:
  /// **'Not a chord or a scale: “{query}” on YouTube and Cifra Club.'**
  String dictionaryYouTube(String query);

  /// Dictionary: tooltip of the magnifying glass beside the field, opening YouTube's search
  ///
  /// In en, this message translates to:
  /// **'Search YouTube'**
  String get dictionarySearchYouTube;

  /// Dictionary: YouTube's results are on their way
  ///
  /// In en, this message translates to:
  /// **'Searching YouTube…'**
  String get dictionaryYouTubeSearching;

  /// Dictionary: the YouTube search found nothing
  ///
  /// In en, this message translates to:
  /// **'YouTube found no videos.'**
  String get dictionaryYouTubeNone;

  /// Dictionary: the YouTube search failed (offline, quota spent)
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load YouTube\'s results.'**
  String get dictionaryYouTubeFailed;

  /// Dictionary: tooltip of a YouTube result, which opens it in a new tab
  ///
  /// In en, this message translates to:
  /// **'Open on YouTube'**
  String get dictionaryYouTubeOpen;

  /// Dictionary: tooltip of the + beside a YouTube or Cifra Club result, adding it to the open capture as a link
  ///
  /// In en, this message translates to:
  /// **'Add to the capture'**
  String get dictionaryAddLink;

  /// Capture tab's search: tooltip of the + beside a YouTube or Cifra Club result, starting a new capture with it as a link
  ///
  /// In en, this message translates to:
  /// **'New capture with this'**
  String get dictionaryNewCapture;

  /// Dictionary: shown after its + added a result to the capture as a link
  ///
  /// In en, this message translates to:
  /// **'Link added to the capture'**
  String get dictionaryLinkAdded;

  /// Dictionary: shown when its + is pressed on a result the capture already has as a link
  ///
  /// In en, this message translates to:
  /// **'That link is already in the capture'**
  String get dictionaryLinkThere;

  /// Dictionary: heading of Cifra Club's results (tabs of the song searched), under YouTube's videos
  ///
  /// In en, this message translates to:
  /// **'Tabs on Cifra Club'**
  String get dictionaryCifraClub;

  /// Dictionary: Cifra Club's results are on their way
  ///
  /// In en, this message translates to:
  /// **'Searching Cifra Club…'**
  String get dictionaryCifraClubSearching;

  /// Dictionary: the Cifra Club search found nothing
  ///
  /// In en, this message translates to:
  /// **'Cifra Club found no tabs.'**
  String get dictionaryCifraClubNone;

  /// Dictionary: the Cifra Club search failed (offline, the site's index down)
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Cifra Club\'s results.'**
  String get dictionaryCifraClubFailed;

  /// Dictionary: tooltip of a Cifra Club result, which opens its page in a new tab
  ///
  /// In en, this message translates to:
  /// **'Open on Cifra Club'**
  String get dictionaryCifraClubOpen;

  /// Dictionary: the fret a chord diagram starts at
  ///
  /// In en, this message translates to:
  /// **'{fret}fr'**
  String dictionaryFret(int fret);

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'major'**
  String get dictionaryScaleMajor;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'minor'**
  String get dictionaryScaleMinor;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'harmonic minor'**
  String get dictionaryScaleHarmonicMinor;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'melodic minor'**
  String get dictionaryScaleMelodicMinor;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'major pentatonic'**
  String get dictionaryScaleMajorPentatonic;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'minor pentatonic'**
  String get dictionaryScaleMinorPentatonic;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'blues'**
  String get dictionaryScaleBlues;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'major blues'**
  String get dictionaryScaleMajorBlues;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'dorian'**
  String get dictionaryScaleDorian;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'phrygian'**
  String get dictionaryScalePhrygian;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'lydian'**
  String get dictionaryScaleLydian;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'mixolydian'**
  String get dictionaryScaleMixolydian;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'locrian'**
  String get dictionaryScaleLocrian;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'phrygian dominant'**
  String get dictionaryScalePhrygianDominant;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'lydian dominant'**
  String get dictionaryScaleLydianDominant;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'harmonic major'**
  String get dictionaryScaleHarmonicMajor;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'double harmonic'**
  String get dictionaryScaleDoubleHarmonic;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'whole tone'**
  String get dictionaryScaleWholeTone;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'diminished'**
  String get dictionaryScaleDiminished;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'dominant diminished'**
  String get dictionaryScaleDominantDiminished;

  /// Scale type
  ///
  /// In en, this message translates to:
  /// **'chromatic'**
  String get dictionaryScaleChromatic;

  /// File screen: the tool that opens a video's edits (trim, sound)
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get videoEditTool;

  /// Video edit: Save on a platform without a video editor
  ///
  /// In en, this message translates to:
  /// **'Videos can\'t be edited here'**
  String get videoEditNotHere;

  /// Video edit: the part of the video kept, from start to end (times like 0:12.3)
  ///
  /// In en, this message translates to:
  /// **'Keep {start}–{end}'**
  String videoEditKeep(String start, String end);

  /// Video edit: keeps from where the preview is
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get videoEditTrimStart;

  /// Video edit: keeps until where the preview is
  ///
  /// In en, this message translates to:
  /// **'End here'**
  String get videoEditTrimEnd;

  /// Video edit: the space bar's name, in Play / Pause's tooltip (it plays or pauses the preview)
  ///
  /// In en, this message translates to:
  /// **'space'**
  String get videoEditSpaceKey;

  /// Video edit: the button (and the Home key) that takes the preview to the kept part's start, or from there to the video's start
  ///
  /// In en, this message translates to:
  /// **'To the start (Home)'**
  String get videoEditToStart;

  /// Video edit: the button (and the End key) that takes the preview to the kept part's end, or from there to the video's end
  ///
  /// In en, this message translates to:
  /// **'To the end (End)'**
  String get videoEditToEnd;

  /// Video edit: the sheet's title, and the button to pick the new track
  ///
  /// In en, this message translates to:
  /// **'Pick a track'**
  String get videoEditPickTrack;

  /// Video edit: picks another track
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get videoEditChangeTrack;

  /// Video edit: the sheet's option to pick a sound file from the device
  ///
  /// In en, this message translates to:
  /// **'A sound file…'**
  String get videoEditTrackFile;

  /// Video edit: the track's shift, none
  ///
  /// In en, this message translates to:
  /// **'The track starts with the video'**
  String get videoEditTrackWith;

  /// Video edit: the track's shift, later (time like 0:01.5)
  ///
  /// In en, this message translates to:
  /// **'The track starts {time} after the video'**
  String videoEditTrackAfter(String time);

  /// Video edit: the track's shift, earlier: its first part is cut (time like 0:01.5)
  ///
  /// In en, this message translates to:
  /// **'The track starts {time} before the video'**
  String videoEditTrackBefore(String time);

  /// App bar and dictionary sidebar: hides the dictionary sidebar
  ///
  /// In en, this message translates to:
  /// **'Hide the dictionary'**
  String get dictionaryHide;

  /// Dictionary sidebar: the Rotate button, while it is at the side; turns it into a panel under the screen
  ///
  /// In en, this message translates to:
  /// **'Show the dictionary at the bottom'**
  String get dictionaryToBottom;

  /// Dictionary panel: the Rotate button, while it is under the screen; puts it back at the side
  ///
  /// In en, this message translates to:
  /// **'Show the dictionary at the side'**
  String get dictionaryToSide;

  /// Video edit: the song lane's bar, for screen readers and the mouse
  ///
  /// In en, this message translates to:
  /// **'Along the video: drag it to move it, its ends to trim it'**
  String get videoEditTrackBar;

  /// Video edit, under the lanes: where the kept part starts (time like 0:01.25), between the buttons that move it 0.05 s earlier or later
  ///
  /// In en, this message translates to:
  /// **'Start {time}'**
  String videoEditCutStartAt(String time);

  /// Video edit, under the lanes: where the kept part ends (time like 0:12.3), between the buttons that move it 0.05 s earlier or later
  ///
  /// In en, this message translates to:
  /// **'End {time}'**
  String videoEditCutEndAt(String time);

  /// Video edit: moves the kept part's start a twentieth of a second earlier
  ///
  /// In en, this message translates to:
  /// **'Start 0.05 s earlier'**
  String get videoEditStartEarlier;

  /// Video edit: moves the kept part's start a twentieth of a second later
  ///
  /// In en, this message translates to:
  /// **'Start 0.05 s later'**
  String get videoEditStartLater;

  /// Video edit: moves the kept part's end a twentieth of a second earlier
  ///
  /// In en, this message translates to:
  /// **'End 0.05 s earlier'**
  String get videoEditEndEarlier;

  /// Video edit: moves the kept part's end a twentieth of a second later
  ///
  /// In en, this message translates to:
  /// **'End 0.05 s later'**
  String get videoEditEndLater;

  /// Video edit: nudges the track earlier
  ///
  /// In en, this message translates to:
  /// **'0.05 s earlier'**
  String get videoEditTrackEarlier;

  /// Video edit: nudges the track later
  ///
  /// In en, this message translates to:
  /// **'0.05 s later'**
  String get videoEditTrackLater;

  /// Video edit: the track's volume, as a percentage (0 to 100), under the volume control and beside its slider
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String videoEditTrackVolumeLevel(int percent);

  /// Video edit: the part of the track used, once trimmed (times like 0:01.5)
  ///
  /// In en, this message translates to:
  /// **'Using {start}–{end} of the track'**
  String videoEditTrackUsed(String start, String end);

  /// Video edit, a take (a video Cam recorded): the sheet's title, to pick the song for its Song lane
  ///
  /// In en, this message translates to:
  /// **'Pick a song'**
  String get videoEditPickSong;

  /// Video edit, a take: the song's shift, none
  ///
  /// In en, this message translates to:
  /// **'The song starts with the video'**
  String get videoEditSongWith;

  /// Video edit, a take: the song's shift, later (time like 0:01.5)
  ///
  /// In en, this message translates to:
  /// **'The song starts {time} after the video'**
  String videoEditSongAfter(String time);

  /// Video edit, a take: the song's shift, earlier: its first part is cut (time like 0:01.5)
  ///
  /// In en, this message translates to:
  /// **'The song starts {time} before the video'**
  String videoEditSongBefore(String time);

  /// Video edit, a take: the song is placed by itself where it played while the take recorded
  ///
  /// In en, this message translates to:
  /// **'Lined up as it played while you recorded'**
  String get videoEditSongLined;

  /// Video edit, a take: the song is placed by itself exactly where the take's own sound has it (the microphone heard it from the speaker), measured to the millisecond
  ///
  /// In en, this message translates to:
  /// **'Lined up by its sound in the take'**
  String get videoEditSongLinedSound;

  /// Video edit, a take: a button under the song's details that keeps the take from where its song starts to where it stops
  ///
  /// In en, this message translates to:
  /// **'Cut to the song'**
  String get videoEditCutToSong;

  /// Video edit, a take: the tooltip of the Cut to the song button
  ///
  /// In en, this message translates to:
  /// **'Keep the take from where the song starts to where it stops'**
  String get videoEditCutToSongTip;

  /// Video edit, a take: the song lined up as it played while recording, then moved later by hand (time like 0:00.2)
  ///
  /// In en, this message translates to:
  /// **'Lined up as recorded, moved {time} later'**
  String videoEditSongLinedLater(String time);

  /// Video edit, a take: the song lined up as it played while recording, then moved earlier by hand (time like 0:00.2)
  ///
  /// In en, this message translates to:
  /// **'Lined up as recorded, moved {time} earlier'**
  String videoEditSongLinedEarlier(String time);

  /// Video edit, a take: the part of the song used, once trimmed (times like 0:01.5)
  ///
  /// In en, this message translates to:
  /// **'Using {start}–{end} of the song'**
  String videoEditSongUsed(String start, String end);

  /// Video edit: the take's own sound's lane (a video Cam recorded)
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get videoEditLaneTake;

  /// Video edit: the lane of the song a take was played along with
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get videoEditLaneSong;

  /// Video edit: the video's own sound's lane (a video Cam didn't record)
  ///
  /// In en, this message translates to:
  /// **'Video sound'**
  String get videoEditLaneVideo;

  /// Video edit: the lane of a sound added to a video Cam didn't record
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get videoEditLaneTrack;

  /// Video edit, a take with no song: in the menu its row's name opens, and in the Download settings; picks a song, which then gets a row of its own
  ///
  /// In en, this message translates to:
  /// **'Add a song'**
  String get videoEditAddSong;

  /// Video edit, a video with no track: in the menu its row's name opens, and in the Download settings; picks a sound, which then gets a row of its own
  ///
  /// In en, this message translates to:
  /// **'Add a track'**
  String get videoEditAddTrack;

  /// Video edit: the song lane's menu: takes the song out of the lane
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get videoEditRemoveSong;

  /// Video edit: a lane's volume control (lane: Take, Song, Video sound or Track)
  ///
  /// In en, this message translates to:
  /// **'Volume ({lane})'**
  String videoEditLaneVolume(String lane);

  /// Video edit: mutes a lane, keeping its level (lane: Take, Song, Video sound or Track)
  ///
  /// In en, this message translates to:
  /// **'Mute ({lane})'**
  String videoEditLaneMute(String lane);

  /// Video edit: unmutes a lane (lane: Take, Song, Video sound or Track)
  ///
  /// In en, this message translates to:
  /// **'Unmute ({lane})'**
  String videoEditLaneUnmute(String lane);

  /// Video edit: the take lane's bar, for screen readers and the mouse
  ///
  /// In en, this message translates to:
  /// **'The whole video, the part kept bright: drag its ends to trim it, and both sounds with it'**
  String get videoEditTakeBar;

  /// Video edit: the take lane's left grip
  ///
  /// In en, this message translates to:
  /// **'Start of the part kept'**
  String get videoEditKeptStart;

  /// Video edit: the take lane's right grip
  ///
  /// In en, this message translates to:
  /// **'End of the part kept'**
  String get videoEditKeptEnd;

  /// Video edit: the time ruler over the lanes
  ///
  /// In en, this message translates to:
  /// **'Where the preview is: tap or drag to go elsewhere'**
  String get videoEditRuler;

  /// Video edit: the app bar's info button, which says how the edit is kept
  ///
  /// In en, this message translates to:
  /// **'About the edit'**
  String get videoEditAbout;

  /// Files list: a link's play button, which opens the link in a new tab
  ///
  /// In en, this message translates to:
  /// **'Play in a new tab'**
  String get eventPlayLink;

  /// Files list: an image's or PDF's play button, which opens its view with the play-along sidebar
  ///
  /// In en, this message translates to:
  /// **'Open to play along'**
  String get eventPlayFile;

  /// Video edit: what the app bar's ⓘ says
  ///
  /// In en, this message translates to:
  /// **'Your edit is kept as you make it and plays with the video; Download makes a file of it.'**
  String get videoEditKept;

  /// Video edit: undoes the whole edit (the whole video, its own sound)
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get videoEditReset;

  /// Video edit: makes a file of the edited video and downloads it
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get videoEditDownload;

  /// Video edit: the arrow beside Download that opens its other choices
  ///
  /// In en, this message translates to:
  /// **'More downloads'**
  String get videoEditDownloadMore;

  /// Video edit: Download's menu: the video as edited, with its sound; format: the file's format (MP4, or WebM in a browser that can't record MP4)
  ///
  /// In en, this message translates to:
  /// **'The video ({format})'**
  String videoEditDownloadVideo(String format);

  /// Video edit: Download's menu: the video as edited, silent; format: the file's format (MP4, or WebM in a browser that can't record MP4)
  ///
  /// In en, this message translates to:
  /// **'The video without sound ({format})'**
  String videoEditDownloadSilent(String format);

  /// Video edit: Download's menu: the edited video's sound alone, as a sound file; format: the file's format (M4A, or WAV in a browser that can't make AAC)
  ///
  /// In en, this message translates to:
  /// **'The sound only ({format})'**
  String videoEditDownloadSound(String format);

  /// Video edit: Download's menu: a zip of the edit's parts, each a file of its own: the video without sound, and each sound lane (the take or the video's own sound, and the song or track) as a sound file
  ///
  /// In en, this message translates to:
  /// **'The separate files (ZIP)'**
  String get videoEditDownloadParts;

  /// Video edit: while a download is made
  ///
  /// In en, this message translates to:
  /// **'Making the file…'**
  String get videoEditDownloading;

  /// Video edit: the download's failure message
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the file'**
  String get videoEditCouldntDownload;

  /// Video edit: the heading of what's drawn over the video (the tab, the title and the watermark)
  ///
  /// In en, this message translates to:
  /// **'On the video'**
  String get videoEditOnTheVideo;

  /// Video edit: the chip that draws the tab over a take, as it showed while recording
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get videoEditLayerTab;

  /// Video edit: the Tab chip's tooltip
  ///
  /// In en, this message translates to:
  /// **'The tab along the bottom, as it showed while recording'**
  String get videoEditLayerTabAbout;

  /// Video edit: the tooltip of the Tab chip, off and disabled, on a take whose tab is already in its picture (burned in as it was saved)
  ///
  /// In en, this message translates to:
  /// **'This take has the tab in its picture'**
  String get videoEditTabInPicture;

  /// Video edit: the tooltip of the Tab chip, off and disabled, on a take saved before takes kept their tab apart (its tab, if it had one, is in its picture)
  ///
  /// In en, this message translates to:
  /// **'This take is from an earlier version: its tab can\'t be drawn over it'**
  String get videoEditTabNotKept;

  /// Video edit: the chip that draws a title (the capture's name and artist, or text typed) at the top left of the video
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get videoEditLayerTitle;

  /// Video edit: the pencil on the Title chip, and its tooltip: opens the title's text fields
  ///
  /// In en, this message translates to:
  /// **'Edit the title'**
  String get videoEditTitleEdit;

  /// Video edit: where the title goes and how it shows, beside the Title heading of its fields
  ///
  /// In en, this message translates to:
  /// **'Top left · the first and last 15 s'**
  String get videoEditTitleAbout;

  /// Video edit: the title's first text field (a song's name, say)
  ///
  /// In en, this message translates to:
  /// **'First line'**
  String get videoEditTitleLine1;

  /// Video edit: the title's second text field, smaller (an artist, say)
  ///
  /// In en, this message translates to:
  /// **'Second line'**
  String get videoEditTitleLine2;

  /// Video edit: puts the capture's name and artist back as the title, forgetting the text typed
  ///
  /// In en, this message translates to:
  /// **'Use the capture\'s name'**
  String get videoEditTitleCapture;

  /// Video edit: turns the title off, keeping the text typed
  ///
  /// In en, this message translates to:
  /// **'No title'**
  String get videoEditTitleOff;

  /// Video edit: the chip of the small "tabs.cam" at the bottom right of the video (only Premium can turn it off)
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get videoEditLayerWatermark;

  /// Video edit: the Watermark chip's tooltip, for a Premium user (who can turn it off)
  ///
  /// In en, this message translates to:
  /// **'“{text}”, small, at the bottom right'**
  String videoEditWatermarkAbout(String text);

  /// Video edit: the locked Watermark chip's tooltip, and what the Premium card it opens starts with
  ///
  /// In en, this message translates to:
  /// **'Premium removes the watermark'**
  String get videoEditWatermarkLocked;

  /// Video edit: the Fades chip (the video fades in from black and out to black, both sounds with it)
  ///
  /// In en, this message translates to:
  /// **'Fades'**
  String get videoEditFades;

  /// Video edit: what the fades do (the Fades chip's tooltip, and above their sliders)
  ///
  /// In en, this message translates to:
  /// **'The video from and to black, both sounds with it'**
  String get videoEditFadesAbout;

  /// Video edit: the master, where both lanes' sound goes (its volume, up to 200%, and Mute), above the fades
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get videoEditMaster;

  /// Video edit: what the master volume does (under its name)
  ///
  /// In en, this message translates to:
  /// **'Both sounds together, up to 200%'**
  String get videoEditMasterAbout;

  /// Video edit: the slider of how long the start fades in from black
  ///
  /// In en, this message translates to:
  /// **'Fade in'**
  String get videoEditFadeIn;

  /// Video edit: the slider of how long the end fades out to black
  ///
  /// In en, this message translates to:
  /// **'Fade out'**
  String get videoEditFadeOut;

  /// Video edit: a fade's length, in seconds (one decimal)
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String videoEditFadeSeconds(String seconds);

  /// Video edit: turns both fades off
  ///
  /// In en, this message translates to:
  /// **'No fades'**
  String get videoEditFadesOff;

  /// Video edit: the title of the tab's style panel (its size, its background's opacity, its colours)
  ///
  /// In en, this message translates to:
  /// **'Tab style'**
  String get videoEditTabStyle;

  /// Video edit: what the tab's style panel changes (under its title, or alone on a wide screen)
  ///
  /// In en, this message translates to:
  /// **'How the tab looks over the video'**
  String get videoEditTabStyleAbout;

  /// Video edit: the Tab chip's button that opens the tab's style
  ///
  /// In en, this message translates to:
  /// **'Change how the tab looks'**
  String get videoEditTabStyleEdit;

  /// Video edit: the slider of how big the tab is drawn over the video
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get videoEditTabSize;

  /// Video edit: the slider of how opaque the tab's background is
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get videoEditTabBackground;

  /// Video edit: the swatches of the tab's colours
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get videoEditTabColors;

  /// Video edit: a tab style slider's value, in percent
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String videoEditTabPercent(int percent);

  /// Video edit: the tab's colours: white text on a black background
  ///
  /// In en, this message translates to:
  /// **'White on black'**
  String get videoEditTabColorsDark;

  /// Video edit: the tab's colours: tabs.cam's gold text on a black background
  ///
  /// In en, this message translates to:
  /// **'Gold on black'**
  String get videoEditTabColorsGold;

  /// Video edit: the tab's colours: the app theme's primary colour (a pale amber) as text on a black background
  ///
  /// In en, this message translates to:
  /// **'Amber on black'**
  String get videoEditTabColorsPrimary;

  /// Video edit: the tab's colours: the app theme's secondary colour (sand, a pale beige) as text on a black background
  ///
  /// In en, this message translates to:
  /// **'Sand on black'**
  String get videoEditTabColorsSecondary;

  /// Video edit: the tab's style: where the tab's text sits across its band (left, centre or right)
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get videoEditTabAlign;

  /// Video edit: the tab's text against the band's left edge (the default)
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get videoEditTabAlignLeft;

  /// Video edit: the tab's text in the middle of its band
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get videoEditTabAlignCenter;

  /// Video edit: the tab's text against the band's right edge
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get videoEditTabAlignRight;

  /// Video edit: puts the tab's style back to its default (white on a 70% black strip, at its usual size)
  ///
  /// In en, this message translates to:
  /// **'Default style'**
  String get videoEditTabStyleReset;

  /// Video edit: on the preview, the tab's toolbar makes it a step smaller
  ///
  /// In en, this message translates to:
  /// **'Smaller tab'**
  String get videoEditPictureSmaller;

  /// Video edit: on the preview, the tab's toolbar makes it a step larger
  ///
  /// In en, this message translates to:
  /// **'Larger tab'**
  String get videoEditPictureLarger;

  /// Video edit: on the preview, the handle at the tab's top right
  ///
  /// In en, this message translates to:
  /// **'Drag up or down to resize the tab'**
  String get videoEditPictureResize;

  /// Video edit: on the preview, the tab's toolbar turns it off
  ///
  /// In en, this message translates to:
  /// **'Hide the tab'**
  String get videoEditPictureHideTab;

  /// Video edit: on the preview, the title's toolbar turns it off
  ///
  /// In en, this message translates to:
  /// **'Hide the title'**
  String get videoEditPictureHideTitle;

  /// Video edit: on the preview, the watermark's toolbar turns it off (Premium)
  ///
  /// In en, this message translates to:
  /// **'Hide the watermark'**
  String get videoEditPictureHideWatermark;

  /// The metronome's button and its sidebar's title
  ///
  /// In en, this message translates to:
  /// **'Metronome'**
  String get metronome;

  /// Tooltip of the metronome's button while its sidebar shows, and of its close button
  ///
  /// In en, this message translates to:
  /// **'Hide the metronome'**
  String get metronomeHide;

  /// Metronome: one BPM less
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get metronomeSlower;

  /// Metronome: one BPM more
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get metronomeFaster;

  /// Metronome: the heading over the time signatures (4/4, 3/4, 6/8…)
  ///
  /// In en, this message translates to:
  /// **'Time signature'**
  String get metronomeTimeSignature;

  /// Metronome: under the time signatures, for 6/8, 7/8, 9/8 and 12/8
  ///
  /// In en, this message translates to:
  /// **'Each click is an eighth note; the first of each group is accented.'**
  String get metronomeEighths;

  /// Metronome: starts the clicks
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get metronomeStart;

  /// Metronome: stops the clicks
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get metronomeStop;

  /// Metronome: its sound couldn't start
  ///
  /// In en, this message translates to:
  /// **'The metronome can\'t play here: {error}'**
  String metronomeFailed(String error);

  /// Delete confirmation (a capture, a file): the checkbox that stops this kind of delete asking on this device
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get deleteDontAskAgain;

  /// Profile: the device setting that brings the delete confirmations back
  ///
  /// In en, this message translates to:
  /// **'Ask before deleting'**
  String get deleteAskTitle;

  /// Profile: under Ask before deleting, when it's on
  ///
  /// In en, this message translates to:
  /// **'Deleting a capture or a file asks first, on this device.'**
  String get deleteAskOn;

  /// Profile: under Ask before deleting, when it's off
  ///
  /// In en, this message translates to:
  /// **'Some deletes happen at once, without asking. Turn it on to be asked again.'**
  String get deleteAskOff;

  /// Profile and the trash screen: the deleted captures and files, kept until purged
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get trashTitle;

  /// Profile / trash screen: nothing in the trash
  ///
  /// In en, this message translates to:
  /// **'Nothing deleted. What you delete waits here until you purge it.'**
  String get trashEmpty;

  /// Profile: what's in the trash ({items}: trashCaptures and trashFiles joined)
  ///
  /// In en, this message translates to:
  /// **'{items}, kept until you purge them.'**
  String trashSummary(String items);

  /// Profile: how many captures are in the trash
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capture} other{{count} captures}}'**
  String trashCaptures(int count);

  /// Profile: how many files are in the trash
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String trashFiles(int count);

  /// Profile: opens the trash screen
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get trashShow;

  /// Button: deletes everything in the trash for good
  ///
  /// In en, this message translates to:
  /// **'Purge'**
  String get trashPurge;

  /// Dialog title before purging the trash
  ///
  /// In en, this message translates to:
  /// **'Purge everything deleted?'**
  String get trashPurgeTitle;

  /// Dialog body before purging the trash
  ///
  /// In en, this message translates to:
  /// **'The deleted captures and files are deleted for good, on every device and in the cloud. This can\'t be undone.'**
  String get trashPurgeBody;

  /// Message after purging the trash
  ///
  /// In en, this message translates to:
  /// **'Purged'**
  String get trashPurged;

  /// Message when purging fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t purge: {error}'**
  String trashCouldntPurge(String error);

  /// Trash screen: puts a deleted capture or file back
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get trashRestore;

  /// Message after restoring a capture or file
  ///
  /// In en, this message translates to:
  /// **'Restored \"{name}\"'**
  String trashRestored(String name);

  /// Trash screen: heading of the deleted captures
  ///
  /// In en, this message translates to:
  /// **'Captures'**
  String get trashCapturesHeading;

  /// Trash screen: heading of one capture's deleted files
  ///
  /// In en, this message translates to:
  /// **'Files deleted from \"{title}\"'**
  String trashFilesOf(String title);

  /// Trash screen: when a capture was deleted
  ///
  /// In en, this message translates to:
  /// **'Deleted {date}'**
  String trashDeletedOn(String date);

  /// Message after deleting a capture or a file, with Undo
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\": restore it from Profile until you purge'**
  String deletedItem(String name);

  /// Action on the deleted message: restores it
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get deleteUndo;

  /// Cam and the web's Scan: the browser couldn't start the camera (NotReadableError), most often because another app holds it
  ///
  /// In en, this message translates to:
  /// **'The camera won\'t start: another app may be using it (Teams, Zoom, the Camera app). Close it and try again, or flip to another camera.'**
  String get camNotReadable;

  /// Cam and the web's Scan: opens the camera again after it failed
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get camTryAgain;

  /// Video edit: a lane's channels (which of its sound's channels play on both sides)
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get videoEditLaneChannels;

  /// Video edit: a lane's channels: as recorded
  ///
  /// In en, this message translates to:
  /// **'Stereo'**
  String get videoEditChannelsStereo;

  /// Video edit: tooltip of the Stereo channels choice
  ///
  /// In en, this message translates to:
  /// **'As recorded'**
  String get videoEditChannelsStereoTip;

  /// Video edit: a lane's channels: its left channel on both sides
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get videoEditChannelsLeft;

  /// Video edit: tooltip of the Left channels choice
  ///
  /// In en, this message translates to:
  /// **'The left channel on both sides'**
  String get videoEditChannelsLeftTip;

  /// Video edit: a lane's channels: its right channel on both sides
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get videoEditChannelsRight;

  /// Video edit: tooltip of the Right channels choice
  ///
  /// In en, this message translates to:
  /// **'The right channel on both sides'**
  String get videoEditChannelsRightTip;

  /// Video edit: a lane's channels: both mixed, on both sides
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get videoEditChannelsMono;

  /// Video edit: tooltip of the Mono channels choice
  ///
  /// In en, this message translates to:
  /// **'Both channels mixed, on both sides'**
  String get videoEditChannelsMonoTip;

  /// Video edit: a lane's balance between left and right
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get videoEditLaneBalance;

  /// Video edit: a lane's balance, in the middle
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get videoEditBalanceCentre;

  /// Video edit: under a lane's channels and balance, when they are changed: the preview can't play them
  ///
  /// In en, this message translates to:
  /// **'Download has the channels and balance; the preview plays the sound as recorded.'**
  String get videoEditStereoPreviewNote;

  /// Video edit: a lane's switch (in its volume popup) that splits its sound into its instruments, each with a level of its own
  ///
  /// In en, this message translates to:
  /// **'Split into instruments'**
  String get videoEditStemsSplit;

  /// Video edit: the tooltip of Split into instruments, saying how the sound is split
  ///
  /// In en, this message translates to:
  /// **'A rough split for now: the bass under 200 Hz, the drums over 4 kHz, the voice in the middle of the mix, the rest at its sides.'**
  String get videoEditStemsTip;

  /// Video edit: the instrument a split lane's voice is (a stem)
  ///
  /// In en, this message translates to:
  /// **'Vocals'**
  String get videoEditStemVocals;

  /// Video edit: the instrument a split lane's drums are (a stem)
  ///
  /// In en, this message translates to:
  /// **'Drums'**
  String get videoEditStemDrums;

  /// Video edit: the instrument a split lane's bass is (a stem)
  ///
  /// In en, this message translates to:
  /// **'Bass'**
  String get videoEditStemBass;

  /// Video edit: the rest of a split lane's sound: guitars, keys and the like (a stem)
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get videoEditStemOther;

  /// Video edit: note under a split lane's instruments once one isn't as it is
  ///
  /// In en, this message translates to:
  /// **'Download has the instruments\' levels; the preview plays the sound as recorded.'**
  String get videoEditStemsPreviewNote;

  /// Video edit: a lane's balance towards the left, percent 5 to 100
  ///
  /// In en, this message translates to:
  /// **'L {percent}'**
  String videoEditBalanceLeft(int percent);

  /// Video edit: a lane's balance towards the right, percent 5 to 100
  ///
  /// In en, this message translates to:
  /// **'R {percent}'**
  String videoEditBalanceRight(int percent);

  /// Keyboard shortcuts overlay: its title
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get keysHelp;

  /// App bar: the keyboard shortcuts button; H opens them too
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts (H)'**
  String get keysHelpTooltip;

  /// Keyboard shortcuts, Cam: the section on moving along the tab
  ///
  /// In en, this message translates to:
  /// **'Turning the tab'**
  String get keysTab;

  /// Keyboard shortcuts, Cam: any key or ↓ goes to the next phrase (neckline)
  ///
  /// In en, this message translates to:
  /// **'Next phrase (a page-turner pedal too)'**
  String get keysNextPhrase;

  /// Keyboard shortcuts, Cam: ↑, Backspace and Page Up go to the phrase before
  ///
  /// In en, this message translates to:
  /// **'Previous phrase (← too, with nothing playing along)'**
  String get keysPreviousPhrase;

  /// Keyboard shortcuts, Cam: the section on recording takes
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get keysTakes;

  /// Keyboard shortcuts, Cam: what the . key does
  ///
  /// In en, this message translates to:
  /// **'Start a take with the song from its start; recording, throw the take away and record it again'**
  String get keysRetake;

  /// Keyboard shortcuts, Cam: what the / key does
  ///
  /// In en, this message translates to:
  /// **'Start a take with the song from its start; recording, save the take and start the next, the song from its start again'**
  String get keysCut;

  /// Keyboard shortcuts, Cam: the section on the play-along player's keys
  ///
  /// In en, this message translates to:
  /// **'Playing along (while the sidebar shows; ↑ and ↓ then turn the tab)'**
  String get keysPlayAlongCam;

  /// Keyboard shortcuts, a capture's or file's screen: the play-along player's keys
  ///
  /// In en, this message translates to:
  /// **'Playing along (while the sidebar shows)'**
  String get keysPlayAlongPlayer;

  /// Keyboard shortcuts: what space and 1 do
  ///
  /// In en, this message translates to:
  /// **'Play or pause the song'**
  String get keysPlayPause;

  /// Keyboard shortcuts: what 0 does
  ///
  /// In en, this message translates to:
  /// **'Back to the start, with the count-in'**
  String get keysRestart;

  /// Keyboard shortcuts: what ← and → do in the player
  ///
  /// In en, this message translates to:
  /// **'10 seconds back or on'**
  String get keysSkip;

  /// Keyboard shortcuts, video editor: the section on the preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get keysPreview;

  /// Keyboard shortcuts, video editor: what space does
  ///
  /// In en, this message translates to:
  /// **'Play or pause the preview'**
  String get keysPlayPausePreview;

  /// Keyboard shortcuts, video editor: what Home does
  ///
  /// In en, this message translates to:
  /// **'To the start of the kept part (again: of the video)'**
  String get keysToStart;

  /// Keyboard shortcuts, video editor: what End does
  ///
  /// In en, this message translates to:
  /// **'To the end of the kept part (again: of the video)'**
  String get keysToEnd;

  /// Keyboard shortcuts, video editor: what ← and → do
  ///
  /// In en, this message translates to:
  /// **'A tenth of a second back or on'**
  String get keysStepTenth;

  /// Keyboard shortcuts, video editor: what Shift + ← and → do
  ///
  /// In en, this message translates to:
  /// **'A second back or on'**
  String get keysStepSecond;

  /// Keyboard shortcuts: the section on keys every screen has
  ///
  /// In en, this message translates to:
  /// **'Everywhere'**
  String get keysGeneral;

  /// Keyboard shortcuts: what H does
  ///
  /// In en, this message translates to:
  /// **'Show or hide these shortcuts'**
  String get keysShowHelp;

  /// Keyboard shortcuts: the note under the list
  ///
  /// In en, this message translates to:
  /// **'Typing in a field, the keys type as usual.'**
  String get keysInFields;

  /// A key's name: the space bar
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keySpace;

  /// A key's name: any key at all
  ///
  /// In en, this message translates to:
  /// **'Any key'**
  String get keyAnyKey;

  /// A key's name, as on the keyboard
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get keyBackspace;

  /// A key's name, as on the keyboard
  ///
  /// In en, this message translates to:
  /// **'Page Up'**
  String get keyPageUp;

  /// A key's name, as on the keyboard
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get keyHome;

  /// A key's name, as on the keyboard
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get keyEnd;

  /// A key's name, as on the keyboard
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get keyShift;

  /// Keyboard shortcuts: the section on the Text view's keys
  ///
  /// In en, this message translates to:
  /// **'In the Text view'**
  String get keysTextView;

  /// Keyboard shortcuts: what ⌘A / Ctrl+A does in the Text view
  ///
  /// In en, this message translates to:
  /// **'Select all the text'**
  String get keysSelectAll;

  /// Keyboard shortcuts: what ⌘L / Ctrl+L does in the Text view
  ///
  /// In en, this message translates to:
  /// **'Select the phrase at the cursor; again, the next one too'**
  String get keysSelectPhrase;

  /// A key's name, as on the keyboard: Control
  ///
  /// In en, this message translates to:
  /// **'Ctrl'**
  String get keyCtrl;

  /// Keyboard shortcuts: the section listing which key each of a game controller's buttons presses
  ///
  /// In en, this message translates to:
  /// **'Game controller'**
  String get keysController;

  /// A game controller's button, read out for its symbol ✕ (a PlayStation controller's)
  ///
  /// In en, this message translates to:
  /// **'Cross'**
  String get buttonCross;

  /// A game controller's button, read out for its symbol ○
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get buttonCircle;

  /// A game controller's button, read out for its symbol □
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get buttonSquare;

  /// A game controller's button, read out for its symbol △
  ///
  /// In en, this message translates to:
  /// **'Triangle'**
  String get buttonTriangle;

  /// A game controller's directional pad, read out for its symbol
  ///
  /// In en, this message translates to:
  /// **'D-pad'**
  String get buttonDpad;

  /// Video edit: the song delay control's label, beside its millisecond steps
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get videoEditDelay;

  /// Video edit: under the delay control, what it is for
  ///
  /// In en, this message translates to:
  /// **'To correct a Bluetooth speaker\'s or headphones\' delay, a millisecond at a time.'**
  String get videoEditDelayHint;

  /// Video edit: tooltip of a delay step moving the song earlier
  ///
  /// In en, this message translates to:
  /// **'{ms} ms earlier'**
  String videoEditDelayEarlier(int ms);

  /// Video edit: tooltip of a delay step moving the song later
  ///
  /// In en, this message translates to:
  /// **'{ms} ms later'**
  String videoEditDelayLater(int ms);

  /// Video edit: tooltip of the delay value, which opens a field to type it
  ///
  /// In en, this message translates to:
  /// **'Type the delay'**
  String get videoEditDelayType;

  /// Video edit: title of the dialog to type the song delay
  ///
  /// In en, this message translates to:
  /// **'Song delay'**
  String get videoEditDelayTitle;

  /// Video edit: helper under the delay field
  ///
  /// In en, this message translates to:
  /// **'Milliseconds: + later, − earlier'**
  String get videoEditDelayHelp;

  /// Video edit: the delay dialog's confirm button
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get videoEditDelaySet;

  /// Video edit: the button under the song's details that lines the song up with the take (the track with the video) by their sounds, or by the rhythm
  ///
  /// In en, this message translates to:
  /// **'Auto-align'**
  String get videoEditAutoAlign;

  /// Video edit, a take: the Auto-align button's tooltip
  ///
  /// In en, this message translates to:
  /// **'Find where the song lines up with the take: by their sounds, or with headphones by a recording of the part you play, or by the rhythm'**
  String get videoEditAutoAlignTip;

  /// Video edit, another video: the Auto-align button's tooltip
  ///
  /// In en, this message translates to:
  /// **'Find where the track lines up with the video, by their sounds, or by the rhythm'**
  String get videoEditAutoAlignTrackTip;

  /// Video edit: Auto-align's progress while it reads the sounds (parts done, of how many)
  ///
  /// In en, this message translates to:
  /// **'Listening… {done} of {total}'**
  String videoEditAlignListening(int done, int total);

  /// Video edit, a take not measured yet: Auto-align measured it first and found the song in the take's sound
  ///
  /// In en, this message translates to:
  /// **'Found by its sound in the take, and lined up there'**
  String get videoEditAlignedSync;

  /// Video edit: Auto-align found the song in the take's sound and moved it that many milliseconds later
  ///
  /// In en, this message translates to:
  /// **'Lined up by the sound: moved {ms} ms later'**
  String videoEditAlignedLater(int ms);

  /// Video edit: Auto-align found the song in the take's sound and moved it that many milliseconds earlier
  ///
  /// In en, this message translates to:
  /// **'Lined up by the sound: moved {ms} ms earlier'**
  String videoEditAlignedEarlier(int ms);

  /// Video edit: Auto-align found the song in the take's sound where it already was
  ///
  /// In en, this message translates to:
  /// **'Lined up by the sound: it was there already'**
  String get videoEditAlignedSame;

  /// Video edit: Auto-align found the song by the sound, but its parts disagree by that many milliseconds (the song may drift along the take)
  ///
  /// In en, this message translates to:
  /// **'Lined up by the sound, roughly: moved {ms} ms later; its parts disagree by {spread} ms'**
  String videoEditAlignedRoughLater(int ms, int spread);

  /// Video edit: as videoEditAlignedRoughLater, moved earlier
  ///
  /// In en, this message translates to:
  /// **'Lined up by the sound, roughly: moved {ms} ms earlier; its parts disagree by {spread} ms'**
  String videoEditAlignedRoughEarlier(int ms, int spread);

  /// Video edit: the song isn't in the take's sound (headphones); the playing's rhythm matched the song's, and it was moved that many milliseconds later
  ///
  /// In en, this message translates to:
  /// **'Lined up by the rhythm: moved {ms} ms later (it could be a beat off)'**
  String videoEditAlignedRhythmLater(int ms);

  /// Video edit: as videoEditAlignedRhythmLater, moved earlier
  ///
  /// In en, this message translates to:
  /// **'Lined up by the rhythm: moved {ms} ms earlier (it could be a beat off)'**
  String videoEditAlignedRhythmEarlier(int ms);

  /// Video edit: the playing's rhythm matched the song's where it already was
  ///
  /// In en, this message translates to:
  /// **'Lined up by the rhythm: it was there already (it could be a beat off)'**
  String get videoEditAlignedRhythmSame;

  /// Video edit: the song isn't in the take's sound (headphones); the notes played in the take matched those of another recording of the capture, as long as the song (the part played, on the song's times), and the song was moved that many milliseconds later. {guide} is that recording's name
  ///
  /// In en, this message translates to:
  /// **'Lined up by your playing, against “{guide}”: moved {ms} ms later'**
  String videoEditAlignedGuideLater(String guide, int ms);

  /// Video edit: as videoEditAlignedGuideLater, moved earlier
  ///
  /// In en, this message translates to:
  /// **'Lined up by your playing, against “{guide}”: moved {ms} ms earlier'**
  String videoEditAlignedGuideEarlier(String guide, int ms);

  /// Video edit: the notes played in the take matched the guide recording's where the song already was
  ///
  /// In en, this message translates to:
  /// **'Lined up by your playing, against “{guide}”: it was there already'**
  String videoEditAlignedGuideSame(String guide);

  /// Video edit, a take: Auto-align found nothing
  ///
  /// In en, this message translates to:
  /// **'The song wasn\'t found in the take\'s sound, nor by the rhythm: zoom in and drag it under the take, or nudge it by ear'**
  String get videoEditAlignNotFound;

  /// Video edit, another video: Auto-align found nothing
  ///
  /// In en, this message translates to:
  /// **'The track wasn\'t found in the video\'s sound, nor by the rhythm: zoom in and drag it, or nudge it by ear'**
  String get videoEditAlignNotFoundTrack;

  /// Video edit: Auto-align couldn't read the take's or the song's sound on this device (a format it doesn't decode)
  ///
  /// In en, this message translates to:
  /// **'The sounds couldn\'t be read here'**
  String get videoEditAlignUnread;

  /// Video edit, a take: under the song's delay, what the song played through while the take recorded (as Cam noted it), by its route
  ///
  /// In en, this message translates to:
  /// **'Played through {route, select, speaker{the speaker} wired{wired headphones} bluetooth{Bluetooth} usb{a USB device} airplay{AirPlay} other{another output}}'**
  String videoEditSongOut(String route);

  /// Video edit, a take: added after videoEditSongOut: the latency the device reported for that output, a hint for the delay, never applied by itself
  ///
  /// In en, this message translates to:
  /// **'; the device reported {ms} ms'**
  String videoEditSongOutLatency(int ms);

  /// Video edit, a take: added after videoEditSongOut: the song played through another output as the take stopped
  ///
  /// In en, this message translates to:
  /// **'; the output changed during the take'**
  String get videoEditSongOutChanged;

  /// Video edit, a take: the output a song delay is kept for on this device (in videoEditSongDelayRemember, Forget and Kept), by its route
  ///
  /// In en, this message translates to:
  /// **'{route, select, wired{these headphones} bluetooth{this Bluetooth device} usb{this USB device} other{this output}}'**
  String videoEditOutName(String route);

  /// Video edit, a take: keeps the song's delay on this device for the takes whose song plays through that output and isn't found in their sound (delay like "+170 ms", output from videoEditOutName)
  ///
  /// In en, this message translates to:
  /// **'Remember {delay} for {output}'**
  String videoEditSongDelayRemember(String delay, String output);

  /// Video edit, a take: drops the song delay kept on this device for that output (output from videoEditOutName)
  ///
  /// In en, this message translates to:
  /// **'Forget the delay for {output}'**
  String videoEditSongDelayForget(String output);

  /// Video edit, a take: the delay shown is the one kept on this device for that output; its takes whose song isn't found in their sound open with it (output from videoEditOutName)
  ///
  /// In en, this message translates to:
  /// **'Kept for {output}: its takes open with it'**
  String videoEditSongDelayKept(String output);

  /// Video edit: the app bar's button (tune icon) that shows the editor's sidebar on its Download tab (what Download puts in the file: on the video, fades, master, the song)
  ///
  /// In en, this message translates to:
  /// **'Download settings'**
  String get downloadSettings;

  /// Video edit: the app bar's tune button while the sidebar shows its Download tab (a press hides the sidebar)
  ///
  /// In en, this message translates to:
  /// **'Hide the download settings'**
  String get downloadSettingsHide;

  /// Video edit and Cam: the sidebar's first tab (♫), the files to play along with
  ///
  /// In en, this message translates to:
  /// **'Play along'**
  String get sidebarPlayAlong;

  /// Video edit and Cam: the sidebar's tab (tune icon) with the Download settings: what Download puts in the file and how it sounds
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get sidebarDownload;

  /// Video edit and Cam: the ✕ at the right of the sidebar's tabs
  ///
  /// In en, this message translates to:
  /// **'Hide the sidebar'**
  String get sidebarHide;

  /// Cam, with the camera in the main row: the sidebar's Download tab says this over an Edit the take button
  ///
  /// In en, this message translates to:
  /// **'A take\'s download is set while it\'s edited: what\'s on the video, how it sounds and its song.'**
  String get downloadTabCam;

  /// Video edit, on a phone: the app bar's menu (⋮) with Dictionary, Metronome, Share and About the edit
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get videoEditMore;

  /// Cam: the main row (bottom of the screen) with nothing playing along: a dashed bar that opens the play-along sidebar's list
  ///
  /// In en, this message translates to:
  /// **'Play along with a song…'**
  String get videoEditMainAdd;

  /// Cam: tooltip of the play button in the header of the main row, which plays the song playing along
  ///
  /// In en, this message translates to:
  /// **'Play the song'**
  String get videoEditMainPlay;

  /// Cam: tooltip of the pause button in the header of the main row, while the song playing along plays
  ///
  /// In en, this message translates to:
  /// **'Pause the song'**
  String get videoEditMainPause;

  /// Cam: screen-reader label of the main row's bar, the song playing along on the time axis; a tap or drag takes it there
  ///
  /// In en, this message translates to:
  /// **'The song playing along: tap or drag it to go there'**
  String get videoEditMainBar;

  /// Cam: screen-reader label of the take's row's bar while a take records (under the main row): blocks where the song playing along plays in the take
  ///
  /// In en, this message translates to:
  /// **'The take recording: where the song plays in it'**
  String get videoEditRecBar;

  /// Cam: screen-reader label of the take's row's bar after a take, its blocks where the song played in it
  ///
  /// In en, this message translates to:
  /// **'The take: where it played along the song'**
  String get videoEditRecTake;

  /// Cam: screen-reader label of the take's row's dashed bar, a take that didn't play along the song in the main row (or no song there)
  ///
  /// In en, this message translates to:
  /// **'The take: not along this song'**
  String get videoEditRecUnplaced;

  /// Cam: item in the menu the take's row's name opens: plays the take back in the viewer, as Cam's Play does
  ///
  /// In en, this message translates to:
  /// **'Play the take'**
  String get videoEditRecPlay;

  /// Cam: the same item while the take plays back: stops it
  ///
  /// In en, this message translates to:
  /// **'Stop the take'**
  String get videoEditRecStop;

  /// Cam: item in the menu the take's row's name opens: opens the take in the editor, in the camera's place
  ///
  /// In en, this message translates to:
  /// **'Edit the take'**
  String get videoEditRecEdit;

  /// Video editor: the transport's camera button (Premium): Cam's camera in the viewer's place, with the video opened as the song playing along in the main row, to record a take over it
  ///
  /// In en, this message translates to:
  /// **'Rec over this'**
  String get videoEditRecOver;

  /// Share's sheet, for the capture's owner: its heading, over the choice of who may open the capture by its link (as on YouTube)
  ///
  /// In en, this message translates to:
  /// **'Who can open it'**
  String get shareWhoCanOpen;

  /// Share's sheet: anyone may find and open the capture (YouTube's Public)
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get sharePublic;

  /// Share's sheet: what Public means
  ///
  /// In en, this message translates to:
  /// **'Anyone can find it, in tabs.cam\'s dictionary and on search engines, and open it. Make public only what you have the right to share.'**
  String get sharePublicDetail;

  /// Share's sheet: anyone holding the link may open the capture (YouTube's Unlisted)
  ///
  /// In en, this message translates to:
  /// **'Unlisted'**
  String get shareUnlisted;

  /// Share's sheet: what Unlisted means
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can open it.'**
  String get shareUnlistedDetail;

  /// Share's sheet: only the owner may open the capture (YouTube's Private)
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get sharePrivate;

  /// Share's sheet: what Private means
  ///
  /// In en, this message translates to:
  /// **'Only you can open it, even with the link.'**
  String get sharePrivateDetail;

  /// Share's sheet: closes it (a choice applies at once)
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get shareDone;

  /// A capture's link, opened by someone else while its owner made it private
  ///
  /// In en, this message translates to:
  /// **'This capture is private: only its owner can open it.'**
  String get linkPrivate;

  /// Dictionary: the heading of the public tabs.cam captures found for what was typed, over YouTube's results
  ///
  /// In en, this message translates to:
  /// **'Public on tabs.cam'**
  String get dictionaryPublic;

  /// Dictionary: tooltip of a public capture found, which opens it
  ///
  /// In en, this message translates to:
  /// **'Open in tabs.cam'**
  String get dictionaryPublicOpen;

  /// Dictionary: the heading of the user's own captures (theirs and those shared with them) found for what was typed, first of the results, over the public ones and YouTube's
  ///
  /// In en, this message translates to:
  /// **'My captures'**
  String get dictionaryMine;

  /// Dictionary: tooltip of one of the user's captures found, which opens it
  ///
  /// In en, this message translates to:
  /// **'Open the capture'**
  String get dictionaryMineOpen;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
