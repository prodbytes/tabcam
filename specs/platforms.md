# Platforms

| | Android | iOS | Web |
|---|---|---|---|
| Minimum | 7.0 (API 24) | 15.5 | A current browser |
| Scan | System document camera (ML Kit, base mode: no filters): edges, straightening, several pages | System document camera (VisionKit) | tabs.cam's camera screen (the browser's camera): several pages, cropped to the page when one stands out |
| Add photos & videos, files | Photo picker; system file picker | Photo library; Files app | Browser file picker (both) |
| Play videos | From the file | From the file | From memory, through a blob URL |
| [Cam](cam.md) takes, [the tab kept with them](cam.md#the-tab-with-the-take) (drawn by the [editor](video-edit.md#layers)) | MP4 (H.264) as the camera records it; the sound recorded by the app (`AudioRecord`, the unprocessed source where there is one) and put in after ([sound first](cam.md#recording-comes-first)) | MP4 as the camera records it; an HEVC take made H.264 as it's saved (AVFoundation) | WebM (MP4 on Safari): the camera's track and the microphone's, recorded as they come (MediaRecorder) |
| [Video edit](video-edit.md) (trim, sound, title, watermark, fades), played as edited; Download | On the device: Media3 Transformer (MP4; the sound only M4A) | On the device: AVFoundation (MP4; the sound only M4A) | In the browser, as long as the kept part plays: each frame encoded with its own time and the sound mixed offline (WebCodecs, H.264 and AAC, written to an MP4 in the app: Chrome, Edge, Safari 26), else canvas, Web Audio and MediaRecorder as it plays (MP4 where the browser records it, WebM on Firefox); the sound only mixed offline, AAC in M4A (WebCodecs' AudioEncoder, or MediaRecorder as it plays), a WAV where AAC can't be made (Firefox) |
| [Rescan's ding](tab-recognition.md#the-ding) | A notification sound (`MediaPlayer`): the notification volume, quiet on silent | A system sound (AudioServices): quiet on silent | Web Audio, woken by the dialog's Rescan tap |
| [Cam's head gestures](cam.md#head-gestures) | ✅ ML Kit face detection | ✅ ML Kit face detection | ✅ MediaPipe Face Landmarker, in the browser (library and model from jsDelivr and Google when Cam opens) |
| [Game controller](keyboard-shortcuts.md#game-controller) (its buttons as the shortcuts' keys) | Gamepad buttons' key events, taken by the activity before Flutter; the D-pad as Android's arrow keys | GameController framework (a gamepad's layout) | Gamepad API (the standard mapping), read each frame while a controller is connected |
| Open links, YouTube's too (`url_launcher`, outside the app) | The browser, or the app for the link (YouTube) | Safari, or the app for the link (YouTube) | A new tab |
| Reading tabs (by itself), Premium only where Premium is set up | ✅ Premium's cloud (ML Kit on the device in builds without the service) | ✅ Premium's cloud (ML Kit on the device in builds without the service) | Premium's cloud (else the Text view says it needs the app) |
| Library | Files in the app's documents | Files in the app's documents | Memory, until the tab closes; the device settings in `localStorage` ([library](library.md#device-settings)) |
| Share | Copies the link | Copies the link | Copies the link |
| Capture links ([opening](sharing.md#opening-a-link)) | App Links: the site's links open in the app | In Safari (the web app) | The web app |
| Sign-in ([cloud sync](cloud-sync.md)) | Credential Manager | Google Sign-In SDK; Sign in with Apple too, with `TABCAM_APPLE_SIGN_IN=1` | Google's button (FedCM); the session kept in `localStorage` |
| tabs.cam Premium ([cloud OCR](cloud-ocr.md#in-the-app)) | Text and Cam locked without it (previews under the card); Upgrade, Redeem a voucher, Home's banner | Same | Same |
| Synced events | Kept in the app's documents | Kept in the app's documents | Downloaded again on each visit: listed first, files after ([cloud sync](cloud-sync.md#listed-first-files-after)) |

**iOS signing**: automatic, with each developer's own team:
`TABCAM_IOS_DEVELOPMENT_TEAM` in `.env` (a free Personal Team works) is written by
`scripts/dart-defines.sh` to the git-ignored
`tabcam_app/ios/Flutter/Private.xcconfig`, which `Debug.xcconfig` and
`Release.xcconfig` include; no team is committed. The same file gets
`GOOGLE_REVERSED_CLIENT_ID`, from `TABCAM_GOOGLE_IOS_CLIENT_ID`: the URL scheme
in `Info.plist` that Google sign-in returns to; and, with
`TABCAM_APPLE_SIGN_IN=1`, `CODE_SIGN_ENTITLEMENTS=Runner/Runner.entitlements`,
the Sign in with Apple entitlement (`com.apple.developer.applesignin`).
That entitlement needs a paid Apple Developer Program team with the
capability on the App ID: a free Personal Team can't sign it, so the
project names no entitlements file itself, and builds without the flag
(free teams, CI) have none; `scripts/dart-defines.sh` removes a generated
`Private.xcconfig` that has nothing left to set. Without a team, iOS
builds are unsigned (CI's are). On a phone, a free team's app opens only after
trusting its certificate (Settings → General → VPN & Device Management),
and must be reinstalled every 7 days. `bash scripts/flutter-run.sh -d
<iPhone id> --release` builds, signs and installs it.

**iOS privacy declarations** ([privacy](privacy.md)):

- `Info.plist` sets `ITSAppUsesNonExemptEncryption` to false, so App
  Store Connect doesn't ask about export compliance for each build. The
  app's only cryptography is HTTPS (the OS's) and SigV4 request signing
  (SHA-256 and HMAC from the `crypto` package): authentication, which is
  exempt.
- `Runner/PrivacyInfo.xcprivacy`, in the Runner target's resources (so
  it's at the root of `Runner.app`), is the app's own privacy manifest: no
  tracking, no tracking domains; collected, linked to the user, for app
  functionality only: email address, name, user ID (the Cognito identity
  ID), photos or videos, and other user content. The app's own code (two
  stock Swift delegates; Dart files are read through Flutter) uses no
  required-reason APIs, so it declares none. Plugins and SDKs bundle
  their own manifests (Flutter, ML Kit, Google Sign-In, GoogleUtilities,
  GoogleDataTransport, the plugins); GoogleDataTransport, which ML Kit
  uses, declares other diagnostic data (not linked, analytics), to
  reflect in the App Store privacy labels.

**iOS dependencies** come two ways: Google sign-in (`google_sign_in`)
and Sign in with Apple (`sign_in_with_apple`, pinned to an exact version)
through Swift Package Manager, its versions pinned in the committed
`Package.resolved` files (`ios/Runner.xcworkspace/xcshareddata/swiftpm/`
and the same under `Runner.xcodeproj/project.xcworkspace/`), so every
build resolves the same ones; ML Kit (text recognition, the document
camera) through CocoaPods, which doesn't support Swift Package Manager
yet. Both bring Google's `GoogleUtilities` and `FBLPromises`, so the app
holds two copies, and iOS warns at launch ("Class … is implemented in
both … may cause spurious casting failures and mysterious crashes"). No
failure has been traced to it so far.

App IDs: `com.nu01.tabcam` (Android application ID and iOS bundle ID).
Google's Android OAuth client matches the app by that ID and the SHA-1 of
its signing key: release builds are signed with the upload key when
`tabcam_app/android/key.properties` is set up, else with the debug key
([app stores](app-stores.md#android-signing)).
The app is named **tabs.cam** everywhere.

The web build is deployed to https://tabs.cam/app/
([deploy](deploy.md)).
