# Upstream & legal attribution

Starkgram Desktop is free software under GPL-3.0. The lines below are the
required source attribution / provenance for the pinned GPL base; they are
legal notices, not product branding. Everything user-visible is Starkgram.

- AyuGram Desktop: https://github.com/AyuGram/AyuGramDesktop
- Branch: `dev`
- Pinned commit: `b4ae06c3e4b9831027c863e5dbb0a70fe8b66404` (2026-12-15)
- License: GPL-3.0
- Telegram Desktop authors: original upstream of the base above.
- Starkgram changes live in `patches/*.patch`, applied in sequence by
  `scripts/fetch-upstream.sh`. The upstream tree is not vendored here.
- Patch 0004 renames internal files/folders/classes/keys to Starkgram.
  Legacy names remain only in license/attribution lines, provenance
  URLs above, and silent compatibility code (old sticker/bio markers,
  deep-link aliases, read-old/write-new settings/database/language
  migration).
