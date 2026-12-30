#!/usr/bin/env bash
# Prune this platform's starkgram3 checkpoints to the newest 1 per group.
# Runs right AFTER every checkpoint save (save-then-prune), so the shared
# 10GB repo cache quota never holds several 2.6GB Windows checkpoints at
# once and evicts something still needed. The newest entry of each group
# is never deleted; if a save failed, the newest is the previous good
# checkpoint and it stays. Only this platform's own groups are touched:
# the other matrix leg prunes its own, BuildKit layer blobs/indexes are
# never deleted here (indexes reference them).
# Usage: prune-checkpoints.sh <windows|linux> [drop-legacy]
# drop-legacy additionally deletes legacy starkgram2-/starkgram- archives,
# but only once a starkgram3 checkpoint for this platform exists.
set -uo pipefail
platform="${1:?platform required}"
legacy="${2:-keep}"
list() { gh cache list --limit 1000 --json id,key,createdAt 2>/dev/null || echo '[]'; }
cache_json="$(list)"
for group in "starkgram3-libs-$platform-qt-" "starkgram3-libs-$platform-media-" "starkgram3-libs-$platform-core-" "starkgram3-thirdparty-$platform-" "starkgram3-out-$platform-"; do
  printf '%s' "$cache_json" | jq -r --arg g "$group" \
    '[.[] | select(.key | startswith($g))] | sort_by([.createdAt, .id]) | reverse | .[1:][] | .id' \
  | while read -r id; do
      [ -n "$id" ] && gh cache delete "$id" || true
    done
done
if [ "$legacy" = "drop-legacy" ]; then
  have_new="$(printf '%s' "$cache_json" | jq -r --arg p "$platform" \
    '[.[] | select(.key | startswith("starkgram3-libs-" + $p + "-") or startswith("starkgram3-out-" + $p + "-"))] | length')"
  if [ "${have_new:-0}" -gt 0 ]; then
    printf '%s' "$cache_json" | jq -r --arg p "$platform" \
      '.[] | select(.key | startswith("starkgram2-" + $p + "-") or startswith("starkgram-" + $p + "-")) | .id' \
    | while read -r id; do
        [ -n "$id" ] && gh cache delete "$id" || true
      done
  else
    echo "No starkgram3 checkpoint for $platform yet; keeping legacy archives."
  fi
fi
gh cache list --limit 20 || true
