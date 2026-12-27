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
  git -C "$DEST" apply --check "$patch"
  git -C "$DEST" apply "$patch"
done
