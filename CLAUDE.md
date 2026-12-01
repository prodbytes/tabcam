@AGENTS.md

## Design guidelines

- **The client device first.** Do the work on the user's device (phone,
  browser) wherever it can be done there, and spend as little as possible
  of the server side's resources (Lambda time, storage, transfer, paid
  APIs).
- **Server side only when needed, and the expensive parts Premium only.**
  When a feature truly needs the server (the device can't do it, or the
  web can't, e.g. for CORS), add it there. Server-side parts that cost
  little per use (sign-in, sync, sharing) may serve everyone; the
  expensive ones (paid APIs, heavy Lambda work such as cloud OCR and Fix)
  are for tabs.cam Premium users only ([specs/cloud-ocr.md](specs/cloud-ocr.md)).
- **Keys in tooltips.** Every button that has a keyboard shortcut
  names it in its tooltip, after what it does: "Redo (.)", "To the
  start (Home)", "Back 10 seconds (←)". A new button with a key, or a new
  key for a button, gets it there in the same change
  ([specs/keyboard-shortcuts.md](specs/keyboard-shortcuts.md)).
- **"Cam" or "camera", never "scanner".** In labels, descriptions, store
  listings, docs and specs, call tabs.cam and its capture "cam" or
  "camera" (e.g. "the system document camera"), not "scanner". Keep
  "scanner" only in code identifiers and third-party names
  (`cunning_document_scanner`, CamScanner).
- **"tabs.cam", all lowercase.** Write the name as "tabs.cam" everywhere
  (app strings, store listings, site, emails, docs and specs), also at
  the start of a sentence; never "Tabs.cam". Earlier entries in
  [specs/requests.md](specs/requests.md) keep the spelling they had.

## Retrain

"Retrain" means: find the current best way to read handwritten tabs,
measured against every tab the user marked **Verified**:

1. **Gather the ground truth**: every capture whose text tab is marked
   Verified (`tabTextCorrect: true` in its `event.json` in the user-data
   bucket), the new ones copied into `test_data/verified` (out of git:
   published songs) with their page and `tab.txt`
   ([test_data/verified/README.md](test_data/verified/README.md)).
2. **Use it to train and to check**: tune the recognition (prompts,
   models, settings, the pipeline) on the verified tabs and score every
   candidate against all of them with `test_data/verified/scripts/vscore.py`,
   starting with what's deployed now.
3. **Try every reader that might do better**, Anthropic's models
   included, when they improve on the best result.
4. **Report** the scores per reader and page, say which is now the best
   way, and record the measurements in
   [specs/cloud-ocr.md](specs/cloud-ocr.md#verified-captures). Ship the
   best way when it beats what's deployed, as its own PR.

## Glossary

Use these words with these meanings, in requests, code, docs and specs:

- **Tab**: the whole document.
- **Phrase**: one neckline (staff), with all its strings.
- **Line**: a single string of a phrase.
- **Note**: a single number on a line.

## Keep the specification up to date

After every user request, update the [specs/](specs/) folder in the same
change:

- Add a dated entry to [specs/requests.md](specs/requests.md) that says what
  was asked and what changed.
- Revise the feature specs the request touches, one file per feature (the
  index is [specs/README.md](specs/README.md)), so they describe the
  software as it is now. Add a feature file, and list it in the index, when a
  request adds a feature. Rewrite or delete statements the request made
  obsolete; don't just append.

## One pull request per change

Every new feature or bug fix starts on a **new branch from `main`**, with its
own pull request:

- Never commit or push directly to `main`.
- Don't bundle unrelated requests into one PR.
- Start from an up-to-date `main` (`git checkout main && git pull`). Stack on
  an unmerged branch only when the new work truly depends on it, and then
  target that branch.
- Merge only when the user says so.
- Include the matching `specs/` update in the same PR as the change.

## Do a barrel roll

"Do a barrel roll" means: run a complete cycle, in this order, stopping to
report if any step fails:

1. **Commit** the pending changes (each on its own branch and PR, as above,
   with their `specs/` updates).
2. **Rebuild** the app and **run the tests** (`flutter analyze` and
   `flutter test` in `tabcam_app/`).
3. **Merge** the open PRs into `main`.
4. **Cut the RC and GA releases**: tags on the merge commit at the tip of
   `main` (see [specs/release.md](specs/release.md)), pushed so the Release
   and Deploy workflows run.
5. **Check the live version**: wait for the Deploy and Deploy RC runs to
   finish, then confirm https://tabcam.nu01.com/app/version.json and
   https://rc.tabcam.nu01.com/app/version.json report the new tags'
   version. Report it updated live, or report the failure (the failing
   run, or the version still live).
6. **Deploy locally**: start the dev servers (`devbox services up`) and
   check they come up healthy.
7. **Redeploy and restart on the Android phone** connected by USB, as a
   release build (`bash scripts/android-install.sh`, or
   `devbox run android-release`): it builds, installs over the app and
   starts it, then checks it runs.
