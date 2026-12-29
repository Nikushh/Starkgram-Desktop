#!/usr/bin/env bash
# Linux app out/ checkpoint in GHCR, never Actions cache: the repo's
# shared 10GB Actions cache quota belongs to Windows alone, so Linux
# (libraries image layers AND app out/) lives in GHCR registry storage
# and can never evict a Windows checkpoint. One rolling tag; the patch
# hash stored inside must match, otherwise the checkpoint is stale
# (different sources) and restore is a no-op.
# Usage: linux-out-checkpoint.sh restore|save   (env: CACHE_IMAGE,
# OUT_HASH, RUNNER_TEMP; docker already logged in to GHCR)
set -uo pipefail
mode="${1:?restore|save}"
cache_image="$(printf '%s' "${CACHE_IMAGE:-ghcr.io/${GITHUB_REPOSITORY:-nikushh/starkgram-desktop}-cache}" | tr '[:upper:]' '[:lower:]')"
ref="$cache_image:linux-out"
src="$RUNNER_TEMP/starkgram-desktop-src"
tmp="$RUNNER_TEMP/linux-out-checkpoint"
rm -rf "$tmp"; mkdir -p "$tmp"
output() { [ -n "${GITHUB_OUTPUT:-}" ] && echo "$1" >> "$GITHUB_OUTPUT" || true; }
if [ "$mode" = restore ]; then
  docker pull "$ref" || { echo "No Linux out/ checkpoint in GHCR yet"; output "restored=false"; exit 0; }
  cid="$(docker create "$ref")" || exit 0
  docker cp "$cid:/checkpoint.tar" "$tmp/checkpoint.tar" || { docker rm "$cid" >/dev/null; output "restored=false"; exit 0; }
  docker rm "$cid" >/dev/null
  tar -xf "$tmp/checkpoint.tar" -C "$tmp" out-hash || { output "restored=false"; exit 0; }
  if [ "$(cat "$tmp/out-hash")" != "${OUT_HASH:-}" ]; then
    echo "Linux out/ checkpoint hash mismatch (stale sources); ignoring"
    output "restored=false"
    exit 0
  fi
  tar -xf "$tmp/checkpoint.tar" -C "$src" out
  output "restored=true"
  echo "Linux out/ checkpoint restored from GHCR"
  du -sh "$src/out" 2>/dev/null || true
elif [ "$mode" = save ]; then
  [ -d "$src/out" ] || { echo "No out/ to checkpoint"; exit 0; }
  printf '%s' "${OUT_HASH:-}" > "$tmp/out-hash"
  tar -cf "$tmp/checkpoint.tar" -C "$tmp" out-hash -C "$src" out
  printf 'FROM scratch\nCOPY checkpoint.tar /checkpoint.tar\n' > "$tmp/Dockerfile"
  docker build -t "$ref" "$tmp" && docker push "$ref"
  if docker buildx imagetools inspect "$ref" >/dev/null 2>&1; then
    output "saved=true"
    echo "Linux out/ checkpoint saved to GHCR and manifest verified ($ref)"
  else
    output "saved=false"
    echo "WARNING: GHCR linux-out push not verified; legacy cache must be kept" >&2
  fi
else
  echo "unknown mode $mode" >&2; exit 1
fi
