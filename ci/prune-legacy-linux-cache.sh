#!/usr/bin/env bash
# Free the shared 10GB Actions cache quota from legacy Linux entries,
# in the only safe order (run #16 lesson: 12.5GB of Linux cache sat
# unused while Windows checkpoints were evicted):
#   duplicate-out : delete all but the NEWEST starkgram3-out-linux-*
#                   slice. Safe any time: the newest slice (the one a
#                   restore-keys prefix match would pick) is kept.
#   buildkit      : delete BuildKit layer blobs + the centos-env cache
#                   index. ONLY after the GHCR centos-final manifest is
#                   verified present, so the libraries image can never
#                   be lost between stores.
#   out           : delete every starkgram3-out-linux-* slice. ONLY
#                   after the GHCR linux-out manifest is verified
#                   present (adopted checkpoint re-saved there).
# The GHCR verification lives here, not in the caller, so no workflow
# edit can prune before the replacement checkpoint really exists.
# Usage: prune-legacy-linux-cache.sh duplicate-out|buildkit|out
# Env: GH_TOKEN, CACHE_IMAGE (for buildkit/out verification).
set -uo pipefail
mode="${1:?duplicate-out|buildkit|out}"
cache_image="$(printf '%s' "${CACHE_IMAGE:-ghcr.io/${GITHUB_REPOSITORY:-nikushh/starkgram-desktop}-cache}" | tr '[:upper:]' '[:lower:]')"
list() { gh cache list --limit 1000 --json id,key,createdAt,sizeInBytes 2>/dev/null || echo '[]'; }
cache_json="$(list)"
delete_ids() {
  while read -r id; do
    if [ -n "$id" ]; then
      echo "Deleting cache id $id"
      gh cache delete "$id" || true
    fi
  done
}
case "$mode" in
  duplicate-out)
    printf '%s' "$cache_json" | jq -r \
      '[.[] | select(.key | startswith("starkgram3-out-linux-"))]
       | sort_by([.createdAt, .id]) | reverse | .[1:][] | .id' | delete_ids
    ;;
  buildkit)
    if ! docker buildx imagetools inspect "$cache_image:centos-final" >/dev/null 2>&1; then
      echo "GHCR centos-final not verified; keeping legacy BuildKit cache"
      exit 0
    fi
    echo "GHCR centos-final verified; deleting legacy BuildKit GHA cache"
    printf '%s' "$cache_json" | jq -r \
      '.[] | select((.key | startswith("buildkit-blob-"))
                    or (.key | startswith("index-starkgram-centos-env-"))) | .id' | delete_ids
    ;;
  out)
    if ! docker buildx imagetools inspect "$cache_image:linux-out" >/dev/null 2>&1; then
      echo "GHCR linux-out not verified; keeping legacy Linux out/ cache"
      exit 0
    fi
    echo "GHCR linux-out verified; deleting legacy Linux out/ Actions cache"
    printf '%s' "$cache_json" | jq -r \
      '.[] | select(.key | startswith("starkgram3-out-linux-")) | .id' | delete_ids
    ;;
  *)
    echo "unknown mode $mode" >&2; exit 1
    ;;
esac
gh cache list --limit 20 || true
