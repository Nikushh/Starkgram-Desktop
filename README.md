<p align="center">
  <img src="assets/starkgram-logo.jpg" alt="Starkgram" width="420">
</p>

<h1 align="center">Starkgram Desktop</h1>

<p align="center">
  <b>The Telegram client that remembers what others delete.</b><br>
  Ghost Mode, deleted &amp; edited history, 3-second audio stickers,
  repeat-send up to 999 — on Windows and Linux, next to Starkgram on iOS.
</p>

<p align="center">
  <a href="https://github.com/Nikushh/Starkgram-Desktop/releases"><b>⬇️ Download</b></a>
  ·
  <a href="https://github.com/Nikushh/Starkgram-Desktop/stargazers"><b>⭐ Star this repo</b></a>
  ·
  <a href="FEATURES.md">Feature checklist</a>
</p>

> ⚠️ **Honest status:** Starkgram Desktop is work in progress. The features
> below are implemented in code (patches `0001`–`0012` on a pinned GPL
> base), but **no build has been tested on real Windows/Linux yet**.
> Published ≠ compiled ≠ tested. First public builds will land in
> [Releases](https://github.com/Nikushh/Starkgram-Desktop/releases).

## Why Starkgram?

- 👻 **Ghost Mode** — read messages and stories, stay "offline", hide
  typing/uploading. Granular switches, your call.
- 🗑️ **Deleted & edited messages, kept** — per-category saving
  (private / bots / groups / supergroups / channels / blocked / own).
  Turn a category off and nothing is cached at all. History survives
  restarts and is only ever deleted by you, manually.
- 🗂️ **Saved history by chat** — browse everything that was deleted or
  edited, chat by chat, delete one message or a whole chat's history.
- 🎧 **Audio animated stickers** — create from import or microphone
  recording, trim to max exactly 3 seconds, preview, save into
  dedicated albums, and send from the 🎧 picker in chat. Encoded
  in-app as VP9 512×512 + Opus `.webm` with the Starkgram marker.
- 🔁 **Repeat-send up to 999** — send the same message many times,
  with confirmation over 50, progress and a stop button.
- 🔥 **Reusable view-once/timed photos & videos** — incoming timed or
  view-once photos/videos can be reopened multiple times and saved to
  files/gallery; after viewing, **Burn — delete permanently** (viewer
  and message menu, with confirmation) removes only the local cache,
  Starkgram saved history and the local message — never the server
  copy or the other person's. Paid media is excluded and never
  unlocked; secret chats do not exist on Desktop, so there is nothing
  to unlock there.
- 🎨 **Whole-message format toolbar** — bold, italic, underline,
  strikethrough, spoiler, mono, quote, code and fonts, applied to the
  entire message in one tap.
- 🏅 **Starkgram profile badge** — see who else is on Starkgram, only
  from a verified recent signal or profile marker. Never a false
  "not using Starkgram" claim, no telemetry.
- 🎞️ **Animated profile photos without Premium** — profile videos play
  in the chat list and in chats; power saving (animations) or the
  toggle off keeps the static photo and downloads nothing.
- 🗂️ **Unlimited chat folders without Premium** — folders beyond the
  server limit stay local-only on this device (no sync, no share
  links, survive restarts); folders within the limit sync normally.
- ✍️ **Format toolbar** — B/I/U/S/spoiler/mono/quote/code for the whole
  message, red/gold, with a close button; audio-sticker albums panel
  closes with Back/Close/Esc.
- 🔄 **Update button** — checks GitHub Releases only when you tap it.
  No background polling, no silent installs.
- Plus: searchable localized settings menu (🇮🇹 Italiano / 🇬🇧 English /
  🇷🇺 Русский, following your Telegram language), QR sign-in, on-device
  voice transcription (never server-side when enabled), New Year mode,
  countdowns and streaks, regex filters & local shadow ban,
  StarkForward, Message Shot, download anti-stall and
  reduced network activity.

## Feature matrix

🧪 = implemented in code, not yet device-tested

| Feature | iOS | Windows | Linux |
|---|:---:|:---:|:---:|
| Ghost Mode (read / stories / online / typing) | 🧪 | 🧪 | 🧪 |
| Deleted & edited history, per category | 🧪 | 🧪 | 🧪 |
| Saved history by chat, manual delete | 🧪 | 🧪 | 🧪 |
| Audio animated stickers (3s) + albums | 🧪 | 🧪 | 🧪 |
| Repeat-send up to 999 | 🧪 | 🧪 | 🧪 |
| Reusable view-once/timed photo/video + Burn (local only) | — | 🧪 | 🧪 |
| Whole-message format / font toolbar | 🧪 | 🧪 | 🧪 |
| Starkgram profile badge | 🧪 | 🧪 | 🧪 |
| Tap-only update check button | 🧪 | 🧪 | 🧪 |
| Searchable menu 🇮🇹/🇬🇧/🇷🇺 | 🧪 | 🧪 | 🧪 |
| QR sign-in | 🧪 | 🧪 | 🧪 |
| On-device transcription | 🧪 | 🧪 | 🧪 |
| New Year / countdown / streaks | 🧪 | 🧪 | 🧪 |
| Filters, shadow ban, StarkForward | 🧪 | 🧪 | 🧪 |
| Message Shot | 🧪 | 🧪 | 🧪 |
| Animated profile photos, no Premium | 🧪 | 🧪 | 🧪 |
| Unlimited folders (extra = local-only) | 🧪 | 🧪 | 🧪 |
| Format toolbar + audio-sticker panel close | 🧪 | 🧪 | 🧪 |

Full honest checklist: [`FEATURES.md`](FEATURES.md).

## Install

Builds are manual-only and published as
`starkgram-desktop-build-<n>-by-nikush` in
[**Releases**](https://github.com/Nikushh/Starkgram-Desktop/releases)
(with SHA-256 checksums). Until the first build is published there is
nothing to download yet — star the repo to get notified.

**Windows**

1. Download `starkgram-desktop-build-<n>-by-nikush-windows.zip` from Releases.
2. Unzip it anywhere.
3. Run the `.exe` inside and sign in (QR sign-in included).

**Linux**

1. Download `starkgram-desktop-build-<n>-by-nikush-linux.zip` from Releases.
2. Unzip it, then make the binary executable: `chmod +x <binary>`.
3. Run it and sign in (QR sign-in included).

> Telegram API credentials are supplied only as CI secrets and are
> embedded in built binaries; anyone downloading a public release binary
> may extract them. Unofficial client, not affiliated with Telegram.

## Repository layout

- `patches/` — Starkgram patches, applied in sequence on the pinned base
- `scripts/fetch-upstream.sh` — fetch the pinned GPL base + apply patches
- `upstream.json` / `UPSTREAM.md` — pinned base and legal attribution
- `ci/` — checks and the manual-only (`workflow_dispatch`) workflow copy
- `assets/` — Starkgram logo and app icons (PNG 16–1024 + Windows `.ico`)

## ⭐ Star Starkgram

If Ghost Mode or deleted-message history is your thing, a star helps
other people find Starkgram — and tells us to keep building.
**[Star this repo](https://github.com/Nikushh/Starkgram-Desktop)** ⭐

## License & attribution

GPL-3.0. Attribution: AyuGram Desktop and Telegram Desktop authors,
GPL-3.0. See [`UPSTREAM.md`](UPSTREAM.md) for the pinned source.
