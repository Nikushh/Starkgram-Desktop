#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-$ROOT/upstream/starkgram-desktop-src}"
COMMIT="b4ae06c3e4b9831027c863e5dbb0a70fe8b66404"
if [ ! -d "$DEST/.git" ]; then
  mkdir -p "$(dirname "$DEST")"
  git init "$DEST"
  git -C "$DEST" remote add origin https://github.com/AyuGram/AyuGramDesktop.git
fi
git -C "$DEST" fetch --depth=1 origin "$COMMIT"
git -C "$DEST" checkout --detach "$COMMIT"
test "$(git -C "$DEST" rev-parse HEAD)" = "$COMMIT"
for patch in "$ROOT"/patches/*.patch; do
  [ -e "$patch" ] || continue
  echo "Applying $(basename "$patch")"
  # Windows checkout may convert patch LF->CRLF, which corrupts GIT binary
  # patch headers ("header lacks filename information"). Base85 binary
  # literals never contain CR, so stripping CR is safe. .gitattributes
  # also marks patches binary; this is belt-and-braces for old checkouts.
  tmp_patch="$(mktemp)"
  tr -d '\r' < "$patch" > "$tmp_patch"
  git -C "$DEST" apply --check "$tmp_patch"
  git -C "$DEST" apply "$tmp_patch"
  rm -f "$tmp_patch"
done
