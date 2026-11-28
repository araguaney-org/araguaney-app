# Phase 33 — Moving the client to araguaney.org

> The backend moved the product to `araguaney.org` (its Phase 29). The web and
> the API now live there, and `araguaney.lat` redirects. This client still
> points at the old host in every place that matters for a release: the API
> base URL and the web base URL it builds into the QR codes it draws. Both old
> hosts still answer today, so nothing is broken on the server side; the
> client is simply on a host that is being retired.

---

## What the backend already did, and what it asks of this client

| Backend state (2026-10-04) | What it means here |
|---|---|
| `api.araguaney.org` is live behind Cloudflare with the Galileo rules | The client can move to it. Cloudflare injects the secret header, so the client sends nothing new |
| `api.araguaney.lat` is still live, "while the native app uses it" | The client must keep working on `.lat` until a release points at `.org` and old binaries are gated out |
| `araguaney.lat` and `www.araguaney.lat` return 301 to `www.araguaney.org` | Links already printed still resolve, but they are no longer canonical |
| Box QR codes are built from the first entry of the backend's `FRONTEND_URL`, which is `https://www.araguaney.org` (checked 2026-10-05) | The QR the phone draws must use that same host, or a label printed from the app and one printed from the panel lead to different URLs. Until task 1 shipped, they differed |

The backend roadmap's Block E ("native app") lists the same work from the
server's side. Its task 19 retires `api.araguaney.lat` and depends on this
phase's task 4.

## Objectives

1. The release build talks to `api.araguaney.org` and draws QR codes that point
   to `www.araguaney.org`.
2. Old binaries that still call `api.araguaney.lat` are told to update before
   that host is retired, not after.
3. Public addresses the store, the docs and the security policy publish match
   the canonical host.

## Non-objectives

- Retiring `api.araguaney.lat` itself. That is the backend's Phase 29 task 19,
  and it waits until no supported version uses the host.
- Android App Links. The manifest declares no `autoVerify` intent filter, so no
  `assetlinks.json` is needed for this migration. Adding verified links is a
  separate product decision.
- Moving the GitHub organisation or repository. Those are identifiers, not the
  domain, and they are tracked outside this phase.

## Tasks

| # | Task | Description | Complexity | Status |
|---|---|---|---|---|
| 1 | Point the QR base at the canonical host | Set the `WEB_BASE_URL` repository variable to `https://www.araguaney.org`. Done 2026-10-05, after finding the variable still at `.lat` while the backend's `FRONTEND_URL` already led with `.org`. Only builds made from now on draw the new QR; binaries already installed keep `.lat` until they update. Both hosts resolve, so the mismatch was wrong but not broken. | 🟠 Media | ✅ Done |
| 2 | Pin the QR host in release builds | The existing test checks the format (`{base}/b/{code}`) but compares against whatever base was configured, so it passes on any host. A new test pins the canonical host when the build defines `WEB_BASE_URL`, and skips otherwise. CI passes the repository variable to that one file, so a release with the old host fails before it is built. Verified red against `https://araguaney.lat` and green against `https://www.araguaney.org`. | 🟢 Baja | ✅ Done |
| 3 | Switch the API base URL | Set the `API_BASE_URL` repository variable to `https://api.araguaney.org` and build a release. Verify on a real device: login, a catalogue read, and an offline intake draining its queue. Checked 2026-10-18 from outside: both hosts serve the same contract, and a request with Dart's user agent reaches the API on `.org` as it does on `.lat`, so Cloudflare does not stand in the way. The variable was switched on 2026-10-18 and the release was `1.2.0+5`, superseded before upload by `1.3.0+7` (2026-11-28), which also carries the terms acceptance fix; what is left is the pass on a phone, on `1.3.0+7`. The name moved from `1.1.0` on purpose: the version gate compares names, so task 4 can only retire the `.lat` binaries if the new build carries a higher one. Verified on a real phone on 2026-11-28 with `1.3.0+7` from the internal track. | 🟠 Media | ✅ Done |
| 4 | Publish the gate target | Once the build from task 3 is downloadable, ask the backend to raise `MIN_SUPPORTED_CLIENT_VERSION` so older binaries are asked to update. Coordinate with the backend's Phase 29 task 18; do not raise it before the binary exists. Done 2026-11-28: the backend publishes `min_supported=1.3.0` once `1.3.0+7` was on the internal track. | 🟢 Baja | ✅ Done |
| 5 | Update the repository's public addresses | `SECURITY.md` (`security@araguaney.org`, the address the backend's policy already publishes), `docs/release/android.md` (both variables), `docs/release/store-listing.md` (privacy policy and the donation link in the full description). The links to the backend repository already point at `araguaney-org`. Done 2026-10-18. | 🟢 Baja | ✅ Done |
| 6 | Update the store listing | Play Console: website, contact address and privacy policy URL (`https://www.araguaney.org/aviso-de-privacidad`) on the canonical host, and the full description, whose donation link now reads `araguaney.org` in `store-listing.md`. Manual step in the console; record it here when done. Done 2026-11-28: contact `hola@araguaney.org`, website `https://www.araguaney.org` and privacy URL were already on `.org`, and the privacy URL moved from the English page (`/en/privacy`) to `https://www.araguaney.org/aviso-de-privacidad`, the language of the listing (`es-419`), which links to the English version; the full description's donation line changed from `araguaney.lat / araguaney.org` to `araguaney.org.`, saved in the console. Play sends it with the app's first review, which waits on the dashboard setup. | 🟢 Baja | ✅ Done |
| 7 | Clean test fixtures | Test emails and the `.lat` domain in `test/` are cosmetic. Replace them with `.org` when the files are next touched, not in a dedicated pass. Done 2026-11-28: the last two test files with `@araguaney.lat` addresses now use `@araguaney.org`. | 🟢 Baja | ✅ Done |

## Suggested order

1. Tasks 1 to 5 are done. `1.3.0+7` is on the internal track, verified on a
   phone, and the backend asks every older binary to update: the minimum is
   `1.3.0`, the first name that ships talking to `.org` (`1.2.0+5` was built
   but never uploaded).
2. Tasks 6 and 7 are done as well: the phase is closed.

## Open question

The client's behaviour after the server move has not been reproduced on a
device. The API still answers on both hosts, and the `.lat` web address
redirects. If something specific fails on a phone, that symptom should be
recorded here before task 3 is scheduled, because it may change the order.

## Done when

- A release built from the repository variables talks to `.org` and draws QR
  codes that point to `www.araguaney.org`.
- The minimum-version gate has been raised after that build was published.
- No file in the repository or the store listing names `araguaney.lat` as the
  address people should use, except where it is named as the redirecting host.
