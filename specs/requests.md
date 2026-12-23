# Request log

Requests that shaped the specification, oldest first. Each entry summarizes
what was asked and what changed. See [README.md](README.md) for the current
spec.

## 2026-10-10

1. **Which OCR library for a Flutter guitar tab scanner?** Recommended
   Google ML Kit text recognition on the device
   (`google_mlkit_text_recognition`), with layout logic of our own on top:
   OCR reads the numbers, but tabs are a grid, so which line a number is on
   and how numbers line up across lines must be worked out separately.
2. **Copy the repository structure of prodbytes/presence, without its app,
   and build a camera app like Adobe Scan or CamScanner for scanning and
   sharing guitar tabs.**
   - Structure, adapted from presence: devbox (Flutter, Python, AWS CLI,
     make, curl), the dev container with its post-create script, the
     `Makefile` and `scripts/` (build, run on web and Android, logs,
     version, RC and GA release tags, deploy, private settings link, health
     monitor), `process-compose.yaml` (web app, index page, health check),
     the Release, Deploy and Deploy RC workflows, `tabcam_infra/` (the
     S3 + CloudFront site and the GitHub OIDC deploy roles),
     `tabcam_index/`, the version files, and this `specs/` folder with
     the CLAUDE.md rules. Left out, as presence's own: the auth API, local
     AWS emulation (Floci), cloud sync, the install script site, and the
     Linux / Raspberry Pi builds. The blank template's PostgreSQL service
     was removed.
   - The app ([tabcam_app/](../tabcam_app)): a [library](library.md) of
     scans, [scanning](scanning.md) with the system document scanner,
     [page filters](page-filters.md), the [scan screen](scan-screen.md),
     [tab recognition](tab-recognition.md) and [sharing](sharing.md).
3. **Fix `devbox services up`, and give this project its own ports
   (not 8080).** It failed because presence's dev stack already held 8080
   and 8081. The web app now serves on **2012** and the index page on
   **2013** (process-compose, the scripts' defaults, the dev container's
   forwarded ports and the docs), so both stacks run side by side.
4. **Create the `tabcam.nu01.com` hosted zone and its delegation, and
   prepare to deploy.** Created the public zone `Z01245733BIHST1A417HE`
   and its NS delegation in `nu01.com` (TTL 3600, like `rbacr` and
   `uplink`); see [deploy](deploy.md). Set the repository variable
   `HOSTED_ZONE_ID`. `TABCAM_HEALTH_EMAILS` is now read from a repository
   secret, not a variable: the repository is public and run logs show
   variables. Pending: deploying the `tabcam-github-deploy` roles stack,
   then the `AWS_DEPLOY_ROLE_ARN` / `AWS_DEPLOY_RC_ROLE_ARN` variables and
   the `TABCAM_HEALTH_EMAILS` secret.
5. **One health check line per run, with an icon, short label and status
   for each dependency; print the local URL once at startup.** The
   monitor now prints the app's and the index's URLs when it starts, then
   one line per check (`🏠 index ✅  🎸 web ✅`) instead of a line per
   service. See [development environment](dev-environment.md).
6. **Merge all pending changes and rebuild.** Merged #1 and the health
   check change (as #3: GitHub closed #2 when #1's branch was deleted).
   Rebuilt web, Android and iOS from `main`; the dev stack restarted
   healthy.
7. **Run on the attached iPhone, with the personal team of
   julio@nu01.com.** iOS now signs with the developer's own team from
   `.env` (`IOS_DEVELOPMENT_TEAM`), through a git-ignored xcconfig; see
   [platforms](platforms.md). Installed and launched on the iPhone after
   trusting the developer certificate.
8. **Make a better icon for the app, then relaunch on the iPhone.** New
   [app icon](app-icon.md): a scanned tab page in amber scanner corners,
   generated for Android, iOS and web. Relaunched on the iPhone with it.
9. **Show a scanned tab in the list; let an opened scan add more tabs,
   photos, and image or video files.** A finished scan now stays on the
   [library](library.md) list (scrolled to, highlighted, with Open in the
   confirmation) instead of opening. Pages can be videos: the scan
   screen's **Add** offers Scan pages, Photos & videos, and Files
   ([scanning](scanning.md#adding-to-a-scan)); videos play in place, are
   skipped by Filter, Rotate, Read tab and the PDF, and are shared as
   they are under the new **Files** format ([sharing](sharing.md)).
10. **Let users rename the scans.** Rename was only inside an opened scan;
    it's now also in each card's menu in the [library](library.md), and a
    long-press on a card. The dialog selects the current title, so typing
    replaces it.
11. **Is there a library or service that reliably transcribes tabs from
    images? Test real services with an uploaded tab.** None does it
    reliably end to end: Soundslice's scanner (paid, no API) and
    PhotoScore read typeset tab; vision LLMs are the only option with an
    API; open-source tools cover ASCII tab or other steps. Proposed a
    benchmark against a made-up riff with a known answer; waiting for the
    sample tab. No change to the app.
12. **Let users sign in, as Presence does, get S3 access through Cognito,
    and sync files with S3.** New [sign-in and cloud sync](cloud-sync.md):
    optional Google sign-in from the library's cloud button; the ID token
    goes to a Cognito identity pool (enhanced flow, no server) for
    credentials limited to the user's own folder in a new user-data
    bucket; scans and their pages sync both ways, deletions as tombstones.
    Scans now have `updated`, and `owner` once synced; Rotate stores a new
    page ([library](library.md)). New stacks `tabcam-user-data` and
    `tabcam-identity` (deployed once by an administrator); the settings
    come from `.env` or repository variables
    ([deploy](deploy.md), [platforms](platforms.md)). The Google OAuth
    clients are still to be created.
13. **Call a scan an "event" from now on, since it can hold more than
    scans; in the code, `CaptureEvent`.** The app and the specs say
    "event" for what was a scan ([library](library.md#events), the
    [event screen](event-screen.md), sharing, sync); scanning pages is
    still **Scan**. In the code `Scan` is `CaptureEvent`, `ScanPage` is
    `EventPage`, `ScanStore` is `EventStore` and `ScanScreen` is
    `EventScreen`. Files on the device keep their names
    (`scans/<id>/scan.json`), so existing libraries load; the cloud
    layout, not yet deployed, becomes `<identity>/events/<id>/event.json`
    in the `nu01-user-events-<account>` bucket
    ([cloud sync](cloud-sync.md)).
14. **Let users add links to events as well.** The event screen's **Add**
    has **Link**: an address (http or https; `https://` added when
    missing) and an optional title, kept as a link page with no file
    ([scanning](scanning.md#adding-to-an-event)). It shows as a card with
    **Open** and **Copy** ([event screen](event-screen.md)); the library
    card counts links; Text and the PDF share them, Files leaves them out
    ([sharing](sharing.md)); they sync inside `event.json`
    ([cloud sync](cloud-sync.md)).
15. **Add a clone button, so captures can be cloned and shared with
    different people.** **Clone**, in a library card's menu and the event
    screen's app bar, copies an event as a new one of the user's own
    ("<title> (copy)", the pages' files copied, links as they are, never
    synced or shared); the event screen opens the copy
    ([library](library.md#events)).
16. **Share captures by email, without sending email: add the granted
    address so they can access it; edit (collaborate) by default, or read
    only.** New [shared captures](shared-captures.md): the event screen's
    **Share with people** grants addresses, to edit or read only. A share
    API (`tabcam_api/shares/`, stack `tabcam-share-api`: Lambda,
    DynamoDB, an HTTP API with a Google JWT authorizer) keeps the grants
    and hands out credentials for one capture's folder. Each sync pass
    then syncs what's shared with the user; read-only copies are locked
    in the app and never upload; **Remove** leaves a share. The API is
    to be deployed by an administrator (`scripts/deploy-share-api.sh`)
    once the OAuth clients exist.
17. **Prefix all variables with `TABCAM_`.** Every setting now has
    the prefix, with one name everywhere: `.env`, the scripts, the app's
    dart-defines and the repository variables and secrets
    (`TABCAM_GOOGLE_WEB_CLIENT_ID`, `TABCAM_HOSTED_ZONE_ID`,
    `TABCAM_AWS_DEPLOY_ROLE_ARN`, …); `TABCAM_STAGE`,
    `TABCAM_VERSION`, `TABCAM_BIND_HOST` and `TABCAM_HEALTH_EMAILS`
    became `TABCAM_*`. `AWS_REGION` is unchanged
    ([dev environment](dev-environment.md)), and so is the share
    function's own environment (set by its stack, not by people).
18. **Let anonymous users capture, stored only locally; require sign-in
    for processing and sharing.** Signed out, capturing works and stays on
    the device; **Read tab** and **Share** open a
    "Sign in to read tabs" / "Sign in to share" sheet first, which goes
    on with the action once signed in
    ([signed out](cloud-sync.md#signed-out)); Share with people already
    showed only signed in. Builds without sign-in set up don't ask. A
    sync pass ending after the app closed no longer notifies.
19. **Let admins put the system in maintenance mode; while it's on, no UI
    is shown at all, just a sorry message.** New
    [maintenance mode](maintenance-mode.md): `scripts/maintenance.sh
    on|off|status` (STAGE=prod or rc) writes the site's `/status.json`
    and invalidates it. The apps check it before showing anything, every
    2 minutes and on resume; in maintenance mode they show only the sorry
    message (the admin's, or a default) and stop syncing. Unreadable
    status fails open, so offline capture keeps working.
20. **Add a copy button to the top of the transcription view.** The text
    tab screen's **Copy** moved from an app-bar icon to a labeled button
    above the text ([text tab editor](tab-recognition.md#text-tab-editor)).
21. **Transcribe a photographed tab with several OCR kits, compare with the
    real tab, and say which combination comes closest.** A local bench
    (`test_data/ocr_bench/`, kept out of git: it holds a published tab):
    Tesseract, EasyOCR, RapidOCR, PaddleOCR, docTR (TensorFlow), Apple
    Vision, AWS Rekognition and Textract, on the photo raw, cleaned and
    binarized, whole-page and cut into string lines. Whole-page OCR loses
    the dash runs; reading line by line with a vote of Tesseract,
    PaddleOCR and RapidOCR came closest. No change to the app.
22. **Could the best one run in AWS Lambda?** Yes, as a container image;
    no change.
23. **Add `tabcam_locr`, a Lambda that transcribes tabs as they're
    scanned, for premium users only (premium from rbacr), offering the
    upgrade to free users.** New [TabCam Premium: cloud OCR](cloud-ocr.md):
    the service in [tabcam_locr/](../tabcam_locr/README.md), triggered by
    page uploads to the user-data bucket (now sending its events to
    EventBridge), checking rbacr's `tabcam/premium` role with a root token
    in Secrets Manager, and writing transcriptions beside the user's events;
    new stacks `tabcam-ocr-repo` and `tabcam-ocr`. The app fills in text
    tabs from them, asks for pages from before upgrading, and offers
    Premium in the account sheet and on the event screen
    ([cloud sync](cloud-sync.md), [tab recognition](tab-recognition.md));
    new setting `TABCAM_OCR_URL` ([deploy](deploy.md),
    [dev environment](dev-environment.md)).
24. **TabCam doesn't work on the iPhone: relaunch and verify.** It
    crashed at launch ("Null check operator used on a null value" in
    `MaintenanceCheck.start`): the maintenance check, started before
    `runApp`, used `WidgetsBinding.instance` before there was one. `main`
    now initializes the binding first. Verified on the iPhone (a profile
    build: it launches, with no errors in its log).
25. **Commit all changes, by intention.** The Swift packages Google
    sign-in's iOS build resolves (Xcode's `Package.resolved`, both copies)
    are committed, so every build uses the same versions;
    [platforms](platforms.md) says where iOS dependencies come from and
    notes the two copies of Google's utilities (ML Kit's CocoaPods and
    sign-in's Swift packages) that iOS warns about.
26. **Create the DNS record for https://local.tabcam.nu01.com, pointing
    to localhost.** Added `local.tabcam.nu01.com` to the
    `tabcam.nu01.com` zone: A `127.0.0.1` and AAAA `::1`, TTL 300, made
    by hand with the AWS CLI (no stack owns it)
    ([deploy](deploy.md), [dev environment](dev-environment.md)).
27. **Local HTTPS through Floci, merged as it was, when asked to merge
    everything.** The dev stack gets Floci as a local CloudFront (HTTP on
    2014, HTTPS on 2443, both on 127.0.0.1) in front of the dev servers,
    with an mkcert certificate for `local.tabcam.nu01.com` and the
    `*.localhost` names (`scripts/local-certs.sh`; the key stays in the
    git-ignored `tabcam_floci/certs`); the health monitor checks the CDN
    and HTTPS too. Still to write: `tabcam_floci/README.md` (with the
    one-time `mkcert -install`) and the [dev environment](dev-environment.md)
    spec for it.
28. **Make the navigation like Presence's: a bottom navigation bar with
    Home (the list), Capture and Profile; Capture with Scan for the camera
    and Add buttons for uploads.** New [navigation](navigation.md): the
    bar (flat, the open tab by color only, the Profile icon the user's
    photo), the tab's name in the app bar. **Capture** has Scan and Add
    (Photos & videos, Files, Link; a link's title names its event), each
    making a new event shown on Home. **Profile** has the account (was
    the app bar's cloud button and its sheet) and About (was an app bar
    button). Import photos through the scanner is gone: photos are added
    as they are.
29. **Make https://local.tabcam.nu01.com work over HTTPS using Floci, as
    presence does.** Finished the local HTTPS from 27. Floci no longer gets
    `FLOCI_PORT` in its environment: it read that as its own listen port,
    so its setup hook couldn't reach it and the container restarted in a
    loop. Wrote [tabcam_floci/README.md](../tabcam_floci/README.md), and
    described `4-floci` and the `cdn` and `https` checks in the
    [dev environment](dev-environment.md) spec, the README and AGENTS.md.
    Checked with `devbox services up`:
    https://local.tabcam.nu01.com:2443/app/ answers with a trusted
    certificate.
30. **The local Google OIDC client ID should be
    `1061413485511-2ndd6lqkmi61j17vpk5f2ntjb91tt38r`; verify and fix.**
    Local builds used the production web client, whose only origin is
    https://tabcam.nu01.com. New setting
    `TABCAM_GOOGLE_LOCAL_WEB_CLIENT_ID` (the "local - web" client),
    which the dev web server uses in its place
    ([dev environment](dev-environment.md)). That client needs
    `https://local.tabcam.nu01.com:2443` among its JavaScript origins, and
    no redirect URI.
31. **Read tab is not working; add the logging needed to troubleshoot it,
    in the client and the server.** The app logs each step of Read tab
    (sign-in, the path taken, per-page preparation, OCR and layout
    results, failures with stack traces), every OCR API call and the cloud
    results it collects. The OCR service logs JSON lines per request, S3
    event, rbacr check and page read, including unexpected failures with
    tracebacks. See the troubleshooting logs in
    [tab recognition](tab-recognition.md#troubleshooting-log) and
    [cloud OCR](cloud-ocr.md#troubleshooting-log).
32. **The Cognito role is failing to assume; create the identity pool in
    infrastructure as code so that authenticated users can write to S3 and
    invoke Lambda functions.** The pool and its role were already in
    `tabcam_infra/identity.yaml` (deployed), with S3 writes to the user's
    own folder. What failed: the pool trusted only the production web
    client, so local builds' tokens (the local web client) were refused
    before any role was assumed. The pool, the OCR service and the share
    API now also trust `GoogleLocalWebClientId`, and the bucket, the OCR
    function URL and the share API allow the origin
    `https://local.tabcam.nu01.com:2443`
    ([cloud sync](cloud-sync.md), [cloud OCR](cloud-ocr.md),
    [shared captures](shared-captures.md)). No `lambda:InvokeFunction` was
    granted to users: the app reaches its functions through the OCR function
    URL and the share API with the Google token, and invoking
    `tabcam-ocr-api` or `tabcam-ocr` directly would let a user forge S3
    events for other users' pages. Deploying the pool change failed:
    Cognito takes one Google client ID of at most 128 characters, so a pool
    can't trust two clients (rolled back, the pool unchanged; see 36).
33. **When a photo is added by hand, crop it to the page, without what's
    under it.** Photos added with Photos & videos or Files are cropped and
    straightened to the page when one stands out (the largest bright
    region, its four corners, a perspective correction), as a JPEG; when
    no page stands out, they're kept as picked
    ([scanning](scanning.md#cropping-photos-to-the-page)).
34. **Hide status messages after a while.** The "Saved … (Open)" message
    after a capture stayed until dismissed, since Flutter keeps a message
    with a button by default; it now goes after 6 seconds, like the
    others, which already went after 4 ([navigation](navigation.md#capture)).
35. **In the Capture view, Scan should open the camera, Photos the album,
    Files the upload.** Photos & videos and Files already did; on the
    web, Scan was a file input with a camera hint, which desktop browsers
    show as a file chooser. It now opens TabCam's own camera screen (the
    browser's camera: a preview, a shutter, several pages, Flip, Done;
    photos instead when there's no camera)
    ([scanning](scanning.md#web)). Android and iOS keep the system
    document scanner. Its pages are cropped to the page, as photos added
    by hand are.
36. **Merge, run and deploy (the local client in AWS); then: a separate
    identity pool for local builds.** Merged the logging and local-client
    PRs and deployed the bucket's CORS, the OCR service (with the
    logging) and the share API. As a Cognito pool can trust only one
    Google client, `identity.yaml` now makes one pool per stack (parameter
    `PoolName`; export `<stack>-pool-id`): `tabcam-identity` (unchanged)
    and the new `tabcam-identity-local`, pool `tabcam-local`, trusting the
    local web client, with its own role on the bucket. The dev web server
    uses `TABCAM_COGNITO_LOCAL_IDENTITY_POOL_ID` with the local client
    ([dev environment](dev-environment.md), [cloud sync](cloud-sync.md)).
    Premium and sharing still don't work in local web builds (the OCR
    service and share API look identities up in the main pool).
37. **In the capture view, let the first button cycle Original, Scan and
    Text (the original, processed and OCR views); no Read tab button: read
    every tab submitted by itself.** The event screen's first tool is the
    view, Original → Scan → Text, which sets the image pages' filter or
    shows the text in place of the pages ([event screen](event-screen.md)).
    Read tab is gone: `AutoReader` reads each capture whenever its image
    pages change (on the device, or Premium's cloud), never replacing a
    text the user edited (`tabTextAuto`), and waits for sign-in signed out
    ([tab recognition](tab-recognition.md)). The text tab screen became
    the Text view.

38. **404s for `/status.json` on the local site.** The local stack had no
    status file, so every [maintenance](maintenance-mode.md) check of the
    local web app logged a 404 (harmless: the app reads a missing file as
    "not in maintenance"). The index now serves
    `tabcam_index/site/status.json` (`{"maintenance": false}`); flip it to
    `true` to try maintenance mode locally. Deploys still upload only the
    index page, so the live sites' status files are untouched.
39. **On the home screen, show both the captures I created and the
    captures shared with me.** Shared captures were already on Home, mixed
    in with the user's own. Home now splits them into two headed sections
    once something is shared: **My captures** above, **Shared with me**
    below, each newest first ([library](library.md),
    [shared captures](shared-captures.md)). With nothing shared, the grid
    has no headings.
40. **Let a user mark an OCR reading as correct; once marked, show the
    text tab by default instead of the image, and the image while it
    isn't.** The text tab editor has **Mark correct** next to Copy (then
    **Correct**, tapped again to unmark), saved on the event as
    `tabTextCorrect` and synced. An event marked correct opens on its text
    tab, its pages one step back; otherwise on its pages, as before. A new
    on-device reading clears the mark; cloud OCR never replaces a marked
    text tab. Specs: [tab recognition](tab-recognition.md#text-tab-editor),
    [event screen](event-screen.md), [cloud OCR](cloud-ocr.md).
41. **The Share button should offer only Link (the default: a link to this
    capture), PDF (every PDF and image combined) or Files (a zip of
    everything); then: keep the text-only share too. The link holds only
    the capture ID; save the owner and the shares in the capture event.
    Web link first, then Android links.** [Sharing](sharing.md) offers
    Link (default), PDF, Text and Files; Files is now one zip with the
    pages, `tab.txt` and `links.txt`. The link is
    `https://tabcam.nu01.com/app/?c=<capture id>`; the web app opens it
    from the user's events (own or shared), after signing in and a sync
    pass if needed. `event.json` in the cloud now has `owner` and
    `shares`, which the owner's app records from the share API
    ([cloud sync](cloud-sync.md), [shared captures](shared-captures.md)).
    Android app links are a follow-up. The text tab and links go in the
    PDF and the zip. (There are no PDF pages: pages are images, videos and
    links, so PDF combines the images.)
42. **Let the owner hide the original image and show only the text and
    attachments.** A capture's owner can now **Hide images** (and **Show
    images**) from the event screen's app bar. This is a synced setting
    (`hideImages` in `event.json`), so it applies to everyone: the owner's
    devices and the people it's shared with, who can't change it. Hidden,
    the event screen shows the text tab as the first page, then the videos
    and links. Library cards show no image, and PDF and Files exports
    leave the images out. The images are kept, Read tab still reads them,
    and grantees still sync them ([hidden images](hidden-images.md)).
43. **(Continuing 37) Android links.** Android App Links: the app opens
    `https://tabcam.nu01.com/app…` and the RC's (verified intent filter),
    and opens the capture a link names, launched or running
    (`IncomingLinks`). Deploys upload `/.well-known/assetlinks.json`, which
    lists the maintainer's debug key; Release-workflow APKs, signed with a
    new debug key each run, aren't verified until there's a release key
    ([sharing](sharing.md#android-app-links), [platforms](platforms.md),
    [release](release.md), [deploy](deploy.md)).
44. **In the camera screen, make auto shutter off the default and remove
    filters.** On the phone, Scan is the system document scanner, which
    lets the app set neither the shutter mode nor (on iOS) the filters.
    Android's scanner now runs in ML Kit's base mode, so it has no filters
    (and no ML clean-up). Auto capture stays the scanners' default, and iOS
    keeps VisionKit's filters ([scanning](scanning.md),
    [platforms](platforms.md)). TabCam's own camera screen (the web) has
    neither auto shutter nor filters.
45. **Bring back the "Text" button in the capture view to flip from scan
    to text; remove the flip button from the top and leave flipping to
    the bottom bar.** The event screen's tools are the view (**Original ↔
    Scan**), then **Text**, which shows the text view in place of the
    pages and reads **Pages** to go back; then Add, Rotate, Delete. The
    app bar's Hide images / Show images button is gone. `hideImages` is
    still honoured, so a capture already hidden stays hidden
    ([event screen](event-screen.md), [hidden images](hidden-images.md),
    [tab recognition](tab-recognition.md#text-view)).
46. **Show the user's role on the profile screen.** The signed-in account
    on Profile has a "Role: Premium" or "Role: Free" line under the name,
    from the premium status the cloud OCR service gets from rbacr ("Free
    (couldn't check)" when rbacr doesn't answer, "Checking…" until the
    first answer). Builds without the service show no role
    ([cloud OCR](cloud-ocr.md#in-the-app), [navigation](navigation.md#profile),
    [cloud sync](cloud-sync.md#signing-in)).
47. **Help me publish the app to the Apple and Google stores, step by
    step; with personal (individual) accounts.** A new
    [app stores](app-stores.md) spec tracks the steps. First, Android
    release signing: `scripts/android-keystore.sh` creates the upload key
    outside the repo and writes the git-ignored `key.properties`, which
    the Gradle build signs release builds with (else the debug key, as
    before); `make appbundle` builds the App Bundle; the Release workflow
    signs Android with the upload key from two secrets (never on pull
    requests) and publishes the `.aab` too; `scripts/android-install.sh`
    explains a signing key mismatch ([release](release.md),
    [platforms](platforms.md), [sharing](sharing.md#android-app-links),
    [cloud sync](cloud-sync.md), [dev environment](dev-environment.md)).

## 2026-10-11

48. **Hide the Premium purchase links in the store apps** (part of
    publishing to the stores). Apple's guidelines 3.1.1 and 3.1.3(b) and
    Google Play's payments policy reject apps that link out to buy
    digital features, and Premium is sold on the web. On Android and iOS
    the Premium card has no Upgrade, Redeem a voucher or "Subscribe with
    <address>" (a free user's card says Premium isn't active, with Check
    again), and the event screen has no Premium hint. Premium users still
    see the role, that Premium is on and until when. The web is
    unchanged. The widgets take a `store` flag, defaulting to the
    platform, tested both ways ([cloud OCR](cloud-ocr.md#in-the-app),
    [navigation](navigation.md#profile), [platforms](platforms.md),
    [app stores](app-stores.md)).
49. **In-app account deletion** (part of publishing to the stores: App
    Store guideline 5.1.1(v), Google Play). The signed-in Profile has
    **Delete account**: a confirmation that says what goes (events in the
    cloud and on the device, shares both ways), that it can't be undone,
    that the Google account stays and a Premium subscription is managed
    where it was bought (no purchase links in the apps); then, with
    progress, it empties the user's S3 folder (paged listing, batch
    DeleteObjects), calls the share API's new `DELETE /account` (grants
    both ways, the OCR service's accounts record, the Cognito identity),
    deletes the user's events on the device and signs out. Failures stop
    it, say what was deleted and offer Try again, the user still signed
    in. The share API gets a `byOwner` index and `DeleteIdentities`; the
    bucket's CORS allows `POST`. What can't be deleted (30-day old
    versions, backups, logs) and the deletion URL for Google Play (the web
    app's Profile; a static page proposed) are in the spec
    ([cloud sync](cloud-sync.md#deleting-the-account),
    [shared captures](shared-captures.md),
    [navigation](navigation.md#profile), [cloud OCR](cloud-ocr.md),
    [app stores](app-stores.md)).
50. **(Continuing 46) The upload key's App Links.** The upload key was
    created (`scripts/android-keystore.sh`, at the default path), backed up
    to the maintainer's Google Drive, set as the Release workflow's
    secrets, and its SHA-256 added to `assetlinks.json`, so release builds it signs open
    the sites' links in the app once deployed
    ([sharing](sharing.md#android-app-links), [app stores](app-stores.md)).
51. **Fix: the minute's sync pass stopped after signing out and back in**
    (found while adding account deletion). Sign-out cancelled the periodic
    timer but kept it, so the next sign-in didn't start a new one; now
    it's cleared, with a test ([cloud sync](cloud-sync.md)).
53. **Draft the Google Play and App Store listings** (part of publishing
    to the stores), in fastlane's layout for a later upload, without
    fastlane yet: [tabcam_store/](../tabcam_store) with the Play title,
    short and full descriptions and changelog; the App Store name,
    subtitle, description, keywords, promotional text, release notes and
    URLs; App Review notes (the test Google account is the maintainer's to
    provide); and draft Data safety, App Privacy, content rating,
    audience and category answers. `scripts/store-metadata-check.sh`
    checks the lengths ([app stores](app-stores.md#store-listings)).
54. **On the Text view, remove the Share text button (the event's Share
    in the app bar is enough), make Copy and Mark correct look alike, and
    make Mark correct a toggle.** Share text is gone. Mark correct is now
    a button like Copy, a toggle: tonal while off, filled and reading
    **Correct** while on ([tab recognition](tab-recognition.md#text-view)).
55. **Add auto-correct: a Lambda that does its best to correct the tab,
    for now from a button on the Text view; short button labels to fit the
    screen's width. It searches online, popular tab sites first, for the
    song's tab, works out the corrections and shows them per note in the
    text view, for the user to accept or not. Make the text view a text
    editor so the tab is easy to correct.** Chosen with the user: Claude
    with web search does the search and comparison, Premium only, and the
    editor gets an overtype mode. The cloud OCR service's API function
    answers `POST /autocorrect` (Premium; Claude `claude-opus-5-5` with
    web search and fetch, corrections by note id, checked against the
    reading); its timeout went to 300 s and it may read the Claude API
    key's secret. The Text view's buttons are now **Copy**, **Correct**
    and **Fix**; Fix asks for the song and shows the corrections per note
    to accept or reject. The editor has **Overtype** (on by default) and
    no keyboard suggestions. Store apps show Fix to Premium users only,
    as they show no upgrade offer ([auto-correct](autocorrect.md),
    [tab recognition](tab-recognition.md#text-view),
    [cloud OCR](cloud-ocr.md#infrastructure)).
56. **In the text editor, add + and − buttons that increment or decrement
    the number under the cursor, up to two digits (15 + → 16, 5 + → 6).**
    − and + under the Text view's buttons change the fret under the
    cursor by one, 0 to 99, keeping the columns
    ([tab recognition](tab-recognition.md#text-view)).
57. **If the document has other notations, such as lyrics and chords, add
    them to the text as well.** Reading keeps the page's notations with
    the tab, in their place: titles, section names, chord names (at the
    tab's columns) and lyrics, without web addresses, page numbers or
    stray marks. On the device for text and typeset tabs, and in the
    cloud, which now also reads the page off the staves with RapidOCR
    ([tab recognition](tab-recognition.md#notations-around-the-tab),
    [cloud OCR](cloud-ocr.md#transcription)).
58. **In the profile panel, add a language setting, for now English,
    Spanish and Portuguese; extract all the texts, translate them, make
    it work, verify and redeploy.** The app's texts moved to ARB files
    (Flutter's gen-l10n), translated to Spanish (neutral Latin American)
    and Portuguese (Brazilian). Profile has **Language**: the device's
    language by default, or one of the three, kept on the device and
    applied at once. iOS lists the three languages
    ([localization](localization.md), [navigation](navigation.md#profile)).
59. **Privacy policy and iOS privacy declarations** (part of publishing
    to the stores). A privacy policy page at
    https://tabcam.nu01.com/privacy (`tabcam_index/site/privacy/`,
    uploaded by `scripts/deploy.sh` as the object `privacy` and checked by
    its smoke test; served by the local index server too), based on what
    the code does; linked from the index page's footer and the Profile
    tab's About (**Privacy policy**). The contact email is a placeholder
    until the maintainer gives one. iOS: `ITSAppUsesNonExemptEncryption`
    false in `Info.plist`, and the app's privacy manifest,
    `PrivacyInfo.xcprivacy`, in the Runner target
    ([privacy](privacy.md), [platforms](platforms.md),
    [deploy](deploy.md), [navigation](navigation.md#profile),
    [app stores](app-stores.md)).
60. **Sign in with Apple on iOS** (App Store guideline 4.8: an app with
    Google sign-in must offer an equally private one). iOS offers **Sign
    in with Apple** above Google's button, per Apple's guidelines, on the
    Profile tab and the sign-in sheets, in builds with
    `TABCAM_APPLE_SIGN_IN=1` (a new dart-define; it also adds the
    `com.apple.developer.applesignin` entitlement through the git-ignored
    `Private.xcconfig`, so free Personal Team and CI builds, which can't
    sign it, have no entitlements). The app keeps one session at a time,
    with its provider; the Apple sign-in checks a hashed nonce, keeps the
    name and email Apple sends once, labels a private relay address "Apple
    ID (private email)", keeps its session in the app's private files
    until the token expires, and signs out a user who stopped using Apple
    ID with the app. Cognito gets Apple's token under `appleid.apple.com`
    (each provider its own identity); the identity pool trusts Apple with
    the new optional `AppleClientId` (the bundle ID); the share API takes
    Apple's tokens on the same routes under `/apple`, with an Apple JWT
    authorizer, the function checking each token's issuer matches its path
    and accepting `email_verified` as a string; the cloud OCR service
    verifies Apple's tokens too (`APPLE_CLIENT_ID`), Premium going by the
    verified address (a relay address has none; without Apple set up the
    app says "Premium needs Google sign-in"). Not on Android or the web
    (the web would need a Services ID, a domain and a return URL: a
    follow-up). Needs the paid Apple Developer Program, the App ID's
    capability and the stacks redeployed
    ([cloud sync](cloud-sync.md#sign-in-with-apple-ios-and-android),
    [shared captures](shared-captures.md#how-it-works),
    [cloud OCR](cloud-ocr.md#who-is-premium), [platforms](platforms.md),
    [app stores](app-stores.md), [tabcam_infra](../tabcam_infra/README.md)).
    Merged after account deletion and localization: Apple users delete
    their account under `/apple` too, and the sign-in buttons and Apple's
    messages are in English, Spanish and Portuguese.
61. **Add instructions to the README on how to install a release on iOS
    or Android.** The README has "Installing a release on a phone". For
    Android: the APK opened on the phone or installed with `adb install
    -r`, what to do about a key conflict, and that Google sign-in waits
    for the upload key's OAuth client. For iOS: the release's app is
    unsigned, so the tag is built and installed with the tester's own
    team, with Developer Mode and trusting the developer, and a free
    team's 7 days ([release](release.md#installing-a-release)).
62. **In the capture's pages, let every file type have a preview: a PDF or
    image as shown, a video or audio with a play / pause button, a link
    with a button to open it in a browser inside the app (mobile) or a new
    tab (web).** Events take two more kinds of page, **audio** (`mp3`,
    `m4a`, `aac`, `wav`, `ogg`, `oga`, `opus`, `flac`) and **pdf**, added
    with Add → Files (now offering those extensions too). On the event
    screen a PDF shows the document itself, scrolling and zoomable
    (`pdfrx`; its PDFium WASM, about 5 MB, loads on the web only when a
    PDF is shown); a recording shows a card with play / pause, a
    scrubbable progress bar and the time (played through `video_player`);
    a video has a play / pause button by its progress bar; a link's Open
    shows it in a browser inside the app on Android and iOS (falling back
    to the browser or the app that handles it), and in a new tab on the
    web. The library card has a PDF icon and a music note for events
    without images, and counts recordings and PDFs; Files (zip) holds
    them too; page MIME types come from one table. An unknown page kind
    from a newer app loads as an image. New texts in English, Spanish and
    Portuguese ([event screen](event-screen.md),
    [scanning](scanning.md#adding-to-an-event),
    [library](library.md), [sharing](sharing.md),
    [cloud sync](cloud-sync.md)).
63. **The app says Premium isn't active: make sure the rbacr integration
    is set up and the premium role is returned for julio@nu01.com.**
    rbacr was fine (`allowed: true` for `tabcam`/`premium`, through the
    service's token). The iPhone's calls never reached it: the identity
    pool refused the app's Google tokens ("Token is not from a supported
    provider"), because an iOS token's `azp` is the iOS client and the
    pool's built-in Google login takes one client ID; sync failed on iOS
    the same way. Both pools now trust Google through an IAM OpenID
    Connect provider listing the web, iOS and local web clients
    (`identity.yaml`: `GoogleAppClientIds`, `GoogleProviderArn`),
    deployed. On the iPhone, `/account` answers premium and sync uploads.
    Existing users got new identity IDs (nothing was stored yet). Android
    clients are to add to the list ([cloud sync](cloud-sync.md#googles-token),
    [app stores](app-stores.md), [tabcam_infra](../tabcam_infra/README.md)).
64. **Make profiles work like in Presence: an authenticated user without a
    profile gets one, in the same style (unguessable, adjectives and an
    animal at the end); identities can be added to the profile; the
    profile has the sum of all roles from all identities.** Chosen with
    the user: the profile owns the data (one Cognito developer identity per
    profile), accounts join with a link code or automatically by the same
    verified address, and the profile API is in the share API. The share
    API makes, finds and links profiles (`/profile` routes; profiles,
    subjects and link-code tables; Presence's word lists), its sharing
    works by profile, and a profile's roles are its addresses' rbacr roles
    together; the identity pool gets the developer provider
    `login.tabcam.profiles`; the cloud OCR service checks Premium by
    profile. The app gets its folder through the profile, moves the user's
    captures when their folder changes, and shows the profile, its roles
    and Linked accounts on the Profile tab
    ([profiles](profiles.md), [cloud sync](cloud-sync.md),
    [shared captures](shared-captures.md), [cloud OCR](cloud-ocr.md),
    [navigation](navigation.md#profile)).
65. **In the capture view, where there are the Scan, Photos, Files and Link
    options, add a Document option for PDFs, first in the Add list; leave
    Scan as is.** Capture's Add list starts with **Document** ("PDF
    files"), which picks PDFs only and makes an event of them, like Files;
    Scan is unchanged. In English, Spanish and Portuguese
    ([navigation](navigation.md#capture)).
66. **When a PDF is added, just like an image, try to parse it into text,
    and present it as a tab.** PDF pages are read by themselves into the
    text tab: their text where they have one (PDFium through `pdfrx`, the
    characters' positions laid out as a text tab, chords and lyrics kept),
    else their pages rendered and read by the device's OCR. Found on the
    way: a read could overwrite pages added while it ran (it saved an old
    copy of the event); it now writes only its text onto the event as it
    is, adding pages does the same, and pages changed during a read are
    read again ([tab recognition](tab-recognition.md#pdfs)).
67. **When the app is reloaded, keep it on the same page it was.** The app
    remembers, on the device, the tab and the event open (Text view or
    pages, and the page), and reopens there after a reload or a restart;
    a capture's link at launch wins
    ([navigation](navigation.md#coming-back-where-the-user-was)).
68. **I still don't see the button for adding PDFs: make sure everything is
    merged and deployed.** The Document option was on the Capture tab
    only (and the web was still the release from before it). The open
    capture's **Add** menu now has **Document** right after Scan pages, the
    menu scrolls (five items overflowed a small phone), and a release
    puts it all on the web ([scanning](scanning.md#adding-to-an-event)).

## 2026-10-12

69. **PDF reading doesn't work: a PDF uploaded wasn't read, and Read again
    does nothing. Fix it, check the logs; PDFs must be scanned just as if
    they were photographed.** The logs showed the PDF was a scan (an image,
    no text), uploaded on the web, signed in with an address that isn't
    Premium: the web has no OCR, and the cloud read photos only, so it was
    "no tab found" every time. The cloud OCR service now reads PDFs (each
    page rendered and read as a photo; the rule takes `.pdf`); Premium
    users' PDFs are read by their text on the device, else in the cloud;
    on the web without Premium, a scanned PDF says what it needs. The
    user's PDF turned out to be a handwritten tab on drawn staff lines,
    which the cloud's engines never read (photographed either): Claude
    (vision) now reads the pages the engines find no tab on, with the
    Claude API key in Secrets Manager (`tabcam/anthropic-api-key`, read
    by name: on as soon as it exists). Read again now makes the cloud read
    every page again, and shows while the text is on its way
    ([tab recognition](tab-recognition.md#pdfs), [cloud OCR](cloud-ocr.md)).
70. **Let users reorder the files they add.** The event screen's app bar
    has **Reorder** (with more than one page, when the user can edit):
    a sheet lists the pages with a thumbnail or icon and what each is,
    dragged by their handles into a new order, saved at each drop and
    synced; photos and PDFs moved are read again in their new order. With
    the images hidden, only the other pages are listed and the images
    stay put. In English, Spanish and Portuguese
    ([event screen](event-screen.md)).
71. **When a user renames a capture, just make it a name, no artist and
    song name; let the user name it whatever.** The rename dialog has one
    **Name** field instead of Song and Artist; what the user types is the
    title, and renaming clears the artist
    ([library](library.md#events)).
72. **Embed a YouTube player when the link added is for a YouTube video;
    if the video can't be seen for any reason, just show the link and
    open it in a new tab.** A link page for a YouTube video gets
    **Play**, which plays it in YouTube's embedded player
    (`youtube_player_iframe`, youtube-nocookie.com) on the web, Android
    and iOS, from the link's start time. Any failure (YouTube's error,
    the page not loading, a 20-second timeout, no web view) goes back to
    the link card, which says the video can't be played here and opens
    it in a new tab ([event screen](event-screen.md),
    [platforms](platforms.md)). The privacy policy names YouTube, which
    is contacted only on Play ([privacy](privacy.md)).
73. **Improve the capture page: keep the title, Rename and Clone; one
    Share, not Share and Share with people; take out the Scan toggle and
    make the first tool the capture's files, then Text, then Add; Rotate
    and Delete are fine but confusing. Home shows every capture; a capture
    shows the list of its files (with the one just scanned) and a preview
    of each; a tap on a file opens only that file.** The event screen is
    now a list of its files, each with a preview (the image itself, or a
    badge for videos, PDFs, recordings and links) and a name ("Page 2",
    "Video 1", a link's title); after Add it scrolls to the new files. A
    tap opens the file alone on a new **file screen**, which has the
    view (Original ↔ Scan, now per image), Rotate and Delete (back to the
    list after a delete). The bottom tools are **Files**, **Text** and
    **Add**; the Original/Scan toggle, Rotate and Delete left the capture
    screen, and so did the pager and its "2 / 5". The app bar has one
    **Share**; **Share with people** moved into its sheet, right after
    Link. A reload reopens the file that was open. In English, Spanish
    and Portuguese ([event screen](event-screen.md),
    [sharing](sharing.md), [shared captures](shared-captures.md),
    [hidden images](hidden-images.md), [page filters](page-filters.md),
    [navigation](navigation.md#coming-back-where-the-user-was)).
74. **Remove the Claude key for now; read it without an LLM first, as well
    as possible.** No key had been stored; Claude's reading is now off
    unless switched on (`VISION_FALLBACK=1`). The cloud OCR service reads
    tabs on drawn staff lines with its engines: staves found, lines erased
    under the numbers, each number read on its own and set on its string,
    in columns; notations read at full size; scanner watermarks dropped.
    Printed tabs on drawn lines read exactly; the user's handwritten page
    reads about two notes in three
    ([cloud OCR](cloud-ocr.md#transcription)).
75. **On the text recognition, make the lines (strings) align as well as
    possible, so a chord shows properly, and all the same length, ending
    together.** On the device, when ML Kit says where each character is
    (its symbols), a text tab's staff is laid out on one grid: every
    character at the column its x implies, from the staff's start in its
    character pitch, so dashes OCR dropped or doubled no longer shift the
    notes after them; every line is padded to the longest, chord names
    placed on the same grid. In the cloud, a staff's lines are measured
    from one start and column width (medians across the staff), and end
    together (trailing dashes trimmed, all padded to the staff's width)
    ([tab recognition](tab-recognition.md#text-tabs),
    [cloud OCR](cloud-ocr.md#transcription)).
76. **Always let users rename added content: captures, files, links, all of
    it.** Every file of a capture (photos, scans, PDFs, recordings, videos,
    links) has a name the user can change: **Rename file** on each row of
    the capture's list (or a long press) and on the file screen's title;
    files added are named after their file name; an empty name goes back
    to the default. Captures renamed as before. Not on captures shared
    read only. In English, Spanish and Portuguese
    ([event screen](event-screen.md)).
77. **When sharing, just copy the link to the capture, no options or extra
    text.** Share copies the capture's link to the clipboard and says "Link
    copied"; the share sheet (Link, PDF, Text, Files) and the exports are
    gone. Share with people, which was in that sheet, has its own button
    in the capture's app bar ([sharing](sharing.md)).
78. **Present the login on the home screen.** Signed out, Home has a Sign
    in card above the captures, with the sign-in buttons; it goes once
    signed in ([library](library.md)).
79. **Make the Fix button also re-format the tab so that the lines
    (strings) are correctly matching.** Fix first lines the tab up, for
    everyone, on the device: each staff's strings named and the bars lined
    up measure by measure, every string ending together, everything else
    untouched; then, with Premium, the online check as before
    ([auto-correct](autocorrect.md#lining-the-tab-up)).
80. **Verify that the Share button immediately copies the share link to the
    clipboard: the URL only, no options or extra text.** It did, but after
    an await (the sign-in check, even signed in) and the start of a sync:
    now, signed in, the copy is the first thing on the tap, the sync after.
    Tests check the clipboard holds exactly `https://tabcam.nu01.com/app/?c=<id>`
    right after the tap, with no sheet, from the capture and from a Home
    card ([sharing](sharing.md)).
81. **Make the home screen a simple welcome / login only, and offer the
    features only to logged-in users.** Signed out (in a build with
    sign-in), the app is a welcome: TabCam, what it does, the sign-in
    buttons, Privacy policy. Home, Capture and Profile come once signed in;
    signing out goes back to the welcome. The Home sign-in card is gone;
    the sign-in text no longer says capturing works signed out
    ([navigation](navigation.md#signed-out-the-welcome), [library](library.md),
    [cloud sync](cloud-sync.md#signed-out)).

## 2026-10-13

82. **Keep #75 (the welcome), but let anonymous users open a shared
    capture in read only mode.** A capture's link now carries a key
    (`…/app/?c=<id>&k=<key>`), made the first time its owner copies it and
    recorded by the share API; anyone holding the link opens the capture,
    read only, signed out (instead of the welcome, with **Sign in**) or
    signed in without it being shared with them. The share API swaps the
    key for read-only credentials to that capture's folder, without a
    token ([sharing](sharing.md#opening-a-link),
    [shared captures](shared-captures.md#how-it-works),
    [navigation](navigation.md#signed-out-the-welcome)).
84. **Let users rename a file, just beside the delete button.** The file
    screen's Rename moved from a pencil in its app bar to a **Rename** tool
    along the bottom, just before Delete (off, like Delete, on a capture
    shared read only); tapping the file's name still renames it, and the
    list keeps its pencil and long press
    ([event screen](event-screen.md#file-screen)).
85. **Generate a preview of the capture to show on the list instead of a
    blank.** A Home card without an image thumbnail showed only an icon.
    Now it shows a preview: a PDF's first page, rendered (and kept in
    memory); else the text tab's first lines in miniature, monospaced;
    else a video's play badge; else a link's title and host; the icon only
    when there's nothing else (a recording alone). A small badge in the
    corner says what else the capture holds. Hidden images are never shown
    ([library](library.md), [hidden images](hidden-images.md)).
86. **Make added links / YouTube open in a new tab on web and on the
    browser on mobile.** Links open outside the app: a new tab on the
    web; the browser on Android and iOS (or the app the system hands
    them to, such as YouTube), no longer a browser inside the app. A tap
    on a link in a capture's list opens it straight away; its chevron
    (**Details**) shows it on the file screen, whose **Open** does the
    same. YouTube's embedded player is gone (and with it
    `youtube_player_iframe` and the web views): a YouTube link shows a
    video icon and opens like any link. The privacy policy no longer says
    YouTube is loaded in the app ([event screen](event-screen.md),
    [platforms](platforms.md), [privacy](privacy.md)).
87. **If you can, make the reorder in the same capture list view, not a
    separate one.** The capture's files list reorders in place: editable,
    with more than one file, each row has a drag handle (in place of the
    arrow) that moves it in the list, saved at each drop as before; tap,
    the rename pencil and long press still work. The Reorder button and
    its sheet are gone (and their "Drag to reorder", "Photo" and "PDF"
    strings). With the images hidden, only the other files move and the
    images keep their places ([event screen](event-screen.md#reordering)).
88. **I renamed a file in a capture (from "PDF 1") but its link still
    shows "PDF 1": make renames and changes effective in captures as soon
    as they're made, on devices and shares.** A file's name was dropped
    whenever an event was read back (only links kept it): the cloud had
    the new name, but other devices, people it's shared with, link
    viewers and the same device after a restart showed the default.
    Names are now kept for every kind of file. Sync looks for changes
    every 10 seconds while the app is in front (every minute behind) and
    at once when it comes back to the front; a capture opened by its link
    reads it again every 10 seconds and on coming back to the front
    ([cloud sync](cloud-sync.md#when-and-how),
    [sharing](sharing.md#opening-a-link)).
89. **Do the best possible locally to make a thumbnail of each added file or
    link; if one can't be made, use a generic one.** The capture's file
    list now shows a PDF's first page and a video's first frame, drawn on
    the device; images already showed themselves. Recordings, and links
    (whose picture would have to come from the internet, YouTube's
    included), keep their generic badges, as does any file that can't be
    drawn ([event screen](event-screen.md)).
90. **Tabs are misaligned: make sure the lines finish together, add or
    remove dashes appropriately, fixed-width font and a little bigger.**
    The stored tabs were aligned (each staff's strings the same length,
    since reading aligns them on one grid); the font wasn't fixed-width
    on the web, which has no system monospace font. Tabs now show in
    Roboto Mono, shipped with the app, a little bigger (15 px in the Text
    view, from 13; 17 px in the review, from 15)
    ([tab recognition](tab-recognition.md)).
91. **Add search to the home screen.** Home has a search field above the
    cards that keeps the captures matching every word typed, in their
    title, artist, text tab, file names, links or who shared them, case
    and accents aside; with no match it says so, with Clear search. In
    English, Spanish and Portuguese ([library](library.md)).
92. **Let users just drag files to the capture view to add them.** Files
    dragged onto the Capture tab make a new capture, and dragged onto a
    capture's screen are added to it, as the Files button would, with
    "Drop files to add" shown while they're over it. On the web, desktops
    and Android (`desktop_drop` 0.8.4), not iOS
    ([navigation](navigation.md#capture), [event screen](event-screen.md)).
93. **When a link is shared, let it have the title and description of the
    capture instead of "TabCam" and the app's description.** Chat apps'
    crawlers asking for a capture's link are sent to its preview page,
    from the share API: the capture's title (and artist) and what it
    holds, as Open Graph tags, read with the link's own read-only
    credentials; a wrong key previews as TabCam. People still get the
    app ([sharing](sharing.md#link-previews)).
94. **In the capture's file list, add a mini player to video and audio
    files so they can be played right from the list; make the rows
    taller.** Videos and recordings have a play / pause button in their
    row and play there, one at a time (a video in its thumbnail), with a
    scrubbable progress bar and the time under the name. Rows are taller:
    80 px previews (from 64), 10 px padding (from 4)
    ([event screen](event-screen.md)).
95. **Protect user privacy per profile: make sure all data is encrypted,
    with keys generated when the profile is created; asymmetric keys; shares
    must still work, even anonymous ones.** Encrypting with the private
    key (for others to decrypt with the public one) would hide nothing, so
    it's the other way round: each capture's own AES key, wrapped with the
    profile's public key. The keys are kept by the API in DynamoDB, the
    private ones wrapped by a single KMS key (about $1 a month, against $1
    a profile a month for a KMS key each). Stage 1, the keys: the KMS key
    and the keys table (deployed with the share API), every profile's key
    pair, the public key in `GET /profile`, content keys unwrapped for the
    owner, people it's shared with and link holders, and link previews of
    sealed captures ([encryption at rest](encryption.md)).

## 2026-10-14

1. **Tag every AWS resource with `project` and `tenancy`, so Cost Explorer
   can split cost by product and stage.** Every stack is deployed with the
   stack tags `project=tabcam` and `tenancy` (`GA` for `tabcam-web`, `RC`
   for `tabcam-rc-web`, `dev` for `tabcam-identity-local`, `shared` for
   the rest), which CloudFormation copies to the resources; the deploy
   roles may now also remove certificate tags
   ([deploy](deploy.md), [tabcam_infra/README.md](../tabcam_infra/README.md)).
2. **Cut TabCam's AWS cost: drop the Route 53 health check, move the rbacr
   token to SSM Parameter Store, and run the cloud OCR on arm64 if it
   can.** The sites' Route 53 health check, its `HealthCheckStatus` alarm,
   the SNS health topic and its email subscriptions, the
   `HealthNotificationEmails` parameter, the `IsRc` condition, the
   `HealthCheckId` and `HealthTopicArn` outputs and the `LanguageExtensions`
   transform are gone from `site.yaml`, with `TABCAM_HEALTH_EMAILS` in
   `scripts/deploy.sh`, the deploy workflows and `.env.example`; the
   `nu01-monitor` stack (nu01 repository) polls both sites'
   `/app/version.json` every 5 minutes instead. The deploy roles keep the
   permissions to delete the old resources until the next GA deploy. The
   rbacr token moved from the Secrets Manager secret `tabcam/rbacr-token`
   to the SSM SecureString `/tabcam/rbacr-token` (standard tier, `aws/ssm`
   key: free): the share API and `tabcam-ocr-api` read it with
   `ssm:GetParameter` (decrypted, once per container; env
   `RBACR_TOKEN_PARAMETER`, stack parameter `RbacrTokenParameterName`),
   and the deploy scripts check it exists without reading its value. The
   OCR functions stay x86_64: PaddlePaddle 3.3.1 has no Linux ARM wheel on
   PyPI, and the one on Paddle's own index aborts loading the PaddleOCR
   models in an arm64 build
   ([deploy](deploy.md), [cloud OCR](cloud-ocr.md), [profiles](profiles.md),
   [tabcam_infra/README.md](../tabcam_infra/README.md)).

## 2026-10-16

1. **Add a "cam" feature: from the capture view, open the camera with the
   tab's OCR text along the bottom, one line of the neck (a "neckline")
   at a time, with Rec and Play, so guitarists can record themselves
   playing along. Any key moves to the next neckline; Backspace, back
   and up to the one before.** The event screen has a fourth tool,
   **Cam**, opening the camera view
   ([`PlayAlongScreen`](../tabcam_app/lib/capture/play_along_screen.dart)):
   the front camera first, the text tab cut into necklines (each staff
   with the chords and labels right above it,
   [`necklines`](../tabcam_app/lib/recognition/necklines.dart)) shown
   one at a time, shrunk to the screen's width. Any key goes to the next
   neckline; Backspace, ←, ↑ and Page Up to the one before (modifiers and
   Escape alone do nothing); a tap and the arrows beside it too. **Rec**
   records video and sound and adds the take to the capture as a video
   named "Take N"; **Play** plays the last take back with the necklines
   turning where they did while recording. Off on captures shared read
   only or opened by link. iOS got `NSMicrophoneUsageDescription`; the
   strings are in English, Spanish and Portuguese
   ([Cam](cam.md), [event screen](event-screen.md),
   [platforms](platforms.md)).
2. **Rename to "tabcam" everywhere: TabScan is gone. Files, dirs,
   domains, repo, everything.** The app is TabCam: the code and docs
   (directories `tabcam_*`, the `tabcam_app` package, `TABCAM_` settings,
   `com.nu01.tabcam` on Android and iOS), the repository
   (`prodbytes/tabcam`), the domains (`tabcam.nu01.com`, its own zone),
   a new Google Cloud project (`tabcam-nu01`) with its own sign-in
   clients, and every AWS stack made again under `tabcam-` names: a new
   bucket, identity pool (provider `login.tabcam.profiles`), share API
   (and KMS key), OCR service and deploy roles. Each profile's folder
   moved to its identity in the new pool, with the tables
   ([migrate-to-tabcam.py](../scripts/migrate-to-tabcam.py)); rbacr has a
   `tabcam` system mirroring `tabscan`. The old domains redirect
   ([deploy](deploy.md#the-old-domains)). Apps installed as TabScan don't
   update to TabCam: it's installed anew (what synced comes back at
   sign-in).
3. **Let the user turn the tab with head gestures: nod up or right for the
   next neckline, down or left for the one before; make it a strong
   gesture so it doesn't trigger by accident.** Cam's frames go to ML
   Kit's face detector (`google_mlkit_face_detection`, on the device;
   Android and iOS). A `NodDetector` counts a gesture only when the head
   swings at least 20° up or down, or 25° sideways, from where it rests,
   and returns to rest within a second (held away longer, like looking at
   the fretboard, it's no gesture), with 0.8 s between gestures. A face
   icon in Cam's app bar switches them on (the default) and off, green
   while a face is seen. Not on the web. The privacy policy now says
   faces are detected on the device, only the head's angle used, nothing
   saved or sent
   ([Cam](cam.md#head-gestures), [platforms](platforms.md),
   [privacy](privacy.md)).
4. **Make the "Text" icon in the capture's bottom bar show the reading
   status: normal when the text is ready, disabled when no text was found
   or it was deleted, a spinner while processing.** The Text tool (an
   `EventTool` with `working` and `dimmed`) shows a spinner while
   `AutoReader` reads the capture (on the device or in the cloud), the
   usual icon with a text tab, and is greyed out without one. It stays
   tappable when greyed, so the Text view can still say why and offer
   Read again or Sign in ([event screen](event-screen.md)).
5. **Show the recorded videos on the capture page by themselves.** Back
   from Cam with new takes, the capture shows its file list (even if it
   was on the Text view), scrolled to the end, where the takes are
   ([Cam](cam.md), [event screen](event-screen.md)).
6. **Make Cam's head gestures work in the web build (the user tried it in
   the browser and nothing happened).** The web now has a
   `WebHeadTracker` (`web_head_tracker.dart`, conditionally imported):
   MediaPipe Tasks Vision's Face Landmarker (`@mediapipe/tasks-vision`
   0.10.21 from jsDelivr, the `face_landmarker.task` model from Google's
   storage), loaded only when Cam opens with gestures on, reads the
   camera preview's `<video>` about 10 times a second; the head's pitch
   and yaw come from its facial transformation matrix (`headAngles`,
   tested with made-up matrices) and feed the same `NodDetector`, so the
   gesture stays as strong. If MediaPipe can't load, it's logged and Cam
   works on without gestures. Recording on the web no longer asks the
   camera for frames it can't stream, and the face icon now also stops
   the tracker's own watching. The privacy policy (dated October 16,
   2026) says the web detects faces in the browser with MediaPipe, its
   code and model downloaded from jsDelivr and Google
   ([Cam](cam.md#head-gestures), [platforms](platforms.md),
   [privacy](privacy.md)).
7. **Add a delete button in the file list to delete a file.** Each row
   of the capture's file list has **Delete file** (a bin, after the rename
   pencil): it asks to confirm, then deletes the file; the last file
   stays, as on the file screen. Not on captures shared read only
   ([event screen](event-screen.md)).
8. **Put the tab overlay into the recorded video, on every device, with no
   server-side spend; Flutter can run platform-specific code for each
   platform.** Cam's takes now have the tab in them: each neckline as a
   band along the bottom of the video while it showed. The bands are
   drawn by the app (`renderBand`); the web records the camera and the
   band onto a canvas as it goes (`MediaRecorder`); Android (Media3
   Transformer) and iOS (AVFoundation) burn them in after recording,
   through the method channel `tabcam/take_overlay`. All on the device;
   a failure keeps the take as recorded ([Cam](cam.md#the-tab-in-the-take),
   [platforms](platforms.md)). Also: the iOS `Podfile.lock` was brought up
   to date with the face detection pod head gestures added.
9. **"The spinner icon is showing for a tab that was already read. Only
   read tabs that were not yet read or that were forced to re-read by
   clicking the icon when it is already ready."** Then: **"icon seems to
   be spinning forever, make it sure it fails after 2x the lambda
   timeout"**, **"make it 3x"**. The cause: with Premium, `AutoReader`
   set `inCloud` and nothing ever cleared it, as the cloud's text comes
   with sync, which it didn't watch, so the Text tool spun on a read tab.
   Now the reader watches every library change (sync's too) and drops the
   state once the event has a text tab or is gone, and `CloudOcr`
   tells it when an event's results are collected (`collected`). Pages
   reordered, rotated, added or deleted no longer re-read an event that
   has a text tab; events without one are read as before. Tapping the
   Text tool on the Text view with a tab asks "Read the tab again?"
   (Cancel / Read again; en, es, pt) and reads it again with the
   spinner. Read again in the cloud now waits for every page's new
   result (by ETag) and replaces an auto text, on-device ones too (it
   used to skip events whose pages it had filled). A read still waiting
   after `cloudReadTimeout`, 3 x the OCR Lambda's 15-minute timeout
   (45 minutes), fails, with Read again; a text that comes later still
   fills in ([tab recognition](tab-recognition.md#reading-by-itself),
   [event screen](event-screen.md), [cloud OCR](cloud-ocr.md)).
10. **The tab overlay isn't in the recorded video: make sure it is.** The
   web recorder was checked end to end (the real Cam screen in Chromium,
   Firefox and WebKit with a fake webcam, the saved take's frames read
   back): the band is there. Where it can't be added, Cam no longer
   stays silent: a message says the take was recorded or saved without
   the tab, and why; a band image that fails is drawn as plain text
   instead. The band is smaller (a six-string staff takes about a third
   of a landscape take) ([Cam](cam.md#the-tab-in-the-take)).
11. **When the app loads, data takes a long while to come: make it
   quicker, perhaps by getting a list first, showing it with a loading
   icon, then fetching.** A pass downloaded each new capture's files one
   after another before showing it, one capture at a time. Now it fetches
   the changed `scan.json` files 8 at a time and shows the captures at
   once; their files download after, 4 at a time (pictures and PDFs
   first, newest captures first), each preview showing a spinner until
   its file is here, and whatever needs a file waiting for it. A file that
   fails to come is asked for again at the next pass
   ([cloud sync](cloud-sync.md#listed-first-files-after),
   [platforms](platforms.md)).
12. **Home shows no tabs though there are some: show a loading icon while
   a signed-in user's captures load, or just the welcome without features
   signed out.** Signed in with nothing on the device, Home now shows
   "Loading your captures…" with a spinner until the first sync pass since
   signing in ends (`CloudSync.firstPassDone`), then the captures (or "No
   tabs yet" if there are truly none); a failed first pass says so, with
   Try again. Signed out was already only the welcome and sign-in
   ([library](library.md)).
13. **Add a button to download each file, and one to download all, on
   top.** Each file row has **Download** (its file under its name in the
   list; scanned `img` pages as `.jpg`), and the app bar **Download
   all**: `<title>.zip` with every file, the text tab and the links
   (`lib/export/download.dart`). The browser downloads; Android and iOS
   show the system's "save as" (`file_picker`). On a phone narrower than
   600 px, Rename, Download and Delete move into a ⋮ menu on each row
   ([event screen](event-screen.md)).
14. **Optimize the OCR Lambda: increase its memory and scan until it stops
   improving, to find the sweet spot of cost and performance.** Measured
   `tabcam-ocr` on a made-up riff page at 2048, 2560 and 3008 MB (the
   account's cap): 144 s, 106 s and 97 s a page warm, $4.79, $4.40 and
   $4.77 per 1000 pages. It now has **2560 MB** (was 3008 MB): the
   cheapest, 8% slower than the cap. Set live with the CLI and in
   `tabcam_infra/ocr.yaml`, so the next deploy keeps it; the spec's
   timeout (15 min) and per-page time were corrected too
   ([cloud OCR](cloud-ocr.md#memory)).
15. **In the text edit screen make the buttons be Copy, Fix, Rescan and
   "Verified" on the first line; on the second line, add borders to make
   clear those are buttons, and make the checkbox a toggle button.** The
   Text view's top line is now **Copy**, **Fix**, **Rescan** (new: Read
   again from the Text view, as the Text tool tapped again) and
   **Verified** (was Correct; the same `tabTextCorrect` mark), compact and
   on one line, scaled down rather than wrapped on a narrow phone. The
   editing tools under it are outlined: − and + as outlined icon buttons,
   and Overtype, which was a checkbox, a toggle button, filled while on
   ([tab recognition](tab-recognition.md#text-view)).
16. **Add ++ and −− buttons to move the note up / down one line (string),
   cycling round past the first or last line.** The Text view's editing
   tools have **++** (up a string) and **−−** (down), after − and +: the
   note under the cursor moves to the next string with room at its column,
   cycling within its staff, leaving dashes behind (`moveNote` in
   `lib/screens/tab_editing.dart`;
   [tab recognition](tab-recognition.md#text-view)).
17. **The Rescan button doesn't seem to work: when pressed, re-scan all the
   original PDFs and images in the capture, delete the current content and
   replace it with the new content.** Rescan ran Read again, which keeps
   a text the user edited (Fix counts) or marked verified, so it seldom
   changed anything. It now asks "Rescan the pages?", empties the text
   tab and clears Verified, then reads every photo and PDF again (on the
   device, or every page in the cloud with Premium), and the new reading
   fills it; meanwhile the Text view shows how the read stands
   ([tab recognition](tab-recognition.md#text-view)).
18. **"The text recognition is still not accurate. Research and test
   pre-processing techniques to make it as accurate as possible. Test with
   the two songs already uploaded."** Then: **"try this one too, black
   magic woman intro by santana"**. The cloud OCR was measured on the
   bench's three pages (a photographed printed tab with red ink, a
   scanned handwritten page, a handwritten intro in fine pen), scoring
   each note by string, order and column, and changed where a technique
   paid: what's still red after the red channel becomes paper; a page
   tilted half a degree or more is levelled; rows of flat marks that
   aren't evenly spaced aren't dash lines, and fewer than four lines
   aren't a staff (a broken drawn line had sent a handwritten page down
   the text-tab path); each note's column comes from its ink on the strip,
   not from the dashes the engines read; on drawn staves, broken lines are
   bridged, the band reaches higher above the staff, cut digits are joined,
   flat strokes and string numbers are left out, PaddleOCR reads the
   crops first, a fine pen's crops are made bolder, and `$`, `C` and
   "5(6)5" are read. Notes read: 77.5% → 90%, 0% → 82.9% and
   42.9% → 88.1%. Strip contrast (CLAHE), sharpening, Sauvola
   binarization, upscaling, dash erasure, label cropping and other page
   sizes were tried and scored worse ([cloud OCR](cloud-ocr.md#verified)).
19. **"Could we highlight in red the notes that were identified with low
   confidence and likely wrong?"** The cloud OCR now says which notes it
   was unsure of (`doubts` in each page's result): on tab lines, a note
   neither other engine read the same; on drawn staves, a number
   PaddleOCR scored under 0.8, or only RapidOCR read. Measured on the
   bench: 21 of 158 notes doubtful, 9 of them wrong, catching 9 of the 16
   wrong notes (most of the rest only a vibrato's length). The app keeps
   them with the text tab (`tabTextDoubts`, synced) and the Text view shows
   them in red, with a line saying what red means, until the user changes
   the note or marks the text Verified. On-device reads have none
   ([cloud OCR](cloud-ocr.md#doubtful-notes),
   [tab recognition](tab-recognition.md#text-view)).
20. **In the camera view add a sidebar to play one of the audio, video or
   link files in the capture while recording; the space bar pauses and
   plays the file or link, in a separate frame above, so the user can
   play while recording.** Cam has **Play along** in the app bar: a
   sidebar of the capture's recordings, videos and links; the one tapped
   plays in a frame above the camera while the user plays and records,
   and the space bar pauses and plays it (instead of turning the tab).
   A YouTube link plays in YouTube's embedded player, any other page
   shows in the frame (on Android and iOS in a web view, the new
   `webview_flutter` dependency); a link straight to a sound or video
   file plays in the app. The privacy policy now says a link chosen in
   Cam shows inside TabCam ([cam](cam.md#playing-along-with-a-file),
   [privacy](privacy.md)).
21. **Make the head icon in the camera view use the primary theme colour,
   not green.** Cam's head gestures icon is now in the theme's primary
   colour (was green) while it sees a face ([cam](cam.md#head-gestures)).
22. **Get TabCam ready for App Store submission: turn on Sign in with
   Apple for store builds, and have Delete account revoke the user's
   Apple tokens (guideline 5.1.1(v)).** Deployed `tabcam-identity`
   (the pool now takes `appleid.apple.com` for `com.nu01.tabcam`),
   `tabcam-ocr` and `tabcam-share-api` with Apple, and set
   `TABCAM_APPLE_SIGN_IN=1` in the maintainer's `.env`. Deleting an
   account signed in with Apple now shows Apple's sheet once more, at the
   share API's step, and sends its fresh authorization code with
   `DELETE /apple/account`; the share API trades it for the user's tokens
   with a client secret signed by TabCam's Sign in with Apple key (the new
   SSM SecureString `/tabcam/apple-sign-in-key`, `{teamId, keyId,
   privateKey}`, which only its function may read), checks they're the
   caller's, and revokes them at `appleid.apple.com/auth/revoke` before
   deleting anything. Until the key's parameter exists, accounts are
   deleted without revoking ([cloud sync](cloud-sync.md#revoking-apples-tokens),
   [shared captures](shared-captures.md#how-it-works),
   [app stores](app-stores.md#status)).
23. **Produce an App Store distribution build and upload it to App Store
   Connect.** `make ipa` archives and exports the signed App Store build
   (automatic signing for the paid team; Xcode made the Apple Distribution
   certificate and the App Store profile, with Sign in with Apple), and
   `scripts/ios-upload.sh` uploads the archive with `xcodebuild
   -exportArchive` (destination `upload`, as Xcode's signed-in account or
   an App Store Connect API key). The first upload waits for the app's
   App Store Connect record ([app stores](app-stores.md#ios-distribution),
   [release](release.md#make)).
24. **Produce all the store graphics needed to publish: Play's icon,
   feature graphic and phone screenshots; the App Store's 6.9" iPhone
   screenshots, and the 13" iPad's if the app runs on iPads. The real app's
   UI with made-up riffs only.** The app runs on iPads
   (`TARGETED_DEVICE_FAMILY` 1,2), so both sets are there. A widget test
   outside `flutter test`'s folder
   ([store_screenshots_test.dart](../tabcam_app/screenshots/store_screenshots_test.dart),
   run by `bash scripts/store-screenshots.sh`) pumps the real app, signed in
   with a fake account (`ana@example.com`, shared with
   `sam@example.com` and `lee@example.com`), over ten made-up captures
   (printed pages of made-up riffs, drawn by the test), with real fonts
   (Roboto; San Francisco for iOS) and a drawn status bar, and writes six
   screens per device at the stores' pixel sizes, RGB without alpha: the
   Text view, a page with the Tab filter, Home, Capture, Cam (a drawn
   guitar neck as the camera's picture) and Share with people; plus Play's
   512 px icon (RGBA) and a 1024 x 500 feature graphic.
   `scripts/store-metadata-check.sh` now also checks each image's size and
   alpha ([app stores](app-stores.md#store-graphics)).
25. **Make the store copy accurate to the app (App Store guideline 2.3),
    set up fastlane, and upload the App Store listing and the TestFlight
    build.**
    - The copy ([tabcam_store/](../tabcam_store)): signing in first
      (Apple or Google on iOS, Google on Play; no scanning signed out),
      Verified (not "Mark correct"), Fix lining the tab up, the tab
      editing tools, Cam (the tab under the camera, takes, playing
      along), search, the zip download, Share copying a read-only link
      (no PDF, text or zip sharing; the link does give access), Share
      with people; dropped: hiding photos (no control any more),
      swiping pages, a link opening only for the people shared with.
      Premium only as cloud transcription, never offered for sale. The
      review notes: the welcome's Sign in with Apple and Google, any
      account working, no sample page attached, Cam among the steps.
      [data-safety.md](../tabcam_store/data-safety.md): data required
      (the app needs signing in), Sign in with Apple's data, audio
      (recordings, Cam's takes), the read-only link, Cam's play-along web
      view (no unrestricted web access, with the caveat), Apple's newer
      age rating questions.
    - The App Store metadata moved to `tabcam_store/ios/metadata/` (deliver
      takes every folder of its metadata path for a language);
      `scripts/store-metadata-check.sh` and `.gitignore` follow.
    - fastlane ([tabcam_store/fastlane/](../tabcam_store/fastlane/Fastfile),
      `scripts/store-upload-ios.sh`) with the App Store Connect API key
      from the environment: `metadata` (deliver: metadata, screenshots,
      categories, copyright, age rating, `ios/age-rating.json`; no
      binary, no submission) and `testflight` (export compliance, the
      internal group Internal, the account holder).
    - Run against App Store Connect: version 0.1.202610161805 has the
      listing, the 6 iPhone 6.9" and 6 iPad 13" screenshots, Music and
      Productivity, the copyright and the age rating; build 1792173901 is
      in Internal, with the account holder, testing internally. Still to
      do before submitting: App Privacy labels, price and availability,
      review contact details ([app stores](app-stores.md#status)).
26. **Bring the privacy policy up to date with the app, add a contact
    email, and make the iOS privacy manifest and the store answers match
    the App Store Connect labels.**
    - The policy ([privacy](privacy.md),
      `tabcam_index/site/privacy/index.html`): signing in is required
      (Google, or Sign in with Apple on iOS; the welcome only, signed
      out), Apple's data and session, the profile, Cam's takes with
      their sound and the microphone, ML Kit's diagnostics (a device or
      installation ID, performance and diagnostic data, not linked) in
      place of "no analytics", Premium's Fix sending the song and the
      tab's text to Anthropic's Claude, Apple and Anthropic among the
      processors, KMS; Share copying a link that anyone holding it can
      open, read only, and that can't be turned off yet (replacing "a
      link gives no access by itself" and PDF or text sharing); Delete
      account's whole scope, Apple token revocation included, and that it
      doesn't cancel Premium. Contact: privacy@nu01.com, replacing the
      placeholder.
    - `PrivacyInfo.xcprivacy`: Audio Data, linked, not tracking, App
      Functionality; its comment names ML Kit's own manifests for the
      not-linked analytics data.
    - [data-safety.md](../tabcam_store/data-safety.md): Apple's labels as
      entered (Name, Email, Photos or Videos, Audio Data, Other User
      Content, User ID linked for App Functionality; Device ID,
      Performance Data, Other Diagnostic Data not linked, for Analytics),
      Play's Device or other IDs row for ML Kit, and a note that ML
      Kit's manifests also list Product Interaction, Other User Content
      and Other Data Types, to check against the app's privacy report.
27. **Disable Fix for now and take it out of the UI** (after an estimate
    of the cost per user put Fix's Claude runs at most of a Premium
    user's cost).
    - The Text view no longer shows **Fix**: it's behind a build flag,
      `TABCAM_FIX` (off; `true` shows it), passed through
      `scripts/dart-defines.sh` and listed in `.env.example`. Lining the
      tab up goes with it. The code, the `/autocorrect` route and the
      tests stay; the tests turn the button on.
    - Specs ([auto-correct](autocorrect.md#hidden-for-now),
      [tab recognition](tab-recognition.md), [app stores](app-stores.md))
      and the store descriptions no longer offer Fix.
28. **Set Premium's price to $10 a month or $100 a year.** The web's
    upgrade offer on the Premium card now gives the price ("$10 a month
    or $100 a year: subscribe with …", US$ in Spanish and Portuguese);
    the store apps still show no purchase information. The charge itself
    is Substack's paid-subscription setting, set there
    ([cloud OCR](cloud-ocr.md#who-is-premium)).
29. **Set cache headers on user data, fetch and cache it through
    CloudFront, and cache it on the device by the same headers** (signed
    URLs chosen over keeping S3 only, or waiting for encryption).
    - Every object says how to cache it: pages a year (`immutable`),
      `event.json` and OCR results `no-cache` (the app's uploads, and the
      OCR service's results).
    - The sites' distributions serve the user-data bucket at `/us-east-1:*`
      to signed URLs only (the share API's new key group, `tabcam-user-data`,
      its key in SSM via `scripts/make-cdn-key.sh`), cached as the objects
      say; the bucket policy names the two distributions alone. The share
      API signs a grant per folder with each set of credentials (profile,
      shared capture, link), one policy per site, and invalidates a
      deleted account's folder.
    - The app reads granted keys through CloudFront and a device cache
      (`HttpCache`: files on phones, IndexedDB on the web, 512 MB),
      falling back to S3; the cache empties on sign-out.
    - The privacy policy names CloudFront, where it caches and for how
      long, the device cache, and that deleting an account drops
      CloudFront's copies. See [caching users' files](cdn.md).
30. **In Cam, open the play-along sidebar by default, with the first file
    that isn't a tab, paused; hide it when there's none; give the player
    Stop and Play.** Cam now opens with the sidebar showing and the
    capture's first recording, video or link loaded in the frame,
    paused (a YouTube video's embed doesn't autoplay; a page that plays
    by itself is paused once loaded). With none, no sidebar and no ♫.
    The frame has **Stop** (pause, back to the start) beside Pause /
    Play. See [Cam](cam.md#playing-along-with-a-file).
31. **Rescan: wait until the reading is done to remove the existing text,
    and only on success; on failure, only a message; keep spinning
    meanwhile.** Rescan no longer empties the text tab first. It reads
    with `readSoon(id, replace: true)` (the cloud's collection and the
    device's write replace the text, edited or verified, only when a
    tab is found), the Text view spins with "Rescanning the pages…" and
    the text, Fix, Rescan and Verified waiting, and a read that finds no
    tab, fails or can't run leaves the text and Verified as they were,
    with a message ending "The text was kept.". The confirmation's text
    says so (en, es, pt). See [tab recognition](tab-recognition.md) and
    [cloud OCR](cloud-ocr.md).
32. **Add to CLAUDE.md design guidelines: always use the client device and
    save as much as possible of the server side's resources; if a feature
    needs the server, add it there but make it available only to Premium
    users.** CLAUDE.md has a Design guidelines section saying so.
33. **When a user adds a link, check whether it's from a known tab site
    (a list of the most popular ones); if so, import the page as if it
    were a PDF print of it, then scan it for tabs.**
    - A list of 14 tab sites (Ultimate Guitar, Songsterr, 911Tabs,
      GuitarTabs.cc, AZ Chords, E-Chords, Guitaretab, Chordie,
      Tabs4Acoustic, Big Bass Tabs, Classtab, Cifra Club, Cifras,
      LaCuerda). A link to one of them, from Capture or an event's Add,
      also adds a PDF print of the page (the title, the tab's text in
      Courier, the address and date at the foot), which the PDF reader
      reads for tab on the device. The link stays.
    - The device fetches the page (Android, iOS); on the web, where CORS
      forbids it, the cloud OCR service's new `POST /page` does, for
      Premium only, from the listed sites only (redirects included).
    - The tab is Ultimate Guitar's page data, other sites' `<pre>`
      blocks, or a plain-text page.
    - Reading tells apart staves one right under another (by a blank
      line's gap, or the first string's name coming back), which merged
      into one before.
    See [tab site links](tab-site-links.md).
34. **When a capture is shared: its owner sees all files; signed out, the
    person opening the link sees only the owner's; signed in, they add
    their own files and recordings and see only theirs and the owner's,
    not other sharees'; the owner sees everyone's and can publish them.
    (A teacher publishes a tab and resources; students upload videos and
    links without seeing each other's; the teacher publishes the ones they
    like.)** Added [contributions](contributions.md):
    - Someone signed in who opens a capture's link joins it (`POST
      /links/{captureId}/join`), with a read grant of their own, so it's
      in their Shared with me; the owner's people sheet says "Joined by
      the link". Up to 500 may join, apart from the 50 email grants.
    - The **read** role is now "Can view and add": readers (by email or
      by the link) see the owner's files and add their own (Add, dropped
      files, Cam's takes) to a contribution in its own folder,
      `<owner>/contrib/<capture>/<their identity>/`, which their
      credentials alone reach besides the capture's (the
      `tabcam-share-access` role now allows `contrib/` too). Editors are
      as before and don't see contributions.
    - The owner's devices list `contrib/` each pass and show each
      reader's files under "From <email>" (the grants now record each
      reader's identity); **Publish** copies one into the capture (a new
      page whose `from` names theirs), for everyone (its link too), and
      tapping again takes it back.
    - Deleting an account deletes what it contributed to others'
      captures (the share API may now delete under `*/contrib/*`).
    - Event screen, file screen, Cam and Home changed to match; strings in
      English, Spanish and Portuguese. [Shared captures](shared-captures.md),
      [sharing](sharing.md), [event screen](event-screen.md),
      [Cam](cam.md), [cloud sync](cloud-sync.md) and the
      [library](library.md) updated.
35. **In the Text view, when the user taps a red (suspicious) note, or
    right to its left or right, remove the red marker.** A tap that puts
    the cursor in a red note or one character beside it, on its line,
    drops that doubt from the event (`doubtAt`), saved and synced; the
    hint under the tools now says to tap a note once it's checked (en,
    es, pt). Not on a capture shared to read. See
    [tab recognition](tab-recognition.md).

## 2026-10-17

1. **In the Cam view, open the player sidebar by default (hidden when
   there's nothing to play), play the video or song in a separate frame,
   always visible, with play / pause, open the first file by default, and
   put that frame in the sidebar, compact, above the list (inside the
   sidebar, not the screen's width).** The sidebar already opened with
   the first file loaded; its frame moves from above the camera into the
   sidebar's top, as wide as the sidebar, pinned above the scrolling
   list, with smaller type and compact Play / Pause and Stop. Close is
   gone (the frame is always there; its string was dropped in en, es,
   pt). ♫ hides the whole sidebar, which pauses what plays; while it's
   hidden, space turns the tab. See [Cam](cam.md).
2. **Merge and check all changes, verify the app is ready for the App
   Store and help release it there.** Merged the Cam sidebar PR (#130;
   the zone merge, #90, stays a draft until its DNS wait is over), with
   `flutter analyze` and `flutter test` passing; released
   `0.2.202610171036` (RC and GA, live on both sites); built the App Store
   build from that commit (build 1792233362) and uploaded it. The App
   Store status is brought up to date: the Sign in with Apple key and the
   privacy contact are done; what's left is the maintainer's (App Privacy
   labels, price and availability, App Review's contact, trying Sign in
   with Apple on a phone) and the submission. See
   [app stores](app-stores.md).
3. **Reduce the font and icons on the capture list on mobile, just a
   little.** On screens narrower than 600 dp, the Home cards' title and
   details line are a point smaller, the ⋮ is 20 dp (24 elsewhere), and
   the preview's icon 40 dp (48) with a 14 dp badge (16). See
   [library](library.md).
4. **Release on the Android store too.** The Play Console account
   exists but can't publish yet: Google is verifying the maintainer's
   identity, and the contact phone is verified after. Added
   `scripts/store-upload-android.sh` and the Fastfile's Android lanes
   (`supply`): the Play listing, and a signed App Bundle (a path or a
   release tag's) to a testing track, as a draft by default, never to
   production. The `0.2.202610171036-GA` App Bundle is checked as signed
   with the upload key. Making the app in Play Console, its first upload
   by hand and the service account wait on the verification. See
   [app stores](app-stores.md#uploading-to-google-play).
5. **TestFlight build 0.1 tested, all good: merge everything and ship
   the latest.** The app PRs were merged already; draft #90 (the DNS
   zone merge) stays open, gated on its migration. Cut
   `0.2.202610171102-RC` and `-GA` at the tip of `main`, built and
   uploaded that App Store build (1792234961), added it to TestFlight's
   **Internal** group and renamed the listing's version to it, ready for
   review once the maintainer finishes App Store Connect's web-only
   steps. Sign in with Apple is marked tried on a phone. See
   [app stores](app-stores.md#status).
   The `testflight` lane no longer fails when a tester is already in
   **Internal**.
6. **Check whether App Store Connect's remaining steps are done.**
   Checked over the API: 0.2.202610171102 with build 1792234961 is
   Waiting for Review (manual release), free in all 175 territories,
   with the review contact, the age rating and the content rights set.
   See [app stores](app-stores.md#status).
7. **A box constraints error in the Text view.** On screens wider than
   1600 px (a 1920 px browser window) the Text view showed Flutter's red
   error: its text asked to be at least the screen's width and at most
   1600 px. It now goes up to the screen's width on such screens. See
   [tab recognition](tab-recognition.md).
8. **The play-along sidebar should be open by default whenever there are
   playable files; add « and » to its mini player; open it in the PDF
   and text viewers too; add a repeat button, on by default.** The
   sidebar already opened when Cam did; it now also opens when a
   recording, video or link arrives later (a sync, the first take),
   unless the user has hidden it. The frame has « and » (10 seconds back
   and forward; a YouTube video's from the time it says) and Repeat (on
   by default). The sidebar moved out of Cam (`PlayAlong`,
   `PlayAlongSidebar`) and is beside the Text view and a PDF too; the
   Text view's text now takes the view's width, not the screen's. See
   [Cam](cam.md#playing-along-with-a-file) and
   [event screen](event-screen.md).
9. **Remove "read again" from the Text tool in the nav bar; leave it
   only in the Text view's button, which is clearer.** Tapping the Text
   tool on the Text view no longer asks "Read the tab again?" (the
   dialog and its strings are gone); it only opens the Text view.
   Reading again is the Text view's Rescan (or Read again, when there's
   no tab). See [event screen](event-screen.md) and
   [tab recognition](tab-recognition.md).
10. **When a zip file is added, add all files inside it.** A zip picked
    with Files (Capture's or an event's Add) or dragged onto the app is
    unzipped on the device and its files added in its place, in order,
    folders flattened, a nested zip too; macOS's metadata files are left
    out; a zip that can't be read, is empty or is too big (over 1000
    files or 1 GB) is counted as left out. The Files picker offers
    `.zip`. Fixed on the way: files made from bytes now carry their name
    on Android and iOS too. See [scanning](scanning.md).
11. **No separate "Share with people" and "Share": just Share, which
    copies the link to send to other people; make sure it works.** The
    Share with people button and its people sheet are gone (with their
    strings); Share is the one way to share: it copies the read-only
    link, and someone signed in who opens it joins the capture to read.
    Captures shared by email before stay shared; the owner can no
    longer list or remove people in the app. Checked live: a link copied
    in the app opened without signing in (the share API's public
    credentials, then `event.json` through tabcam.nu01.com and
    rc.tabcam.nu01.com). Store screenshot 6 is now Share's "Link
    copied", and the listing text, review notes and data-safety answers
    say Share by link only, for the next upload (0.2's listing is in
    review). See [sharing](sharing.md) and
    [shared captures](shared-captures.md).
12. **Make the file names links with proper params, so a file can be
    opened in a new tab.** A file's link is the capture's with
    `&f=<file id>`; it opens the capture with that file open (signed
    in, signed out by its key, or after joining). In the list each file
    name is a link to it (a link file's, to its address): on the web a
    real anchor, so Cmd/Ctrl/Shift-click, a middle click or the
    browser's menu opens it in a new tab, while a plain click opens it
    in place. Checked in the local web app: plain click in place, and a
    file's link loaded fresh opens that file. See
    [event screen](event-screen.md) and [sharing](sharing.md).
13. **Swap the build waiting for App Review for the latest.** Added
    `scripts/store-submit-ios.sh` (fastlane `withdraw` and `submit`):
    withdrew 0.2.202610171102 (build 1792234961) before review started,
    renamed the version to 0.2.202610171415 and uploaded its listing and
    screenshots (Share by link only), and submitted it with build
    1792246500: Waiting for Review. Google Play: still verifying the
    maintainer's identity. See [app stores](app-stores.md#submitting-for-review).

## 2026-10-19

1. **Cost review, then: syncing every 10 seconds is too frequent; on
   startup and every 5 minutes is fine; go ahead with the other cost
   changes that don't hurt quality, usability or performance.** This
   change, the app's side:
   - Sync passes run on startup, 2 seconds after a change here, every 5
     minutes while the app is in front (was 10 seconds), none while it's
     behind (was every minute), and at once on coming back to it.
   - The owner's devices list `contrib/` only when a capture can have
     contributions (a link key, recorded shares, or some already).
   - The link viewer looks for the owner's changes every 5 minutes in
     front (was 10 seconds), not while hidden, and stops on a link gone
     for good (404, deleted).
   - The maintenance check pauses while the app is behind.
   See [cloud sync](cloud-sync.md#when-and-how), [sharing](sharing.md),
   [contributions](contributions.md),
   [maintenance mode](maintenance-mode.md).
2. **Cost: Premium pages read once.** The app no longer asks
   `/transcribe` when pages are added (their uploads already start the
   reading, so pages being read were read again); only Read again and
   Rescan ask. The backfill for pages without results waits 20 minutes
   (was 2), past the OCR worker's timeout. `tabcam-ocr` keeps each
   `ok`/`no-tab` reading by the image's ETag too, and an upload of an
   image read before (a clone, a published contribution, the same file)
   copies it instead of reading again. See [cloud OCR](cloud-ocr.md).
3. **Cost: server caps and fewer writes.**
   - `/autocorrect` is off on the server unless `AutocorrectEnabled=1`
     (it answers 503 as when the Claude key is missing), and its fetched
     pages are capped at 30,000 tokens.
   - The OCR API writes an identity's account record once an hour at
     most when nothing changed (it wrote on every request); the share
     API saves a profile's `lastSignInAt` at most hourly (it wrote on
     every request, every sync pass).
   - The OCR image repository keeps 3 images (was 10).
   - Not done: reserved concurrency for OCR (the account's Lambda limit
     is 10, all of which must stay unreserved; it already caps every
     function at 10 at once), and reusing the RC's iOS build in CI (the
     repository is public: Actions minutes are free).
   See [auto-correct](autocorrect.md), [cloud OCR](cloud-ocr.md),
   [profiles](profiles.md).
4. **Publish the app on Google Play and the App Store.** App Store:
   0.2.202610171415 is still Waiting for Review (nothing to do until
   it's approved; released by hand). Google Play: the account is
   verified, so the app was made in Play Console (app ID
   4975838614790670668), the GA App Bundle uploaded to an internal
   testing draft, and the store listing, store settings, privacy policy,
   content rating and most App content declarations filled in from
   [data-safety.md](../tabcam_store/data-safety.md) (Data safety as a
   draft, with voice or sound recordings added, and the privacy page as
   the deletion URL). Left for the maintainer: a Google test account for
   Play's Sign in details, then Target audience and submitting Data
   safety, the internal testers and rollout, and the closed test. See
   [app stores](app-stores.md#status).
5. **Do the rest of the Play setup.** The internal testing release
   (versionCode 1792246557) is rolled out to the **Internal** list (the
   maintainer's account); Play warned the Unix-seconds versionCode nears
   its 2,100,000,000 limit (about 2036; codes can switch to +1 then).
   Play's app signing key is in assetlinks.json. Not done, as they need
   the maintainer: the Google test account for Sign in details (and so
   Target audience and submitting Data safety), and the Android OAuth
   clients for Play's and the upload key's SHA-1 (Google Cloud asks for
   the password again). See [app stores](app-stores.md#android-signing).
4. **Delete everything of TabScan and recreate only what's needed, with
   tabcam names; the outage is fine.** Added `scripts/retire-tabscan.sh`
   for an administrator to run (the deletions are for good, so not run
   by the agent): it keeps the `accounts.google.com` OIDC provider
   (Retain), deletes every `tabscan-*` stack with its data, the old
   secret, parameter, log groups, `local.tabscan.nu01.com` and the old
   GitHub variables, imports the provider into `tabcam-identity`
   (TabCam's 3 Google clients only, the old project's 5 dropped), and
   redeploys the old domains' redirects as `tabcam-old-domain` and
   `tabcam-rc-old-domain`. `identity.yaml` keeps the provider on
   deletion. See [deploy](deploy.md#the-old-domains).
6. **Next Play steps; keep 18+.** Sign in details saved (the maintainer
   entered the reviewers' Google account, nu01test@gmail.com), Target
   audience 18 and over, Data safety submitted, and the closed testing
   track Alpha set up with the bundle, all countries and the Internal
   list. Younger groups were considered and left out: Play applies its
   Families policy to any group under 18 in some countries. The review
   submission waits for Play's key's Android OAuth client. See
   [app stores](app-stores.md#status).
7. **Scan failed on a test device: "Permission Denial … with revoked
   permission android.permission.CAMERA".** Where ML Kit's scanner isn't
   there (no Google Play services), the scanner falls back to the system
   camera app, and Android won't open it for an app that declares CAMERA
   (Cam does) without it granted. Scan now asks for the camera then and
   tries again; refused, it says the camera isn't allowed. See
   [scanning](scanning.md#android-and-ios).
8. **Update the app store releases and give the link to install the
   test version.** `0.2.202610191330-GA` went to both testing tracks:
   on Play, its App Bundle (versionCode 1792416626) to internal testing,
   uploaded by hand (no service account yet; the browser tool takes files
   under 10 MB only), rolled out to **Internal**, installed from the opt-in
   link; on the App Store, `make ipa` and `scripts/ios-upload.sh` (build
   1792417537), then `store-upload-ios.sh testflight 1792417537` into the
   TestFlight group **Internal**. The App Store review submission
   (0.2.202610171415) was left as it is. See
   [app stores](app-stores.md#status).
9. **Say "cam" or "camera", never "scanner" (add to memory and
   CLAUDE.md).** CLAUDE.md's design guidelines now say so. The store
   listings are now "TabCam: Guitar Tab Camera", "a camera app made for
   guitar and bass tablature", with a "POINT, SHOOT, DONE" section; the
   READMEs, the privacy page, the data safety notes, the App Review notes
   and the specs call the system's document scanner "the system document
   camera". Code identifiers and third-party names (`cunning_document_scanner`,
   CamScanner) keep theirs. See [app stores](app-stores.md) and
   [scanning](scanning.md).
9. **Sign-in stopped working in the Play build; offer Sign in with Apple
   there too.**
   - Google: the Play app signing key's Android OAuth client exists
     (`TabCam Android - Play signing`, made 2026-10-19), but neither it
     nor the debug key's client is in `tabcam-identity`'s
     `GoogleAppClientIds`, which AWS checks a Google token's `azp`
     against. Adding them is a stack deploy for the maintainer.
   - Apple on Android, planned first and approved with the share API
     route: the Services ID `com.nu01.tabcam.signin` made, the share
     API's `POST /apple/callback` redirect, both audiences in the
     identity pool, share API, OCR and token revocation, and the app's
     web flow on Android. The maintainer agreed that cheap server-side
     parts may serve everyone; only the expensive features are Premium
     (CLAUDE.md's design guideline says so now). See
     [cloud sync](cloud-sync.md#android-the-web-flow).

## 2026-10-20

1. **Google sign-in picks the account but doesn't get into the app (the
   Play build).** The phone's log: "Android clients and Web clients
   (server client ID) must be in the same project" (28444). Two causes:
   - On 2026-10-19 `retire-tabscan.sh`'s last step redeployed
     `tabcam-identity` with that stack's own Google parameters, which were
     still TabScan's: the Google provider lost TabCam's five clients (web,
     iOS, local web and two Android) and kept TabScan's, so AWS refused
     every TabCam Google sign-in, on every platform. They were put back
     (`GoogleWebClientId` and `GoogleAppClientIds` with TabCam's
     `tabcam-nu01` IDs), and the script now redeploys only right after the
     import, with the provider's clients and the web client from `.env`.
   - Play's Android OAuth client was made in the old TabScan project
     (`tabscan-511213`); it has to be in `tabcam-nu01`, with the web
     client. To do, in the Google Cloud Console. See
     [app stores](app-stores.md#android-signing).
2. **App Review rejected 0.2.202610171415 (guidelines 2.3.10 and
   2.1(b)).** The iOS screenshots' status bar drew Android's (Material)
   icons: it now draws Apple's glyphs, the iPad's with the date and no
   signal. And App Review took the Premium card ("TabCam Premium isn't
   active", Check again) and the listing's "TabCam Premium subscribers"
   for a subscription it couldn't buy (there are no in-app purchase
   products): in the store apps free users now see no word of Premium,
   the App Store and Play descriptions no longer mention it, and the
   review notes say there are no in-app purchases or subscriptions. See
   [cloud OCR](cloud-ocr.md#in-the-app) and
   [app stores](app-stores.md#store-graphics).
3. **Resubmitting after the rejection.** The `submit` lane refused while
   the rejected submission was open (Unresolved Issues), then Apple
   refused it while its item was still marked rejected. The lane now
   resubmits that submission, marking its rejected item resolved:
   0.2.202610201114 (build 1792494901) is Waiting for Review. See
   [app stores](app-stores.md#submitting-for-review).
4. **Sign in with Apple's web flow: Continue and Cancel did nothing.**
   Apple's authorize call answered 403, with no reason, for the return
   URL on the share API's `execute-api.us-east-1.amazonaws.com` address.
   The return URL is now on TabCam's own domain,
   `https://tabcam.nu01.com/apple/callback`, which the site's CloudFront
   passes to the share API (`site.yaml`), and the Services ID was renamed
   "TabCam" (Apple shows it on the sign-in page). See
   [cloud sync](cloud-sync.md#android-the-web-flow).
5. **`/apple/callback` answered 403 on the site.** CloudFront takes the
   first matching path, and `/app*` (the web app, GET only) matched
   `/apple/callback` first; the Apple route now comes before it in
   `site.yaml`.
6. **Match the web app as `/app/*` so it isn't ambiguous.** The site's
   web app routes are now `/app/*` and `/app` (redirected to `/app/` by
   the function), not the prefix `/app*`, deployed and in the local
   Floci CloudFront alike.

## 2026-10-21

1. **Sign in with Apple on Android: verify and fix.** Apple's side works:
   the web flow returns a token for the Services ID, and the "Continue
   does nothing" was a desktop artifact (the first press worked; the
   `intent://` redirect does nothing on a computer, and later presses get
   403). On throwaway pools, Cognito's built-in Apple login took
   `com.nu01.tabcam;com.nu01.tabcam.signin` literally and refused the
   token; so Apple moves to an IAM OpenID Connect provider for
   `appleid.apple.com` listing both IDs (`identity.yaml`), as Google did.
   Folders stay: they're the profiles', found by the sign-in's
   `issuer#sub`. See [cloud sync](cloud-sync.md#android-the-web-flow).
2. **Get TabCam out in the stores.** Apple: 0.2.202610201114 is in
   review (manual release once approved). Play: the listing changes
   (title, description) sent for review; production needs the closed test
   on Alpha to have 12 opted-in testers for 14 days (Play's rule for new
   personal accounts; 1 so far). Android's Apple-enabled build
   0.2.202610210617 to upload to Internal and Alpha. See
   [app stores](app-stores.md#status).
3. **Testers by link: a Google Group, nu01-testers, for all apps.**
   nu01.com's Workspace didn't let outside accounts join groups, so its
   Groups sharing settings now allow public groups and external members;
   `nu01-testers@nu01.com` (anyone can join; members see conversations,
   only the owner posts, only managers see members) replaced Alpha's
   **Internal** email list, whose testers were added to it. Alpha has
   0.2.202610210617, sent for review with the testers change. See
   [app stores](app-stores.md#status).
4. **In the play-along sidebar's mini player, a range with a start and an
   end, to repeat a section; local recordings and videos only.** Under
   the frame's progress bar: a range slider, the section's times (to the
   tenth of a second), start / end it where it plays now, and Play all of
   it. At the section's end it goes back to its start (Repeat) or pauses
   there. Links have none. See [Cam](cam.md).
5. **Drop the Text view's warning about notes in red being low
   confidence: it's obvious.** The line under the editing tools is gone
   (and its string, en, es, pt); the notes are still red. See
   [tab recognition](tab-recognition.md).
6. **In the Text view, a Review button opening the scanned tab side by
   side, to review the misses easily.** Review (a toggle beside Copy, when
   the capture has photos or PDFs) shows the scanned page beside the
   editable text: side by side on a wide screen, above it on a phone held
   upright; numbered buttons switch pages. See
   [tab recognition](tab-recognition.md).
7. **Sign in with email: the address typed, a sign-in link with a code
   emailed; signed in like with Google or Apple, the email address
   identifying the profile.** Decided: Amazon SES from tabcam.nu01.com,
   and a Cognito user pool with email codes (EMAIL_OTP). Part 1, the
   infrastructure: `email.yaml` (SES identity, DKIM, MAIL FROM, DMARC;
   production access requested) and `email-signin.yaml` (the user pool,
   its app client, the function writing the emails), both deployed. See
   [cloud sync](cloud-sync.md#sign-in-with-email).
8. **Sign in with email, part 2: trusted like Google and Apple.** The
   share API takes the user pool's tokens under `/email` and deletes an
   email account's pool user with the account; the cloud OCR service and
   the identity pool trust the pool. Deployed. See
   [cloud sync](cloud-sync.md#sign-in-with-email).
9. **Sign in with email, part 3: the app.** Sign in with email on every
   platform: the address, a code emailed (with a link that fills it in),
   signed in like Google or Apple; the waiting sign-in and the session
   are kept, the token renewed, the refresh token revoked on sign-out.
   The build settings `TABCAM_EMAIL_USER_POOL_ID` and
   `TABCAM_EMAIL_CLIENT_ID` (`.env`, the repo's variables, the Release
   and Deploy workflows). AWS denied SES production access, so the user
   pool sends through Cognito's own mail (50 a day) until it's granted
   (`Sender` in `email-signin.yaml`). See
   [cloud sync](cloud-sync.md#sign-in-with-email).
10. **The cloud OCR keeps spinning and shows nothing: troubleshoot it,
    it's the app's most important part; and can the cold start be
    improved (a ping as the app opens, or keeping state)?** The page was
    read correctly, in 200 to 245 s: the first page after a deploy (80
    to 120 s of it the new image's cold start). Meanwhile Read again had
    started a second reading of it, and the page was deleted before
    either finished, which still wrote its result. Fixed: a page being
    read has a `.reading` marker, and isn't queued again while it's
    there; a page deleted while read gets no result; each deploy warms
    the worker. Measured where the time goes (the reading itself, 60 to
    200 s, not the cold start, 6 to 14 s); keeping a worker warm (about
    $27 a month) wasn't done; the account's Lambda limits (10
    concurrent, 3008 MB) were asked to be raised. Opening the camera, a
    premium user's app has a worker warm up (`POST /warm`, at most every
    5 minutes), and the Text view says the cloud takes about 1 to 3
    minutes a page. See [cloud OCR](cloud-ocr.md#speed).
11. **Speed up the cloud OCR (the plan agreed: measure oneDNN and more
    CPU).** A bench (`tabcam_locr/scripts/bench.sh`, `locr/bench.py`)
    runs a temporary Lambda function on pages in the bucket. oneDNN
    still fails in Lambda; PaddleOCR with one thread per CPU instead of
    8 read the same three pages 18-31% faster with the same text, and is
    now the default. More memory waits for the account's limits. See
    [cloud OCR](cloud-ocr.md#speed).

## 2026-10-22

1. **App Review rejected the iOS app under 5.2.1 (third-party lyrics or
   sheet music): check it; in the next submission, explain the app has
   no content, it's all user generated.** The app ships no songs, and the
   screenshots' tab ("Amber Lane") is made up; but the reviewed build
   imported tab sites' pages (Ultimate Guitar, Songsterr…) into a
   capture as a PDF of their tab. Decided: the iOS and Android store apps
   no longer import them (a tab site's link is a plain link); the web
   app and desktops still do. The review notes now say the app comes
   with no content. 0.2.202610221321 (build 1792675277) resubmitted,
   Waiting for Review. See [tab site links](tab-site-links.md) and
   [app stores](app-stores.md).
2. **Make it evident in the spec, the descriptions and the submissions
   that the app is for musicians practicing and scanning their own tabs
   ("make sure you have the right to the content you upload"); add the
   disclaimer on Home and on the empty capture list; fix the copyright
   issues and resubmit.** Home (empty, and under the captures) and
   Capture show "TabCam is for musicians practicing with their own tabs.
   Only add what you have the right to use: tabs you wrote, your
   teacher's, ones you bought, or ones free to share." (en, es, pt).
   Link's line no longer says "the song online" ("A lesson, a backing
   track, a video"). The App Store and Play descriptions start with who
   it's for and end with YOUR TABS, YOUR RIGHTS; new promotional text;
   "sheet" left out of the keywords; screenshots rendered again (the
   note shows); the review notes quote the note. The product spec says
   who it's for. 0.2.202610221407 (build 1792678057) resubmitted,
   Waiting for Review. See [README](README.md),
   [library](library.md), [app stores](app-stores.md).
3. **Open the Play Console page to upload the Android bundle, or better,
   add a Play service account; update the Play listing.** The Play
   listing got the new full description and phone screenshots 1 and 4
   (saved for review). A service account,
   `tabcam-play-upload@tabcam-nu01.iam.gserviceaccount.com`, was made;
   nu01.com forbids service account keys, so (decided: keyless) the
   upload script gets a short-lived token for it through the signed-in
   gcloud user, and calls the Android Publisher API itself
   (`scripts/play_publish.py`), in place of fastlane's key-file login.
   See [app stores](app-stores.md#uploading-to-google-play).
4. **Go ahead, do it all.** The service account was invited in Play
   Console (TabCam only: testing tracks, tester lists, store presence).
   `store-upload-android.sh metadata` uploaded the listing and `upload
   0.2.202610221407-GA alpha completed` the bundle (versionCode
   1792678049); Play sends this app's changes for review by itself, so
   the uploader commits that way when the unreviewed commit is refused.
   See [app stores](app-stores.md#uploading-to-google-play).
5. **No need to say "First release"; anything else to do for the store
   publication?** The release notes (Play's `changelogs/default.txt`,
   the App Store's `release_notes.txt`) now say what TabCam does and how
   to sign in; the descriptions' sign-in line names Google, Apple and
   email. Play's listing uploaded (in review); the App Store's goes with
   its next version (it can't change while in review); Alpha's notes
   with its next upload.

## 2026-10-29

1. **Move the copyright disclaimer to the capture page.** The note on
   whose tabs go in TabCam ("TabCam is for musicians practicing with
   their own tabs. Only add what you have the right to use…") is now
   only on Capture, under the Add cards; Home no longer shows it (not
   under the empty state, not under the captures). The App Store review
   notes say Capture shows it. The store screenshots, rendered before,
   still show it on Home until they're rendered again. See
   [navigation](navigation.md#capture), [library](library.md),
   [app stores](app-stores.md).
2. **Add a property to captures to group them, studies; set it when a
   capture is open, discreetly, since it's rarely used.** A capture has
   an optional `study`, synced with it and kept by Clone. The open
   capture's rename dialog (its title or pencil; also a card's Rename)
   has an optional Study field under Name, suggesting the user's studies;
   the study shows muted under the title. Home shows study chips under
   the search only once a study exists, each filtering to its captures;
   search finds the study. Shared captures' studies are the owner's and
   not shown. See [studies](studies.md), [library](library.md),
   [event screen](event-screen.md).
3. **In the cam view, also show the PDF files; a PDF clicked shows to the
   left of the screen in a separate sidebar, like Review on the edit
   page, to follow either the text at the bottom or the PDF if the tab
   is still inaccurate.** Cam's play-along sidebar now lists the
   capture's PDFs too, under "Follow a PDF" (and opens by itself when
   the capture has one, playable files or not); a tap shows that PDF in
   a pane on the left of the camera, scrolling and zoomable, with its
   name and ✕ at the top; tapped again, or ✕, hides it; hiding the
   sidebar keeps it. The Text view's and file screen's sidebars are
   unchanged. See [cam](cam.md#following-a-pdf).
4. **On the mini player for audio and video files, a slowdowner right
   below the slider for repeat, to slow the playback down by any amount.**
   The play-along sidebar's frame has, under the section range, a speed
   slider from 0.25× to 1.5× (5 % steps) for anything playing in the app
   (a recording, video or media link; not a page in a frame), the speed
   beside it, and a tap on the speed back to 1×. The pitch stays; the
   speed is kept for the next file. See [Cam](cam.md#playing-along-with-a-file).
5. **In the bottom part of the cam view, beside Rec and Play, add a
   button to show or hide the text tab overlay.** Cam's bottom row has a
   third control, **Hide tab** / **Show tab**, that takes the tab off
   the screen and puts it back. Hidden, the tab still turns and is
   still burned into takes; it shows again each time Cam opens. See
   [Cam](cam.md).
6. **In the PDF sidebars, in Review in the Text view and in Cam, add a
   separator to slide, to resize and show a bigger PDF, even if the cam
   gets smaller.** Cam's PDF pane and the Text view's Review split have
   a draggable separator (a line with a grip, a resize cursor on a
   computer; a double tap resets it). In Cam the PDF widens down to a
   96 px camera, its width kept for the next PDF; in Review the page and
   the text each keep at least 120 px. See
   [Cam](cam.md#following-a-pdf) and
   [tab recognition](tab-recognition.md#text-view).
7. **In the Text view, below the mini player, at the bottom of the right
   sidebar, add a quick sheet showing the tablature reference for
   hammer-ons, pull-offs, slides and bends.** The Text view's play-along
   sidebar ends in a notation sheet: `5h7` hammer-on, `7p5` pull-off,
   `5/7 7\5` slide up, down, `7b9 r7` bend, r release, each symbol in
   the tab's font with its name, in English, Spanish and Portuguese.
   Cam's and the file screen's sidebars don't have it. See
   [tab recognition](tab-recognition.md#text-view).
8. **In the Text view, a single row of buttons at the top: −, +, ++, −−
   and Overtype on the left, and Copy, Review, Rescan and Verified on
   the right, on the same row.** The editing tools moved up onto the
   buttons' line, left-aligned, the other buttons right-aligned (two
   fifths and three fifths of the line, each side scaled down if too
   wide). See [tab recognition](tab-recognition.md#text-view).
9. **Remove the Review button; instead, let the user pick the PDF to open
   in the sidebar, in the right sidebar's mini player bar, exactly as in
   Cam.** The Text view's play-along sidebar now lists the capture's PDFs
   under "Follow a PDF", as Cam's does, and opens by itself when the
   capture has one; a tap shows the PDF in a pane on the left of the
   text, with the draggable separator, its name and ✕. Review (and its
   split with the scanned photos) is gone, with its strings. See
   [tab recognition](tab-recognition.md#text-view) and
   [Cam](cam.md#following-a-pdf).
10. **Tab notation seems to be missing parenthesis () and tilde ~.**
    The Text view sidebar's notation sheet now also shows `7~` vibrato
    and `(5)` a ghost note (played softly), after the bend. See
    [tab recognition](tab-recognition.md#text-view).

## 2026-10-30

1. **When a capture is started by file upload (as opposed to scan), use
   the file name (without extension) as the capture's name instead of
   "Tab $TIMESTAMP".** Document and Files on Capture, and files dropped
   on it, name the new capture after the first file picked, without its
   extension (a zip's own name). Scan, Photos & videos (whose names the
   photo library makes up) and a link without a title keep the date and
   time. See [navigation](navigation.md#capture).
2. **At the end of the Profile section, add "iPhone" and "Android" links
   that open instructions on how to download (from GitHub) and install
   the app on the phone while it isn't in the app stores.** The Profile
   tab ends with **Get the phone app**: iPhone and Android links, each
   opening a sheet with the install steps and a button to GitHub (the
   latest release for Android, the README's iOS build guide for iPhone,
   since the release's iOS app is unsigned). Only outside the store apps,
   which go to the stores and can't point to other installs. In English,
   Spanish and Portuguese. See [navigation](navigation.md#profile).
3. **Same for video files, usually named after their content in
   teaching.** Photos & videos names the new capture too, after the
   first file picked with a real name: a video keeps its name in the
   photo picker. Names a picker or a camera made up (`image_picker_…`,
   `IMG_1234`, `VID_20261030_…`, `PXL_…`, screenshots, dates, UUIDs)
   are skipped, in every upload; with none left, the date and time. See
   [navigation](navigation.md#capture).

## 2026-11-03

1. **Zoom in and out buttons on every PDF view (the PDF page and the
   PDF beside the camera); the play-along player a little wider; the
   speed icon resets the speed.** Every PDF view (`PdfPage`: the file
   screen's, and the pane beside Cam and the Text view) has **Zoom in**
   and **Zoom out** at its bottom right, besides pinching. The
   play-along sidebar, with its player at the top, is 44% of the
   screen's width, from 132 to 310 px (was 40%, from 120 to 280 px). A
   tap on the speed icon left of the speed slider goes back to 1×, as a
   tap on the speed does. In English, Spanish and Portuguese. See
   [event screen](event-screen.md#file-screen) and
   [Cam](cam.md#playing-along-with-a-file).
2. **Handwritten recognition: are the AWS requests through?** No code
   change. Both Bedrock quota requests for Claude Opus 5.5 (filed
   2026-10-29) are still pending, every Claude tokens-per-minute quota
   is 0 and no Claude model answers, so the vision work stays blocked;
   AWS support case 179372611300700 (Service limit increase, free on
   Basic Support) was opened from the console asking for them.
3. **Make the Text and Cam features Premium only; a user without
   Premium is told so when they open the app, and how to subscribe
   (the App Store or the Stripe link); tapping Text or Cam shows a
   preview of the screen, all disabled, with an overlay explaining the
   feature and how to subscribe.** In a build with Premium set up, Text
   and Cam carry a lock, and each opens its screen as a greyed-out
   preview that takes nothing (the Text view with the capture's text or
   a sample tab; Cam with no camera) under the Premium card: what the
   feature is, the offer with the Substack/Stripe subscribe link, Redeem
   a voucher, Check again, Not now. Nothing is read by itself without
   Premium (the reading waits for it). Home opens with a banner, "Text
   tabs and Cam are TabCam Premium features.", with Upgrade. The offer
   now shows in the store apps too (the `store` flag is gone; in-app
   purchases through the App Store aren't built, so the link is the
   Stripe-backed one), which is a review risk noted in the spec. In
   English, Spanish and Portuguese. See
   [cloud OCR](cloud-ocr.md#in-the-app), [event screen](event-screen.md),
   [Cam](cam.md) and [tab recognition](tab-recognition.md#reading-by-itself).
4. **With Repeat on in the play-along player, playback must repeat at
   the song's end or at the section's end; it stopped at the song's end
   when the two coincided.** A section ending at the file's end (or near
   enough for the player to reach it first) completed the player, which
   paused itself at the end, and the section's end check only ran while
   it played. Now a player paused at the file's end counts as reaching
   the section's end: with Repeat it goes back to the section's start
   and plays on, without it it's paused at the section's start. See
   [Cam](cam.md#playing-along-with-a-file).

## 2026-11-05

1. **When an image file is opened, also open the mini player sidebar.
   When an audio file is opened, open it in the mini player sidebar, as
   usual, and open images and documents to the side, as in the other
   views.** On the file screen an image now has the play-along sidebar
   beside it, open, with ♫ in the app bar, as a PDF has. A recording of
   the capture's own opens in the sidebar: it opens with that recording
   loaded in its frame, paused (not the first file to play), and lists
   the capture's images and PDFs under **Follow a page or PDF**; a tap
   shows one in the pane on the left, as Cam and the Text view follow a
   PDF (an image pinch-zoomable; **Show the page beside it** / **Hide
   the page**). The screen itself is a card saying the recording plays
   in the sidebar; the old player card stays only for a contribution's
   recording, which the sidebar doesn't list. Cam's and the Text view's
   sidebars still list PDFs only. In English, Spanish and Portuguese.
   See [event screen](event-screen.md#file-screen) and
   [Cam](cam.md#following-a-pdf).

## 2026-11-07

1. **In the mini player, add buttons to slow down, speed up and reset
   the speed beside the speed control; make the overall mini player a
   little larger.** The speed row of the play-along player is now
   **Slower** (−), the slider, **Faster** (+), the speed (`0.75×`, a tap
   resets it, as before) and **Normal speed** (↺): − and + move one 5 %
   step and grey out at the slider's ends; ↺ lights up once the speed
   isn't 1× and puts it back. The player is a little larger: the sidebar
   is half the screen's width, from 160 to 360 px (was 44%, 132 to
   310; the frame's height cap stays a third of the screen, more runs
   the sidebar out of room on a short screen), its buttons roomier and
   its small text 12 px. In English, Spanish and
   Portuguese. See [Cam](cam.md#playing-along-with-a-file).
2. **Add a button at the top of every file viewer, and of Cam and all
   the views: a little dictionary where the user searches for anything.
   For now a chord dictionary (a chord shows the chord, as jguitar's)
   and the same for scales (as guitarscale.org's); anything that's
   neither is probably a song, so search YouTube instead.** A
   **Dictionary** button (a book icon), first in the app bar of the
   event screen in every view, of the file screen and of Cam (locked
   previews and captures opened by link included), opens a search
   screen. A chord typed (`C`, `Am7`, `F#m7b5`, `G/B`, `Cmaj9`, `Do
   menor`…) shows its notes, degrees and voicings as chord diagrams, the
   voicings found on the device (every shape within four frets a hand
   can hold, root in the bass, the best eight up the neck); a scale (`A
   minor pentatonic`, `D dorian`, `C major scale`…) shows its notes and
   the fretboard to the twelfth fret with them on it; anything else
   offers, and Enter opens, YouTube's search for it. Nothing is fetched
   but that. In English, Spanish and Portuguese, with the note and type
   names of all three. See [dictionary](dictionary.md),
   [event screen](event-screen.md) and [Cam](cam.md).
3. **When a recording is opened as a video, let the user make some
   basic edits: trim the beginning and end; remove the audio or add the
   audio as a new track; adjust the new track to fit the video.** A
   video's file screen has **Edit** (scissors, before Rename), opening
   the edit screen: the preview (plays the kept part only), **Trim** (a
   range with its times, Start here and End here), and **Sound**:
   Original, None, or New track, one of the capture's recordings or a
   sound file, with a slider shifting it earlier or later along the
   video (its first part cut, or silence first; cut to the kept part).
   Save applies the edit on the device (Media3 Transformer on Android,
   AVFoundation on iOS, a canvas and MediaRecorder pass in the browser)
   and puts the result in the video's place, as a new page with its
   name. In English, Spanish and Portuguese. See
   [video edit](video-edit.md), the [file screen](event-screen.md#file-screen)
   and [platforms](platforms.md).

4. **For some reason, the arrow keys are not working on the text
   editor. Make sure that the arrow keys move the cursor and the text
   editor works as a normal text editor.** The arrow keys do move the
   cursor, in every browser and on the phones; what went wrong was the
   editing tools: on a computer, a tap outside the text field unfocuses
   it, so pressing −, +, ++, −− or Overtype (or Copy, Rescan, Verified)
   took the keyboard focus off the text, and the arrow keys and typing
   went nowhere until the text was clicked again. The whole line of
   buttons is now part of the text field's tap region
   (`TextFieldTapRegion`): a press keeps the focus and the cursor in the
   text, and the next keys go to it. Seen in Chrome, Safari's engine and
   Firefox; a widget test presses the tools with a mouse and checks the
   focus and the cursor. See [tab recognition](tab-recognition.md#editing-tools).

5. **Add two more tools to the text editor, beside the plus and
   minus buttons: a pipe button that adds a pipe on each string, making a
   vertical separator, and a double pipe that aligns the endings of each
   string to the longest one, so they all end together. And one with the
   equal sign that adds a full fretboard: six strings, beginning with the
   standard notes and with pipe ends, 80 characters wide in all.** The
   editing tools now end, before Overtype, with **|** (a bar across every
   string of the cursor's staff, at its column), **||** (every staff's
   strings padded with dashes to the longest, before a shared closing
   bar) and **=** (an empty staff, `e B G D A E`, each string 80
   characters with a bar at both ends, under the cursor's line or
   staff). A short string such as `B|-5|` now counts as part of its staff
   for these tools. In English, Spanish and Portuguese. See
   [tab recognition](tab-recognition.md#editing-tools).

6. **In the quick reference for tab notation, add that parentheses
   are also a bend; and that `_` means a slur (ligature), either a
   hammer-on or a pull-off.** The Text view's notation sheet has two more
   rows: `5_7`, a slur, a hammer-on or a pull-off (after `7p5`), and
   `7(9)`, a bend too, the pitch in parentheses after the note (after
   `7b9 r7`). `(5)` on its own stays a ghost note. In English, Spanish and
   Portuguese. See [tab recognition](tab-recognition.md) (notation sheet).
7. **A capture should open on its list of files, not go straight to the
   text, and it takes a long time; look for performance optimizations.**
   A capture now always opens on its files list, a text tab marked
   correct included (Text shows the tab; a reload still comes back to
   the view the user was on). What made opening slow: on the web every
   player (the Text view's play-along frame, each video's thumbnail in
   the list) was handed the whole file as a base64 data URL; they now
   play from a blob URL of the bytes, made at once and released with the
   player (`media_url.dart`). The list's video thumbnails open their
   players one after another instead of all at once, so the list shows
   at once and the frames fill in. See the
   [event screen](event-screen.md), [tab recognition](tab-recognition.md#text-view)
   and [platforms](platforms.md).
8. **Make the dictionary a sidebar instead of a full-screen view: like
   the mini player, opened on the right side, with the same features.
   Make all sidebars resizable, so the user can set the right size if
   one is too narrow.** The Dictionary button now shows and hides a
   sidebar on the right (at the right edge, beside the play-along
   player's when both show), with its title and ✕, the search field and
   the same chord, scale and YouTube results; the viewer stays beside it
   and keeps working. Its open state and search are app-wide (open on
   the capture, it's open on a file and in Cam). In Cam, typing in it no
   longer turns the tab. In a narrow sidebar the scale's fretboard
   stands up (low E on the left, frets going down); wider than 480 px it
   lies across as before. Both sidebars (the dictionary's, 40% of the
   screen from 280 to 420 px by default; the play-along player's, half
   the screen from 160 to 360 px) now have a separator on their left
   edge: dragged, they get wider or narrower (from 160 px, leaving the
   viewer 96 px, the camera 120 px); a double tap puts the default back.
   The widths are the same on every screen and kept on the device
   (`SidebarWidths`, the library's `sidebars` meta file). The player's
   buttons shrink to fit a narrow sidebar. In English, Spanish and
   Portuguese. See [dictionary](dictionary.md), [Cam](cam.md) and
   [event screen](event-screen.md).
9. **Move the buttons to the top: on the top row, the back button,
   the title and, to the right, Copy, Rescan and Verified, so the
   character actions are on their own line, enough for mobile.** In the
   Text view the event screen's app bar has the view's Copy, Rescan and
   Verified (and Fix, when shown) right of the title, and the line above
   the text has the editing tools alone. On a screen narrower than 600 px
   those three are icons with tooltips, the app bar's other buttons
   (Dictionary, which shows or hides its sidebar, Play along, Rename,
   Clone, Download all, Share) go in a More menu, and the tools sit 4 px apart with Overtype an icon and each
   tap area its 40 px button. The tools never shrink now: on a 390 px
   phone they fit one line, and beside the play-along sidebar they wrap
   on to more lines at full size (each was about 10 px wide on a phone,
   and 18 px beside the sidebar, scaled down). This reverses the
   earlier choice of Copy above the text and not in the app bar. See
   [tab recognition](tab-recognition.md#text-view) and the
   [event screen](event-screen.md).
10. **On the video editor's first row, the player's current time at
   the right of the play arrow, so the user knows where they are and sets
   the trims right; and a second bar for the audio, which the user trims
   and moves to match the video.** The preview's control row ends with
   the current time (`0:12.3`). A new track has a **track bar** under
   its name: the track drawn along the kept part where it plays; dragged
   it moves, dragged by either end it's trimmed (the rest staying put),
   with ‹ and › nudging it a tenth of a second and the shift and the
   part used in words. The app works out what part of the track fits
   and hands it to the platforms (`gapMs`, `fromMs`, `toMs`). In
   English, Spanish and Portuguese. See [video edit](video-edit.md).

## 2026-11-08

1. **Add the play buttons on the links as well, and when they're
   clicked, open them in a new tab.** In a capture's files list (and its
   contributions), a link's row now has a play button (▶, "Play in a new
   tab") where a video's or recording's has one; it opens the link
   outside the app, as a tap on the row does: a new tab on the web, the
   browser or the YouTube app on Android and iOS. In English, Spanish
   and Portuguese. See [event screen](event-screen.md).
2. **Continue: fix the sidebar player that was 37 px too tall on a
   phone.** In a phone's sidebar (195 px wide on a 390 px phone) the
   notation sheet's lines wrap, and it took 482 of the sidebar's 708 px,
   leaving the player 130 px, too short for its buttons. The sidebar's
   footer now takes at most 30% of its height and scrolls when taller, so
   the player shows whole. See [tab recognition](tab-recognition.md)
   (notation sheet).
3. **Continue: on a phone, start the play-along sidebar closed, so the
   text and its tools get the full width.** In the Text view on a screen
   narrower than 600 px the sidebar no longer opens by itself; Play along
   in the app bar's More menu opens it, and loads the first file to play
   then (`PlayAlong.opensByItself`). Cam and the file screen are
   unchanged. The tools written as text (`++`, `−−`, `|`, `||`, `=`) now
   fit an icon's 24 px box: at 44.5 px, three of them pushed Overtype to
   a second line on a 390 px phone. See the
   [event screen](event-screen.md) and
   [tab recognition](tab-recognition.md#editing-tools).
4. **The local app isn't loading: rebuild and restart.** The Flutter
   web dev server had stopped once (restarted), then served, but the
   debug build is ~1,500 modules and, with other projects' containers
   loading the machine, each took seconds through Floci, so the page
   never got past its loading bar. `scripts/flutter-web.sh` gains
   `TABCAM_WEB_RELEASE=1` (environment or `.env`): it builds the release
   web app and serves it under `/app/` with Python's `http.server`; the
   web service's readiness probe waits up to 20 minutes for the build.
   See [development environment](dev-environment.md).
5. **Make all files and links in captures have a play button; for the
   documents that miss one, open the document's view.** Every row of a
   capture's files list (and its contributions) now has the ▶ button:
   videos and recordings play in the list as before, links open in a new
   tab, and images and PDFs ("Open to play along") open their view on
   the file screen, the play-along sidebar beside them, as a tap on the
   row does. In English, Spanish and Portuguese. See
   [event screen](event-screen.md).
6. **When Verified is checked, disable Rescan so a correct tab isn't
   overwritten.** The Text view's Rescan is off while the text is marked
   Verified, its tooltip saying "The text is verified: unmark Verified to
   rescan"; unmarking turns it back on. Behind the button, neither the
   device reader nor the cloud's collection replaces a verified text,
   even for a Rescan, and the Rescan dialog no longer says it replaces a
   verified text. In English, Spanish and Portuguese. See
   [tab recognition](tab-recognition.md#text-view).
7. **Improve the mini video editor: play / pause under the frame; a new
   track plays along the muted video, trimmed and placed, with no Save
   and no slow re-render; Download makes the file, with the video and
   the sound alone in its menu. A sound file added as the track goes in
   the capture's files too.** The edit is now kept with the video's page
   (`EventPage.edit`, a `PageEdit`, synced and cloned with it) as it's
   made, and the video's file is never changed: the editor's preview and
   the file screen's player play it as it says (`EditedPlayback`: the
   kept part, the video muted, the track along it). Save and Cancel
   gave way to **Reset** and a **Download** split button: the video as
   edited, or from its menu the video without sound or the sound only,
   made on the device (the sound only: an `OfflineAudioContext` render
   to WAV in the browser, M4A from Media3 and AVFoundation on the
   phones, new `video: false` on the `tabcam/video_edit` channel). The
   play button over the frame is gone; the controls are under it. A
   sound file picked as the track is added to the capture as a
   recording. In English, Spanish and Portuguese. See
   [video edit](video-edit.md).

## 2026-11-09

1. **In Cam, when recording, note each phrase pass (arrows, keys or a
   head gesture), its time and direction, in a file apart from the
   video, and show it in the mini player; the next time through the song
   (it loops, or plays again), turn the phrase by itself at those times;
   passes within two seconds of each other merge at their average time.
   A switch beside Hide tab turns this auto-pass on and off. The timings
   show in no list or sidebar.** While recording with a song playing in
   the play-along player, each turn of the tab is noted at the song's
   position with its direction and the neckline it went to
   (`PhraseTimes`, `BackingTrack.recordPass`), merged into one the same
   way within two seconds at their average (weighted by how many each
   holds), and kept apart from the video in the capture's `event.json`
   as `phrases` by song (a reader's in their own contribution), so it
   syncs and clones but is no file in any list; the take keeps its own
   from its necklines. The player marks each pass on the song's
   progress bar, with their count and ✕ to forget them. **Auto-pass**
   (beside Tab, on by default, kept on the device) follows the song's
   position every 100 ms and turns the tab at each pass, and after a
   jump (Repeat starting over, «, », a scrub) shows the neckline the
   passes give there (`AutoPass`); a pass by hand the same way within two
   seconds after one it made counts as that one. In English, Spanish
   and Portuguese. See [Cam](cam.md#phrase-passes).

2. **Add shortcuts to the mini player: 0 goes to the beginning of the
   song or section** (and the space bar pauses and plays, which already
   worked in Cam). In the play-along player, **0** (top row or keypad)
   goes back to the start of the file, or of its section when one is
   set, playing on if it was playing (`BackingTrack.restart`; a link by
   Stop, played again if it played). In Cam it's one of Cam's keys while
   the sidebar shows, so it no longer turns the tab then; in the Text
   view and on a recording's file screen a tap in the sidebar now gives
   it the keyboard (`PlayAlongKeys`), for 0 and space. Ctrl / ⌘ + 0 and
   typing in a field are left alone. See
   [Cam](cam.md#playing-along-with-a-file) and the
   [event screen](event-screen.md).
3. **In the mini player sidebar, also add a link to open the text, as
   the first one, opening it to the side, just like documents and
   pages, but now with the text.** In Cam and on the file screen (beside
   a PDF, an image or a recording) the play-along sidebar's list now
   starts with **Text tab** when the capture has one; a tap shows the
   text in the pane on the left, as a PDF or a page is followed (its
   name and ✕, the separator to drag), in the tab's font, lines not
   wrapped, scrolling both ways, selectable, following edits. One thing
   shows in the pane at a time: the text, a PDF or a page. With only a
   text tab, ♫ now shows (the sidebar doesn't open by itself for it).
   The Text view's sidebar doesn't list it. In English, Spanish and
   Portuguese. See [Cam](cam.md#following-the-text) and the
   [event screen](event-screen.md#file-screen).
4. **In Cam, make ← and → go left and right in the mini player (skip
   back and on in the song), and ↑ and ↓ move the tab's phrases.** While
   the play-along sidebar shows with a file loaded, ← and → skip the
   song 10 seconds back and on, as « and » (held, again and again), and
   no longer turn the tab; ↑ goes to the phrase before and ↓ to the next,
   as before. With the sidebar hidden, ← and → turn the tab as they did.
   See [Cam](cam.md#playing-along-with-a-file).
5. **Remember in the project's CLAUDE.md that "tab" means the whole
   document, "phrase" a neckline with all its strings, "line" a single
   string and "note" a single number on a line.** CLAUDE.md gains a
   **Glossary** section with these four words.
6. **Add a count-in to the mini player: wait 2 seconds, in silence,
   before playing, while the user moves from the keyboard to the
   instrument; show those seconds on the mini player in a different
   colour, with a button before them to turn it off, all on the time
   indicator's line.** In the play-along player, Play (the button, the
   space bar, a file tapped in the list) of a recording, video or media
   link now waits 2 seconds before it plays (`BackingTrack.countIn`, on
   by default, kept on the device in the `play-along` meta file). The
   progress bar's line starts with the **Count-in** button (a timer, amber
   while on), then `2s` and a short bar in amber, which count down and
   fill while it counts in; Play shows Pause meanwhile, and pressing it
   (or Pause, Stop) cancels. In English, Spanish and Portuguese. See
   [Cam](cam.md#count-in).
7. **Add to the notation cheat sheet in the sidebar that X means a ghost
   note / palm mute.** The Text view's notation sheet gains a last row,
   `x`: a ghost note or palm mute (muted, no pitch), in English, Spanish
   and Portuguese. See
   [tab recognition](tab-recognition.md) (Notation sheet).

8. **In the dictionary, after a couple of seconds, if what's typed is
   not a chord or a scale, show YouTube's search results right below,
   in the same sidebar, with a link to open each in a new tab.** Once
   typing stops for two seconds (Enter: at once), the sidebar asks the
   YouTube Data API's search from the device (`YouTubeSearch`, with the
   build's public API key `TABCAM_YOUTUBE_API_KEY`, passed by
   `scripts/dart-defines.sh` and the workflows) and lists eight videos
   under the Search YouTube button, each with its thumbnail, title and
   channel, opening on YouTube in a new tab. It says so while it
   searches, when it fails and when nothing is found; the last 50
   searches' results are kept on the device. Without a key the sidebar
   is as before. The privacy policy, `specs/privacy.md`, the store
   answers and the iOS privacy manifest declare the searches (search
   history, not linked). In English, Spanish and Portuguese. See
   [dictionary](dictionary.md) and [privacy](privacy.md).
9. **Something in prod loses the login and asks to sign in again in the
   middle of a session: make sessions last much longer (a week's idle
   timeout), and remember the signed-in user until the session ends or
   they sign out.** The cause: each session was the provider's hour-long
   ID token; on the web Google's quiet renewal (FedCM) often fails (a
   background tab, Safari, Firefox), so sync asked to sign in again and a
   reload forgot the user; Apple's sign-in ended with its token. Now, in
   builds with the share API, signing in starts a TabCam session there
   (`POST /session`): a refresh token that lasts a week past its last use
   (90 days at most), kept on the device and as a hash on the server, and
   hour-long ID tokens signed by a KMS key, taken by the share API (under
   `/tabcam`) and the cloud OCR service as the sign-in that started it.
   The app (`SessionAuthService`) restores the user at once at launch,
   renews the token quietly, and no longer shows Google's prompt at launch
   when restored; sign-out, deleting the account and unlinking end the
   session. Users signed in before keep their sign-in. The first deploy
   failed (rolled back, nothing changed): API Gateway checks the issuer's
   discovery document when it makes the authorizer, and this API serves
   it; so the stack's new `EnableSessionAuthorizer` parameter lets the deploy
   script add the authorizer and the `/tabcam` routes in a second step,
   once the code is up. See
   [sign-in sessions](sessions.md), [cloud sync](cloud-sync.md#signing-in).
10. **Now "Loading your captures" spins forever: troubleshoot, make sure
    the logs have all the information needed, redeploy, and say when it's
    verified working.** The session (item 9) replaces the provider's ID
    token a moment after sign-in, while the first sync pass runs; a pass
    stops when the token changes, and a new token of the same user didn't
    start another, so the first pass never ended and Home waited for it
    until the 5-minute tick. Now the same user's new token starts the pass
    again whenever one is running or none has ended yet (also covering the
    hourly renewal). Logs: each sync pass and session event in the app's
    log; a JSON line per share API request (route, status, time, provider,
    account hash, error); API Gateway access logs for 30 days, which show
    the authorizers' refusals. See [cloud sync](cloud-sync.md#when-and-how),
    [sign-in sessions](sessions.md#logs), [privacy](privacy.md).
11. **Add another tool besides the dictionary and the mini player as a
    sidebar: a metronome. Clicking the metronome icon opens it in a
    sidebar; 4/4 and 80 BPM by default; the user adjusts the BPM, picks
    one of the most common time signatures, and plays it, with simple
    sounds like a regular metronome.** A **Metronome** button (a stopwatch
    icon) after Dictionary on every capture, file screen and Cam (in the
    phone's More menu too) shows a resizable sidebar on the right: the
    tempo (−, +, a 30–250 slider), time signatures 2/4, 3/4, 4/4, 5/4,
    6/8, 7/8, 9/8 and 12/8, a light per beat, and Start / Stop. Clicks are
    made on the device, accented on the bar's first beat (and each
    group's in eighth-note meters): Web Audio on the web, a looping WAV
    of whole bars through the media player on the phones (no new
    library). The tempo and signature are kept on the device; it stops
    when its sidebar closes or the user leaves the screens that have it.
    In English, Spanish and Portuguese. See [metronome](metronome.md).
12. **When a rescan is requested, show a timer right after the
    "Rescanning the pages…" label while it spins, and when it ends a
    simple message with the total time it took; also a subtle sound
    effect when it's done, like a ding.** The Text view's progress line
    now reads "Rescanning the pages… 0:12", the timer counting each
    second from the dialog's Rescan tap (m:ss). When the read ends, a
    message says "Rescanned in 0:42." (when no tab was found or the read
    failed, the time comes first, then why and "The text was kept."),
    and a soft ding plays: about 0.7 s, bell-like, made in the app with
    no sound file; Android plays it as a notification sound, iOS as a
    system sound (both quiet on silent), through the new `tabcam/sound`
    channel, and the web through Web Audio, woken by the confirming tap.
    In English, Spanish and Portuguese. See
    [tab recognition](tab-recognition.md#the-ding) and
    [platforms](platforms.md).
13. **When the Verified button is clicked, remove all the red notes
    marked.** Marking the text Verified now clears every doubtful note
    (`tabTextDoubts` emptied and saved with the mark, so it syncs), and
    unmarking it doesn't bring them back. Before, Verified only hid them
    while it was on. See
    [tab recognition](tab-recognition.md#text-view).
14. **In the text editor, make the Overtype button a circle, like the
    others, and the first one, as it's kind of special. Make the equal
    sign add one dash on each line, vertically, like a spacer. Then add
    two new buttons: `|>` to make the ends of the phrases match the last
    end (what the align-ends button did), and `<|` to make them match
    the first end.** The Text view's tools are now all round outlined
    icon buttons, Overtype first (a keyboard icon, filled while on, on
    every screen size; its "Overtype" label is gone). **=** is a spacer:
    a dash down the cursor's phrase at its column, the rest of each line
    pushed right. **|>** replaces **||** (each phrase's lines padded to
    the longest), and the new **<|** cuts each phrase's lines back to the
    shortest, never cutting a note. Adding an empty phrase, which `=` did,
    moved to a **New phrase** tool (a list-add icon) at the end of the
    line. With ten tools, a 390 px phone shows eight on the first line
    and two on a second. In English, Spanish and Portuguese. See
    [tab recognition](tab-recognition.md#editing-tools).
15. **At the bottom of the mini player, a button to clear all the timing
    marks, on the right side of the bar perhaps. And there's no need for
    the passes count label: remove it.** The play-along player's
    "3 phrase passes" row under the progress bar is gone. The button
    that clears the passes moved onto the progress bar's line, at its
    right end (the count-in is at its left): a clear-all icon in the
    marks' primary colour, "Clear the phrase passes marked on the bar",
    shown while the song has passes. In English, Spanish and Portuguese.
    See [Cam](cam.md#phrase-passes).

## 2026-11-10

1. **Make sure the auto-pass time marks are per file: different audio
   and video files have their phrases passed at different times (a
   timings file with the source's base name and another suffix and
   extension, or whatever correlates them best), in the mini player.**
   They already were: each song's passes are kept in the capture's
   `event.json` under its page ID, the base name of its file
   (`<id>.<extension>`), and the player and auto-pass read only the
   passes of the file that plays. They stay there rather than in a
   `<id>.phrases.json` beside the file, because page files never change
   once written (sync and the file cache rely on it) and passes change
   at every take. What wasn't per file is fixed: a file deleted (from
   the capture or a reader's contribution) left its passes behind until
   the next save, and now takes them with it; a file the owner publishes
   from a contribution now brings its passes to the copy, as a clone's
   copies do. New tests: two songs recorded along in one take keep their
   own passes and auto-pass follows the one that plays; deleting,
   publishing and taking back a file. See
   [Cam](cam.md#phrase-passes) and
   [contributions](contributions.md#what-the-owner-sees-and-publishes).
2. **Add a "rotate" button in the dictionary view to show the dictionary
   as a bottom panel instead of side, and orient the neck scale
   horizontally.** The dictionary's sidebar has a **Rotate** button
   beside its ✕: it turns the sidebar into a panel under the screen,
   across its width (the viewer over it), and back to the right side.
   The panel's top edge is the separator: dragged, it sets the panel's
   height (40% of the screen's by default, from 180 to 360 px; 120 px at
   least, the viewer keeping 96 px), a double tap puts it back. In the
   panel the search field and the buttons share one row, and the necks
   lie down, the nut at the left and the frets going right, the high E
   at the top: a chord's diagrams (the same picture turned, the starting
   fret labelled under it, each string's note at its right end) and a
   scale's fretboard (across however narrow the panel, sized to the
   panel's height), beside the name and notes where the panel is 560 px
   wide or more. At the side they stand as before. The layout and the
   height are app-wide and kept on the device with the sidebars' widths
   (the `sidebars` meta file: `below` and `dictionaryHeight`), so every
   screen that has the dictionary (the capture in all its views, a
   file, Cam) shows it where it was left. Turning it keeps the viewer,
   what was typed and the keyboard. The play-along sidebar stays in the
   viewer, over the panel, and the metronome's at the right of both. On
   small screens the sidebar's content is cut rather than overflowing
   (the panel's too, laid out 240 px wide at least, where the
   metronome's sidebar beside it leaves it narrower), and the panel
   keeps its field's row where a screen is too short for both. New tests: rotating and back, the necks lying, the height's
   drag, a small phone, and the choice kept on the device. See
   [Dictionary](dictionary.md).
3. **When auto-pass is off, do not record timing files.** Recording in
   Cam with Auto-pass off now notes no phrase passes at all: not the
   song's (`BackingTrack.recordPass` isn't called) and not the take's
   own. Until now they were noted while recording whatever Auto-pass
   was. The passes there already are left as they are, neither changed
   nor deleted. Switched during a take, the turns made while it was on
   are noted and kept (the song's and the take's), those made while it
   was off aren't; the take still shows every turn (burned in, and on
   Play). The button's tooltip while off says so ("…and no phrase
   passes are recorded"), in English, Spanish and Portuguese. New
   tests: a take recorded along with a song with Auto-pass off keeps
   nothing for the song or the take and leaves the song's earlier pass
   alone, and switched on mid-take only the turns from then on are
   noted (the take's own passes checked in full). A stretch with it off
   leaves a gap in the passes, which the spec now spells out: the tab
   stays through it and catches up at the next pass, and before a first
   pass that follows turns made while off it shows the neckline that
   pass turned from. See [Cam](cam.md#phrase-passes).
4. **When the Rec button is pressed, automatically start the selected
   file.** In Cam, Rec now also plays the file loaded in the play-along
   player (the sidebar showing), as its Play would: after the count-in,
   from where it is. One already playing plays on; with the sidebar
   hidden, nothing starts. See
   [Cam](cam.md#playing-along-with-a-file).
5. **Show the time marking in the timeline as soon as a phrase is
   passed.** It already did while recording (passes are noted only
   while Rec is on, as the user confirmed): the mark is drawn on the
   progress bar the moment the pass is made. Now a test checks it, and
   the spec says so. See [Cam](cam.md#phrase-passes).
6. **When the clear button is pressed, clear the timelines but keep
   recording, as long as auto-pass is on.** It already did: clearing
   during a take drops the marks at once, the take records on, and
   passes made after (Auto-pass on) are noted and marked again; only
   those are kept. Now a test checks it, and the spec says so. See
   [Cam](cam.md#phrase-passes).

## 2026-11-11

1. **Show the metronome and dictionary on the home screen.** Home's app
   bar now has **Dictionary** (book) and **Metronome** (stopwatch), on
   the Home tab only, as on every file viewer; two icons fit any phone
   beside the title, so there's no More menu. Their sidebars are the
   same widgets (`DictionaryBeside`, `MetronomeBeside`) with the same
   app-wide state, widths and Rotate choice, at the right of the
   captures (the dictionary turned: a panel under them), between the app
   bar and the navigation bar, never over it. On Capture and Profile the
   buttons and sidebars don't show (still open, they show again on
   Home), and the metronome stops there, as when leaving a screen that
   has it; both widgets gained an `enabled` flag for that, which keeps
   the captures' state. Going back from a capture to Home no longer stops
   the metronome, since Home has it now. Squeezed on a phone, a capture's
   card drops its ⋮ rather than overflow, and Home's empty, loading and
   couldn't-load messages scroll. New tests
   (`home_sidebars_test.dart`): the buttons open and close each sidebar
   beside working captures, above the navigation bar; the other tabs hide
   them and stop the metronome; it plays on into a capture and back; the
   panel under the captures; and a small phone, with captures and
   without, overflows nothing. After review: Home stays under every
   screen opened from it, so a metronome sidebar counts as a place that
   has the metronome only while it's on screen, not covered by another
   screen (a dialog or a menu over it doesn't count); a capture link
   still loading, or unavailable, over Home now stops it. A card too
   narrow for its ⋮ opens that menu on a long-press, so its actions (and
   a read-only shared capture's) stay in reach. Tests for both. See
   [Navigation](navigation.md), [Library](library.md),
   [Dictionary](dictionary.md) and [Metronome](metronome.md).
2. **Make notification messages show from the top and without
   dislocating page elements so that buttons in nav are not covered;
   make notification background 42% transparent.** The app's messages
   were Flutter SnackBars, at the bottom: over the bottom navigation
   bar's buttons, and pushing floating buttons up. Now every one of them
   (Home, the event screen, a file, Cam, the camera, the Text view, the
   video edit, Share, Clone, the account's) is a banner at the top,
   just under the app bar, sliding down over the page: it moves and
   resizes nothing, leaves both the app bar's buttons (back, actions)
   and the bottom navigation bar uncovered and usable, and shows over
   dialogs too. Its background is the inverse surface at alpha 0.58
   (42% transparent), slightly blurred behind so the text, fully opaque
   like the action, stays readable; 560 px wide at most, centred. It
   keeps what the messages had: their text, Open and Upgrade, one at a
   time (queued, or replacing where they did), gone after 4 seconds (6
   for "Saved … (Open)"), the Text view's Premium offer with Upgrade
   kept until dismissed as before, and dismissible by a swipe (now up)
   or a tap. One mechanism for all: `TopMessages` around the app's
   navigator, `showMessage` / `replaceMessage` / `Messenger`. New
   tests: the message at the top, under the app bar, the FAB and both
   bars where they were, the bottom navigation, the app bar's action and
   a back button taking taps while it shows, the background's alpha
   0.58 with opaque text in both themes, one at a time and replacing,
   the Premium offer staying until dismissed, the action, a tap and a
   swipe dismissing it, compact on wide screens, under the status bar
   and the app bar and inside the safe area's sides, over a dialog and
   outliving a page, nothing left behind, and the app's own "Saved"
   message. See [Messages](messages.md).
3. **Add a "dont ask again" checkbox on delete confirms.** Every delete
   confirmation (a capture from its card on Home, removing a capture
   shared with the user, a file from a capture's list, a reader's own
   file under Your files) now goes through one shared dialog
   (`confirmDelete`, `lib/screens/delete_confirm.dart`) with a **Don't
   ask again** checkbox, in English, Spanish and Portuguese. Ticked and
   confirmed, that kind of delete no longer asks on this device: the
   next one deletes at once; ticked and cancelled, nothing changes. Each
   kind is skipped on its own (a file's doesn't skip a capture's), kept
   in the library's `deleteconfirms` meta file (letters and digits only,
   which the apps' store requires of a meta's name), not synced; on the
   web, where metas are in memory, until the tab is reloaded. The way
   back is a new device setting on the Profile tab, **Ask before
   deleting** (under Language): on when every kind asks, and turned on
   it brings them all back; it only turns them on, so a stray tap never
   stops every confirm. Deleting the account keeps its own confirm,
   which always asks. New tests: the meta name passes the apps' check;
   the checkbox shows; ticked and cancelled changes nothing; ticked and
   confirmed deletes and the next one doesn't ask, read back from the
   device; kinds are independent, through the UI for a capture, a shared
   capture's Remove and a reader's own file; the Profile switch brings
   the confirms back and can't turn them off; deleting the account still
   asks. See the new
   [delete confirmations](delete-confirms.md) spec, and
   [library](library.md), [event screen](event-screen.md),
   [contributions](contributions.md),
   [shared captures](shared-captures.md) and
   [navigation](navigation.md#profile).
4. **When editing a recording, add a volume control to the side of the
   audio track. Left side.** The video edit screen's track bar (Sound:
   New track) now has the track's volume at its left, on the same row,
   the bar narrowing to make room: a speaker over the level (`100%`);
   tapped, it opens a slider from 0% to 100% in steps of 5%, with Mute
   (Unmute puts back the level it had before Mute or a slide down to
   0%; 100% for an edit saved muted). It fits its row at any text size
   (level on one line, shrunk with the speaker when too large). It's
   part of the edit kept with the video (`trackVolume`, in its JSON only when not 100%, read
   defensively from older or broken edits) and applies wherever the
   edit plays: the editor's preview (at once, without stopping the
   track), the file screen, and Download on every platform (Android: a
   Media3 `GainProcessor` on the track; iOS: an `AVMutableAudioMix`;
   the web: a gain node, recorded and offline). Reset puts it back to
   100%. The range stops at 100% because the players can't play a file
   louder than it is, so a boost would only reach the download and
   sound different from the preview. It's the track's only: Original
   keeps the video's own sound as it is. Labels in English, Spanish and
   Portuguese. New tests: the control is left of the bar on its row;
   the slider and Mute change the kept edit and the preview track's
   volume without pausing it; Download and the phones' channel get it;
   JSON round trip, defaults and defensive reading; Reset; a kept
   edit's track plays at its volume on the file screen; Unmute after a
   slide to 0% and after reopening a muted edit; no overflow at 200%
   text; and, in Chrome, the web editor's track at half volume is half
   as loud, in the sound alone and in the recorded video. See
   [Video edit](video-edit.md).
5. **In the cam screen make the "1" key be a shortcut to toggle
   recording on/off.** In Cam, **1** (on the top row or the keypad)
   now presses Rec / Stop as the button does: it starts a take (and the
   sidebar's song with it) or stops it and saves the take, with the
   play-along sidebar showing or not, and no longer turns the tab. It
   acts on the key down only, so holding it doesn't start and stop a
   take; while the button is dead (a take saving or playing back) it
   does nothing; with Ctrl, ⌘ or Alt it's left to the other shortcut
   and turns the tab as before. The button's tooltip now names the key
   ("Rec (1)", "Stop (1)"), in English, Spanish and Portuguese, like
   the sidebar's "Play (space)". New tests: 1 starts a take and 1 again
   saves it, the keypad's 1 too, its repeats don't toggle, it doesn't
   turn the tab while other keys still do, Ctrl + 1 does, it's dead
   while a take plays back, and with the sidebar showing it starts the
   song with the take. See [Cam](cam.md#rec-key).

6. **In the mini player sidebar, to the right of files, add the delete
   button. So I can delete anything, especially the takes.** Each file
   in the play-along sidebar (in Cam, beside the Text view and on the
   file screen) now ends in a **Delete** button (a bin, its tooltip
   "Delete <name>", in English, Spanish and Portuguese), after the
   playing or followed mark; the text tab's row has none. It's the
   capture's list's Delete file, moved into one shared function
   (`deleteFile` and `mayDeleteFile`, `file_delete.dart`, which the
   list now uses too): the same question, the last file kept, and the
   same rules on who may delete what (on a capture shared to read, none
   of the owner's files). It's greyed while a take records, saves or
   plays back, and isn't in Cam's Premium preview or on a capture
   opened by its link. The file the sidebar's player had loaded, once
   deleted (from the sidebar or anywhere else), is let go of: it stops
   and the frame closes; a followed PDF or page closes its pane; Cam's
   Play has no take once its take is deleted. On a recording's file
   screen, the recording's own row has no Delete (the screen's own
   Delete deletes it and goes back). New tests: Delete at the right of
   a take's row, asking first, cancelled keeping it, confirmed deleting
   it and its file; deleting the song playing stops it; a followed PDF
   deleted closes its pane; a reader sees none on the owner's files;
   the file screen's own recording has none. See
   [Cam](cam.md#deleting-from-the-sidebar).
   From the review: on a capture shared to read, the sidebar now lists
   the reader's own files (their takes) after the capture's, not those
   published, so a reader deletes their takes there too (the known
   limitation that it didn't is gone from
   [contributions](contributions.md)); beside the Text view, the
   sidebar's Delete also stops the file if the list plays it (the list
   plays on in the Text view) and shows in the screen's progress bar,
   as the list's Delete does. New tests: a reader's take listed after
   the owner's files, the only one with Delete, deleted from their
   contribution with its file; a recording the list plays, deleted from
   the Text view's sidebar, stops.
   Merged with main's takes-last and Don't ask again: the takes' rows
   under **Takes** have Delete too (a reader's own takes listed there
   with the capture's, theirs first), and the sidebar's Delete asks in
   the shared delete confirm with **Don't ask again** (the list's "file"
   kind, or "contribution" for a reader's own), so a choice made in the
   sidebar or the list holds in both; its messages show at the top. A
   test that Don't ask again ticked in the sidebar skips the list's
   confirm too. See [delete confirmations](delete-confirms.md).
   From the merge's review: in Cam, the sidebar's Delete is now greyed
   too while "." saves a take for the next, until the next take has
   started, where between saving one and starting the next it was
   live (with Don't ask again ticked, the song could be deleted and
   the new take start without it). A test checks it's greyed then.
7. **take the takes be the last thing on the sidebar.** The play-along
   sidebar (Cam, the Text view, the file screen) now lists Cam's takes
   last, after the text tab, the files to play along and the PDFs or
   pages to follow, under a heading of their own, **Takes** (Spanish
   **Tomas**, Portuguese **Takes**), in the capture's order (Take 1
   first). Cam now marks the takes it saves (`take` on the page, kept
   when it's renamed, edited, cloned or published, and synced with it);
   takes saved before are recognised by their name as Cam gives it, in
   any of the app's languages ("Take 3", "Toma 3"), on videos. The file
   loaded first in the sidebar's player is still a song to play along
   with, not a take, unless the capture has nothing but takes. New
   tests: with a song, a link, a video, a PDF and takes (marked, renamed
   and an old one), the rows run text, songs, PDF, then the takes under
   Takes, and a song is loaded first; with only takes, the first loads;
   which pages count as takes and that the mark survives renaming and
   JSON; on a recording's file screen, the take comes after the pages
   and PDFs to follow. See [Cam](cam.md#playing-along-with-a-file) and
   the [file screen](event-screen.md#file-screen).
   Then, asked to **start them in reverse order, so that the most recent
   one is the first**: the takes are listed most recent first, and with
   only takes to play along, the most recent is the one loaded.
8. **When a capture is open in a view, and the browser refreshes, keep
   the same view and capture as it was.** The web app already meant to
   come back where the user was, but kept the place in the library's
   meta file, which on the web is only in memory: a reload lost it (and
   the captures themselves, until the first sync pass brings them down
   again), so it always opened on Home. On the web the place is now kept
   in the page's address, replaced at every move without adding history
   entries: `?tab=…&open=<capture>&view=text|files&file=<file>`, the
   site's base (`/app/`) and Flutter's fragment kept. At launch it waits
   for the library and, signed in, for the first sync pass to bring the
   capture, then opens it on its view (and its file); a capture a pass
   that works doesn't bring leaves Home quietly and drops out of the
   address (a failed pass, offline, keeps it waiting for the next). A
   capture's link still wins at launch, and its key leaves the address
   once a capture is open; a sign-in email's code leaves it too. Clone's
   copy is now the place while it's open (it was the original's). The
   apps keep the place on the device as before. Cam isn't kept (a reload
   comes back to the capture under it). New tests: the address reads
   back as written (base, port and fragment kept, bad IDs left out, the
   link's key dropped), a reload opens the capture on its Text view and
   its file, an unknown capture falls back to Home, moving around and
   Clone write the address, a link wins over it, and signed in it waits
   for the first pass, past a failed one. See
   [navigation](navigation.md#coming-back-where-the-user-was).
   Then, from review: the browser's Back, which shows the first history
   entry's address again (Flutter's history handling) before closing
   what's open, no longer brings back a capture's link and its key, nor
   an older place over a screen the place doesn't follow (Cam): the
   place is written over it at once, and a link stays in the address
   only while it's the one the page opened at and no capture has
   opened. Rotate, which gives the file a new ID, keeps it the place's
   file. A capture a reload is still waiting for no longer opens over
   where the user has moved on to (another tab, a new capture, a screen
   opened over Home); the place forgets it. New tests for each.
9. **Also in camre view make the "." button stop recording and start a
   new take.** In Cam, **.** (on the main keyboard or the keypad's
   decimal key) now saves the take being recorded as Stop does (added,
   named "Take n", its phrase passes kept, the message shown) and, once
   it's saved, starts the next take as Rec does. The song in the
   play-along sidebar stops at once, back at its start (its section's),
   and plays from there with the new take, after the count-in if it's
   on. Not recording, . starts a take as 1 does. It acts on the key
   down only, not with Ctrl, ⌘ or Alt (then it turns the tab as any
   key), and no longer turns the tab otherwise. While the take is saved
   for the next, Rec, Play, the camera switch, 1, . and Back do nothing,
   so a second press can't double up; if the next take can't start, the
   first is kept and a message says why. Rec's tooltip while recording
   is now "Stop (1) · new take (.)" (Spanish and Portuguese too). New
   tests: . starts a take, saves Take 1 and records again, the keypad's
   . too, held it doesn't repeat, Ctrl + . turns the tab, presses while
   saving are ignored, a failed start keeps the take, and with a song in
   the sidebar it stops at once and restarts from its start with the new
   take. Review fixes: Rec, 1 and . pressed again while a take starts
   (before the camera records) are ignored, where they started a second
   recording alongside the first (on the web, a corrupt take); and the
   keypad's decimal key is matched by where it is too, so on the web,
   where it types "," (Brazilian, German and most European layouts) and
   its logical key is the comma, it's still a new take, not a turn of
   the tab. Tests for both. See [Cam](cam.md#new-take-key).
10. **(Found in review) Device settings forgotten: on the web at every
    reload, and the count-in on the phones.** The library's device
    settings (its metas: Cam's Auto-pass, the count-in, Don't ask again,
    the sidebars' widths and the dictionary's turn, the language, the
    metronome) were kept in memory on the web, so every reload forgot
    them; and on Android, iOS and the desktop the count-in's meta was
    named `play-along`, which the apps' store refuses (`checkId`: letters
    and digits only), so it was never kept there. Now every meta name is
    in one list (`MetaNames`, `lib/library/meta_names.dart`), the
    count-in's renamed `playalong` (every other name already passed); the
    web keeps the device settings, and only them, in the browser's
    localStorage (`tabcam.meta.<name>`), falling back to memory silently
    where storage is refused; cloud sync's and cloud OCR's state, like
    the captures and their files, stay in memory there (a reload brings
    the captures down again). The web's store refuses the names the
    apps' store does, so a bad one fails in tests. Signing out and
    deleting the account keep the settings, as on the apps (they're the
    device's). New tests (`test/meta_names_test.dart`): every name passes
    `checkId`, the classes' names are the ones listed, `lib/` names metas
    only through `MetaNames`, the apps' store round-trips each, the web's
    store keeps the settings across a new store in a fake localStorage
    and nothing else, falls back to memory when storage throws, and
    refuses a bad name. A capture opened by its link has a library of
    its own, whose settings stay in memory (`PlatformEventStore.memoryOnly`),
    as on the apps: it neither reads nor changes the device's settings in
    localStorage, where it would otherwise have shared them with the
    user's library and disagreed with its in-memory copy (tests in
    `test/meta_names_test.dart` and `test/public_capture_test.dart`). See
    [library](library.md#device-settings), [sharing](sharing.md),
    [delete confirmations](delete-confirms.md).
11. **let the user download as MP3 only the audio, or MP4 the entire
    video** — the user then chose the sound only as **M4A (AAC)** rather
    than MP3 (no MP3 encoder is bundled), in the video editor's Download
    menu only. Android (Media3 Transformer) and iOS (AVFoundation)
    already made MP4 and, for the sound only, M4A (`audio/mp4`): checked,
    unchanged. The web now makes them too: the video is recorded as MP4
    (`video/mp4;codecs=avc1.42E01E,mp4a.40.2`, then simpler MP4 types)
    where the browser can (Chrome, Edge, Safari), WebM only where it
    can't (Firefox), named by what was recorded; Chrome's MP4 says its
    length and seeks. The sound only, still mixed offline, is encoded as
    AAC by WebCodecs' AudioEncoder and written into an M4A by a small
    muxer in Dart (`m4a.dart`, no library added), its edit list cutting
    the encoder's delay (measured once) so it's as long as the kept
    part; without the AudioEncoder, MediaRecorder records it as AAC as
    it plays (an older Safari); a WAV only where AAC can't be made
    (Firefox). Safari 26's AudioEncoder describes its AAC as a whole ES
    descriptor (Apple's magic cookie), from which the M4A takes the
    AudioSpecificConfig (as it was, the file played nowhere), and its
    delay is taken as Apple's 2,112 samples, not measured; every M4A
    also has a `roll` sample group, as Apple's MP4s do, so Safari and
    AVFoundation cut only the edit list's delay (checked in Chrome,
    WebKit, Firefox, AVFoundation, `afconvert` and FFmpeg). Recording
    the sound as it plays starts its AudioContext at Download's tap,
    before the slow decoding, and falls back to a WAV if the browser
    still won't play it. The track's volume goes into every output. The menu says
    each format: "The video (MP4)", "The video without sound (MP4)",
    "The sound only (M4A)" (Spanish and Portuguese too), "(WebM)" and
    "(WAV)" where those are what the browser makes. A video the edit
    doesn't change downloads as it is when it's already MPEG-4 (`.mp4`,
    `.m4v`; in Firefox too) or in the format made here (a WebM where
    WebM is recorded); made again otherwise (e.g. a WebM take in
    Chrome). New tests: the recorder types' order and fallback, files
    named by format, the M4A's boxes (`ftyp` M4A,
    `moov`/`trak`/`mp4a`/`esds`, sample tables, edit list, `roll`
    group, `mdat`), the AudioSpecificConfig taken from Safari's ES
    descriptor, the menu's labels and file names, which unchanged
    videos are kept as they are; the browser test (Chrome) checks the
    video is an MP4 that says its length, the sound only an M4A as long
    as the kept part with the track at its volume, the recorder and WAV
    ways, and a WAV when the recorder's sound won't play. See
    [video edit](video-edit.md).
12. **Make sure that when recording, in the camera view, adequate
    priority is given to the recording process, so that it don't
    damages the audio. The audio recording is the most important
    thing.** Cam now records a take's sound as a musician wants it and
    makes way for it while it records (new
    [`take_priority.dart`](../tabcam_app/lib/capture/take_priority.dart)).
    Web: the camera opens without sound and the take recorder opens the
    microphone itself when Cam opens, kept open, with echo cancellation,
    noise suppression, automatic gain and voice isolation off (they took
    out the song playing along, treated held notes as noise and pumped
    the level), stereo and 48 kHz where there are; the take's sound at
    192 kbps (was the browser's default), its video at 5 Mbps, VP8 before
    VP9 (both encoded in software in Chrome, VP9 at several times the
    cost; H.264, maybe hardware-encoded, not taken: Firefox and Safari
    don't play it in a WebM, and an MP4 take is a change of its own),
    and the tab drawn into it at most 30 times a second (was every
    display refresh, up to 120). With no microphone (refused or
    missing) Rec now records nothing and says why ("No take without its
    sound: …"); before, the camera's `getUserMedia` failed and Cam
    didn't open, and with the camera opened without sound a take would
    have been silent. Should the tab recorder fail, the camera's own
    recording gets the microphone's track (it would have had no sound). iOS: the
    camera's sound at 128 kbps (was the encoder's default); the
    microphone joins the camera when Cam opens (was as the take started,
    losing its first moments and changing the audio route under the
    song), and a new method channel `tabcam/audio` sets the audio
    session for it then and as each take starts: play and record in the
    `videoRecording` mode (the microphone by the camera, no voice
    processing), mixed with others with no ducking, 48 kHz preferred;
    its mode goes back to the default when Cam closes. A take played
    back in Cam now mixes with others (it took that away on iOS, so the
    next take stopped a song in another app; on Android it took the
    audio focus). While a take records, head gestures look about 7
    times a second instead of 10, and cloud sync starts no pass (one
    asked for runs 2 s after the take ends, so the **.** key's next
    take isn't shared with the upload of the one before). With head
    gestures off, a take streams no camera frames to the app (they
    were streamed and dropped; on iOS each is copied on the queue that
    writes the take's sound); with them on, every frame still crosses
    (the plugin streams no fewer). The list's video thumbnails open
    their players mixed with others (the capture's screen, under Cam,
    made the new take's as it was saved and so took "mixed with others"
    from the session again, maybe during the next take). **Android's
    take sound is unchanged**: still the camcorder source with the
    maker's gain and noise processing; recording it separately in
    native code (`AudioRecord`, `UNPROCESSED`) is what would change it,
    not done here. New tests: the web's microphone constraints, bitrates and formats, the
    tab drawn at 30 a second whatever the display, the iOS session set
    on iOS only (and a failure only logged), Cam on iOS preparing the
    sound when it opens and again at Rec, head gestures told when a
    take records, the take played back mixed with others, sync held
    during a take, no frames streamed in a take with gestures off, Rec
    refused without a microphone, the camera alone given the
    microphone's sound (or refused without one), a video thumbnail
    mixing with others, and, in Chrome, the recorder asking for the
    microphone without processing, a refused microphone giving no sound,
    and a microphone's track lent to the camera's stream once. See
    [Cam](cam.md#recording-comes-first).
13. **(Editor redesign, step 1 of 11) Captures keep fields a newer app
    wrote.** The user asked for a new video editor: the take's own sound
    and the song played along with on two lanes, mixed, each with its
    volume and mute; the tab shown as a layer over the video instead of
    burned into the take; a two-line title (the song and artist) fading
    in; and a small "Recorded by TabCam" watermark, which only Premium
    users can turn off. It ships in 11 steps; this first one adds nothing
    visible. A page's details and a video's edit now keep the JSON keys
    this version doesn't know (`extra` on `EventPage` and `PageEdit`,
    `lib/library/json_extra.dart`) and write them back after the known
    ones, which win; renaming, editing (`setPageEdit`), rotating,
    replacing, publishing and cloning a page carry them (a clone copies
    them as they are), and so does the video editor, even through Reset
    (the edit then stays, as the whole video, and downloads as the video
    itself). Known keys are read and checked as before and are never
    taken from `extra`; only plain JSON, at most 32 levels deep, is kept.
    So the take log and the new editor's settings that later steps add
    survive an older app re-saving the page, provided this one ships at
    least a release before takes stop being burned in. Tests
    (`test/keep_unknown_keys_test.dart`, `test/video_edit_test.dart`):
    round trips, every rebuild path, clone, publish, known keys winning,
    values that aren't JSON. See [library](library.md#events) and
    [video edit](video-edit.md).
14. **(Editor redesign, step 2) One render plan for Download (same output
    as today).** Download and the players now work from one description
    of a video's edit, the render plan (`lib/capture/render_plan.dart`,
    pure Dart, derived from the edit, never stored): the input and the
    part kept, the format and whether the picture goes in, the video's own
    sound at a volume or none, and the song lane (the track's file and
    volume, and its clips in output time, cut to the kept part), and
    whether it's a passthrough (the whole video as it is, already in the
    format made: then the file is saved as it is, which replaces
    `VideoEdit.changes`; `VideoEdit` is gone, its shortest length is
    `PageEdit.minLength`). Today's edits give the same output as before:
    Original keeps the own sound, None neither lane, New track one clip
    where `trackSpan` puts it; the video without sound is the same plan
    with neither lane; the sound only has no picture. The method channel
    `tabcam/video_edit` has a `render` method taking the plan (own and
    song lanes, a list of clips) in place of `edit`'s flat arguments, on
    Android (Media3: the own sound through a gain, the song a sequence of
    gaps and clips) and iOS (AVFoundation: the clips inserted where they
    start, the volumes through an audio mix), and the web renderer takes
    the plan directly (its song plays in its clips, so a track trimmed at
    its end now stops there instead of playing on to the video's end; the
    sound only mixes each clip offline). The phones now report progress
    every quarter of a second (`Transformer.getProgress`, the export's
    `progress`), so their progress bar says how far along it is. The
    preview (`EditedPlayback`) plays the same plan, finding the song's
    place with the shared `songAt`; the file screen's player finds the
    track's length as the editor does (`mediaLength`: the player's, else
    the editor's, as for a take the browser recorded, else the end the
    edit keeps for the track), so such a track still plays there. Found
    by running the iOS renderer's
    smoke test against macOS's AVFoundation: a render with a track failed
    (the code on main too), as the track's asset was let go before the
    export finished; it's now held until then (still to be seen on an
    iPhone). Layers and fades come in later steps.
    Native smoke tests were added: an XCTest (`ios/RunnerTests`) and an
    Android instrumented test (`android/app/src/androidTest`, with a 2 s
    made-up clip and tone) render a trimmed plan with a song clip, the
    sound alone, and refuse a plan with nothing to make. Tests
    (`test/render_plan_test.dart`, `test/video_edit_test.dart`,
    `test/web_video_editor_test.dart`): every `trackSpan` case as plan
    clips, clips cut to the kept length, `songAt`, passthrough only for an
    untouched video in the format made, the channel's arguments and
    progress, the plans the editor's Download renders, the file screen
    playing a track whose player can't say its length, and in Chrome the
    plan rendered with several clips and a track trimmed at its end. See
    [video edit](video-edit.md#the-render-plan).
15. **(Follow-up) Android: the take's sound recorded without the phone's
    processing.** Following item 12 ("make sure that when recording, in
    the camera view, adequate priority is given to the recording
    process, so that it don't damages the audio. The audio recording is
    the most important thing"), which left Android's take sound as the
    camera plugin records it (CameraX's camcorder source, with the
    maker's gain control, noise suppression and limiter; no source or
    bitrate to set). Now on Android the app records it itself: when Cam
    opens, it asks for the microphone and opens it with `AudioRecord`
    (the `UNPROCESSED` source where the phone has it, else
    `VOICE_PERFORMANCE`, else `MIC`; 48 kHz stereo where it can), tried
    once, and the camera opens without sound; failing that, the camera
    records the sound as before. Rec starts the sound before the camera
    (read on an urgent-audio thread, encoded to AAC at 256 kbps on
    another); Stop stops the camera, then the sound, and puts the sound
    into the camera's MP4, both copied as they are, in step: the sound
    before the video's start (told by the camera's start, the sound's
    by the system's timestamps) is dropped as it's encoded, so its first
    frame is the video's. Then the tab is burned in as before (copying
    the sound). The camera plugin, which would open the microphone with
    the camcorder source even with its sound off (and so bring that
    processing back), sees the microphone refused while its recording
    starts (`MainActivity.checkPermission`). A take whose sound didn't go
    in is saved without it, and a message says so; one whose sound
    stopped early or is all silence, with a message too. New files:
    `TakeSound.kt`, `TakeMux.kt`, `TakeSoundMath.kt` (the pure
    arithmetic, kept apart for JVM tests), `lib/capture/take_sound.dart`; `RECORD_AUDIO` declared in
    the app's manifest too. Tests (fake channel): the camera opened
    without sound, the sound started before the camera and stopped after
    it, the take saved being the one with the sound (then burned), the
    . key's next take the same, the microphone closed with Cam; the
    camera recording the sound when the app can't; no take when the
    sound doesn't start; the sound dropped when the camera doesn't
    start; the take kept with a message when the sound isn't put in or
    has a problem; `TakeSound`'s replies. Built (debug APK), **not yet
    tried on a phone** (none was connected): the step (a clap test,
    with the two video starts logged at Stop), the source a phone gives
    and the AAC encoder's priming are to check there. Then, from the review: the
    sound kept in step through the take (a timestamp each second; lost
    frames put back as silence, with a message, and a microphone clock
    off its rate made up a frame at a time), where before only the
    start was put in step and the sound could slip by tens of ms over a
    long take; an encoder failing mid-take no longer leaves the queue
    growing till Stop (it's still emptied); and the microphone refused
    at the app's prompt but allowed at the camera's own (which asks
    again) now gets the app's sound for the takes, not the camera's
    processed one (`prepare` again, without asking). JVM unit tests
    added for the native arithmetic (`android/app/src/test`,
    `TakeSoundMathTest`, junit). See
    [Cam](cam.md#recording-comes-first).
16. **(Editor redesign, step 7) Two audio lanes: the take's own sound and
    a song, mixed.** The video editor no longer chooses one sound
    (Original, None or New track): the video's own sound and a song are
    two lanes on one time axis, both heard, mixed, each with its volume
    and Mute at its left. The screen now has a ruler (tapped or dragged,
    the preview goes there; it replaces the preview's scrub bar), the
    **Take** lane (the whole video, the part kept bright, its grips the
    trim, which replaces the Trim section; the song stays put along the
    video and is cut with it) and the **Song** lane (a dashed "Add a
    song" until one is picked; the picker lists the capture's videos
    and takes too now; dragged, trimmed by its ends, ⋮ Change or
    Remove), with a playhead across them; for a video Cam didn't record
    they read "Video sound" and "Track". Start here and End here moved
    to the row under the preview; the song's details (its name and the
    tenth-of-a-second nudges) sit under the lanes; the "kept, not
    applied" hint moved behind ⓘ in the app bar. **Mute keeps the
    level** (it used to set it to 0%, and an edit reopened at 100%).
    The edit is stored as version 2 (`v: 2`): new keys `ownVolume`,
    `ownMuted`, `songMuted` and `song` (`manual`, `off`; `auto` is
    reserved for the song lined up by itself, a later step; absent with
    a `trackId`, as a later version writes a song that's the page's
    default, it reads as `auto`, the track keys' one clip, and stays
    absent when written back), beside the
    old keys, which keep their meaning; `sound` is still written for
    older apps, worked out from the lanes (`track` when only the song
    is heard, `none` when neither is, `original` otherwise). An edit
    from before is read by its old `sound` (Original keeps a picked
    track as a muted manual lane, None mutes both, Track mutes the own
    sound) and downloads as before; an edit whose `sound` an older app
    changed since is read with that app's meaning for the lanes, its
    levels and newer keys kept. `PageEdit` has one `copyWith` (in place
    of `withTrackId` and `withTrackVolume`), its `==`, `hashCode` and
    `toString` from one list of fields; Reset now gives no edit at all
    (the song taken out; after Remove, the explicit `song: off` keeps
    Reset on). A song of unknown length holds back Download only while
    it's heard (a muted one is left out of the download). On a take,
    the picker and the song's details say "song" ("Pick a song", "The
    song starts…", "… of the song"), as its lane does; "track" on other
    videos. The preview (`EditedPlayback`) plays the own
    lane at its level and keeps a muted lane at 0 (muting re-seeks
    nothing), and every 2 seconds seeks the song back when it's drifted
    more than 150 ms. The web renderer mixes both lanes offline first
    (the same mix the sound only uses; 22.05 kHz past 8 minutes) and
    plays the mix into the recording, the muted video following its
    clock (its speed nudged to 0.98–1.02 while more than 40 ms off);
    as `decodeAudioData` decodes whole files, a file over 8 minutes is
    decoded at 22.05 kHz, and a video over 16 minutes, or one whose
    sound won't decode, has its own sound streamed from the playing
    video (through its gain) instead of decoded, so a long take trimmed
    short neither runs out of memory nor loses its sound unsaid; the
    sound only, with nothing to stream from, fails with the browser's
    reason when the own sound won't decode. Android and iOS already
    mixed both lanes from step 2's plan. The
    fades in and out (3 s by default, configurable, the picture from
    and to black and both lanes ramping with it) come in a later step:
    each lane's level is one level throughout for now. Tests
    (`test/two_lanes_test.dart`, `test/video_edit_test.dart`,
    `test/render_plan_test.dart`, `test/web_video_editor_test.dart`):
    each old form read and downloaded as before, `sound` worked out
    from the lanes, an older app's change winning with the levels and
    newer keys kept, mute keeping the level through JSON, every field
    round-tripped and counted in `==`, `EditedPlayback` with fake
    players (the own level, 200 ms of drift re-sought, 100 ms let be, a
    level change seeking nothing), and on the screen two volume
    controls with their own keys, the picker's videos and takes, muting
    both lanes turning Sound only off, the Take grips trimming both
    lanes, Remove keeping `song: off`, Reset giving no edit, and both
    lanes fitting at the largest text size on a phone and a wide
    screen; in Chrome the offline mix is the sum of the lanes to the
    sample, the own lane's level reaches the video, streamed too, and a
    video without sound renders with its song (its sound alone fails).
    See
    [video edit](video-edit.md).
17. **(Editor redesign, step 3) Cam keeps a take log: tab marks, necklines
    and lag.** Each take Cam saves now keeps a log on its page
    (`takeLog`, `EventPage.takeLog`, `lib/capture/take_log.dart`, JSON
    v1), written once as it's saved: the necklines it showed (each text
    once, so later changes to the capture's tab change nothing) and every
    turn of the tab as it came (Auto-pass off, tab hidden, back to the
    same text: all kept; the bands and the take's phrase passes are
    worked out as before); whether the tab is in its picture (`burned`:
    true when drawn in by the web recorder or burned in on the phones;
    false with no tab, the web recorder's fallback to the camera alone,
    or a failed burn); the lag between the file's start and the take's
    clock (`lagMs`, with `lagFrom` and the raw readings `lagRaw`: on the
    web the MediaRecorder's `start` event, which `start()` now waits for,
    at most a second; on the phones the middle of where the start call's
    and the stop call's bounds agree, the file's length read from the
    MP4's index, `lib/capture/mp4_length.dart`); and an empty `song`, for
    a later step. It syncs, publishes and goes into contributions with
    the page; a clone's names the copy's songs; replacing the page's file
    drops it. The phones' burn now places each band at its time in the
    file (the turn's time plus the lag), so the burned tab, Play and the
    editor's later tab layer agree. **Play** in Cam now plays the
    capture's last take (also after reopening Cam), its necklines turning
    as its log says, with the lag; a neckline the tab no longer has shows
    as it was; on a tab with the same neckline twice, the take just
    recorded turns to the copy that showed, as before (Cam keeps its
    lines), and an older one to the copy nearest the one before. Nothing
    else visible changes. Tests
    (`test/take_log_test.dart`, `test/play_along_test.dart`,
    `test/keep_unknown_keys_test.dart`, in Chrome
    `test/web_take_recorder_test.dart`): unfiltered turns, de-duplicated
    necklines, JSON round trips and lenient reading, the lag's midpoint
    and its fallback, a made-up MP4's length, the log saved burned, not
    burned, with no tab and from the web recorder, kept through rename,
    restart and clone, an older take's necklines on Play after Cam
    reopens, and a tab with a neckline twice played back on the right
    copy. See [Cam](cam.md#what-a-take-keeps),
    [library](library.md) and [video edit](video-edit.md).
18. **"parsing text from multiple files makes sure to add dividing line in
    the text indicating the file switch. Preferably with the file name, in
    the beginning."** A text tab read from two or more files (photos,
    PDFs) with tab now has a divider at the start of each file's part,
    the first's too: `―― <name> ―――…` (U+2015 bars, 40 characters in
    all), the name the file's in the capture's list (its title, else
    "Page 2", "PDF 1"), on one line and cut to 60 characters with `…`
    (`lib/recognition/file_dividers.dart`; `fileLabel` moved to
    `lib/library/file_label.dart`). One file, or one of several with tab,
    gets none. Every path: the device's reading (each photo now read on
    its own), Read again, Rescan, Premium's PDFs read here, and the
    cloud's per-file results, joined on the device with the doubts moved
    past the dividers (no server change, nothing to deploy). Nothing
    reads a divider as tab: `isTabLine` (so the editing tools and
    overtype), Fix's `reformatTab`, Cam's necklines (no neckline of its
    own, none heads with it, so auto-pass's numbers count staves only),
    and the cloud's auto-correct parse (a `―` line is text; a test
    added there). The file list's text entry shows the first line past
    the dividers; Copy, sharing, the download and previews keep them.
    A PDF's pages stay one file (no divider between them); a renamed
    file's divider keeps the old name until read again, and so does an
    unnamed one's ("Page 1" is its place) after the pages are reordered,
    deleted or added, since the device doesn't read a text again for
    that. Tests
    (`test/file_dividers_test.dart`, `test/auto_reader_test.dart`,
    `test/cloud_ocr_test.dart`, `test/pdf_reading_test.dart`,
    `test/hide_images_test.dart`,
    `tabcam_locr/tests/test_autocorrect.py`). See
    [tab recognition](tab-recognition.md#several-files),
    [cloud OCR](cloud-ocr.md#in-the-app), [Cam](cam.md),
    [auto-correct](autocorrect.md) and [hidden images](hidden-images.md).
19. **(Editor redesign, step 4) Layers in the editor and Download,
    starting with the tab.** What's drawn over a video is now a list of
    **layers** in the render plan (`PlanLayer`: a look the app draws,
    shown from–to in the output, an opacity reached over a fade-in from
    its start, and an anchor, top left, bottom right or along the whole
    bottom, sized in fractions of the frame's short side so no one but
    the renderer needs the frame's size). The first is **the tab**: on
    a take whose log has its tab and says it isn't in the picture
    (`burned: false`), one band per neckline from the log's turns,
    mapped through the lag and the trim (cut to the kept part), its
    text the log's own copy; `PageEdit.tab` (written `tab: false` only
    when turned off). The editor has an **On the video** row with a
    **Tab** chip (on by default; off and disabled on a burned take or
    one from before take logs, in a tooltip saying why, shown on a
    tap, "This take has the tab in its picture" or "This take is from
    an earlier version: its tab can't be drawn over it", a `Tooltip`
    around it since a disabled chip shows none of its own; none on
    other videos or a take without a tab, a take from before the logs
    counting as one when its capture's tab has no necklines). One
    drawing serves the preview and the file (`lib/capture/edit_layers.dart`: each look
    a picture, painted over the preview by `EditLayers`, which follows
    the player with the frame clock between its reports, restarted only
    by a new place, not by its volume or buffering notices, and made a PNG
    for Download); the file screen's player draws them too, also with
    no edit (an edit of null now means the defaults, a take's tab
    included, so Download renders it rather than saving the file as it
    is). All three renderers draw layers with fades and anchors: Android
    an `OverlayEffect` with one `LayersOverlay` per kind (alpha through
    `setAlphaScale`, the first frame's time as the output's 0), iOS a
    video composition with Core Animation layers (moved over from the
    burn's code; the song lane's clips cut to the video track's kept
    part, as the take's own sound is, so the composition never outlasts
    its instruction), the web on its canvas with `globalAlpha`. A
    `--dart-define=TABCAM_TAB_OVER_BURNED=true` build draws the tab over
    burned takes too, to check on each platform that the drawn bands sit
    over the burned ones. Cam still burns the tab in (the next step
    stops it), so for now only a take whose burn failed shows the chip
    on. Tests (`test/edit_layers_test.dart`, `test/two_lanes_test.dart`,
    in Chrome `test/web_video_editor_test.dart`; JVM `EditLayersTest`;
    the Android instrumented and iOS XCTest render tests gained a layer
    case, compiled, not yet run on a device): bands through a start trim
    (marks at 0, 4.21 and 8.38 s from 3 s: 0–1.21, 1.21–5.38, 5.38–end),
    the lag, a same-line repeat and an end trim; the log's text after
    the capture's tab changed; the chip only for an unburned log, Tab
    off stored and out of the preview and the plan, disabled for burned
    and older takes with its why in a tooltip, none for an older take
    whose capture has no tab; the file screen's layers; the painter
    following the player, carrying on through volume and buffering
    notices; anchors and fades; a band drawn in a browser's render while
    it shows and not after. See [video edit](video-edit.md#layers) and
    [Cam](cam.md#what-a-take-keeps).

## 2026-11-12

1. **(Editor redesign, step 3, review fixes) Cam's take log written back
   as it came; Play waits safely for a take to open, and skips one the
   device can't play.** A take's log read from the capture's details is
   now kept whole and written back exactly as it came when its page is
   saved again (renamed, edited, published, cloned): before, it was
   rebuilt from the fields this version reads, so a newer app's
   `lagFrom`, fields inside the tab, a turn or a song segment, and
   values it couldn't read were dropped. A clone only renames the pages
   the log's song segments name, those this version can't read too
   (`TakeLog.toJson`, `withPages`). In Cam, while the take Play plays
   opens (a take from another device whose file is still downloading),
   Play shows Stop, which lets it go, and Rec, 1 and . wait: before,
   a take could start and the old one then play into it, Rec greyed
   until it ended. On iOS Play passes over a WebM take (recorded in
   Chrome or Firefox), which its player can't play, for the last one it
   can (`takePlaysHere`). Tests (`test/take_log_test.dart`,
   `test/play_along_test.dart`): a newer app's log through a rename and
   a clone; Rec, 1 and . waiting while a take opens, Play letting it go;
   on iOS, Play greyed with only a WebM take and playing the MP4 before
   one. See [Cam](cam.md#what-a-take-keeps) and [library](library.md).

2. **(Editor redesign, step 5) Cam stops burning the tab into takes.**
   A take is now saved at once as the camera recorded it, with no tab
   in its picture and no second encode: `_burn`, the "Adding the tab to
   the video…" card, the `tabcam/take_overlay` channel
   (`take_overlay.dart`, Android's `TakeOverlay.kt`, iOS's `TakeOverlay`
   and `TakeOverlayBurner`) and the strings `camAddingTab`,
   `camNoOverlay` and `camRecordingNoTab` (en, es, pt) are gone. Every
   take's log is saved with `burned: false`, so the editor's Tab chip
   is on and draws the tab in its preview, the file screen's player and
   its Download (step 4); Cam's Play follows the log as before. On the
   web, `WebTakeRecorder` records the camera preview's own video track
   and the microphone's straight into MediaRecorder (no canvas, no
   per-frame drawing, nothing frozen while the browser's tab is
   hidden), keeping the microphone's settings, bitrates and formats;
   `start()` takes no neckline, the recorder's interface moved to
   `take_recorder.dart`, and `TakePriority.webFps`/`frameDue` went with
   the canvas. Should the recorder fail, the camera plugin's own
   recording (with the microphone lent) is the same take, so no message
   is shown. On Android the take's sound is still put in (`TakeSound`'s
   remux) and that file is the take. On iOS the take's codec is asked
   for as it's saved (`take_h264.dart`, methods `codec` and `h264` on
   `tabcam/video_edit`): H.264 is kept as it is, anything else (HEVC) is
   exported once as H.264 through the editor's renderer, nothing drawn
   ("Saving the take so every browser plays it…" meanwhile; should it
   fail, the take is kept as recorded and "The take was saved as the
   camera recorded it, which some browsers can't play: …" says so).
   The file list's play buttons, the play-along sidebar and the list's
   Download and Download all keep using the raw file, now without the
   tab; the editor's Download makes the finished video. Tests
   (`test/play_along_test.dart`: a take saved with no burn call, no
   "Adding the tab" card, the camera's file as it is and
   `burned: false`, on the phones, with Android's sound and from the
   web's recorder; iOS's H.264 kept, HEVC converted with its card, and
   the conversion failing; `test/take_h264_test.dart`; the band tests
   moved to `test/take_log_test.dart` and `test/edit_layers_test.dart`;
   in Chrome `test/web_take_recorder_test.dart`: the take's frames the
   camera's, top to bottom, no band, the microphone's settings kept; a
   RunnerTests case and a Mac harness of the iOS conversion). See
   [Cam](cam.md#the-tab-with-the-take), [video edit](video-edit.md) and
   [platforms](platforms.md).

3. **(Editor redesign, step 6) Title and watermark on the video (Premium
   removes the watermark).** The video editor's **On the video** now has,
   for every video, a **Title** ✎ chip and a **Watermark** chip beside a
   take's Tab. The title is on by default with the capture's name
   (`captureTitleLines`: the title, a copy's " (copy)" left off, and the
   artist; with no artist, "Blue Riff by Made-up Band" or " – " / " - "
   split in two; the name the app gave a capture, "Tab 2026-11-11 10:00",
   is no title, the chip then saying + Title); ✎ or a tap on the title in
   the preview opens its two lines (80 characters each), **Use the
   capture's name**, **No title** (off, the text kept) and **Done**, in
   place of the chips on a phone; on a wide screen (840 points and more)
   On the video is a side panel with the fields always under its chips.
   Typing shows in the preview at once (the title unfaded while it's
   edited) and never seeks the song again. The title is drawn at the top
   left, white with a soft shadow on a 35% black box (Roboto Medium at 5%
   of the short side, the second line Regular at 80%), **fading in over
   the kept part's first 3 s, then staying to its end** (the user's
   decision). The watermark reads **"Recorded by TabCam"** on takes and
   **"Made with TabCam"** on other videos (es "Grabado con" / "Hecho
   con", pt "Gravado com" / "Feito com"), small, white at 60%, at the
   bottom right, lifted above the tab's tallest band in the output; both
   are on by default, and **only Premium removes either**: the chip is a
   toggle for a user with Premium now, or in a build without the
   service, and otherwise locked on, a tap opening the Premium card in a
   sheet ("Premium removes the watermark"); a late Premium answer
   unlocks it in place. The rule is applied in `RenderPlan.of` for the
   one downloading, at Download (`watermarkUnlocked`): `watermark: false`
   from a Premium user still downloads with it for a collaborator
   without Premium, and when Premium isn't known. `CloudOcr.premiumNow`
   is the service's answer, or its last one for the same account kept on
   the device (meta `premium`, a week at most) while it can't answer.
   `CloudOcr` is handed EventScreen → FileScreen → VideoEditScreen. The
   edit keeps `title` (`{on, lines}`, absent for the capture's name) and
   `watermark: false`; a fresh video's edit stays none and Reset off,
   but Download makes the file (the watermark), so a video downloads as
   it is only with the watermark off and no title. The file list's
   Download and Download all keep giving the raw file (the user's
   decision: the editor's Download makes the finished video). The file
   screen's player draws a take's tab and the title, as the plan has it,
   but not the watermark, which is the downloader's (their Premium) and
   only the editor's preview and Download show. Title lines are cut at
   80 characters as a person counts them (`clipChars`: grapheme
   clusters, as the fields' `maxLength` counts, so an emoji is never
   split). A clone's copy opens with `CloudOcr` too, so its Text, Cam
   and watermark stay locked without Premium. Roboto Regular and Medium ship
   with the app (`assets/fonts`, Apache 2.0, the family `TabCamRoboto`).
   Layers gain `liftW` (a fraction of the frame's width, what a band's
   height goes by), read by Android's `LayerLayout` and iOS's
   `Layer.rect`, so the watermark sits above the bands whatever the
   frame's shape. Tests (`test/title_watermark_test.dart`: the default
   title, the fade at 0, 1.5 and 3 s after a start trim, the watermark
   rule, the lift, the pictures' heights, Premium kept a week per
   account, typing without a song seek, No title keeping the text, the
   phone's fields, the locked chip and a late unlock, the largest text
   size on a phone and a wide screen; passthrough tests in
   `test/video_edit_test.dart` now turn the watermark off; JVM
   `EditLayersTest` and an XCTest case for `liftW`). See
   [video edit](video-edit.md#layers) and
   [TabCam Premium](cloud-ocr.md#in-the-app).

4. **(Editor redesign, step F) Fade in and out, 3 s by default and
   adjustable: the video from and to black, both sounds with it.** Asked
   after the plan: "add a fade-in and fade-out by default 3 seconds
   configured by the user. For the video track, fade to black." The edit
   keeps `fadeInMs` and `fadeOutMs` (written only when not 3000; read
   within 0 and 10 s); absent, 3 s each, so edits kept before this step
   get the fades too (decided: they were asked for by default, nothing
   is made until Download, and the watermark already changed what older
   edits download as). The render plan carries `fadeIn` and `fadeOut`,
   each at most half the kept part (`PageEdit.fadeWithin`), and one
   level function (`Fades.levelAt`: straight lines up from 0 over the
   fade in and down to 0 over the fade out; before the start and past
   the end as at the nearest end, so a fade set to 0 cuts hard and never
   turns a frame drawn a little past the kept part black, in Dart and
   Kotlin alike); a plan that fades is never a passthrough. **On the video** gets a **Fades** chip (on by default;
   tapped, both none or back as they were) whose tune button opens two
   sliders, **Fade in** and **Fade out** (0 to 10 s by tenths, at most
   half the kept part, the length beside each), **No fades** and
   **Done**, in place of the chips on a phone and always under the
   title's fields on a wide screen; the Take lane draws the fades as
   ramps at the kept part's ends. The preview paints the black over the
   picture and its layers while it plays (paused, the frame as it is, so
   a trim shows where it cuts) and ramps both players' volumes at each
   tenth-of-a-second check (and before Play starts); the file screen's
   player leaves the fades out, as it does the watermark. Download: the
   web draws a black `fillRect` over each frame after the layers, and the
   offline mix goes through one more gain ramped with
   `linearRampToValueAtTime` (a streamed own sound's gain set each
   frame); Android adds a `FadeOverlay` (a black bitmap scaled to the
   frame, its alpha in 64 steps) over the other overlays and a
   `GainProcessor` with `DefaultGainProvider`'s linear fades on the
   composition's mix (`Composition.Builder.setEffects`); iOS adds a black
   `CALayer` with a linear opacity `CAKeyframeAnimation` over the layers
   (the video composition made for fades alone too) and
   `setVolumeRamp` in and out on each audio track's mix input. The sound
   only (M4A) and the video without sound fade the same. The channel's
   `render` takes `fadeInMs` and `fadeOutMs`. Strings in en, es and pt.
   Tests: `test/fades_test.dart` (the level, the edit's keys and limits,
   the plan and its channel arguments, the black painted, the preview's
   volume ramp with fake players, the chip, the sliders on a phone and a
   wide screen, the largest text size, Reset, the file screen's player);
   passthrough tests elsewhere now turn the fades off too; the browser
   test checks the offline mix is the plain one ramped, to the sample, and
   a faded video's first frame dark; the JVM `EditLayersTest` (the levels,
   the 64ths, the channel's keys), XCTests (keyframes, volume ramps, a
   rendered fade) and an Android instrumented case (a rendered fade, its
   sound only). See [video edit](video-edit.md#fades).

5. **"In the editor, when editing the final clip, let the user change the
   size of the tab in the video. The transparency, the colors, customize
   a little bit. Make the UX really nice."** The tab's bands over a take
   get a style, kept with the edit (`tabStyle`: `size` 0.5–2, the
   background's `opacity` 0–1, `colors` `dark`/`light`/`gold`/`brand`,
   each written only when not the default; absent, the bands look as
   they always did). **On the video**'s Tab chip gets a palette button
   ("Change how the tab looks"), and, on a phone, a long press on the
   band in the preview opens the style too (a tap on the band still
   plays or pauses, as anywhere on the picture): on a phone in place of
   the chips, as the title's fields and the fades' sliders are; on a
   wide screen always under the fades' sliders. It has **Size** (50%–200%
   by 5%, offering only the sizes that change the band over the video:
   from the smallest that reads on its frame, 90% on a portrait one, to
   the largest at which a band still grows), **Background**
   (0%–100% by 5%, 70% by default), **Colours** (four swatches drawn as
   little bands: White on black, Black on white, Gold on black, Black on
   gold), **Default style** and, on a phone, **Done**; the preview draws
   each change as a slider moves, and a change turns the tab on. The
   style is drawn into the band's picture (`BandLook` carries it;
   `TabLayout` lays it out): bigger text never wider than the band nor,
   grown, higher than 40% of the frame, nor smaller than reads on the
   frame (its text against the frame's short side, as at 50% on a 16:9
   one); the text always opaque and outlined in the background's colour
   as the background fades below 70%, the outline fully opaque from 50%
   down. Bands are now drawn as wide as the video's frame (1280–4096
   pixels; `RenderPlan.of`'s `frame`, from the player), so no renderer
   scales the text up; the web, Android and iOS get the styled band as
   its image, as before, so their renderers are unchanged. The watermark
   rises above a grown band. Strings in en, es and pt. Tests:
   `test/tab_style_test.dart` (the keys, their bounds, old edits, the
   plan's looks, the frame's width and bound, the watermark's lift, the
   painter's heights, opacities, colours and outline by pixel, the
   channel's images, the smallest size on each frame's shape, the Size
   slider's range, the panel on a phone and a wide screen, a tap (play
   or pause) and a long press (the style) on the band, the largest text size on a 360-point phone, Reset, the file
   screen's player). See [video edit](video-edit.md#layers).

## 2026-11-13

1. **"Text recognition of handwritten tabs is still very poor and
   inaccurate. What could we do to improve it? Check the ones that are
   marked as Verified in the system, already marked a couple."** No code
   change: a measurement. The two captures marked Verified (scanned
   handwritten pages in marker) were fetched with the cloud's stored
   readings of them and scored fret by fret: the cloud OCR had 71% and
   62% of the frets right (phantom notes from the string numbers and
   the marks at the staves' ends, 10, 12 and 13 misread, notes missed),
   and no bar line, slide or slur. Read whole by a vision model with one
   prompt, Claude Opus 4.6 and Sonnet 4.6 (the ones Bedrock gives this
   account) do no better, putting right digits on wrong strings; Claude
   Opus 5.5 and Sonnet 5.5 (run outside Bedrock, as a test) read 99% and
   100%, and 94% and 97%, with the bar lines and slides. The pages, the
   readings and the scorer are in `test_data/verified` (out of git). See
   [cloud OCR](cloud-ocr.md#verified-captures).
2. **"Also test other models that are available on Bedrock, AWS won't
   grant Claude 5.5 yet."** No code change. Every Bedrock model that
   takes an image and answers for the account read the two verified
   pages whole, with the same prompt. One reads them: Kimi K3.1
   (Moonshot), 93% and 89% of the frets, and 86% to 99% over three
   readings each of four handwritten pages (the cloud OCR: 62% to 90%),
   with the slides and slurs, at about $0.12 to $0.22 a page for its
   thinking. The others (Kimi K3 and K2.5, Claude Opus 4.5 and Haiku
   4.5, Nova, Mistral, Qwen3-VL, Gemma, Nemotron) put the notes on the
   wrong strings or miss them; OpenAI's, Grok and GLM aren't available
   for the account, as Claude 5. See
   [cloud OCR](cloud-ocr.md#verified-captures).
3. **"Let's do it, the best we can with what we have."** Handwritten tabs
   are now read by Moonshot AI's Kimi K3.1 on Amazon Bedrock too. A page
   on drawn staves whose engines' reading is unsure (more than a tenth of
   its frets doubtful: handwriting) is read whole by the model, twice at
   once, and the reading closest to the engines' replaces theirs; the
   engines' reading stands when the model fails, is cut short or reads
   too little. The model gets the page as it came (it read those a little
   better than the cleaned page), throttles are waited out, and a PDF's
   handwritten pages are read five at a time. Its text has no red notes.
   Measured end to end on the four handwritten pages: 95%, 84%, 89% and
   98% of the frets, against 71%, 62%, 83% and 90%; about $0.44 a
   handwritten page, Premium only. The stack gives the worker the model
   through its US inference profile (`VisionModel`, `VisionReads`) and no
   longer the unused Claude key; the privacy policy says handwritten
   pages are read by Kimi in Amazon Bedrock. See
   [cloud OCR](cloud-ocr.md#handwriting-read-by-a-vision-model),
   [tab recognition](tab-recognition.md#text-view) and
   [privacy](privacy.md).
4. **"Any way we could make it cheaper without making it less
   reliable?"** The vision model now reads on Bedrock's **flex** service
   tier: the same model at half the price. Measured on the four
   handwritten pages, 13 flex readings read as well as the default
   tier's (93.7% of the frets a reading, 96.1% keeping the closer of two,
   against 92.7% and 94.7%), as fast (about 52 s), and none was turned
   away; a reading flex turns away goes to the default tier at once, so a
   busy Bedrock costs a little more, not the reading. A handwritten page
   now costs about $0.22, from $0.44. Tried and not taken: a smaller
   thinking budget (8000 tokens: 31% at worst for one reading, 78% for the
   closer of two), a single reading (56% at worst), the global profile
   (9% cheaper, but pages could be read outside the United States). The
   stack's `VisionTier` (default `flex`) sets it; the log says which tier
   served each reading. See
   [cloud OCR](cloud-ocr.md#handwriting-read-by-a-vision-model).

## 2026-11-14

1. **"Getting a sync failed unauthorized in prod, check and fix."** Every
   401 the share API gave in two days (15) was its `/tabcam` authorizer
   refusing a good TabCam token: it fetches the session issuer's
   discovery document and keys from this same API whenever its copy
   expires, gives up after 1.5 s, and the function serving them took 3.7 s
   when cold ("invalid_token: OIDC discovery endpoint communication
   error"), so after the app sat idle the profile's credentials, the
   shared list or the profile failed. The two documents are now served by
   a function of their own, `tabcam-share-api-keys`, that only returns
   them from its environment (no library, no AWS call), so it answers at
   once even cold; the deploy reads the key's JWKS from KMS (the stack's
   `SessionJwks`) and checks the API serves exactly that. See
   [sessions](sessions.md). (An unmerged branch, `share-api-401-retry`,
   retries such requests in the app instead; not needed for this.)
2. **"The tab notation guide: remove the parentheses for ghost notes in
   the second to last line. Parentheses for bends."** The Text view's
   notation sheet no longer has `(5)` "ghost note (played softly)": in
   tab, parentheses are for bends (`7(9)`, already on the sheet). Ghost
   notes stay as `x` ("ghost note / palm mute"), the last line. Then:
   **"Also remove the parenthesised phrases in descriptions: only the
   name of the effect will do (bend, slide, hammer-on, etc.)"**: each
   line now names its technique only (hammer-on, pull-off, slur, slide,
   bend, release, bend, vibrato, ghost note / palm mute), with no
   explanation in parentheses or after a colon. Spanish and Portuguese
   use the English names guitarists use there, with "ligado" and "nota
   fantasma". See [tab recognition](tab-recognition.md#text-view).
3. **"In the cam view, in the rec button, add a drawer menu to select the
   recording device (like Google Meet)."** Rec now has an arrow beside it
   that opens a menu of the microphones takes can record from, the
   default first and the one in use checked; the choice opens at once,
   for the takes to come, and is kept on the device, so Cam opens from it
   next time (one not connected: the default, and a message when it's
   just been picked). The web lists the browser's audio inputs and opens
   the take recorder's microphone from the device chosen; Android lists
   the phone's own, wired, USB and line inputs (not Bluetooth headsets)
   and opens `AudioRecord` with the device preferred; iOS lists the audio
   session's inputs and sets its preferred input, which the camera
   records from. No arrow where the camera records the sound on Android,
   nor in the preview, and it does nothing while a take records. See
   [Cam](cam.md#rec-menu).
4. **"Make sure that on browser reload the same view and session is
   preserved. I still can not see the deployed button drawer in prod.
   Sync git and redeploy."** The microphone menu (3. above) was merged
   and released (`0.2.202611140907-RC`, `0.2.202611140908-GA`); it was
   only on its branch before. A reload already kept the sign-in, the tab,
   the capture, its view and its file, but not Cam: a reload in Cam came
   back to the capture. The place now keeps Cam too (`cam=1` in the web's
   address, `cam` in the apps' place file), and a reload or a restart
   opens Cam again over the capture, once the service says the user has
   Premium (never as the preview); closing Cam takes it out. See
   [navigation](navigation.md#coming-back-where-the-user-was).
5. **"In the video editor, when a new track is added, place it to the
   right (end) of the timeline."** A song (track) picked in the Song
   lane, added or changed, now goes at the timeline's end: one shorter
   than the kept part ends where the kept part ends, with silence before
   it; one as long or longer still starts with the kept part, so none of
   its start is cut. A kept edit opens with its song where it was. See
   [video edit](video-edit.md).
6. **"In the editor, let the user click the timeline to place the play
   head."** Besides the ruler, a click or tap on the Take lane's bar or
   the Song lane's (once it has a song) now takes the preview there,
   exactly where it's clicked; dragging still trims the take and moves or
   trims the song. See [video edit](video-edit.md).

## 2026-11-15

1. **"I just bought the tabs.cam domain, add it to CloudFront and ACM
   and watermark."** / **"Also change app name, logo, Google OIDC,
   everything."** The app is now called **Tabs.cam** wherever its name
   shows: the app bar on Home and the welcome screen, a shared
   capture's page, the browser tab's title and the installed web app's
   name (the RC's "🧪 Tabs.cam RC"), the phones' home screens (Android's
   label, iOS's bundle and display names) and iOS's permission texts,
   every message in English, Spanish and Portuguese ("Tabs.cam
   Premium"), the video editor's watermark ("Recorded by Tabs.cam" /
   "Made with Tabs.cam", "Grabado con Tabs.cam", "Gravado com
   Tabs.cam"…), the sign-in code emails, a shared link's preview page,
   the PDFs it makes, the index and privacy pages, the store listings'
   texts ("Tabs.cam: Guitar Tab Camera") and the docs. The store app
   IDs (`com.nu01.tabcam`), code identifiers, stack and file names stay,
   as do the app's log lines (`TabCam: …`). The domain (tabs.cam, its
   certificate and CloudFront, Google sign-in's origins, the sign-in
   emails' sender) and the new logo come in their own changes. See
   [navigation](navigation.md), [video edit](video-edit.md).
2. **"Also change app name, logo, google oidc, everything."** The logo
   part: a new icon,
   a camera lens reading a line of tab (a gold ring round a cream disc
   with a six-line staff and the fret numbers 3, 5, 7, and a red rec dot
   on the ring), and a logo, the lens and the wordmark "tabs.cam" ("tabs"
   in cream, ".cam" in gold). Every platform's icon (Android, adaptive
   too, iOS, the web's favicon and PWA icons), Play's icon and its feature
   graphic (now with the logo) are made again from the new masters, and
   `scripts/app-icon.sh` makes all of it in one go. The name, the domain
   and the sign-in change apart. See [app icon](app-icon.md).
3. **"On the sidebar, let the user change the font size of the tab.
   Also, show the settings on the preview, like a video editor such as
   DaVinci Resolve would do"**, then **"I mean show the preview as the
   rendered result would be, including the user options for tab, title,
   watermark and fades"**, choosing on-screen controls on the picture
   itself. The editor's preview already drew what Download renders; now,
   paused, it outlines each layer drawn at that frame (the take's band,
   the title, the watermark), and a tap picks one: outlined in the
   primary colour, with a toolbar beside it on the picture. The band's
   has Smaller and Larger tab (a Size step), its four colours, its whole
   style (on a phone) and Hide; a handle at its top right resizes it
   (dragged up it grows, on the Size slider's steps). The title's has Edit
   and Hide; the watermark's Hide with Premium, Premium's card without. A
   badge at the top right says when a fade covers the frame ("Fade in ·
   3.0 s") and opens the fades. A tap on the band now picks it before
   playing (then plays and pauses as before); nothing shows while it
   plays. See [video edit](video-edit.md#on-the-picture).
4. **"Add a volume indicator beside the rec button in the cam screen,
   with green, yellow and red levels, just like rec software."** A level
   meter now stands left of Rec: 12 segments from -60 dBFS to full scale,
   finer near the top, green below -18 dBFS, yellow to -6, red above,
   rising at once, falling 24 dB a second, the peak held 1.5 s. It reads
   the microphone the app already holds for takes, between takes as in
   them: on the web a Web Audio analyser on the take recorder's stream;
   on Android a new channel, `tabcam/take_level`, fed by the take's
   reader and, between takes, by a thread that keeps the microphone
   recording (so Android's microphone indicator now shows while Cam is
   open). None on iOS, where the camera records the sound, nor where the
   camera records it on Android. See [Cam](cam.md#level-meter).
5. **"When recording over a playback, in the camera view, save that
   information along with the media files so that when the take is
   opened for editing it already contains the video and the track in the
   editor in the correct times as it was recorded, so there is no need
   to manually sync the playback."** Cam now notes the song playing
   along while a take records (`SongNotes`): each stretch of one song
   playing on, as segments in the take's log (`song`, empty until now),
   on the take's clock, each start told again from a fresh reading of
   the player; a pause, a seek, a skip, Repeat or a section starting
   over, another song or another speed starts another. The editor opens
   such a take with that song in its Song lane, **lined up by itself**
   (`song: auto`, at last): its clips where it played in the file (the
   log's lag after the take's clock), silent between them, in the
   preview, the file screen's player and Download alike. It's the
   take's default, so nothing is kept until something changes, and
   Reset puts it back; ‹ › and a drag move all of it and keep it lined
   up (for what the lag doesn't catch); trimming it, or picking another
   song, places it by hand; Remove keeps it out. Its track keys place
   the first clip, which is what older apps play. See
   [video edit](video-edit.md), [cam](cam.md#what-a-take-keeps).
6. **The domain, tabs.cam (first step: the site).** tabs.cam, registered
   at GoDaddy, got its own Route 53 zone (GoDaddy names its name
   servers). Both sites' stacks now serve **tabs.cam** and
   **rc.tabs.cam**, with one ACM certificate for the new name and the
   old, on the same CloudFront distributions: tabcam.nu01.com and
   rc.tabcam.nu01.com answer their index page and app with a permanent
   redirect to the same path and query on tabs.cam, so shared links
   keep working, but still serve what installed apps ask of them by
   name (users' folders' signed URLs, Sign in with Apple's return URL,
   `/.well-known/`). The share API signs CDN URLs for both names and
   takes both as preview sites (tabs.cam by default); the share API,
   cloud OCR and user data bucket allow the new origins; the deploy
   roles may change the new zone's records, and the deploy checks the
   old name's redirect. The app moves to tabs.cam (its links, CDN,
   sign-in, sender) once the site is live. See [deploy](deploy.md),
   [CDN](cdn.md).

7. **Change how sharing works: a shared link is read only to others,
   only the owner changes the capture; adding a file to a shared capture
   makes a clone for the user; copy on write, so files are copied only
   when the user changes them.**
   - **Read only**: every capture shared with the user is read only,
     those shared by email to edit before too: the app never uploads one,
     and the share API's credentials only read (a grant to `edit` is
     refused; one made before lists as `read`). The banner says "Read
     only · What you add goes to your copy"; "Can edit" is gone
     ([shared captures](shared-captures.md)).
   - **Adding makes the user's copy**: Add, dropped files, a tab site's
     print and Cam's takes on a shared capture go to the user's own copy
     (`Library.copyToAdd`: their newest capture `clonedFrom` it, or a new
     clone), which opens in its place ("Added to your copy, …"); Cam
     opens on the copy. No new [contributions](contributions.md) are made;
     those from before still show and publish.
   - **Copy on write** ([library](library.md#events)): a clone's pages
     show the original's files (`source: {event, page}`) instead of
     copying them, on the device and in the cloud (sync neither sends nor
     brings them; cloud OCR doesn't read them). A page gets its own file
     when a change makes a new one (Rotate, an edited video), before the
     original's file is deleted (the owner deletes it or the capture, the
     share goes or is left, or the user deletes their own original), and
     before the clone gets a link (Share). Clones of the user's own
     captures work the same way.
8. **The domain, tabs.cam (second step: the app).** Once the site
   answered at tabs.cam, the app moved there: a capture's link
   (`https://tabs.cam/app/?c=…`), the maintenance notice's
   `status.json`, the privacy policy's link, the page YouTube's player is
   embedded from, and the web app's reading of users' folders from its
   own site (the old names still count as Tabs.cam's). Android opens
   tabs.cam's and rc.tabs.cam's links as App Links (and the old names').
   The sign-in emails come from `Tabs.cam <signin@tabs.cam>` (SES as
   tabs.cam, its own identity stack) and their links default to
   tabs.cam. Sign in with Apple's return URL stays at the old name,
   which keeps serving it, until the Services ID names tabs.cam. See
   [sharing](sharing.md), [cloud sync](cloud-sync.md).
9. **"Go ahead"** (with the store listings, Apple's Sign in, after the
   move to tabs.cam). The store listings' URLs (the App Store's support,
   marketing and privacy URLs, and the Data safety answers' privacy and
   deletion URLs) are tabs.cam's now. Not uploaded yet: App Store
   Connect refuses every change until the account holder accepts
   Apple's updated Program License Agreement (which also blocks the
   Developer portal, so the Services ID can't name tabs.cam yet), and
   the Play upload needs gcloud signed in for its service account's
   token. See [app stores](app-stores.md).
10. **"Change the share links to use the new domain tabs.cam and use
   short hashes."** Share now copies a short link,
   `https://tabs.cam/s/<key>` (a file's adds `?f=<file id>`), on
   rc.tabs.cam for the RC; the phone apps' links name tabs.cam. A new
   link key is 12 random letters and digits (about 71 bits) instead of
   32 base64url characters, and an owner's old key is replaced by a
   short one the next time they copy the link (old links keep working).
   The share API answers `GET /s/{key}` with a redirect to the full link
   (`/app/?c=<id>&k=<key>`), found by the key alone, which the site's
   CloudFront serves at `/s/*` and keeps a day; Android's App Links take
   tabs.cam, rc.tabs.cam and `/s/` too, and the app resolves a short link
   itself; link previews name the short link. Needs the tabs.cam site
   (entries 2 and 8) live. See [sharing](sharing.md#short-links).
11. **"Only show premium feature call to non premium users, I saw it even
   being premium already, always check first."** Premium was offered
   whenever the app had no "premium" answer: before the check answered,
   when it failed, or when rbacr didn't answer (Home's banner showed
   then, and the card showed the offer). Now Premium is offered only to
   a user known to have none: signed out, or signed in and the service
   checked they have no Premium (`CloudOcr.free`). Home's banner, the
   card's offer, the Text and Cam tools' lock badge, Fix's Upgrade and
   the web import's "needs Premium" all wait for that answer; the card
   checks first when it opens (`checkFirst`) and, until it's known,
   says "Checking…" or "Couldn't check Premium" with **Check again**; a
   web import asks before deciding. See
   [cloud OCR](cloud-ocr.md#offered-only-when-known),
   [autocorrect](autocorrect.md), [tab site links](tab-site-links.md).
12. **"Never physically delete files, only hide them so that they may be
   recovered if the user wants to, until purge is pressed explicitly in
   the profile view."** Deleting a capture now puts it in the trash
   (`trashed`, synced: hidden on every device, files kept), deleting a
   file moves it to its capture's `deletedPages` (file and passes kept),
   and Rotate and an edited video keep the file they replaced there too.
   A message says so, with Undo. Profile has **Deleted**: Show lists the
   trash to restore each capture or file, and **Purge** (always asking)
   deletes it all for good, on the device, in the cloud and on the other
   devices. Files stay in the cloud until purged. See
   [Deleted and Purge](trash.md).

## 2026-11-16

1. **"Make sure that the user data bucket uses S3 Intelligent-Tiering and
   if possible Glacier for really old data, so that storage costs are
   minimal."** Checked: it does. The deployed bucket's lifecycle moves
   everything (current and old versions) to Intelligent-Tiering on day 0,
   and the app uploads with that storage class: of its 433 MB, all is in
   Intelligent-Tiering (the 49 objects in Standard are under 128 KB, 0.1
   MB together, which S3 doesn't tier). Data unread for 90 days is
   already in its Archive Instant Access tier, at Glacier Instant
   Retrieval's price and still read at once. The archive tiers that need
   a restore (Glacier Flexible Retrieval's and Deep Archive's prices) stay
   off: the app, CloudFront and cloud OCR read files directly, so those
   would make old captures unreadable for hours, for about $0.003 per GB a
   month more saved. Nothing changed in the bucket; the storage tiers are
   now described in [cloud sync](cloud-sync.md#whats-synced-and-where).
2. **"The camera access is granted but fails to open"** (Cam, in Chrome
   on Windows; it works on the Mac). camera_web lists cameras by opening
   each one, and fails as a whole when one won't start, which on Windows
   is common (an infrared Windows Hello camera, a virtual camera, a webcam
   another app holds); Cam then showed the error, and Flip camera hid
   with it. Now the web's list leaves out cameras that don't start
   (`listCameras`), infrared ones go last, Cam and Scan open the next
   camera when one fails, and the error for one that won't start says
   another app may be using it, with **Try again** and Flip camera. See
   [Cam](cam.md#a-camera-that-wont-start).

2. **"Change the keyboard shortcuts in recording: when . is pressed,
   start a new take and delete the previous one (keep only the latest),
   and / cuts but keeps both, the past one and a new one."** In Cam,
   while recording, **/** (main keyboard or keypad) now does what . did:
   saves the take and starts the next. **.** (main keyboard or the
   keypad's decimal key) throws the take being recorded away, never
   saved or synced, its file deleted from the device (on Android, the
   app's sound for it dropped), says "Take thrown away: recording it
   again", and starts the next; only the last take is kept, once
   stopped. Takes saved before are never touched. Not recording, both
   start a take as 1 does. Stop's tooltip is now "Stop (1) · new take
   (/) · redo (.)" (Spanish and Portuguese too). See
   [Cam](cam.md#new-take-key).
3. **"Make tabs.cam lowercase instead of Tabs.cam, every occurrence."**
   The name is now written "tabs.cam" everywhere, also at the start of a
   sentence: the app's strings in English, Spanish and Portuguese (and
   its tests), the iOS app name and permission texts, the web app's
   title and manifest (and the RC's "🧪 tabs.cam RC"), the shared
   capture pages' titles and previews, the sign-in email, the site and
   its privacy policy, the store listings, the infrastructure's
   descriptions, the READMEs and these specs. The logo's wordmark was
   lowercase already. Earlier entries of this log keep the spelling they
   had. CLAUDE.md now says to write it lowercase.
4. **"Make head gesture disabled by default."** Cam now opens with head
   gestures off (each time; the choice isn't kept): nothing watches for
   faces, the camera streams no frames for them, and on the web the
   face model loads only once they're switched on with the face icon in
   the app bar. See [Cam](cam.md#head-gestures).
5. **"In the rendering place the watermark in bottom right."** The
   watermark no longer rises above the tab: with a take's tab drawn it
   was lifted above the tallest band in the output (`liftW`), which
   with a big tab or a staff put it well up the frame. It now always
   sits in the bottom right corner, 3% of the short side in, drawn over
   the bands, in the editor's preview, the file screen's player and
   Download on every platform. The planner no longer measures bands for
   it (`RenderPlan.of` lost `bandAspect`); the layers keep `liftU` and
   `liftW` for the renderers, at 0. See
   [video edit](video-edit.md#layers).
6. **"In the editor let the master track have a volume control as well,
   if possible up to 200%, right above the fade options."** The video
   editor has a **Master** volume: Mute and a slider from 0% to 200%
   (steps of 5%), through which both lanes play, after their own levels.
   It sits right above the fades' sliders (on a wide screen in the On
   the video panel; on a phone above On the video, where the Fades chip
   opens them). It's kept with the edit (`masterVolume`, `masterMuted`;
   older apps keep the keys and play the lanes without it, and read no
   sound while it's muted), Reset puts back 100%, and the render plan
   gives each lane its level times the master's. Past 100%, only the
   download is louder (the players stop at 100%): Android lifts the
   sound with a gain of our own that clips (Media3's wraps 16-bit
   samples around), iOS inserts a louder lane twice at half its level
   (an audio mix stops at 1), and the web's Web Audio gains go past 1
   as they are. See [video edit](video-edit.md).
7. **"In the camera view if the user clicks the volume meter let the
   input volume be adjusted up or down."** Tapping Cam's level meter
   beside Rec now opens an Input volume menu: the volume in dB, an
   upright slider from −24 to +24 dB (up louder, down quieter) and
   Reset (back to 0 dB, as the microphone gives it). It applies at once,
   to the meter and the next takes, and is kept in Cam's settings
   (`gainDb`). On the web a Web Audio gain node sits before the meter's
   analyser, and a take recorded at anything but 0 dB records through
   it; on Android the app's microphone multiplies its samples, clipped
   at full scale (channel `tabcam/take_level`, method `gain`). Between
   takes only: the meter can't be tapped while a take records. iOS has
   no meter, so no input volume. See [Cam](cam.md#input-volume).
8. **"Instead of Take $NUMBER let's use Take $HOUR:MINUTE [date hidden
   but still grouped by day]."** Cam now names a take by the time it
   started, 24-hour ("Take 14:32"; with the seconds, then a number, should
   a take of that day have the name already) instead of "Take 1",
   "Take 2"…; takes saved before keep their names. The sidebar's Takes
   list, still most recent first, is grouped by day under small headings,
   Today, Yesterday, else the date ("Sat, Nov 14", with the year when not
   this one), in English, Spanish and Portuguese. The day comes from the
   take page's ID (its creation time), so older takes are grouped too.
   Old number names still count as takes (`isTake`). See
   [Cam](cam.md#playing-along-with-a-file).

9. **"The editor does not seem to be working, make sure that space bar
   toggles play and there are buttons to do the same and clicking the
   timeline moves the playhead and that the editor works, testing with
   latest 'take 5'."** Opened on Take 5 (a take recorded in the
   browser), the editor's ruler and lane clicks left the playhead at
   the start, the time read "-150119987579:00.1", and Play went black,
   stuck at the start: the browser's player says a WebM it recorded is
   endless, video_player_web reports that as a duration far below zero,
   and video_player kept every seek within it. A player that can't say
   its length is now told it as it opens (on the web, from the editor's
   length, as the editor's own timeline already found it; and wherever
   the editor finds a length for a player), so seeks go where they're
   asked: the ruler, the lanes, Start here / End here, Play from the
   kept part's start, the song lane lined up, and other players of
   recorded files (Cam's play along, the file screen). The **space bar**
   now plays and pauses the editor's preview, as **Play** / **Pause**
   (whose tooltip names it) and a tap on the preview do; not while the
   title is typed in. See [Video edit](video-edit.md).

## 2026-11-17

1. **"In the mini player sidebar, in the list of takes add an edit
   button besides the delete button to open the editor on that take,
   including the backing track and all, as if it was opened from the
   main capture."** Each of Cam's takes in the play-along sidebar (in
   Cam, beside the Text view, beside a recording's file screen) now has
   **Edit** (scissors, "Edit <name>") right before Delete. It opens the
   video editor on that take as the take's own file screen does, from
   the same code (`VideoEditScreen.open`): its edit, its song lined up,
   its tab, the watermark as Premium says (Cam now gets the Premium
   service to pass on). What played along pauses first. Only on the
   capture's own takes where it isn't read only; not in the Premium
   preview or a capture opened by its link; greyed when Delete is
   (recording, saving, playing back). New string `camAlongEdit` in
   English, Spanish and Portuguese. See
   [Cam](cam.md#editing-a-take-from-the-sidebar).
2. **"The watermark can be only https://tabs.cam (no 'Recorded by'), or
   better yet, only tabs.cam."** The video editor's watermark now reads
   just **"tabs.cam"**, on takes and on every other video, in every
   language, in place of "Recorded by tabs.cam" / "Made with tabs.cam"
   (and their Spanish and Portuguese). The text is one constant
   (`watermarkText`); the strings `videoEditWatermarkTake` and
   `videoEditWatermarkMade` are gone. Where it sits, its size and that
   only Premium removes it are as before. See
   [video edit](video-edit.md#layers).
3. **"In the mini player loop selector when the user drags the control
   show the highlighted yellow repeat section over the timeline played
   (red)."** While either end of the play-along player's section range
   is dragged, the section now shows on the progress bar above it: a
   band in the primary colour (the range's yellow) from the section's
   start to its end, drawn over the part played (red), following the
   drag and gone when it's let go. Nothing else about the section
   changed. See [Cam](cam.md#playing-along-with-a-file).
4. **"Make '0' key always go back to beginning (including 2s header if
   marked) in all views when the side bar mini player is open."** 0 now
   works in every screen whose play-along sidebar shows (Cam, the Text
   view, a file's screen) without a tap in the sidebar first: the
   player's keys are read before the screen's
   (`FocusManager.addEarlyKeyEventHandler`), not only while the sidebar
   has the keyboard. And it goes back to the beginning with the
   count-in: playing (or counting in) with the count-in on, the song
   goes silent at its start (its section's), counts the 2 seconds in
   again and plays; paused, it stays paused at the start; with the
   count-in off it plays on from the start, as before. Still not while
   typing in a field (in the Text view's editor 0 is a fret), under a
   dialog or menu, or with Ctrl / ⌘ (the browser's zoom). See
   [Cam](cam.md#keys-in-every-screen).
5. **"'1' or spacebar toggles play / pause in the mini player, every
   view as well."** The space bar, like 0, now pauses and plays in
   every screen with the sidebar showing, with no tap in it first, and
   in the Text view and on a file's screen **1** (top row or keypad)
   does the same. In Cam, 1 is still Rec / Stop (which starts the song
   too), as asked on 2026-11-11; there the space bar pauses and plays.
   See [Cam](cam.md#keys-in-every-screen).
6. **"Also make sure that recording and backing track aligns as well as
   possible and marked on timings file so that when opened in editor it
   can help to cut precisely."** A take's song is now **found in the
   take's own sound** and lined up there, to the millisecond: the log
   (the take's timings) had where Cam noted the song playing, a tenth
   of a second or so off at worst; the microphone heard the song from
   the speaker, so the take's sound is compared with the song's, on the
   device (cross-correlation, phase weighted; `SongSync`), each of the
   song's longer segments on its own, and what's found is **kept with
   the take's log** as `sync` (the song, each segment's shift in ms and
   how clearly it was found; "not found" too, as with headphones, where
   the line-up stays as noted). Cam has each take measured once it's
   saved (never while a take records); the editor measures one that
   wasn't as it opens. New readers of a file's sound as samples: Web
   Audio in the browser, `MediaCodec` on Android, `AVAssetReader` on
   iOS (channel `tabcam/video_edit`, method `samples`). **In the
   editor**, the Song lane then lies exactly over the song heard in the
   take ("Lined up by its sound in the take"), and **the song's marks**
   (where it starts and stops, clip by clip) are drawn on the ruler and
   the Take lane: **a Take grip dragged near a mark snaps to it**, and
   **Cut to the song** keeps the take from the song's first start to
   its last stop. An edit kept before the song was found follows it,
   unless the song was moved by hand. Two things found on the way, on
   the web, fixed: the take's **lag is now counted from when the
   recorder is told to start**, not from its `start` event (Chrome
   sends it a tenth of a second late, so the tab and a song not found
   by sound were that much early); and **a WebM's sound is placed where
   the file has it start** (often some tens of ms in), in the
   measurement and in Download's mix, which had the take's own sound
   that much early against its picture. New strings
   `videoEditSongLinedSound`, `videoEditCutToSong` and
   `videoEditCutToSongTip` in English, Spanish and Portuguese. Checked
   with made-up riffs, in Chrome with a video recorded as a take is,
   and iOS's reader on a Mac; not yet on a phone (Android's reader is
   compiled, not run). See
   [Cam](cam.md#the-song-found-in-the-takes-sound) and
   [video edit](video-edit.md#the-songs-marks).

7. **"Let's improve the index page, make it show a header and I will
   send you the images right away, one for each key feature: Scan your
   tabs: OCR, find and use them quickly; Record your practice: video
   recording and editing; Sharing and playing along: use with your
   students and friends."** Then, with the first picture: **"make a text
   box shadow over"**, and **"make it look nice like html5up.com"**. The
   site's root no longer redirects to the app: it's a page of its own,
   dark, in the brand's colours, with a top bar (the logo, Open the
   app), a header ("A camera for your guitar tabs", Open tabs.cam) and
   the three key features, each a wide picture with its text in a
   shadowed box over it (over a corner on wide screens, under the
   picture's edge on narrow ones), then the way in again and the footer
   with the privacy policy. The first two features have their pictures
   (WebP, two widths); the third's box stands alone until its picture
   comes. Only a capture's link naming the root (`/?c=…`) still goes on
   to `/app/`. The deploy uploads the page's `img/` folder and checks
   the new page and its logo. See [index page](index-page.md).

8. **"In the download button in editor make the download have
   _$current_timestamp so that multiple renders can be taken and
   downloaded without overlapping."** The editor's Download (the
   video, the video without sound and the sound alone, made or as it
   is) now names the file as the video is in the list followed by the
   time it's downloaded, `_YYYYMMDD-HHMMSS` in the device's time (e.g.
   `Made-up riff_20261117-180509.mp4`); a long name is cut so the time
   always fits. The file list's Download and Download all keep their
   names. See [video edit](video-edit.md).

9. **"Also in the editor, in the tab text settings, let the user align
   tabs to the left, center or right (default left)."** The tab's style
   has **Alignment** under Colours: Left (the default), Centre and
   Right, three icon buttons, each with its name as its tooltip. The
   band's text sits against its left or right padding, or in the
   middle; the preview and Download draw it the same (it's in the
   band's picture). Kept as `align` in the edit's `tabStyle`, only when
   it isn't left; an unknown one reads as left. Bands used to be
   centred, so edits made before draw their tab to the left now.
   Default style puts it back to the left. See
   [video edit](video-edit.md).

10. **"The 'black on white' color scheme is awful remove that"** and
    **"the black on gold too remove"**. The tab's style offers two
    colours now, White on black (the default) and Gold on black. An
    edit kept with black on white or black on gold draws white on
    black, as any colour the app doesn't know. See
    [video edit](video-edit.md).

11. **"On the dictionary view, on the pills, always offer the capture
    title as first pill. if not found, search also cifraclub besides
    youtube and show it below. show top 3 of each is fine."** Nothing
    typed, the dictionary's first pill is the capture's title (on the
    capture, a file and Cam; Home has no capture), before the examples.
    Anything that's not a chord or a scale is now searched on Cifra
    Club too, from the device (the site's own search index, which
    answers the browser as well; no key, no server), and its three
    songs show under YouTube's three videos ("Tabs on Cifra Club"),
    each opening its page outside the app; searching, failing and
    finding nothing are told for each on its own. New strings
    `dictionaryCifraClub*` in English, Spanish and Portuguese; the
    intro says YouTube and Cifra Club. See
    [dictionary](dictionary.md).

12. **"The shortcuts are wrong, here is how it should be: 0 => back to
    the beginning (keep playing if playing, stopped if stopped); 1 =>
    play / pause; spacebar -> play / pause; . => back to the beginning,
    recording and playing, delete current take and start a new one; /
    => cut and start a new take, preserve current and new one separately
    at this time."** In Cam, **1** (top row or keypad) is now the
    sidebar's song's play / pause, as the space bar, while the sidebar
    shows (recording or not: the take records on), as it already was in
    the other screens; it no longer presses Rec / Stop. **/** cuts: the
    take so far is saved and the next starts, and the song **plays on**
    through the cut (it stopped and restarted before). **.** starts
    over: the song stops at once, back at its start, the take recording
    is thrown away, and the next take starts with the song from its
    start (after the count-in, if on); not recording, . starts a take
    with the song back at its start, where / starts one as Rec does.
    **0** goes back to the start as before (paused, it stays paused;
    playing, it plays on, counting in first when that's on, as asked
    earlier today), and the space bar pauses and plays, as before. Rec's
    tooltip is now "Rec (.)" and Stop's "Stop · new take (/) · redo (.)"
    (Spanish and Portuguese too); `PlayAlongKeys` lost its `oneToggles`
    switch. See [Cam](cam.md#rec-key).

13. **"In timestamped take name only hour and minute is fine, no need
    to break more."** A take is now named by its hour and minute only
    ("Take 14:32"): takes started in the same minute share the name,
    where the seconds, then a number, were added before ("Take
    14:32:07", "Take 14:32:07 (2)"; takes named so keep their names, and
    still count as takes). `takeName` no longer looks at the capture's
    pages. See [Cam](cam.md#rec-key).

## 2026-11-18

1. **"Make the tabs watermark fixed width font."** The watermark
   ("tabs.cam", bottom right) is drawn in Roboto Mono, the fixed-width
   font the tabs are shown in, instead of Roboto; its size, colour,
   shadow and place are unchanged, in the preview and the downloaded
   file alike. See [video edit](video-edit.md).
2. **"Adjustments can be in steps of 0:00.1"**, then **"half of that to
   be sure."** The video editor's adjustments now step by **0.05 s** (a
   twentieth of a second). **The cut's two ends** have steps of their
   own, under the lanes: **Start 0:02.5** and **End 0:41.0**, each
   between **‹** and **›**, which move that end 0.05 s earlier or later
   (the preview, paused, shows the frame cut at; the song stays where
   it is along the video). **The song's ‹ and ›** nudge it 0.05 s too
   (they were a tenth). A cut's or the song's time is shown to the
   hundredth when it isn't on a tenth (`0:02.55`), so every step shows.
   The grips still drag freely and snap to the song's marks; Start here
   and End here cut where the preview is. New strings
   `videoEditCutStartAt`, `videoEditCutEndAt`, `videoEditStartEarlier`,
   `videoEditStartLater`, `videoEditEndEarlier` and `videoEditEndLater`,
   and `videoEditTrackEarlier` / `videoEditTrackLater` reworded, in
   English, Spanish and Portuguese. See
   [video edit](video-edit.md#the-cuts-steps).
3. **"In the dictionary view, in the chord or scale view cards, add a +
   button to write it on the text; when pressed add that phrase, scale or
   chord to the text."** Beside the event's Text view, each chord voicing
   in the dictionary has a **+** under its diagram, and a scale one beside
   its name. A chord is written as one column across the six strings (high
   E on top), a scale as one five-fret position from its root on the low E,
   a note a column going up. They go in at the cursor's column when it's on
   a six-line phrase, pushing the rest right, else in a new phrase under the
   cursor's line; the cursor ends after them, so the next + follows (a
   progression on one phrase). No + where there's no text to write in.
   See [dictionary](dictionary.md#writing-in-the-text) and
   [tab recognition](tab-recognition.md#text-view).

4. **"Add to the dictionary 'half diminished' (the cut circle) and
   whatever the triangle is, and how to write it."** The dictionary reads
   the chord symbols however they're typed and says what they are:
   - **ø** (the cut circle) is half-diminished, `m7b5`: `Bø`, `BØ`,
     `B∅`, `Bø7`, `Bm7(b5)`, `B-7b5`, or in words `B half diminished`
     (`half-diminished`, `half dim`), `Si semidisminuido`, `Si
     meio-diminuto`.
   - **Δ** (the triangle) is a major seventh, `maj7`: `CΔ`, `CΔ7`, and
     the triangle as `∆` (a Mac's ⌥J), `△` or `^` (`C^7`), `C7M`, `C
     major 7`, `C major seventh`, `Do séptima mayor`, `Dó sétima maior`;
     `CΔ9` is `Cmaj9`, `CmΔ7` and `C-Δ7` are `Cm(maj7)`. (`CΔ7` was
     already listed but didn't work: lower-casing the query turned the Δ
     into a δ.)
   - `˚` is read as `°`, `C diminished 7` as `Cdim7`, `C augmented` and
     `C(#5)` as `Caug`; `C diminished` alone stays the scale.
   - A chord's result says, under its degrees, the quality in words where
     it has a symbol (half-diminished, major seventh, minor major seventh,
     diminished, diminished seventh, augmented) and **"Also written"**
     its other symbols (`Bø, Bø7, Bm7(b5), B-7b5`).
   - The empty sidebar has a **Chord symbols** key under its examples:
     ø, Δ, °, °7 and +, each with its name, an example to tap (`Bø`,
     `CΔ7`, `B°`, `B°7`, `C+`) and how else it's written, then how to type
     them (on a phone, hold o for ø and º; on a Mac ⌥O, ⌥J and ⌥0; or the
     letters or the name).
   See [dictionary](dictionary.md).
5. **"make the video editor simple but working super nicely. for some
   reason it is not playing. make the play position click on the ruler
   work and play from there. there should be play buttons. tracks in the
   botton without so much space. like a mini 'da vinci resolve' or track
   based editor."** (asked 2026-11-17) Play in a cut part jumped back to
   the kept part's start, so a click on the ruler there couldn't be
   played from, and a double press could leave the player dead with
   Pause showing; the editor was one scrolling list (the preview at most
   a third of the screen, a small Play at the far left, the lanes mid-list
   with room kept at their right, Reset and Download in a bottom bar).
   The editor is now a **fixed frame**: the viewer on top, as large as
   it fits; on a phone the master, On the video and the song's details
   scroll under it (beside it on a wide screen or a phone on its side);
   and docked at the bottom edge the **transport** (the time over the
   part kept; **To the start**, **Play** / **Pause**, **To the end**,
   centred; **Start here** / **End here**) right over **the lanes**: the
   ruler directly on them, each lane with a header (its name, then its
   volume; the Song lane's name opens Change and Remove), the playhead
   with a handle, and the cut's steps under them. A click or drag on the
   ruler or a lane moves the playhead and keeps playing if it was;
   paused, Play or the space bar plays from exactly there, anywhere in
   the video (the plain video in the cut parts; it stops and rests at
   the kept part's end, and Play then starts at its start). **Home**,
   **End** and **←** / **→** (Shift: a second) move it too. **Reset** and
   **Download** are in the app bar. The transport and the lanes give way
   to the on-screen keyboard. A player that fails says so, with **Try
   again**. New strings `videoEditToStart` and `videoEditToEnd` in
   English, Spanish and Portuguese. See [video edit](video-edit.md#the-edit-screen).

6. **"In the track editor also add a balance to tracks. Let user clone
   the audio of a track to both channels (my recording take is only left
   and I want it left and right)."** Each lane of the
   [video editor](video-edit.md#a-lanes-channels-and-balance) (Take or
   Video sound, and Song or Track) has, in its volume's popup under the
   slider:
   - **Channels**: Stereo (as recorded), **Left** (its left channel on
     both sides: the take recorded on the left only plays left and
     right), Right, and Mono (both mixed, on both sides).
   - **Balance**: left 100% through Centre to right 100%, in steps of 5%;
     the other side turned down in a straight line.
   - Kept with the edit (`ownChannels`, `ownBalance`, `songChannels`,
     `songBalance`, only when not the default; older apps keep them and
     play the sound as it is), and Reset clears them. Download applies
     them on every platform from one matrix the plan works out: Web Audio
     (splitter, gains, merger) in the browser, Media3's
     `ChannelMixingAudioProcessor` on Android, an `MTAudioProcessingTap`
     on iOS (where a one-channel track stays in the middle). The preview
     can't pan (the players have no balance), so it plays the sound as
     recorded, and the popup says Download has them.
   - Checked: the model, the stored keys and the plan's matrix
     (`test/lane_stereo_test.dart`), the popup kept and reopened
     (`test/video_edit_test.dart`), and in Chrome a tone recorded on the
     left only made both sides, panned, and a one-channel tone panned
     (`test/web_lane_stereo_test.dart`); the Kotlin and Swift argument
     readers and the Swift sample math have native tests (compiled, not
     run on a phone).

7. **"Add the B half diminished and Gmaj7 with symbols in the pills as
   examples."** The dictionary's example pills, nothing typed, add `Bø`
   and `GΔ7` after `G/B`: a tap looks up Bm7b5 and Gmaj7, written with
   the cut circle and the triangle. See [dictionary](dictionary.md).
   Then **"also add a chord with added 9th, maybe one with 9th and
   11th"**: `Cadd9` (1 3 5 9) and `Am11` (1 b3 5 b7 9 11) follow them.
8. **"yes do it"** (fix the 3 tests failing on main, in
   `play_along_test.dart` and `backing_section_test.dart`). They had
   failed since the Cam keys change (request 12 of 2026-11-17, PR
   #304), which made **1** the sidebar song's play / pause in Cam, no
   longer Rec / Stop; the app does what that request asked, the tests
   were left behind: one still stopped a recording with 1 (it taps Stop
   now), one expected 1 to wait while a take's Play opens as Rec does
   (only Rec and . are checked there now: 1 plays the song), and one,
   rewritten then, left the sidebar hidden before checking that its keys
   work (it shows the sidebar again first, as before). No change to the
   app.

9. **"Add a help button on top bar or press 'h' to show keyboard
   shortcuts overlay."** A keyboard button ("Keyboard shortcuts (H)") in
   the app bar of Cam, a capture's and a file's screens and the video
   editor, and the **H** key there, open an overlay listing the screen's
   keys by section (Cam's tab turning and takes, the play-along player's,
   the editor's preview), each key in a box. The button shows on the web,
   computers and tablets (a phone's app bar has no room); H works
   everywhere, not while typing in a field nor with Ctrl, ⌘ or Alt, and
   in Cam no longer turns the tab. H, Esc or Close shuts the overlay. See
   [keyboard shortcuts](keyboard-shortcuts.md).

10. **"When title is on, fade it out after start and in before end,
    double the time of fades."** The video's title (on by default) no
    longer stays on to the end: it shows as **two cards**, at the kept
    part's start (fading in over 6 s, held 3 s, fading out over 6 s) and
    at its end (fading in over 6 s, 15 s before it, and held to it). Its
    fades are 6 s, twice the 3 s it faded in over before; the hold of
    3 s is ours, so it's read at full strength, and the video's own fades
    (3 s by default) are unchanged. A kept part shorter than 40 s, with
    no room for both cards apart, keeps one title throughout, fading in
    over 6 s (at most half of it). Plan layers gain a `fadeOut`
    (`fadeOutMs` on the channel), read by the web's render, Android's
    `PlanLayer.alphaAt` and iOS's opacity animations. While the title's
    text is edited the preview shows it throughout, unfaded; paused,
    it's outlined only while a card is on. The title's fields say "Top
    left · the first and last 15 s" (es, pt too). Tests: the cards'
    times and levels, the short kept part, a layer's fade out in Dart,
    Kotlin (JVM) and an XCTest render. See
    [video edit](video-edit.md#layers).

11. **"Delete take button does not seem to be working properly."** On
   tabs.cam the user's only capture was one video, and a capture's last
   file couldn't be deleted: Delete (in Cam's sidebar, the capture's list
   or the file's screen) only said "An event keeps at least one page;
   delete the event instead", so a take there never went (Profile's
   Deleted was empty). Deleting a capture's last file now deletes the
   capture with it, once the user confirms ("Delete "<capture>"?",
   saying the file is its only one, so the capture goes with it, to
   Deleted), to the trash as Home's Delete does, with Undo, and the app
   goes back to Home (Cam, the capture and the file's screen having
   nothing left to show). On a capture shared with the user to edit,
   which only its owner deletes, the last file still stays, the message
   now "A shared capture keeps at least one file: only its owner deletes
   the capture." New string `eventDeleteLastFile` in English, Spanish
   and Portuguese. Deleting takes otherwise worked (checked in Cam with
   three takes deleted one by one). See
   [Cam](cam.md#deleting-from-the-sidebar) and the
   [event screen](event-screen.md).

12. **"Besides that, show the control to offset the difference,
   precisely, in steps of the minimal audible difference, to correct
   Bluetooth delays and things like that"** and **"in the editor add a
   reset button to roll everything back to as it was untouched
   (alignments, volumes, all)."** The editor's song details have a
   **delay control** under ‹ and ›: the song's delay in milliseconds,
   signed (`+120 ms` later, `−35 ms` earlier), with −10, −1, +1 and +10
   ms steps (a millisecond being about the smallest difference heard),
   tapped to type a value (at most 10 s either way), and a note that
   it's for a Bluetooth speaker's or headphones' delay. For a song lined
   up by itself it's how far it's moved from that line-up. It moves the
   song as ‹ and › do, is kept with the edit, and Reset clears it. New
   strings `videoEditDelay*` in English, Spanish and Portuguese. **Reset**
   was already there (in the app bar since today's layout: named on a
   wide screen, an icon on a narrow one, greyed while nothing's changed)
   and already puts back everything the edit keeps: the cut, both lanes'
   volumes, mutes and balance, the master, the song and its line-up
   (this delay included), the tab and its style (alignment, colour), the
   title, the watermark and the fades; so it's unchanged. See
   [video edit](video-edit.md#the-songs-delay).

13. **"Zoom in the timeline a little more so edits are more precise."**
   The editor's timeline zooms: Zoom out and Zoom in in the corner
   left of the ruler (1× to 32×, the zoom shown between them), and Ctrl
   / ⌘ + the wheel or a trackpad's pinch. Zoomed in, the ruler, both
   lanes and the playhead are that many times wider and scroll sideways
   together under fixed lane headers; the playhead stays where it was
   on screen as the zoom changes, and the timeline follows it while the
   preview plays. Taps, drags, grips and the song's moves work at the
   zoom's precision, the ruler ticks down to tenths of a second, and a
   grip's snap to the song's marks is a hundredth of the part in view
   (a millisecond at 32×), not of the whole video. The zoom's buttons
   use the PDF view's "Zoom in" / "Zoom out" strings. See
   [video edit](video-edit.md#zoom).

14. **"Make tracks show waveform if possible."** Each of the editor's
   lanes draws its sound as a waveform over its bar: the Take lane the
   video's own, the Song lane the song's, where it plays along the
   video (each clip of one lined up in clips), brighter in the part kept
   and dim outside it, each scaled to its loudest. The sound is read on
   the device once (as the editor opens, or a song is picked) with the
   readers the song's line-up uses (Web Audio, MediaCodec,
   AVAssetReader), kept as its loudest every 5 ms, so it stays fine at
   the timeline's highest zoom; until then, or where it can't be read,
   the lanes show as before. See [video edit](video-edit.md#waveforms).

15. **"The audio recording fails to play back in sync when edit."** The
   preview (the editor's, and the file screen's player of an edit)
   started the song's player only at the check after the video started,
   sought it where the video had been and never allowed for its start-up,
   then compared the two only every 2 seconds and corrected only past
   150 ms: so the song could play up to 150 ms off the take, heard as an
   echo or late. Now the song is kept in step at every check (each tenth
   of a second): both players asked where they are at once, within 8 ms
   left as is, up to 250 ms caught up by nudging its speed (5% at most)
   over about a second, further sought again; and its start is sought
   ahead by its player's start-up, learnt each time it starts. The
   downloaded file was already exact and is unchanged. See
   [video edit](video-edit.md#preview-in-step).

16. **"Let's try to have a very smart signal processing algorithm to sync
   the backing track and the take as well as possible."** Finding the
   song in a take's sound now measures each segment in up to four 8 s
   windows spread along it (it was one 12 s window from its middle),
   fits the drift between the take's clock and the song player's
   through the windows' own matches, and adds up the windows'
   phase-weighted correlations (GCC-PHAT, as before), each moved by
   that drift to the segment's middle, before finding the peak to a
   fraction of a sample. So a song quieter in the take is found (in
   tests with a made-up riff under a louder guitar, at 0.06 of full
   level where one window needed 0.1, about 4 dB better; the old way's
   peak at 0.03–0.04 was 400 ms off, the new one's right though not yet
   clear enough to count), a drifting clock no longer blurs the match
   (150 ppm over 40 s: the old window's match wasn't clear, the new one
   is, at the middle's 114 ms), and a Bluetooth speaker's quarter
   second is found to the millisecond, as before. The log's format is
   unchanged (the drift is logged, not kept). See
   [Cam](cam.md#the-song-found-in-the-takes-sound).

17. **"When a link is shared open as well as possible in the same
    context, for example, if a capture is shared, open in the capture
    (list of files), if a file is shared open the capture in the file,
    if it was being edited, the edit view for that file on that
    capture. remember that source capture is always shared read only
    and copied on write to the sharee capture (different id, copy on
    write content)."** Share is now on the file screen too (the file's
    link, `f`) and in the video editor (the file's edit view's link,
    `f` and `e=1`), besides the capture's. A link opens where it was
    shared from: the capture's list, the file over it, or the editor
    over the file; on a capture shared with the user (read only), the
    editor opens on their copy (made then, as Add and Cam do), over the
    copy's page of that file (copy on write); by its key, signed out,
    the file opens, and the editor once signed in and joined. A reload
    or restart also comes back to the editor (`edit` in the place). The
    short link's redirect and its CloudFront cache key keep `e`. See
    [sharing](sharing.md), [shared
    captures](shared-captures.md#shared-with-me),
    [navigation](navigation.md#coming-back-where-the-user-was),
    [event screen](event-screen.md#file-screen) and
    [video edit](video-edit.md).

## 2026-11-19

1. **"Continue"** (checking tonight's editor changes live in Chrome, on
   tabs.cam). The zoom works there (4×, the ruler to fifths of a second,
   the scrollbar), but zoomed in, an empty Song lane's **Add a track**
   zoomed with the lanes, its label off screen: it now stays as wide as
   the view. The waveform reads there too: the capture's test video's
   sound is one steady tone, so it draws as a flat band. See
   [video edit](video-edit.md#zoom).

2. Follow-up to 2026-11-18's 17 (a link opens in the context it was
   shared from), from its review: an edit link on a capture shared
   with the user makes a copy only for a video of the capture's own
   files; when their copy has no page of that file (or can't be made),
   the file opens on the shared capture, read only, as its plain link
   does, and "The editor opens on your copy" shows only when it does. A
   take edited from a sidebar isn't remembered as the file screen's
   editor for a reload. The editor opened from Cam gets cloud sync, so
   its Share copies the keyed link. See [sharing](sharing.md) and
   [shared captures](shared-captures.md#shared-with-me).

3. **"Let's ensure that recording aligns as well as possible with the
   backing track: when recording, looping or starting a new take always
   include the 2 s offset for a breath and sync margin; check the
   compensation needed for a Bluetooth output (if that matters); review
   the code to remove any delays or reasons for mismatch."**
   - **Every take counts in**: while a take records, the song always
     waits the 2-second count-in before it plays, the count-in switched
     off or not (`BackingTrack.countsIn`), so each take opens with the
     user's breath and with the song's start safely inside it. Rec
     pressed during a count-in starts it again from the take's start
     (`BackingTrack.playWithTake`).
   - **Looping counts in**: with Repeat on, each start over (the file's
     end, or a section's) pauses, counts in and plays again, whenever
     the count-in is on or a take records; the player's own looping is
     off meanwhile. Off and not recording, it loops at once, as before.
   - **A new take (/) pauses the song** at the cut instead of playing
     on while the take is saved (seconds on iOS, the H.264 conversion),
     and plays it on from there after the next take's count-in, so the
     next take misses none of it. **.** counts in always too.
   - **A mismatch removed**: a song segment's start was pinned to when
     the player said it played, its position held at the start until
     its sound came out, so the log put the song that much (tens to
     hundreds of ms) early; Cam now reads the player at once, 0.3 s and
     1 s into each segment (each reading timed halfway through its
     call), moves the segment's start later when a reading says the
     sound started later, and keeps each reading to its own segment.
   - **Bluetooth**: checked, and no fixed offset added. ExoPlayer,
     AVPlayer and the browsers already count the output's reported
     latency in their position (they keep video in step with the sound
     heard); an offset of Cam's would count it twice. What the system
     misreports is measured from the take's sound when the microphone
     hears a speaker; with headphones, the editor's Delay corrects it.
   See [Cam](cam.md#count-in) and
   [What a take keeps](cam.md#what-a-take-keeps).

4. **"then, in the editor, could we show the sound waveforms in the
   bars so that they could be matched? also add the controls to shift
   left right to make that happen. also, make a magic button that does
   its best to auto-align the recording and the backing track."**
   (asked on 2026-11-17; the waveforms and the shift controls shipped
   with 2026-11-18's 12–14: the delay to the millisecond, the zoom and
   the lanes' waveforms). Now the magic button: **Auto-align**, a wand
   in the song's details beside Cut to the song, for any song in the
   Song lane (lined up, placed by hand, or a track on another video),
   not offered where no sound can be read (the desktop). A take not
   measured yet is measured first (and, found, lined up there).
   Otherwise it looks for the song in the take's sound around where the
   Song lane has it now, as the measure does (four 8 s windows a clip,
   the drift fitted, the correlations added up) but 2 s either way and
   with a higher bar (16); the parts more than 30 ms apart, it says
   "roughly". Where the song isn't in the take's sound (headphones), by
   the rhythm: the take's onsets against the song's, near the lane's
   place (a Gaussian 0.7 s wide; with 0.4 s, a lane 420 ms off was put
   a beat off), counted when they correlate at 0.13 a window or more
   ("it could be a beat off"). Thresholds set on made-up riffs: a guitar
   in the song's time matched 0.15–0.28, one in another tempo 0.11 at
   most; a guitar without the song scored under 13 by the sound. It
   moves the song as the delay control does (still lined up, kept with
   the edit) and never writes the log's `sync`; a spinner and
   "Listening… 1 of 4" while it runs, then what it did (moved so many
   ms later or earlier, already there, roughly, by the rhythm, not
   found: zoom in and drag it or nudge it by ear, or the sounds
   couldn't be read here). New strings `videoEditAutoAlign*` and
   `videoEditAlign*` in English, Spanish and Portuguese. Checked on
   made-up riffs and in the editor's tests; not yet on a phone (its
   time, and the thresholds on real speaker and headphones takes). See
   [video edit](video-edit.md#auto-align) and
   [Cam](cam.md#the-song-found-in-the-takes-sound).

5. **"in take 15:54 i can see a slight misstiming between video recorded
   track and playbkack, they should align perfectly. on recording time
   do not fix anything, just try to take the correct timing so overlay
   is as good as possible, maybe add a delay control to compensate
   bluetooth in the settings of editor."** (asked on 2026-11-17; the
   delay control itself shipped with 2026-11-18's 12.) Cam still fixes
   nothing as a take records; it notes more. A take's log keeps what
   the song played through (`out`): the route (speaker, wired,
   Bluetooth, USB, AirPlay, other), a fingerprint of the output's name
   (8 hex digits of its SHA-256, never the name, which can carry the
   owner's), the latency the platform reports (iOS's audio session,
   the web's Web Audio; none on Android) as a hint, how it was told,
   and whether it changed during the take; read as the take's clock
   starts (not waited for) and again after the stop (Android
   `TakeSound` `output`, iOS `TakeAudio` `output`, the web's recorder).
   No platform's figure is applied by itself: Android's player position
   already allows for the system's own estimate, iOS's and the web's
   are for other paths (as 3 above found). On Android the sound's lead
   before the video is kept in `lagRaw` (`soundLeadMs`). In the
   editor, under the delay control, a take says what its song played
   through ("Played through Bluetooth; the device reported 160 ms"),
   and for a song lined up by itself, not found in the take's sound,
   through headphones, **Remember** keeps the delay for that output on
   the device (the device setting `outdelays`, −500 to 2500 ms),
   "Kept for this Bluetooth device" says it's the one kept, and
   **Forget** drops it; a take through that output whose song wasn't
   found, its lane not moved by hand, opens with it (kept with the
   edit, so Download and other devices play it there), and follows its
   song when that's then found in its sound. New strings in English,
   Spanish and Portuguese. Checked by tests (`take_log_test`,
   `play_along_test`, `take_priority_test`, `out_delays_test`,
   `meta_names_test`, `video_edit_test`, with made-up riffs); the
   Kotlin built into a debug APK and the Swift type-checked, not yet on
   a phone; take 15:54's log (its `lagFrom` and `sync`) still to be
   read to say which case it is. See
   [Cam](cam.md#what-the-song-played-through) and
   [video edit](video-edit.md#the-songs-delay).

6. **"In the section loop selector, in the overlay on top of currently
   played, make sure both lines are transparent so the overlap if any is
   visible as well as visible separately."** The section's band over the
   play-along player's progress bar (shown while its range is dragged,
   2026-11-17's 3) was solid yellow and hid the part played under it. It
   is now see-through (the primary colour at half), and the part played
   is red at 60% (it was the player's default 70%), so where the section
   and the part played overlap the two mix, and each shows on its own
   where they don't. The band is now exactly as high as the bar's line,
   not its padding too. See [Cam](cam.md#playing-along-with-a-file).

7. **"In the index page, besides search, add a 'sort by' button."** and
   **"Make default sort be 'least recently opened'."** Home (the
   captures' grid) has **Sort by** at the search field's right: a menu
   of Least recently opened (the default), Recently opened, Newest
   first, Oldest first, Title and Artist, the one in use ticked. Home
   was newest first; now, until another order is chosen, the captures
   not opened for longest come first (never opened ones before any,
   newest first among them) and one just opened goes last. To know
   that, the app now notes when each capture is opened on the device
   (from its card, a link, or a reload where the user was); that and
   the order chosen are kept on the device (`libraryorder`), not
   synced. New strings `homeSort` and `homeSort*` in English, Spanish
   and Portuguese. See [library](library.md).

8. **"On the index page already offer google one click auth, adjust the
   layout around that."** The index page (tabs.cam/) now signs people
   in with Google itself: not signed in, it loads Google Identity
   Services and shows One Tap (FedCM, no auto-select) at once, and
   Google's own **Continue with Google** button ("Continue as …" with a
   Google account in the browser) in the header and the closing
   section. **Open tabs.cam** sits beside it, an outline of the same
   height, for the other ways in; on phones the two stack, full width.
   Without One Tap's FedCM, Google draws the prompt under the top bar at
   the right instead of over it. A sign-in is left where the app's
   Google sign-in keeps its own (`localStorage` `tabcam.session`) and
   the app opens, starting its tabs.cam session from it with no prompt.
   Someone signed in already gets **Open your tabs** and "Signed in as
   …", and Google's script isn't loaded; without a client ID, or with
   the script blocked, the page is as before. The client ID is filled
   in by the new `scripts/index_page.py`, by the deploy (which checks
   it's live) and by the local index server (`5-index`, the local
   app's client). The privacy policy says the front page loads Google's
   sign-in. See [index page](index-page.md#the-way-in),
   [sessions](sessions.md) and [privacy](privacy.md).

9. **"In the tab text view, add a button on top to split the view in
   two columns and break the tabs in half. Button in the top of view
   along 'copy' and 'rescan'."** The Text view has **Two columns** after
   Copy (in the app bar on the event screen; an icon on a phone): a
   toggle showing the tab split in half, side by side, the break at the
   blank line nearest the middle so no phrase is cut
   (`splitInHalf`). It's for reading: while it's on the editing tools
   hide and the text can't be edited; off again, the editor is back.
   Below 900 px wide (a tablet held upright) the Text view's buttons in
   the app bar are now icons, as on a phone, so the title keeps room.
   New strings `textViewColumns`, `textViewColumnsTip` and
   `textViewColumnsOn` in English, Spanish and Portuguese. See
   [tab recognition](tab-recognition.md#text-view).

10. **"While repeat is on keep the repeat shadow on the timeline just
   like when selecting."** The section's band over the play-along
   player's progress bar showed only while its range was dragged. Now,
   while Repeat is on (the default), it stays there for as long as the
   section is set, so the part that repeats shows on the bar as it
   plays; with Repeat off it still shows only while the range is
   dragged. See [Cam](cam.md#playing-along-with-a-file).

11. **"When playing a song make the play bar in the mini player the same
   as css primary color in theme, when it is recording then use the red
   color in the bar."** The play-along player's progress bar showed the
   part played in red at all times (6 above). It is now the
   theme's primary colour, and the theme's red (its error colour) only
   while a take records (`BackingTrack.recording`, from
   `TakePriority.recording`); both still at 60%, so a section's band over
   it still shows. See [Cam](cam.md#playing-along-with-a-file).

12. Follow-up to 8: its deploys (0.2.202611191545, RC and GA) put the
    page live, client ID and all, but their check failed: it searched
    the live page with `curl | grep -q`, and with the page now longer,
    grep stopped reading before curl had written it all, curl failed
    (23) and, under `pipefail`, so did the check. The deploy now fetches
    the index page and the privacy policy whole, then searches them. See
    [deploy](deploy.md).

13. **"Make it the first button so it is not weirdly the only one
   without label among labeled ones."** Follow-up to 9 (Two columns):
   the Two columns toggle, an icon alone, now comes first among the
   Text view's buttons in the app bar, before Copy, instead of between
   the labelled Copy and Rescan. See
   [tab recognition](tab-recognition.md#text-view).

14. **"In the mini player, make 'arrow back' be << (-10s) and arrow
   right the flipside."** The ← and → keys now skip the play-along
   player 10 seconds back and on (as its « and » buttons do) wherever
   its sidebar shows: the Text view, a capture's files, a file's screen,
   as well as Cam, where they already did. The keyboard shortcuts
   overlay already listed them there. They're handled with 0, 1 and the
   space bar in `PlayAlongKeys` (Cam's own copy is gone); typing in a
   field (the Text view's editor) still moves the cursor. See
   [Cam](cam.md#keys-in-every-screen).

15. **"Let's make the play bar the primary color, red if recording and
   the selection bar the secondary color, all a little transparent."**
   In the play-along player, the part played stays the theme's primary
   colour (red, its error colour, while a take records). The section
   (its range under the progress bar, its times, and its band over the
   bar) is now the theme's secondary colour; it was primary. The part
   played, the band and the range's line are all at 75% opacity (the
   part played was 60%, the band 50%). See
   [Cam](cam.md#playing-along-with-a-file).

16. **"When a chord or scale is added with + button, add the chord /
   scale name on top of the phrase bar."** The dictionary's + now writes
   the chord's or the scale's name on the line above the phrase, over
   the first column written; a progression's names share that line,
   each over its chord (what's written is at least as wide as its name
   and a space). A line of names already there takes it (the names
   after it pushed right with their notes); otherwise, or with a heading
   in the way, a line of its own goes in above the phrase. `TabWriter`'s
   `write` takes the name. See
   [dictionary](dictionary.md#writing-in-the-text).

17. **"On the search results on the dictionary besides the open button
   add a '+' button to add the link to the capture."** Each YouTube
   video and Cifra Club song in the dictionary's results now has a
   **+** ("Add to the capture") just before its open-in-new mark, on a
   capture's screen (and the file screen or Cam over it). It adds the
   result to the capture as a link, as Add's Link does (a Cifra Club
   page imported beside it as a PDF), named by its title; "Link added
   to the capture", or "That link is already in the capture" for one it
   has. No + on Home, on a capture shared to read or opened by its
   link. New strings `dictionaryAddLink`, `dictionaryLinkAdded` and
   `dictionaryLinkThere` in English, Spanish and Portuguese. See
   [dictionary](dictionary.md#adding-a-result).

18. **"Remove the 'type a chord' paragraph, just a 'type anything'
   placeholder and the pills is fine. Not even need so many pills, just
   the first (same name), a couple simple chords, the accidented ones, a
   few scales."** The dictionary, nothing typed, no longer explains
   itself in a paragraph (`dictionaryIntro` removed): the field's
   placeholder says "Type anything" ("Escribe lo que quieras", "Digite o
   que quiser"; it was "A chord, a scale or a song"). The pills are the
   capture's title first, as before, then `C`, `Am`, `F#m7b5`, `Bb`, `A
   minor pentatonic`, `E blues` and `D dorian` (eleven examples before;
   `Am7`, `G/B`, `Bø`, `GΔ7`, `Cadd9` and `Am11` dropped, `Am` and `Bb`
   added). The Chord symbols key under them stays. See
   [dictionary](dictionary.md).

19. **"The chords dictionary below is fine, reduce font size a bit."**
   The dictionary's text (in the panel below the screen and in the
   sidebar alike) is now the app's text theme at 90%: the field, the
   results' headings, notes and degrees, the pills and the rest about
   1.5 px smaller (16 → 14.4, 14 → 12.6), a result's name 24 → 21.6.
   The diagrams keep their sizes. See [dictionary](dictionary.md).

20. **"The search button can be just a magnifying glass beside the text
   field, no need for a line below."** The dictionary's **Search
   YouTube** was a button on a line of its own under "Not a chord or a
   scale…". It is now a magnifying glass at the field's end, before its
   ✕, shown once something is typed (tooltip "Search YouTube"), and the
   decorative magnifying glass at the field's start is gone. It sits in
   the field, not after it, so the panel below the screen at its
   narrowest (a phone with another sidebar open) keeps the field's
   width. The sentence over the results now reads "Not a chord or a
   scale: “…” on YouTube and Cifra Club." (it said "Search YouTube for
   “…”."), in English, Spanish and Portuguese. See
   [dictionary](dictionary.md).

## 2026-11-20

1. **"Lets add a couple more font colors to the editor download
   settings, using the theme primary and secondary colors besides black
   and white."** The tab's style in the video editor (the colours its
   bands are drawn in, on the picture and in the downloaded video)
   offers four colours now: White on black and Gold on black, as before,
   and two new ones, **Amber on black** and **Sand on black**: the app
   theme's primary (`#F2BE6E`) and secondary (`#DCC3A1`) as text on
   black ("Ámbar/Arena sobre negro", "Âmbar/Areia sobre preto"). They are
   the colours of the theme's dark scheme, made for dark backgrounds,
   fixed so a video looks the same on any device, whatever its theme (a
   test keeps them equal to the theme's). Kept in the edit as `colors`
   `primary` and `secondary`. Both the style panel and the band's
   toolbar on the picture show the four swatches. See
   [video edit](video-edit.md).

2. **"now lets make the edit view and the cam view the same. when a
   video is open, open it in the editor with it being the only track.
   when a backing track is selected, open that in the "main" track
   instead. when a recording starts, record on a separate row on top of
   those (bottom om the screen, let the opened one be first). also let
   the current video "download" settings (watermark, faders, delays,
   etc) be a side bar view, toggled on top, just like metronome,
   dictionary and others."** Built in steps, one pull request each.

   **Step 1 of 6: the Download settings in a sidebar.** This step
   moves the video editor's settings into a sidebar: what was beside
   the viewer on a wide screen, and under it on a phone (the Master; On
   the video, its chips for the tab, the title, the watermark and the
   fades, with their fields and the tab's style; the song's details
   with its nudges, delay, Remember, Auto-align and Cut to the song) is
   now the **Download settings** sidebar, with its title and ✕, shown
   and hidden by a new **Download settings** button (a tune icon) in
   the editor's app bar, as the metronome's and the dictionary's
   buttons do theirs. It's beside the viewer where the editor's room is
   wide (840 points, or 560 in a window under 480 high, the on-screen
   keyboard aside), 320 points by default and resizable by its edge
   down to 224 (the width kept with the other sidebars'), and under the
   viewer on a phone. It's open the first time in each session, and
   hidden it stays hidden in the next editor of the session. A tap on
   the title, a fade's badge, a long press on the band (a phone) or a
   tap picking the band (a wide screen) shows it where hidden, scrolled
   to that field. The editor's app bar also gets **Dictionary** and
   **Metronome**, their sidebars beside the editor (usable during a
   download, the metronome playing on from the file's screen); whether
   the editor is wide now goes by the width of its own room, beside
   those sidebars, not the screen's, and its body is laid out at least
   360 points wide, cut rather than squeezed beside them on a phone. On
   a phone, Dictionary, Metronome, Share and About go into a **More**
   menu (⋮). In English, Spanish and Portuguese. See
   [video edit](video-edit.md#download-settings),
   [dictionary](dictionary.md), [metronome](metronome.md) and
   [keyboard shortcuts](keyboard-shortcuts.md).

   **Step 2 of 6: the opened video as its only row.** In the video
   editor, a video now opens as the only row of its timeline: the empty
   dashed "Add a song" ("Add a track") lane under it is gone. **Add a
   song** (**Add a track**) is in the menu the video's row's name opens
   (a ⋮ beside "Take" or "Video sound", while it's the only row) and in
   the Download settings' song section, where the song's details are
   once there's one; either opens the same sheet. The rows' names are 16
   points wider (72 on a phone, 136 on a wide screen), the ⋮'s room, so
   the ⋮ doesn't cut a name short ("Sonido del video" stays whole on two
   lines on a phone). A song picked gets a
   row of its own under the video's, and a take whose song is lined up
   from its log opens with both, Take then Song, the Song row there from
   the first frame (empty while its player opens) so the viewer doesn't
   jump; Remove takes the row away, and Reset puts a take's back. The
   dock is as high as its rows (82 points for the video alone, 128 with
   a song, where it was always 128), so the viewer grows, and a phone on
   its side now has room for the cut's steps under a video alone. Inside,
   the timeline is built from rows (`_rows`), and the ruler, the
   playhead, a tap on a row and the zoom go by the time axis's getters
   (the opened video's for now), so a later step can put a backing
   track in the main row. In English, Spanish and Portuguese (the
   existing labels). See [video edit](video-edit.md#the-song-row).

   **Step 3 of 6: Cam's work in a session of its own.** This step
   changes nothing the user sees, so that a later step can show Cam in
   the editor's view. What Cam does moved out of its screen into
   `CamSession`
   ([`cam_session.dart`](../tabcam_app/lib/capture/cam_session.dart), a
   `ChangeNotifier`): the camera and Try again, the head gestures, the
   tab and auto-pass, the microphone, its input volume and Cam's
   settings, the takes (Rec, the / and . keys, a take saved with its log
   and its song measured, `TakeSyncer`), Play and Cam's keys. It makes
   its play-along list as first used, opening on the file it's handed
   (none here: the first to play) and by itself unless told not to. What
   it has to tell the user comes out as a `CamNote`, which the screen
   says in the app's language. Its widgets moved to
   [`cam_controls.dart`](../tabcam_app/lib/capture/cam_controls.dart):
   `CamView` (the camera, its error, or the take playing back),
   `CamPhrase` (the phrase, still keyed `neckline`) and `CamStrip` (Rec
   with the microphone's menu and the level meter, Play, Tab and
   Auto-pass, with the same keys and tooltips). `PlayAlongScreen` keeps
   its constructor and its statics (`now`, and `takeName` and
   `takePlaysHere` beside it) and only lays these out, rebuilt as the
   session changes; the session lets go of the camera, the players and
   the timers in the order the screen did. The Cam suites pass
   unchanged (`play_along_test`, `count_in_test`,
   `backing_section_test`, `backing_speed_test`, `place_cam_test`,
   `keys_help_test`, `take_log_test`, `cloud_ocr_test`). See
   [Cam](cam.md).

   **Step 4 of 6: one view for editing and Cam.** The video editor and
   Cam are now one view, `StudioView`
   ([`video_edit_screen.dart`](../tabcam_app/lib/screens/video_edit_screen.dart),
   Cam's parts in
   [`video_edit_cam.dart`](../tabcam_app/lib/screens/video_edit_cam.dart)):
   one frame whatever is in its **main row**, a page opened to edit or,
   in Cam, the camera. `VideoEditScreen` and `PlayAlongScreen` keep
   their constructors and build it. In Cam the camera is the viewer,
   the phrase under it, and the dock under them has Cam's controls (Rec,
   Play, Tab, Auto-pass) over the ruler and the main row: the backing
   track chosen in the play-along sidebar (or loaded there by itself),
   its name, the part played and its section on a bar as long as the
   ruler, played and paused from the row's header ("Play the song"), a
   tap or a drag on it taking the same player there (`BackingTrack.seek`,
   kept within the section); with none loaded, a dashed **Play along
   with a song…** opens the sidebar with its first file loaded. A take's
   **Edit** in the sidebar now opens the take in place, in the camera's
   place, instead of the editor pushed over Cam: the editor's viewer,
   transport, rows (Take, then its Song), Download settings, app bar
   and keys, with **Back** at the app bar's start. The camera stays open
   behind it, its head gestures paused; the metronome plays on and the
   dictionary stays open. Back, or a file tapped in the sidebar (which
   then plays in the main row), keeps the edit and puts the camera back
   with the song as it was. The keys go by what's in the main row: Cam's
   and the play-along player's with the camera, the editor's alone with
   a take (the space bar plays its preview; /, ., 1 and 0 do nothing),
   and the keyboard help lists that state's. In a short window the
   controls always show and the phrase wherever it fits, the camera
   taking what's left; the rows come after them, only where the camera
   keeps at least 160 points, so a phone on its side keeps the camera,
   the whole phrase (six strings too) and the controls, without the
   rows. The rows also give way where their bar would be narrower than
   120 points (a phone beside the sidebar, whose player has the same
   song); on a phone, and on a phone on its side, a take's Edit hides
   the sidebar so the editor has the room, and the camera's return
   shows it again. While a take is edited, its song deleted in the
   sidebar leaves its Song row first, as Remove does (its player let go
   of, the edit no longer naming it). In English, Spanish and
   Portuguese. Tests: a new `studio_test.dart` (the main row switched in
   place; Cam's view: the song as the main row and its seek, Play along
   with a song…, Edit in place and a file picked during it, the take's
   song deleted while it's edited, the keys by state, the camera and the
   metronome through Edit, the settings as the dictionary narrows the
   room, a phone's Edit and Back, a phone on its side with a six-string
   phrase and at the largest text, the tab hidden giving the rows its
   room),
   `BackingTrack.seek` in `backing_section_test.dart`, and Cam's Edit
   test in `play_along_test.dart` rewritten for Edit in place. In a
   browser (a release web build of Cam's view with the browser's fake
   camera and the real head tracker, driven by Playwright in Chromium
   and WebKit, 1280 and 390 wide), through a take's Edit and Back, twice,
   the camera preview's `<video>` stays in the page and plays on while
   the take is edited (only not drawn), shows live again after Back,
   and the head tracker is paused then active again. Not yet tried on a
   phone, nor with a real face nodding. See
   [video edit](video-edit.md#in-cam), [Cam](cam.md#cams-view),
   [keyboard shortcuts](keyboard-shortcuts.md),
   [navigation](navigation.md), [dictionary](dictionary.md) and
   [metronome](metronome.md).

   **Step 5 of 6: the take records on its own row.** In Cam, a take now
   has a row of its own in the dock, right under the main row (the
   opened one first): the take's row
   ([`video_edit_cam.dart`](../tabcam_app/lib/screens/video_edit_cam.dart)).
   While a take records it's red, its header says how long it has
   recorded ("● 0:12", told four times a second by `CamSession.elapsed`,
   a ticker that runs only while recording and is stopped on Stop and
   as Cam closes, rebuilding only the dock, never the camera's preview),
   and its bar shows, along the main row's song, the parts of the song
   that have played in the take so far, as its log notes them
   (`SongNotes.soFar` and `songSpansOn` in
   [`take_log.dart`](../tabcam_app/lib/capture/take_log.dart)): the
   block grows as the song plays, stops while it's paused, and a song
   moved on meanwhile plays on in a block of its own after a gap. With
   no song with a time in the main row, the ruler is the take's clock,
   rounded up to the next 30 seconds. After Stop the row is the take,
   named as it is ("Take 10:01"), placed where it played along the song
   from its log, or unplaced (a dashed bar) when the main row has
   another song or none; its name opens **Play the take** (Cam's Play)
   and **Edit the take** (the take in the camera's place, as the
   sidebar's Edit, the song that played along paused first, Back
   putting the camera back). The next take, by Rec,
   / or ., replaces it, and Cam opened again shows the capture's last
   take the same way. Where the window is too short for both rows, the
   take's gives way first. The take itself is saved, logged and lined
   up as before. In English, Spanish and Portuguese. Tests:
   `take_log_test.dart` (`soFar`, `songSpansOn`) and `studio_test.dart`
   (the row on Rec, growing with the song, a gap where it moved, the
   camera's preview not built again by the ticks; the take after Stop,
   placed from its log; Play, / twice, Edit to Take then Song, the song
   paused, and Back;
   the take's clock without a song, from 0:30 to 1:00; no timer left
   once Cam closes while recording; Cam opened again, placed, then
   unplaced with the take itself in the main row). See
   [Cam](cam.md#the-takes-row) and [video edit](video-edit.md#in-cam).

   **Step 6 of 6: Rec over this.** The video editor gets a camera,
   **Rec over this**: in the transport right after To the end, and on a
   phone first in the app bar's ⋮ menu, where the transport has no room
   for a third button beside Start here and End here (they keep their
   48-point size: named only where both fit by their names, measured at
   the text size, and where half the row is too little for them, the
   time at the left gives them room). It records a take over the video
   edited, "the opened one first". It's tabs.cam Premium's, as Cam is:
   without Premium (`premiumNow`, as the watermark) a press shows
   Premium's card, led by what Cam does, and no camera opens; a small
   lock on the camera and its tooltip say it's Premium's only once the
   service said the user has none (`CloudOcr.free`), as the event
   screen's Cam tool does. With it, the edit is kept, the editor's
   players are let go of, and Cam's camera takes the video's place in
   the same view, with the video in the main row as the song playing
   along, loaded paused where the preview was (nothing else loaded on
   the way, even where a take's Edit had hidden the sidebar), and the
   play-along sidebar open on it; Rec records over it, and the take's
   row then offers Play and Edit, Edit giving the take with the video
   lined up as its Song. **Back** puts the edit back as it was kept
   (what plays along paused first), and Back again closes the editor.
   No page Back is still to bring back shows Delete or Edit in the
   sidebar, and one synced away meanwhile is skipped (nothing left, the
   view closes). The video plays raw, its file as it is (no trim, fades
   or Song row of its own): a take's log notes where in the file its
   song played, and a take's edit has one song lane. In the editor
   opened over the file screen, Cam's session is made only when it's
   first pressed (on the video's capture, its sidebar not opening by
   itself), its camera, microphone and face detection opened only once
   the editor's players are let go of, so an editor where it's never
   pressed opens none of them; once made, it stays open behind the edit
   until the editor closes, as in Cam. In Cam, a take edited in the
   camera's place offers it too. In English, Spanish and Portuguese.
   Tests: `studio_test.dart` (with Premium: by To the end, no lock, the
   edit kept, the editor's player let go of, the video in the main row
   on a player of its own from where the preview was, paused, the list
   open on it, a take recorded over it with the video as its song,
   placed in its row, its Edit giving Take then the video with neither
   the video nor the take offering Delete, Back to the camera, Back to
   the edit as kept with the song paused; without Premium: the lock,
   the card and no camera, no cameras asked for and nothing asked of
   the take's sound; Premium not known yet: no lock, the card, no
   camera; an editor where it isn't pressed asks for none of them; on a
   phone, in the ⋮ menu with the trims 48 points, Back giving the edit
   the width with the sidebar hidden, and Rec over this again on the
   same camera; on a phone, a take edited in Cam with the sidebar
   hidden, one player more, the take's; a take edited in Cam put in the
   main row, Back to its edit, then the camera; the page on Back's list
   synced away, Back closing the editor), the editor's frame test
   checks it on screen with the transport's buttons at full size at
   every size and language (on a phone, in the ⋮ menu), and the phone
   ⋮ test has it at the largest text in every language. Not yet tried
   on a phone. See [video edit](video-edit.md#rec-over-this),
   [Cam](cam.md), [navigation](navigation.md) and
   [tabs.cam Premium](cloud-ocr.md#in-the-app).

## 2026-11-21

1. **"In the files view, show create date after file name in smaller
   darker font."** Each row of the capture's file list (the Files view,
   contributions included) shows the date the file was made after its
   name, in the theme's small text and a dimmed colour: "Nov 21" this
   year, "Mar 4, 2025" before, in the app's language (`fileDate` in
   [`event_screen.dart`](../tabcam_app/lib/screens/event_screen.dart)).
   The date is the file's ID read as a time (`timeOfId`, as the
   play-along sidebar groups takes by day), so every file has one, old
   ones too; an ID that isn't a time shows none. Beside the name where
   the row has room, on the line under it on a phone, where the row's
   buttons leave the name about 80 px: neither cuts the other. Tested in
   `file_dates_test.dart`. See [event screen](event-screen.md#file-dates).

2. **"When a download is made in the editor, keep a copy of the
   downloaded file and use that when the user plays from the file
   preview or file viewer or when shared."** The editor's Download of
   **the video** (not the video without sound, the sound only, a video
   downloaded as it is, nor a download cancelled) now keeps the file it
   made with the video's page, as its **render** (`render` on the page:
   the file's ID and extension, the edit it was made from and the title
   it shows; `Library.keepRender`), a file of the capture's own beside
   the video's, after keeping any change still waiting. The file list's
   play button and the file screen's player play that file, as
   downloaded (nothing mixed or drawn over it: its watermark and fades
   are in it), while it's still the edit's: the same edit, the same
   title, its file on the device (`currentRender`, `openPagePlayer` in
   [`video_page.dart`](../tabcam_app/lib/screens/video_page.dart));
   otherwise the video plays as its edit says, as before. Cloud sync
   sends and brings it like a page's file, so it plays on the user's
   other devices, for the people the capture is shared with, and for
   link holders (who get it with the capture; one not up yet is left
   out). A change of the edit (Reset too) drops it, its file deleted
   on the device, in the cloud and on the other devices; a new Download
   replaces it; it stays with a deleted video in the trash and goes
   when that's purged. A clone's videos and a published contribution's
   copy have none. Tests: `kept_render_test.dart` (the page's JSON, a
   broken one, its files; keeping, replacing and dropping it; the trash
   and a clone; when it's still the edit's; the editor keeping it, the
   file list and file screen playing it until the edit changes, a
   cancelled download, the sound only and a video as it is keeping
   none, a change waiting kept first), `cloud_sync_test.dart` (up and to
   another device, gone everywhere once the edit changes; to a reader
   it's shared with) and `public_capture_test.dart` (with the link, one
   not up yet left out). See [video edit](video-edit.md#the-kept-download),
   [event screen](event-screen.md), [cloud sync](cloud-sync.md),
   [sharing](sharing.md), [shared captures](shared-captures.md),
   [library](library.md) and [trash](trash.md).

3. **"When the user is not signed in always offer the sign in 1-click
   top right."** Signed out, every screen now has a one-click sign-in at
   its top right (`QuickSignIn`, in the new
   [`quick_sign_in.dart`](../tabcam_app/lib/screens/quick_sign_in.dart)):
   the welcome, above its own buttons, and a capture or a file opened by
   its link, as the app bar's last button (also while the capture opens
   or can't), so someone reading a shared link signs in where they are
   instead of going through the welcome. One tap signs in, with Google's
   own button on the web, Google's sheet on Android and Sign in with
   Apple on iOS; on a phone it's the icon alone, its name as a tooltip;
   signed in, or with email alone, there's none. On the web, Google's
   One Tap (FedCM, which Chrome shows at the top right on computers) was
   offered at launch only: it's now offered again each time the user is
   signed out (signing out, a session ending), once the providers have
   signed out, so Google asks first instead of signing them straight back
   in (`AuthService.offerQuickSignIn`, which waits for a sign-out under
   way). No new strings. Tested in `quick_sign_in_test.dart`,
   `public_capture_test.dart` and `session_sign_in_test.dart`. See
   [navigation](navigation.md#the-one-click-sign-in-top-right),
   [sharing](sharing.md#opening-a-link), [cloud sync](cloud-sync.md) and
   [sessions](sessions.md).

4. **"In the share link button, let the share be public, unlisted or
   private (same meanings as youtube)"**, and, asked where Public
   captures are found: search engines and the dictionary; **"also in the
   home in the future when we have enough public pages to show there"**.
   Share still copies the link on the tap; for the capture's owner a
   sheet then shows **Who can open it**: Public (anyone, also found by
   the dictionary's search and search engines; "Make public only what
   you have the right to share"), Unlisted (anyone with the link, what
   every link was until now, and the default) or Private (only the
   owner, even with the link). A choice applies at once and the link
   stays the same (its key is kept), saved on the capture (`visibility`,
   synced) and recorded by the share API, which keeps it in a new
   captures table. Private refuses the link's credentials and joining
   ("This capture is private: only its owner can open it.") and suspends
   every grant of the capture, so it goes from the libraries of whoever
   it was shared with, until it's unlisted or public again. Public keeps
   the title and artist (re-sent each time the capture syncs, so renames
   follow; in the trash it's unlisted) in a sparse index the new
   `GET /public?q=` searches; the dictionary shows "Public on tabs.cam"
   over YouTube's results when it finds some, a tap opening the capture
   as its link does. For search engines: `/robots.txt`, a `/sitemap.xml`
   of public short links (production's site only, from the share API
   through CloudFront), and no `noindex` on a public capture's preview
   and short link there. Home's list of public captures is left for
   later. The privacy policy and the store notes say so. See
   [sharing](sharing.md#who-can-open-it), [shared
   captures](shared-captures.md), [dictionary](dictionary.md#public-captures).

5. **"Lets add a stem separation feature. In the editor, per track. When
   activated, this feature 'splits' the sound into its instruments. No
   need for a great algorithm for now, do the easy thing now we'll
   improve it later."** Each of the video editor's sound lanes (the Take
   row's and the Song row's) has **Split into instruments**, a switch in
   its volume popup under Channels and Balance; on, the lane has four
   instruments, **Vocals**, **Drums**, **Bass** and **Other**, each with
   a Mute and a 0–100% slider of its own (muting keeps the level), kept
   with the edit (`ownStems`, `songStems`, written only while split, with
   the instruments not at 100%; older apps keep them and play the lanes
   whole). The easy split, on the device: a Linkwitz-Riley crossover at
   200 Hz (Bass) and 4 kHz (Drums), the band between split by its place in
   the mix, its middle Vocals and its sides Other; at 100% throughout it
   sounds as it did, and isn't processed. (Its middle band as "the sound
   minus its lows and highs", simpler still, was ruled out: the low band's
   phase would leave most of the bass in with Bass muted.) Download
   applies it on all three platforms (Web Audio IIR filters in the web's
   mix; a Media3 `StemsProcessor` on Android; the lane's processing tap on
   iOS), each a copy of `StemSplit.apply` in Dart, the frequencies sent
   from there; the preview and the file screen's player play the lane
   whole, as they do its channels and balance, with a note saying so,
   until the editor's Download is kept. Picking another song, Remove and
   Reset put a lane back whole. Tested in `lane_stems_test.dart` (the
   model, the plan and the split's levels at each pitch),
   `video_edit_test.dart` (the popup), `web_lane_stems_test.dart` (Chrome)
   and `RunnerTests` (iOS); the Kotlin compiled. See
   [instruments](stems.md), [video edit](video-edit.md#a-lanes-instruments).

6. **"only show the tools (metronome, dictionary, help) to logged in
   users. same for navigation (edit, rename, delete). only show edit
   rename and delete for the same user that created (owns) the file.
   other users are read only and must not see those buttons."** Signed
   out, a capture opened by its link (the only screen a signed-out user
   reaches besides the welcome) and a file opened from it have no
   **Dictionary**, **Metronome** or **keyboard shortcuts' help**: not
   their app bar buttons, not their items in a phone's Text view More
   menu, not the H key, and not their sidebars, even left open
   app-wide from before signing out (the metronome stops there, as on
   a screen without it). Signed in, a link's capture has them as
   before. On the file screen, **Rotate**, **Edit**, **Rename** and
   **Delete** now show only to the capture's owner: on a capture shared
   with the user or opened by its link, and on a contributed file,
   they're gone instead of greyed out (an image keeps its Original /
   Scan view, which only changes what shows; a reader's video, PDF,
   recording or link has no bottom bar at all). The capture's own
   screen, Home's cards and the play-along sidebar already left Rename,
   Delete, reordering, a take's Edit and the text tab's editing tools
   out for readers. Tests: `public_capture_test.dart` (signed out, with
   the dictionary left open: no tools or sidebars on the capture, its
   Text view, a phone's More menu or a file's screen, which has only
   its view; signed in by its link: the tools, no Rename) and
   `rename_files_test.dart` (a reader's link has no bar, its name
   renames nothing; a reader's photo has only its view). See
   [event screen](event-screen.md#file-screen),
   [sharing](sharing.md#opening-a-link),
   [shared captures](shared-captures.md),
   [navigation](navigation.md#signed-out-the-welcome),
   [dictionary](dictionary.md), [metronome](metronome.md) and
   [keyboard shortcuts](keyboard-shortcuts.md).

7. **"For all the text view, let the user have another button to select
   text vertically (besides the edit in place / insert mode). For all
   buttons, if there is a selection, make the action only on the
   selected notes. Let's have a select all shortcut (cmd+a) and select
   next / phrase (cmd+l), with respective buttons."** The Text view's
   editing tools gain three, after Overtype: **Vertical selection**, a
   toggle (off by default) under which a drag, Shift and the arrows, or
   a phone's handles select a block, the same columns on every line
   (drawn by the text's controller, the field's own selection hidden);
   **Select all** (⌘A, Ctrl+A off Apple's systems); and **Select
   phrase** (⌘L / Ctrl+L): the cursor's phrase, and pressed again the
   next one too. With notes selected, the tools work on them alone: −
   and + change every selected fret together (none past 0 or 99), ++
   and −− move every selected note a string together (all or none; a
   block follows them), | and = go into the selected lines alone at the
   selection's first column, |> and <| end only the selected lines
   together, New phrase goes under the selection, and Copy copies the
   selection (a block a line of it per line). Typing, pasting or
   deleting over a block does it on each of its lines (Overtype keeping
   the columns), and ⌘C / ⌘X copy and cut a block. The keys overlay
   lists ⌘A and ⌘L under "In the Text view". Logic in
   [`tab_editing.dart`](../tabcam_app/lib/screens/tab_editing.dart)
   (`TextBlock`, `selectionSpans`, `bumpSelected`, `moveSelected`,
   `barOnLines`, `spacerOnLines`, `replaceBlock`, `BlockFormatter`);
   tested in `tab_selection_test.dart` and
   `tab_text_selection_test.dart` (a mouse drag making a block, the
   keys on Android and macOS, Copy, ⌘C, typing and Backspace over a
   block), and in Chromium, WebKit and Firefox on a web build of the
   Text view driven by Playwright (⌘L, ⌘A, a mouse drag making a block,
   ⌘C copying it, + on it, a key and Backspace typed through the
   browser's text input going on each of its lines, Select phrase, and
   typing at a cursor as before once it's off). Not yet tried on a
   phone. See
   [tab recognition](tab-recognition.md#selecting) and
   [keyboard shortcuts](keyboard-shortcuts.md).

## 2026-11-22

1. **"if a user is already logged in, in the index page, move to the
   app"**. The index page (`/`) sends anyone signed in on the browser
   (a tabs.cam session, or a Google sign-in whose token is still good:
   the same check that showed "Open your tabs" and "Signed in as …")
   straight on to `/app/`, from its first script, the page blank
   meanwhile and replaced in the history so Back skips it. Those
   signed-in touches are gone with it, as only visitors not signed in
   see the page now; a capture's link naming the root (`/?c=…`) still
   goes on to the app with its query. Checked in Chromium, WebKit and
   Firefox. See [index page](index-page.md#signed-in-already).

2. **"in the text tab view in the editor also let it have zoom and drag
   controls"**. The Text view (the tab's text editor) gets a PDF view's
   **Zoom in** and **Zoom out**, over its bottom right, with **Drag to
   move** (a hand, a toggle) over them, in the editor and in Two columns.
   The zoom is the text's size (50% to 300% in eight steps; zoomed, the
   percentage shows between the buttons and, tapped, puts it back to
   100%), so the text still edits and the widest lines don't wrap; a
   button's zoom keeps the top left of what shows in place. A pinch (two
   fingers or a trackpad's) and Ctrl / ⌘ + the wheel zoom too, about
   where they are, the wheel not scrolling meanwhile. Drag to move puts
   a layer over the text: a drag, a mouse's too, moves it any way
   instead of selecting or editing, and the wheel still scrolls. Neither
   is kept. Tested in `text_zoom_test.dart`. See [tab
   recognition](tab-recognition.md#zoom-and-drag-to-move).

3. **"add a "back to beggining" button to mini player sidebar (equals
   pressing zero)"**. The play-along sidebar's frame has a **|◀** button
   first among its controls, before «: "Back to the start (0)" (in
   Spanish and Portuguese too), which does what the **0** key does
   (`BackingTrack.restart`, the one method both call): back to the start
   of the file, or of its section when one is set, count-in included;
   paused, it stays paused there; playing, it starts over as Play starts
   it. In every screen with the sidebar (Cam, the file screen, the
   editor). The row of buttons still fits the narrowest sidebar (160
   px), scaled down as before. Tested in `backing_section_test.dart`.
   See [Cam](cam.md#playing-along-with-a-file).

4. **"when spacepar is pressed to pause the mini player also stop the
   recording"**. In Cam, the space bar pausing the play-along sidebar's
   song (playing, or counting in) while a take records now stops the
   take too, saved as Stop (Rec) saves it; until now the take recorded
   on. **1**, the song's play / pause as the space bar (one key in the
   request of 2026-11-17, one code path), does the same. Playing the
   song with either never starts a take, and the frame's own Pause
   button still only pauses the song. `PlayAlongKeys` tells a key's
   pause (`onKeyPause`, through `PlayAlongBeside`), and Cam answers with
   `CamSession.keyPaused`: Rec's Stop when a take records and Rec can
   be pressed. The other screens with the sidebar have no take, so
   nothing changes there. Tested in `play_along_test.dart`. See
   [Cam](cam.md#space-stops-take).

5. **"make sure that when a capture is shared all files are included,
   including timings so that auto pass works"**. Checked end to end:
   the capture's `event.json` reaches whoever it's shared with as a
   whole (by email, joined, or by its link; the share API's read-only
   credentials cover its whole folder, `<owner>/events/<id>/*`, with
   no filter by file), and with it every page's take log and the songs'
   phrase passes, so the shared capture itself has them all. The gap
   was the user's **own copy** of a shared capture, where Cam records
   (and Add adds): made once, the first time, it never took what the
   owner added after, neither files nor timings: a copy made before the
   owner recorded the passes had none, so auto-pass didn't turn the tab
   there. Now the copy [catches up](library.md#catching-up) each time
   Cam, Add or a file's edit view goes to it: the files it never had
   (each with its take log, naming the copy's songs), the owner's passes
   for songs it has none for, and a take's song found in its sound; what
   the user deleted or recorded in it stays theirs. A clone keeps which
   page of the original each of its pages is (`clonedPages`, synced),
   and copies each page whole, as its JSON has it (any key a newer app
   keeps with a page comes too), instead of field by field. The zip
   download is unchanged: it's the files for people (no take logs, no
   passes), not something tabs.cam reads back. No server change. Tested
   in `shared_timings_test.dart`. See [library](library.md#catching-up),
   [shared captures](shared-captures.md).

6. **"when the user places a phrase pass event, mark it in the take
   track timeline just as it is marked on the mini-player timeline."**,
   then, instead: **"actually, make the time marks show in the backing
   track track, and associate with that so that users can delete their
   takes and keep the timings for auto pass"**. The song's phrase
   passes (its own, kept with the capture by its page ID, as before)
   are now marked on the video editor's song rows with the play-along
   player's ticks (`PhraseMarks`, made public from the sidebar): on
   Cam's main row (the backing track, on its own time; a pass recorded
   shows at once, Clear takes them away) and on the edit view's Song
   lane, where the song plays them along the video (moved and trimmed
   with it, clip by clip, zoomed with the lanes; `songPhrasesOnLane`).
   The timings were already the song's, apart from any take: deleting
   or purging a take never touched them, and auto-pass keeps turning
   the tab along the song with no take left (now tested). For songs
   with none kept while their takes have passes (none noted, or
   cleared by an older app), a take deleted, purged or deleted from the
   user's contribution now gives the song its takes' passes, at the
   song's times their logs noted (`songPhrasesOf`), all the capture's
   takes along it merged oldest first as live passes are, so they
   outlive the take. Clear on the player's bar now keeps the song as
   cleared, an empty list in `phrases` (older apps read it as none), so
   no take gives its passes back. Several takes along one song: the
   song's passes are all of theirs merged, as recorded. See
   [cam](cam.md#phrase-passes), [Cam's main row](cam.md#the-main-row),
   [video edit](video-edit.md#the-song-row), [trash](trash.md).

7. **"also the waveform preview would be great to work, seems not to be
   appearing since merger with cam mode"**. The editor's lanes still
   drew their waveforms (checked live), but Cam's rows, which came with
   the merge, never had any: Cam's main row ("Song") now draws the
   song's sound over its bar (brighter in the section), and the take's
   row, once the take is saved, the take's own sound in its blocks,
   fitted to the song's speed. Read on the device as the editor's, and
   the last six kept (`WaveCache`), so Cam opened again draws them at
   once without reading again; none while recording, nor on a desktop
   build. `WavePainter` takes a rate per span for the fitting. Tested
   in `studio_test.dart` and `waveform_test.dart`. See [Cam](cam.md#waveforms-in-cams-rows).

8. **"in the index page add an "open source and learnable" link pointing
   to our github project and prodbytes substack"**, then **"make it
   "Open" in the top menu"**. The index page's top bar has **Open**
   after Scan, Record and Share, to a new box under the features
   (`#open`, numbered 04, like Share's without a picture): **Open source
   and learnable**, the code open under the MIT License to read, run
   and learn from, and the Production Bytes newsletter on how it's built
   and shipped, with links to the GitHub project
   (https://github.com/prodbytes/tabcam) and the Substack
   (https://prodbytes.substack.com/). The top bar's links now scroll
   their section to just below the bar (`scroll-margin-top`), where the
   pictureless boxes (Share, Open) used to land with their top under
   it. See [index page](index-page.md#the-page).

9. **"i dont see the download and settings tab (with watermark, title,
   faders, etc) that are gone since merger of views, they should be a
   tab of the sidebar now"**, then, asked: the tab replaces the panel
   everywhere, and with the camera in the main row it offers Edit the
   take. Since the merge, the Download settings showed only while a page
   was edited, in a panel beside or under the viewer (on a phone, under
   it), and never with the camera in Cam's main row. They're now the
   **Download** tab of the editor's sidebar: in Cam's view the
   play-along sidebar has tabs at its top (`SidebarTabs`,
   [`sidebar_tabs.dart`](../tabcam_app/lib/screens/sidebar_tabs.dart)),
   **Play along** (its files, kept loaded meanwhile) and **Download**,
   and ✕ to hide it; in the editor alone (over the file screen) a
   sidebar of its own with the Download tab alone
   (`DownloadSidebarBeside`), as wide as the play-along sidebar (one
   width, `SidebarWidths.playAlong`, at least 224 points on Download).
   The panel beside and under the viewer is gone, and with it the
   phone's fields in place of the chips and their Done buttons, the
   Fades chip's tune button and the Tab chip's palette: the tab always
   has the roomy layout (chips, then the title's fields, the Master,
   the fades' sliders and the tab's style, then the song). A take's Edit
   turns the sidebar to Download, the camera back to Play along. With
   the camera in the main row, the Download tab says a take's download
   is set while it's edited, over **Edit the take** (the take's row's
   take, in the camera's place, the sidebar staying on Download, even
   on a phone; greyed with no take, while one records or saves, or
   during a download). The app bar's **Download settings** (tune) and
   **Play along** (♫) show the sidebar on their tab, or hide it where
   theirs shows. A phone opens the editor alone with the sidebar
   hidden (the editor keeps its width), until asked; a tap on the
   picture that opens a field (the title, a fade's badge, a long press
   on the band) shows the sidebar at it. In a sidebar under 400 points
   high (a phone on its side) there are no tabs, so the play-along
   player keeps its room (the app bar's buttons switch). A take's Edit
   on a phone on its side no longer hides the sidebar (the editor
   keeps 360 points beside it). In English, Spanish and Portuguese
   ("Play along", "Download", "Hide the sidebar"; the Done and "Change
   the fades" strings, unused now, removed). Tests: the Download
   settings suite rewritten for the sidebar (`download_settings_test`),
   the phone tests of the tab's style, the fades and the title
   (`tab_style_test`, `fades_test`, `title_watermark_test`), and in
   `studio_test` the tabs through Edit and Back and the Download tab's
   Edit the take with the camera (wide and on a phone). See
   [video edit](video-edit.md#download-settings) and
   [Cam](cam.md#the-sidebars-tabs).

10. **"Add both buttons "." (clear take, restart from the beginning) and
   ("," or "/") (start a new take, from beginning, but keep the old one).
   When I say beginning that should include the 2s "breath" intro."**
   Cam's controls gain **Redo** (the . key; on only while a take
   records) and **New take** (the / key, and now the comma key too),
   right after Rec. Both keys and both buttons now start the next take
   **from the beginning**: the song in the sidebar stops at once, back
   at its start (its section's), silent while the take is saved (New
   take) or thrown away (Redo), and plays with the next take after its
   2-second count-in, so every take opens with its breath, then the
   song from the top. Until now / left the song paused where it was and
   played it on from there. Not recording, /, , and New take start a
   take with the song from its start, as . did already. The comma key
   no longer turns the tab (the keypad's decimal key typing "," is
   still .). Tooltips name the keys ("Redo (.): …", "New take (/ or ,):
   …"); the keys overlay lists / and , together. With six controls on
   a phone, a name too wide gets smaller (down to 80 %) before it's cut
   short; with the real Roboto the English names fit whole at 360
   points. In `cam_session.dart` (`nextTake`) and `cam_controls.dart`
   (`_Label`); tested in `play_along_test.dart` (the buttons; / and .
   with a song, the song back at its start each time; the comma key).
   Not yet tried on a phone. See [Cam](cam.md#new-take-key) and
   [keyboard shortcuts](keyboard-shortcuts.md).

11. **"In the cam view (record / editor) also have button for down and
   up (pass phrase up and down), always tooltip the keyboard shortcut
   on all buttons."** The arrows beside Cam's phrase, which pass it, are
   now **↑** and **↓** (they were ‹ and ›), as the keys that pass it,
   their tooltips "Previous phrase (↑)" and "Next phrase (↓)" (they
   said "Previous line" and "Next line"). Every button in Cam and the
   editor that has a key now names it in its tooltip: the player's «
   and » ("Back 10 seconds (←)", "Forward 10 seconds (→)"), the
   editor's "To the start (Home)" and "To the end (End)", Cam's main
   row's "Play the song (space)" (only while the sidebar shows, where
   the space bar is the song's), and Stop's "new take (/ or ,)"; Rec,
   Redo, New take, |◀ (0), Play (space) and the keyboard button (H)
   named theirs already. Kept as a rule: the design guidelines in
   [CLAUDE.md](../CLAUDE.md) and [keyboard shortcuts](keyboard-shortcuts.md)
   say every button with a key names it in its tooltip. Tested in
   `play_along_test.dart` (the arrows' icons and every tooltip in Cam)
   and `video_edit_frame_test.dart` (Home, End). Built on the Redo and
   New take change before it. See [Cam](cam.md) and
   [video edit](video-edit.md).

## 2026-11-24

1. **"Make the default text edit type be overtype disabled (currently
   enabled)."** The Text view's **Overtype** toggle now starts off, so
   typing inserts (pushes the line right) until it's turned on; it was
   on by default. Still not remembered: each Text view opens in insert
   mode. In `tab_text_view.dart` (`_overtype`); tested in
   `tab_text_view_test.dart` (off at first, on when tapped) and
   `tab_text_keys_test.dart` (the Insert tooltip);
   `tab_text_selection_test.dart` turns it on for typing over a block.
   See [tab recognition](tab-recognition.md).

2. **"Make the icon for two column display be two column, currently
   three," and "let it be named Columns as well."** The Text view's
   **Two columns** toggle is now **Columns**, and its icon shows two
   columns side by side: Material's two stacked bars (`view_agenda`,
   outlined while off, filled while on) turned upright, in place of
   `view_column`, which has three. Its tooltips name it: "Columns: show
   the tab in two columns, split in half" and "Columns: back to one
   column, to edit" (Colunas / Columnas in Portuguese and Spanish). In
   `tab_text_view.dart` (`_columnsIcon`); tested in
   `two_columns_test.dart` (the name, both icons, no three-column icon).
   See [tab recognition](tab-recognition.md).

3. **"Show columns ruler at top of text view."** The Text view's editor
   has a **column ruler** over its text: the columns counted from 1,
   every fifth numbered (the number's last figure on its column), dots
   between (`····5···10···15`). It's in the text's font, size and
   letter spacing and starts at its margin, so each mark stands over its
   column; it scrolls sideways and zooms with the text and stays at the
   top as the text scrolls down. The cursor's column is marked. Not in
   Columns (reading) nor Fix's review. In `tab_text_view.dart`
   (`_ColumnRuler`, `_Unwrapped`'s `ruler`) and `tab_editing.dart`
   (`columnRuler`, `cursorColumn`); tested in `column_ruler_test.dart`
   (the ruler's characters, the cursor's column, the ruler lined up with
   the text's columns at 100%, zoomed and scrolled sideways, staying put
   as the text scrolls down, none in Columns). See
   [tab recognition](tab-recognition.md#column-ruler).

4. **"In the chord dictionary, in the label with string description
   (x2345) make the font a little larger."** The frets written under a
   chord diagram (`x32010`) are 1.2 times the theme's labelSmall: about
   12 px in the dictionary (its text is 0.9 of the app's), from 9.9. In
   `diagrams.dart` (`fretsLabelScale`); tested in `dictionary_test.dart`
   (the frets' size). See [dictionary](dictionary.md).

5. **"Review the function that copies a chord to the neck so it pastes
   copies correctly regardless where the cursor is (any chord where the
   cursor is should not matter, copy on the correct strings)."** The
   dictionary's + (`writeColumns`) was reviewed against every cursor
   position, and fixed where it went wrong:
   - A cursor inside a note (between the 1 and the 2 of `12`), on any
     line, split it (`12` became `10-2`); the chord now goes before the
     note, which stays whole.
   - Right after a note, the chord ran into it (`12` then `0` read
     `120`); a dash now goes first, on every line, and the name over
     the chord.
   - A phrase written low E first (`E A D G B e` from the top) got each
     fret on the wrong string; the lines' names now say which is which.
   - Two six-line phrases touching (no blank line between) got a new
     phrase; the cursor's phrase now takes the chord.
   - The cursor on the line of names (or a heading) just above a phrase
     started a new phrase; it now writes into the phrase below.
   - Any line's name or opening bar, not just the cursor's line's, is
     kept clear.
   Which line of the phrase the cursor is on still doesn't matter. In
   `tab_editing.dart` (`writeColumns`, `_phraseAt`, `_lowOnTop`); tested
   in `tab_editing_test.dart` (every line of the phrase, the line of
   names, inside a note, right after one, low E on top, touching
   phrases); two tests that expected `03` now expect `0-3`. See
   [dictionary](dictionary.md#writing-in-the-text).

6. **"In the chord dictionary, add a pin button beside the add button
   that pins a chord or scale in the view; in that case, show in the end
   of the dictionary sidebar the pinned chords,"** then **"remember the
   pinned chords for each capture in a dictionary metadata file
   (hidden),"** **"better yet, make it part of the capture metadata file
   so that it is easier to share,"** and **"all hidden to the user, just
   thinking on the system."** Beside each + (under every chord diagram,
   beside a scale's name) a **pin** pins that voicing or scale to the
   capture open, and unpins it again; it shows wherever the capture's
   screen is open underneath, on a capture the user can change. What's
   pinned shows at the dictionary's end under "Pinned", oldest first, as
   diagrams and necks with their names (tapped, looked up), + and pin;
   read only, the owner's pins show without pins. They're kept in the
   capture's event.json (`pins`: each the dictionary's query and, for a
   chord, the voicing's frets), so they sync, are shared with the
   capture and kept by a clone, and no file shows them. In
   `library/dictionary_pin.dart` (`DictionaryPin`), `capture_event.dart`
   (`pins`), `library.dart` (the clone), `dictionary_sidebar.dart`
   (`PinKeeper`, `DictionaryState.keeper`, `_PinButton`, `_Pinned`) and
   `event_screen.dart` (the keeper); tested in
   `dictionary_pins_test.dart` (the JSON and what's left out, event.json
   and a clone, every chord and scale read back, pinning, the end
   section, looking up, unpinning, read only, Home, the event screen).
   See [dictionary](dictionary.md#pinned) and [library](library.md#events).

## 2026-11-25

1. **"Let's add PS4 controller support just like shortcuts. Make the R1
   be left arrow, R2 right arrow, X same as space, circle same as zero,
   triangle same as "/", square same as ".", arrows same as arrows."**
   A game controller now works as a keyboard with those keys: ✕ Space,
   ○ 0, □ ., △ /, R1 ←, R2 →, the D-pad the arrows. Each press goes
   through the app's key handling as that key would, so every screen's
   shortcuts work from it (Cam's tab and takes, the play-along player,
   the video editor) with the same rules (the screen on top, not while
   typing in a field); the other buttons do nothing, and a held button
   doesn't repeat. The buttons are read on the device: on Android
   `GameController.kt` takes them in `MainActivity.dispatchKeyEvent` and
   tells Dart on the channel `tabcam/controller` (the D-pad is Android's
   arrow keys); on iOS the GameController framework (`ControllerButtons`
   in `AppDelegate.swift`), on the same channel; on the web the Gamepad
   API, read each frame while a controller is connected
   (`game_controller_web.dart`). `screens/game_controller.dart` turns
   each button into its key's event. The shortcuts overlay ends with a
   *Game controller* section: the buttons for the screen's keys, "=",
   the keys. Tested in `game_controller_test.dart` (each button's key,
   once while held, the channel, the buttons read each frame),
   `web_game_controller_test.dart` (the browser's controllers, and
   every button's key event on the web, whose `&` keeps 32 bits; now
   in `scripts/test-browser.sh`),
   `play_along_test.dart` (Cam from a controller) and
   `keys_help_test.dart` (the overlay's section). See
   [keyboard shortcuts](keyboard-shortcuts.md#game-controller) and
   [platforms](platforms.md).

## 2026-11-30

1. **"In the text view: when showing the two columns, let the user drag
   the divider. Also, if there is a line starting with #, use that as
   the dividing point."** In Columns, the line between the two columns
   is now a handle (`SplitHandle`, as the sidebars' edges): dragged
   sideways it shares the width differently, each column keeping 80 px
   at least; a double tap puts it back in the middle; it isn't kept. A
   line starting with `#` now starts the second column (of several, the
   one nearest the middle), before the blank-line and phrase rules. In
   `tab_editing.dart` (`splitInHalf`) and `tab_text_view.dart`
   (`_twoColumns`, `_columnsShare`); tested in `two_columns_test.dart`
   (the # break, several and on the first line; the drag, its least
   and the double tap). See
   [tab recognition](tab-recognition.md#text-view).

2. **"In the text view, collapse the tab notation to the bottom of the
   sidebar with a little up icon to present it."** The play-along
   sidebar's notation sheet now starts folded: only its heading, "Tab
   notation" with a small up arrow, along the sidebar's bottom; tapped,
   the sheet opens under it (the arrow down), and tapped again it folds.
   Not kept between Text views. Tooltips "Show the tab notation" / "Hide
   the tab notation", in Spanish and Portuguese too. In
   `tab_notation.dart` (`NotationSheet`, now stateful); tested in
   `mini_player_test.dart` (folded at the bottom, opened and folded, a
   phone's narrow sidebar opened). See
   [tab recognition](tab-recognition.md#text-view).

## 2026-12-01

1. **"In the divider, ignore the first 3 lines so that the first title
   is in one column and the second on another."** In Columns, a line
   starting with `#` among the first three lines with text (the tab's
   heading) is no longer a break, so the first title stays in the first
   column and the second title starts the second (before, only one on
   the first line was skipped, and a first title just under the
   heading could win as the one nearest the middle). In
   `tab_editing.dart` (`splitInHalf`); tested in
   `two_columns_test.dart` (a heading and a first title, the second
   title the break). See [tab recognition](tab-recognition.md#text-view).

2. **"Add this to your rules: when I ask you to 'retrain', take all the
   tabs marked as verified as ground truth for training and checking
   what is the current best way to transcribe handwritten tabs. You can
   even use Anthropic if that would improve the best case."** A
   "Retrain" section in `CLAUDE.md` defines the word: gather every
   Verified capture into `test_data/verified`, tune and score every
   candidate reader against all of them (`vscore.py`), Anthropic's
   models included, report the best and record it in
   [cloud OCR](cloud-ocr.md#verified-captures), shipping it when it beats
   what's deployed. No code changed.

3. **"In the home page for the user list the capture in order of most
   recently accessed first by default, let user sort alphabetically."**
   Home's default order is now **Recently opened** (the last opened
   first; one never opened counts as opened when it was made), instead
   of 2026-11-19's Least recently opened, and it's first in **Sort by**'s
   menu. Sorting alphabetically was there already and stays: Sort by →
   **Title** (A to Z, case and accents aside; **Artist** too). So the
   new default reaches the devices that never picked an order, the
   `libraryorder` file now keeps `sort` only once the user picks one
   (`"v": 2`); an older file's Least recently opened was written as the
   default, chosen or not, so it counts as never chosen (any other order
   in one was chosen and stays). In `library_order.dart`
   (`LibraryOrder.defaultSort`, `_chosenIn`); tested in
   `home_sort_test.dart` (the default and its place in the menu, an
   opened capture going first, the choice kept, the old file). See
   [library](library.md).

4. **"In the dictionary search, also search in the user tabs and public
   tabs from all users. Before the current YouTube and Cifra Club."**
   What's typed in the dictionary that isn't a chord or a scale is now
   searched in the user's own captures first: "My captures", five at
   most, over the rest, found on the device as it's typed (no wait,
   nothing asked of anyone) by the rule Home's search uses (title,
   artist, study, text tab, file names, links, who shared it), those
   matching by title or artist first, the user's own before those
   shared with them (which say "shared by …"); each shows its first
   image or an icon, and a tap opens the capture over whatever is open.
   The capture open isn't offered. tabs.cam's public captures from all
   users (already searched since they exist, by title and artist) stay
   next, under the user's and over YouTube's, now without those in the
   user's library (listed once, among theirs), five of the 20 the search
   answers; then YouTube and Cifra Club, as before. No server change. In
   `library_search.dart` (`findCaptures`, new), `dictionary_sidebar.dart`
   (`CaptureOpener`, `DictionaryState.opener`, `PinKeeper.captureId`,
   `_MineResult`), `home_screen.dart` (Home hands its library and opens
   the capture; closed, the place under it is remembered again) and
   `public_search.dart` (keeps all 20); strings
   `dictionaryMine` and `dictionaryMineOpen` in the three languages.
   Tested in `dictionary_captures_test.dart` (the rule and its order;
   from Home: shown at once over YouTube's and Cifra Club's, a tap
   opens it, the open one left out, found again as the library changes,
   public ones under them and not twice, the cover, a phone and the
   panel). See [dictionary](dictionary.md#my-captures),
   [library](library.md), [navigation](navigation.md) and
   [privacy](privacy.md).

5. **"Retrain."** The first run of the Retrain of `CLAUDE.md`. Four
   captures are marked Verified, two of them new (a page in pencil and
   one in marker): their pages and texts are in `test_data/verified`
   (out of git), 374 frets. Scored on them: the cloud OCR as it runs
   reads 55% of the frets, with the engines alone, because Amazon
   Bedrock has refused the account's requests since 2026-11-17 at the
   latest and the vision model's readings fail; **Claude Opus 5.5**
   reading the whole page once reads 98.8% (97% to 100% on each of 13
   readings), Claude Fable 5.2 as much at twice the price, Sonnet 5.5
   85%, Haiku 5.5 36%. Measured through the Claude API until the key's
   credit ran out (six readings), then as Claude Code subagents. The
   measurements and the limitation are in
   [cloud OCR](cloud-ocr.md#verified-captures). No code changed; the
   reader ships as its own change.

6. **"In the player sidebar add the current playhead time beside the
   filename."** The play-along player's frame (Cam, the Text view, a
   recording's file screen) shows where it plays now, as m:ss, at the
   right of the file's name, following it as it plays, scrubs and
   skips; anything playing in the app has it, a link (its page keeps
   its own time) and a file that can't play don't. In
   `play_along_sidebar.dart` (`playheadTime`, `_BackingFrame`); tested in
   `backing_section_test.dart` (the format; shown and following a seek).
   See [Cam](cam.md).

7. **"Retrain" (the reader it found).** Handwritten pages are now
   read by **Claude Opus 5.5** through the Claude API, once, in place of
   Kimi K3.1 on Amazon Bedrock read twice: on the four verified pages it
   reads 98.8% of the frets (97% to 100% on every reading), where what
   was deployed read 55% (Bedrock refuses the account, so the engines
   read alone). `vision.py` reaches a model by its ID: a Claude model's
   through the Claude API (`claude.py`'s key, the secret
   `tabcam/anthropic-api-key`; one streamed request, adaptive thinking at
   effort `medium`, read in the United States only, the API's fallback
   model after a mistaken decline; the API's refusals for now waited out
   as Bedrock's throttles are, a reading dropped after 300 s), a Bedrock
   profile's through Bedrock as before. `ocr.yaml`: `VisionModel`
   defaults to `claude-opus-5-5` and `VisionReads` to 1, the worker gets
   `ANTHROPIC_KEY_SECRET` and may read that secret (a Claude model) or
   invoke the Bedrock profile (any other); `deploy.sh` the same
   defaults. Until the secret exists the engines' reading stands, as it
   did. The privacy policy, [privacy](privacy.md) and the store's data
   safety notes say a handwritten page's image goes to Anthropic (read
   in the United States, not trained on, deleted within 30 days). Tested
   in `test_vision.py` (the request, an unfinished or declined answer, a
   busy API waited out and one that isn't, no key, the worker's
   deadline, a reading too long). See
   [cloud OCR](cloud-ocr.md#handwriting-read-by-a-vision-model).

8. **"Add # (title and heading 1) ## (heading 2) "tip" to tab
   notation."** The Text view's notation sheet ends in a small **Tip**
   with two rows written as the others: `#` title, heading 1 and `##`
   heading 2, in English, Spanish and Portuguese. In
   `tab_notation.dart` (`NotationSheet`); tested in
   `mini_player_test.dart` (the sheet scrolled to its last row, `##`).
   See [tab recognition](tab-recognition.md#text-view).

9. **"Keep last N takes / let user keep a take."** Cam keeps the last
   10 takes of a capture; the sidebar's **Takes** heading picks how many
   (3, 5, 10, 20 or all, kept on the device), and as Cam saves a take
   the older ones go to the capture's Deleted (restorable until purged),
   Cam's message saying so. Each take's row has **Keep** (a bookmark): a
   kept take is never pruned and doesn't count. The user chose the
   default (10, a setting) and where pruned takes go (Deleted). In
   `keep_takes.dart` (`KeepTakes`), `Library.pruneTakes` and
   `keepTake`, `EventPage.kept`, `play_along_sidebar.dart` (Keep, the
   heading's menu) and `cam_session.dart`; `isTake` moved to
   `library/takes.dart`. Tested in `play_along_test.dart` (the menu, Keep,
   five takes kept to three and the kept one; `kept` through JSON) and
   `meta_names_test.dart`. See [Cam](cam.md#keeping-the-last-takes).

## 2026-12-02

1. **"Let capture start with a search, same as dictionary search,
   starting from same as scan and other add options, add search
   there."** The Capture tab's Add has a **Search** card, first: it
   opens the dictionary's search on a screen of its own (the same field
   and results, the same search as the sidebar, without its title row),
   where each YouTube video's and Cifra Club song's + ("New capture with
   this") closes it and makes a new capture of that link, as Link does,
   named by the result (a Cifra Club page imported beside it as a PDF).
   The dictionary's `LinkAdder` names its + (`addTooltip`), and
   `DictionarySidebar` can leave out its title row (`header`). In
   `capture_search.dart` and `home_screen.dart`; tested in
   `capture_search_test.dart` and `widget_test.dart` (Add's order). See
   [navigation](navigation.md#capture) and
   [dictionary](dictionary.md#adding-a-result).

## 2026-12-02

1. **"Do it all"**: make the old name's records survive a recreated
   distribution. rc.tabcam.nu01.com had stopped resolving: the RC site
   stack was recreated on 2026-12-01 with a new distribution, but the
   record people reach, in the `nu01.com` zone (prodbytes/nu01's
   `nu01-dns`, since that repository merged tabcam.nu01.com's zone into
   nu01.com on 2026-11-08), still aliased the deleted one; the site stacks
   wrote theirs into the old `tabcam.nu01.com` zone, which nothing
   delegated to any more. So every Deploy RC failed its old-name check
   although rc.tabs.cam served the release. Fixed by hand first, then:
   `nu01-dns` makes tabcam.nu01.com and rc.tabcam.nu01.com CNAMEs to
   tabs.cam and rc.tabs.cam (prodbytes/nu01 #26); the site stacks no
   longer write the old name's records and validate its certificate in
   nu01.com (`TABCAM_OLD_HOSTED_ZONE_ID` and `tabcam-github-deploy`'s
   `OldHostedZoneId` now name `Z04838091YTBIM6PNI1XK`), which replaces
   each stage's certificate once; and the `tabcam.nu01.com` zone
   (`Z01245733BIHST1A417HE`, $0.50 a month) is deleted. In `site.yaml`
   (`NoOld`, `DnsRecordA`/`AAAA`), docs in `tabcam_infra/README.md`,
   `github-deploy.yaml` and `scripts/deploy.sh`. See
   [deploy](deploy.md).

2. **"In the text viewer, along with zoom and pan controls add a button
   that shows notes along with their numbers in the fretboard
   considering the tuning on the start of the line or standard tuning
   by default."** Asked which, the user chose "the letters where the
   numbers were, keeping formatting as close as possible to original".
   **Notes** (a note), over Drag to move: the tab to read with each fret
   number replaced by its note in sharps, tuned by the line's name or
   standard tuning by its place in the phrase; a wider name takes the
   dash after it. In `tab_notes.dart` (`tabNotes`), `text_zoom.dart`
   (`TextViewControls`) and `tab_text_view.dart`; tested in
   `tab_notes_test.dart` and `text_zoom_test.dart`. See
   [tab recognition](tab-recognition.md#notes).

## 2026-12-07

1. **"When there is no tab / scan fail, let user add in the text editor
   from scratch."** The Text view's message when there's no tab (none
   found, a failed read, nothing to read, or not read) has **Write it
   yourself**: the capture's text becomes one blank six-string phrase in
   standard tuning, saved as the user's own, and the Text view opens on
   it with the cursor on the first string. Not while a read is on its
   way, nor on a capture shared to read. A blank text (only spaces and
   line breaks) now counts as no text, so a read fills it. In
   `event_screen.dart`, `tab_text_view.dart` (`writing`),
   `tab_editing.dart` (`blankTab`) and `auto_reader.dart`; tested in
   `event_view_test.dart` and `auto_reader_test.dart`. See
   [tab recognition](tab-recognition.md#writing-the-tab-from-scratch).

## 2026-12-16

1. **"In the player, show the current playhead a little darker and the
   repeat section a little lighter."** In the play-along player's
   progress bar, the part played (up to the playhead; the primary colour,
   or red while a take records) is mixed 20% toward black, and the
   repeat section (the band over the bar and the range's line under it,
   in the secondary colour) is mixed 30% toward white, both still at 75%
   opacity, so the two read apart where they overlap. In
   `play_along_sidebar.dart` (`_SectionMark.played`, `band`, `darken`,
   `lighten`); tested in `backing_section_test.dart`. See
   [cam](cam.md).
2. **"No need for a time slider, just + and − to set speed and click on
   it to reset, in the same line as title and time."** The play-along
   player's speed moved from its own line under the section to the end
   of the line with the file's name and where it plays now: **−**, the
   speed (`0.75×`; a tap on it goes back to 1×) and **+**, each a 5 %
   step from 0.25× to 1.5×. The speed slider and the **Normal speed**
   (↺) button are gone. In `play_along_sidebar.dart` (`_SpeedBar`);
   tested in `backing_speed_test.dart`. See [cam](cam.md#the-speed-buttons).
3. **"On the tabs view, text, move the controls (zoom, and notes) to the
   top line beside other buttons, remove hand drag."** The Text view's
   Notes, Zoom out, the zoom and Zoom in no longer float over the
   text's bottom right: they're round tonal buttons on the line of
   buttons above the text, right after the editing tools, as one group
   (on a phone on a line of their own below the tools; alone on the line
   while Columns or Notes shows the text to read). Not in the app bar
   beside Columns: with three more icons the title had no room (22 px on
   a 390 px phone, and the bar overflowed at 600 px). The zoom's
   percentage now always shows, `100%` too, so the buttons don't move
   as it changes. **Drag to move** (the hand) is gone, with its layer
   over the text and its two strings: a drag edits or selects the text
   again; a pinch and Ctrl / ⌘ + the wheel still zoom. The line above
   the text takes at most half the view's height and scrolls past it (a
   phone's view squeezed beside the dictionary). In `text_zoom.dart`
   (`TextViewControls`, `TextMover`) and `tab_text_view.dart`; tested
   in `text_zoom_test.dart` and `text_app_bar_test.dart`. See
   [tab recognition](tab-recognition.md#zoom).

## 2026-12-17

1. **"In the text view let the numbers / note names switch button have
   one more state, intervals, that shows the intervals (in Roman
   numerals so it doesn't mix with fretboard numbers)."** Asked what
   the intervals count from: "the root note in the beginning of the
   line, or standard tuning if needed; the chord one, not the tab one"
   (in a chord, the note on its lowest string is I), spelled `I bII II
   bIII III IV #IV V bVI VI bVII VII`. The Text view's **Notes** button
   now cycles frets → notes → intervals → frets (`TabNotation`); the
   intervals' button shows `IV`. A chord is a phrase's notes in the same
   columns on two strings or more; a note alone counts from the last
   chord's root (carried across phrases), or before any chord from the
   first note. A name wider than its fret takes the dashes after it but
   leaves one before the next note, and where there isn't room the
   whole phrase grows by the same dashes on every line, so its columns
   stay lined up (Notes' names too). In `tab_notes.dart`
   (`tabIntervals`, `intervalName`, `TabNotation`), `text_zoom.dart`
   and `tab_text_view.dart`, with the new tooltips in English, Spanish
   and Portuguese; tested in `tab_notes_test.dart` and
   `text_zoom_test.dart`. See
   [tab recognition](tab-recognition.md#intervals).

## 2026-12-21

1. **"In the video editor add an option to download a zip with separate
   media files (video, recording and backing tracks)."** Download's
   menu has a fourth item, **The separate files (ZIP)**: one zip of the
   video as edited without sound (`Made-up riff.mp4`), the video's own
   sound alone (`Made-up riff - Take.m4a`; "Video sound" on a video
   that isn't a take) and the song alone, placed as in the edit
   (`Made-up riff - Song.m4a`; "Track"), each from the kept part's
   start and as it is in the mix, so together from their starts they're
   the video Download makes. A lane that isn't heard has no file, and the
   item is off when neither is; nothing is kept with the page. All made
   on the device with the renderers Download already uses (a sound
   plan with one lane: `RenderPlan.ownAlone`, `songAlone`), zipped
   stored (`zipFiles`, `suffixed` in `download.dart`); in
   `video_edit_screen.dart` (`_downloadParts`, with `_download` now
   sharing `_making`), the item's name in English, Spanish and
   Portuguese; tested in `video_edit_test.dart`,
   `kept_render_test.dart`, `render_plan_test.dart` and
   `download_test.dart`. See
   [video edit](video-edit.md#the-separate-files).
2. **"Also, in the PDF viewer, besides the zoom buttons, let there be a
   two column button opening the same file in a side viewer so that
   user can have two pages."** A PDF's view has **Two pages** over its
   Zoom in and Zoom out (the two-columns icon of the Text view's
   Columns, filled while on): it shows the same PDF again in a second
   viewer beside the first, opened on the page after the one the first
   shows, each scrolling and zooming by itself with zoom buttons of its
   own, a handle between them sharing the width (neither under 120 px;
   a double tap, half each). Off, the first viewer stays where it was
   read. So that a page that fitted still fits its half, a PDF viewer's
   zoom now follows its width whenever it's made narrower or wider (the
   window or a sidebar too; before, it kept its zoom and the page was
   cut off). In every PDF view (the file screen, the pane beside Cam and
   the Text view); not kept. In `pdf_page.dart` (`PdfPage`,
   `PdfZoomButtons`), its tooltips in English, Spanish and Portuguese;
   tested in `file_previews_test.dart`, and seen in Chromium with a
   made-up four-page PDF (two viewers on one document, the second
   opening on the next page, each zooming by itself). See
   [the file screen](event-screen.md#two-pages).

## 2026-12-23

1. **"lets work on the sync of video, backing track and recording in
   the editor and final download. research deeply on how we could make
   them perfectly in sync in the final output and in the editor. then,
   lets use my most recent take to test it"** (the second part: the
   playing against the song). On that take (a guitar plugged in, the
   song in Bluetooth headphones) the guitar was about a quarter of a
   second behind the song where the editor had it, and nothing could
   tell: the song isn't in the take's sound, and Auto-align's rhythm
   rightly refused (the guitar's onsets against a backing track's
   matched at 0.03 to 0.07 where 0.13 is asked). The capture also held
   the guitar's part alone, as long as the song. So **Auto-align now
   lines a headphones take up by a guide**: another of the capture's
   recordings, as long as the song (within 150 ms), whose notes the
   take's notes are on (each note's attack and pitch; the same pitches
   in any octave paired, the place most agree on, then the middle one
   of how late the paired notes are). Tried after the sound and before
   the rhythm; it says "Lined up by your playing, against “…”: moved
   N ms later" with the guide's name, and the move goes through the
   delay control as the others do (so it can be kept for the Bluetooth
   output). On the take it found the guitar's recording (28 notes, a
   lead of 1.7 to 1.9, the same place to the millisecond from anywhere
   1.2 s either side): the song 247 ms later than it was, where the
   browser had told 242 ms for the headphones; the whole mix and the
   song itself weren't taken for guides. Good to about a hundredth of
   a second (other ways of counting the notes moved it 6 to 8 ms). In
   `song_sync.dart` (`notes`, `pitchOf`, `noteAlign`, `AlignFrom.guide`,
   `SongAlign.guide`) and `video_edit_screen.dart` (`_align`), its
   messages and tooltip in English, Spanish and Portuguese; tested in
   `song_sync_test.dart` (group `align`) and `video_edit_test.dart`
   (group `Auto-align`) on made-up riffs. See
   [video edit](video-edit.md#by-a-guide) and what was measured of
   [Bluetooth](cam.md#bluetooth-measured). Still open: why the log was
   short by the delay told (the position not counting it, or the
   headphones later than told), and a way to measure an output's delay
   once (a headphone held to the microphone) so takes need no guide.
