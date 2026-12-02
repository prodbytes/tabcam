# Deploy

The web app is served at https://tabs.cam/app/ (production) and
https://rc.tabs.cam/app/ (release candidate), from a private S3
bucket behind CloudFront ([tabcam_infra/site.yaml](../tabcam_infra/site.yaml)).
Both names live in the `tabs.cam` Route 53 zone
(`Z0433171ZYGSBVI5JP5S`); the domain is registered at GoDaddy, which
names the zone's four name servers.
The old name, `tabcam.nu01.com`, is in the `nu01.com` zone
(`Z04838091YTBIM6PNI1XK`; its own zone was merged into it and deleted on
2026-12-02), where prodbytes/nu01's `nu01-dns` stack holds its records:
`tabcam.nu01.com` and `rc.tabcam.nu01.com` as CNAMEs to `tabs.cam` and
`rc.tabs.cam` (so a recreated distribution can't strand them), and
`local.tabcam.nu01.com`, A `127.0.0.1` and AAAA `::1` (TTL 300), so a name
under the real domain reaches the [local dev servers](dev-environment.md).
The site stacks only validate their certificates for the old names there.
`/` is the [index page](index-page.md), which presents tabs.cam and
links to the app at `/app/` (its footer links the privacy policy), with
its pictures under `/img/`; `/privacy` is the
[privacy policy](privacy.md).

## The old domains

**tabcam.nu01.com** (and rc.tabcam.nu01.com), the name before tabs.cam
(2026-11-15), is on the same distributions as the new one (one
certificate has both names): its index page and app answer with a
permanent redirect (301) to the same path and query on tabs.cam (and
rc.tabs.cam), so links shared before still open, and still preview as
the capture. What installed apps still ask of it by name is served, not
redirected: users' folders (their [signed URLs](cdn.md) name the host
they're for, and the share API signs for both names), Sign in with
Apple's return URL (`/apple/callback`), and `/.well-known/` (App Links).
The deploy checks the redirect.

TabCam was TabScan: `tabscan.nu01.com` and `rc.tabscan.nu01.com` (zone
`Z10277161AEN9OU2H73PJ`, kept for them) are permanent redirects (301) to
the same path and query on `tabcam.nu01.com` and `rc.tabcam.nu01.com`
(which send them on to tabs.cam),
so links shared before the rename still open, and still preview as the
capture: the `tabcam-old-domain` and `tabcam-rc-old-domain` stacks
([site.yaml](../tabcam_infra/site.yaml) with `RedirectTo`). Deploy them
again only to change that.

Nothing else of TabScan is left: `bash scripts/retire-tabscan.sh` (run
once by an administrator) deleted every `tabscan-*` stack and its data
(the old user data bucket, tables, identity pools, OCR images, deploy
roles), the old secret, parameter, log groups and GitHub variables, and
moved what's still needed under tabcam names: the redirects (above) and
the account's `accounts.google.com` OIDC provider, which
`tabscan-identity` owned and `tabcam-identity` now does (imported,
`DeletionPolicy: Retain`, trusting tabs.cam's Google clients only;
`tabcam-identity-local` uses it by its ARN). rbacr's `tabscan` system is
separate and stays until Presence's vouchers name `tabcam`.

## Production

A pushed `*GA` tag runs the [Deploy workflow](../.github/workflows/deploy.yml),
which runs `scripts/deploy.sh` for that tag:

1. builds the web app for `/app/` with the tag's version
   (`TABCAM_STAGE=prod`);
2. deploys the `tabcam-web` stack: certificate, bucket, CloudFront and
   DNS records; with `TABCAM_SHARE_API_URL` set, its domain is the stack's
   `ShareApiDomain`, which turns on [link previews](sharing.md#link-previews)
   (the share API as a second origin, for `/preview/*`, `/s/*` and
   `/sitemap.xml`);
3. uploads `index.html`, its Google client ID filled in
   (`scripts/index_page.py`, [index page](index-page.md#signing-in-here)),
   and the index page's pictures
   (`img/`, synced), the [privacy policy](privacy.md) (as the
   object `privacy`, so it's served at `/privacy`), the web build (`Cache-Control: no-cache`,
   Flutter's files aren't content-hashed) and
   `/.well-known/assetlinks.json` ([App Links](sharing.md#android-app-links))
   and `/robots.txt` ([search engines](sharing.md#search-engines)),
   and invalidates `/*`;
   `/status.json` ([maintenance mode](maintenance-mode.md)) is left as
   it is;
4. checks, for up to 10 minutes, that `/app/version.json` reports the
   version, `/` is the index page (with the Google client ID, when the
   build has one; its logo served) and
   `/privacy` the privacy policy.

One production deploy runs at a time; a newer tag waits.

## Release candidates (rc.tabs.cam)

A pushed `*RC*` tag, or a manual run (with an optional tag; empty deploys
the selected branch's commit), runs the
[Deploy RC workflow](../.github/workflows/deploy-rc.yml): the same script
with `STAGE=rc`, into its own stack, `tabcam-rc-web`. The RC's title is
"🧪 tabs.cam RC" in the browser and the app, so it never passes for
production.

## Access

AWS access is keyless: GitHub's OIDC token is exchanged for
`tabcam-github-deploy` (only `*GA` tags) or `tabcam-github-deploy-rc`
(`*RC*` tags and manual runs from `main`, only `tabcam-rc-*` resources and
the `rc.tabs.cam` and `rc.tabcam.nu01.com` records) ([tabcam_infra/github-deploy.yaml](../tabcam_infra/github-deploy.yaml)).
Repository variables: `TABCAM_AWS_DEPLOY_ROLE_ARN`, `TABCAM_AWS_DEPLOY_RC_ROLE_ARN`,
`TABCAM_HOSTED_ZONE_ID` (tabs.cam's zone), `TABCAM_OLD_HOSTED_ZONE_ID`
(nu01.com's, where tabcam.nu01.com is), and for [sign-in and cloud sync](cloud-sync.md)
`TABCAM_GOOGLE_WEB_CLIENT_ID`, `TABCAM_GOOGLE_IOS_CLIENT_ID` (releases only),
`TABCAM_COGNITO_IDENTITY_POOL_ID`, `TABCAM_USER_DATA_BUCKET` and (for
[shared captures](shared-captures.md)) `TABCAM_SHARE_API_URL` and (for
[tabs.cam Premium](cloud-ocr.md)) `TABCAM_OCR_URL`, compiled into
the builds (empty: no sign-in, no sharing, or no Premium). Their stacks,
`tabcam-user-data`, `tabcam-identity`, `tabcam-share-api`,
`tabcam-ocr-repo` and `tabcam-ocr`, are
deployed by an administrator, not by the workflows. Every stack carries the
cost-allocation tags `project=tabcam` and `tenancy` (`GA`, `RC`, or `shared`
for the stacks both stages use; see [tabcam_infra/README.md](../tabcam_infra/README.md)). One-time setup:
[tabcam_infra/README.md](../tabcam_infra/README.md).

Uptime isn't watched by these stacks: the `nu01-monitor` stack (in the nu01
repository) fetches https://tabcam.nu01.com/app/version.json and the RC's
(the old names: it follows their redirect to tabs.cam)
every 5 minutes and emails when one fails. It replaced the sites' Route 53
health checks, alarms and SNS topics (removed 2026-10-14, to save their
cost); the deploy roles keep the permissions to delete those until the
next GA deploy has.

By hand, with admin credentials: `TAG=0.2.<Z>-GA bash scripts/deploy.sh`
(`STAGE=rc` for the RC; `SKIP_BUILD=1` to reuse a build).
