# Starkgram Desktop

Windows and Linux client based on AyuGram Desktop (GPL-3.0), itself a fork
of Telegram Desktop. Starkgram keeps every AyuGram Desktop function,
renamed visibly to Starkgram, and ports the original Starkgram iOS
features and fixes to desktop: per-category deleted/edited saving,
persistent saved history with manual-only deletion, download anti-stall,
saved-history-by-chat, searchable localized menu (Italian/English/Russian,
following Telegram's language), New Year/countdown/streaks, QR sign-in,
on-device transcription, whole-message format toolbar, repeat-send up to
999, 3-second audio animated stickers with albums, verified profile
badge, and a tap-only GitHub update check.

Status: work in progress. Code present or published is not compiled, and
compiled is not tested on Windows/Linux. See `FEATURES.md` for the honest
checklist.

## Layout
- `upstream.json` — pinned AyuGram Desktop base
- `scripts/fetch-upstream.sh` — fetch pinned base and apply patches
- `patches/` — Starkgram patches applied in sequence
- `ci/` — checks and manual-only workflow copies
- `assets/starkgram-logo-source.jpg` — full Starkgram logo supplied by
  Emanuele (emblem + STARK INDUSTRIES lettering)
- `assets/icon/` — app icons derived from it (PNG 16–1024 + Windows
  `.ico`), cropped centered on the emblem; the lettering is unreadable
  at small icon sizes, so icons show the emblem only. The same logo
  should be used for the iOS icon in a later iOS patch.

Builds are manual only (`workflow_dispatch`) and publish
`starkgram-desktop-build-<n>-by-nikush` releases. Telegram API credentials
are supplied only as CI secrets and are embedded in built binaries;
anyone downloading a public release binary may extract them.

Attribution: AyuGram Desktop and Telegram Desktop authors, GPL-3.0.
Unofficial client, not affiliated with Telegram.
