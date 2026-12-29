#!/usr/bin/env bash
# Build the centos_env libraries image with a REAL checkpoint after every
# library stage, not only at the end of one monolithic docker build.
#
# Why: the upstream Dockerfile is multi-stage, one library per named stage
# (zlib, ffmpeg, qt, webrtc, ...). A single `docker buildx build` with
# --cache-to mode=min exports only the final image layers, and only when
# the whole build finishes: killed at the slice budget, hours of finished
# libraries were never checkpointed. Here each named stage is built in
# Dockerfile order as its own target and exported immediately to its own
# GHCR registry cache tag (centos-<stage>); a slice timeout or failure
# loses at most the one library in flight, and the next slice/run imports
# every finished stage and skips it. Tags must be per-stage: builds
# sharing one cache ref overwrite each other's cache index.
# Registry cache for every EXPORT, never type=gha: the finished image
# layers alone exported a 9.2GB blob into the repo's shared 10GB Actions
# cache (2026-12-29), evicting the 2.6GB Windows libraries checkpoint.
# GHCR storage does not count against the Actions cache quota, so Linux
# layers can never evict Windows checkpoints again. mode=min per target
# is enough (the target image layers are exported; dependency stages
# have their own tags) and registry blobs are deduplicated by digest
# across tags.
#
# Transition import (read-only): run #13 exported that 9.2GB blob with
# --cache-to type=gha,scope=starkgram-centos-env,mode=min. Importing it
# as an extra --cache-from (NEVER a --cache-to) lets the next build
# reuse the finished final-image layers and re-export them to GHCR
# instead of recompiling for hours. Caveat that shapes the flow below:
# mode=min exported only final-image layers (builder + COPY --link of
# each library's install tree), NOT the intermediate library-stage
# compile records. Building each stage target first would therefore
# recompile library stages whose records were never exported, even
# though the finished image is cached. So we first try the final
# assembly (bounded): on a cache hit it loads + checkpoints to GHCR
# centos-final and we skip the stage loop; on a miss/timeout we fall
# through to per-stage checkpointing, reusing whatever the attempt
# already built in the local builder cache of this job.
set -euo pipefail
cd "$RUNNER_TEMP/starkgram-desktop-src"
git submodule update --init --recursive
pipx install poetry || python3 -m pip install --user poetry
export PATH="$HOME/.local/bin:$PATH"
poetry --version
df -h / "$RUNNER_TEMP" || df -h
docker buildx create --use --name starkgram-builder 2>/dev/null || docker buildx use starkgram-builder
cd Telegram/build/docker/centos_env
poetry install
generated="$RUNNER_TEMP/centos_env.Dockerfile.generated"
poetry run gen_dockerfile > "$generated"
# Named stages in Dockerfile order (builder first, then every library).
mapfile -t stages < <(sed -nE 's/^FROM[[:space:]].*[[:space:]][Aa][Ss][[:space:]]+([A-Za-z0-9_.-]+)[[:space:]]*$/\1/p' "$generated")
if [ "${#stages[@]}" -lt 10 ]; then
  echo "Parsed only ${#stages[@]} stages from generated Dockerfile; refusing to guess." >&2
  exit 1
fi
cache_image="$(printf '%s' "${CACHE_IMAGE:-ghcr.io/${GITHUB_REPOSITORY:-nikushh/starkgram-desktop}-cache}" | tr '[:upper:]' '[:lower:]')"
echo "Checkpointing ${#stages[@]} library stages to $cache_image: ${stages[*]}"
cache_from=()
if [ -d "$RUNNER_TEMP/docker-cache" ] && [ -n "$(ls -A "$RUNNER_TEMP/docker-cache" 2>/dev/null)" ]; then
  cache_from+=(--cache-from "type=local,src=$RUNNER_TEMP/docker-cache")
fi
# Legacy GHA cache from run #13: import only, never export (see header).
# Multiple --cache-from flags are cumulative in buildx; order is not a
# priority, BuildKit queries every source. type=gha needs the Actions
# cache runtime env, which GitHub does NOT expose to plain run: steps
# (run #16 silently recompiled every stage because of this): the
# workflow exposes it with crazy-max/ghaction-github-runtime before
# this script. Cache service v2 uses ACTIONS_RESULTS_URL; v1 used
# ACTIONS_CACHE_URL. Accept either, warn loudly if neither is present.
# Presence only, never values. Run #17: token+results URL were exposed
# but ACTIONS_CACHE_SERVICE_V2 was not, so BuildKit defaulted to cache
# service v1 and never found the v2 index (importing/CACHED = 0).
# Force v2 explicitly in the cache-from string AND the env.
for v in ACTIONS_RUNTIME_TOKEN ACTIONS_RESULTS_URL ACTIONS_CACHE_URL ACTIONS_CACHE_SERVICE_V2; do
  if [ -n "${!v:-}" ]; then echo "cache env $v: present"; else echo "cache env $v: MISSING"; fi
done
if [ -n "${ACTIONS_RUNTIME_TOKEN:-}" ] && [ -n "${ACTIONS_RESULTS_URL:-}" ]; then
  export ACTIONS_CACHE_SERVICE_V2=true
  cache_from+=(--cache-from "type=gha,version=2,scope=starkgram-centos-env")
  echo "Legacy GHA cache import enabled (type=gha,version=2,scope=starkgram-centos-env, read-only)"
elif docker buildx imagetools inspect "$cache_image:centos-final" >/dev/null 2>&1; then
  echo "Legacy GHA env missing but GHCR centos-final present; using GHCR only"
else
  echo "ERROR: Actions cache runtime env missing and no GHCR centos-final; refusing silent cold recompile" >&2
  exit 1
fi
finish_image() {
  docker buildx prune -af || true
  rm -rf "$RUNNER_TEMP/docker-cache" "$RUNNER_TEMP/docker-cache-new"
  docker system df || true
  df -h / "$RUNNER_TEMP" || df -h
}
# Transition fast path: final assembly first, bounded so a cold miss
# still leaves slice time for per-stage checkpointing below. A hit on
# the legacy GHA blob (or on GHCR centos-final from a previous run)
# loads the finished image and re-exports it to GHCR; no library
# recompiles. 100m leaves 50m of the 150m slice for the stage loop,
# and slice 2 resumes stage checkpointing from GHCR tags.
probe_minutes="${STARKGRAM_FINAL_CACHE_PROBE_MINUTES:-100}"
echo "=== Final image first (cache probe, max ${probe_minutes}m) ==="
if timeout "${probe_minutes}m" docker buildx build --progress=plain "${cache_from[@]}" \
    --cache-from "type=registry,ref=$cache_image:centos-final" \
    --cache-to "type=registry,ref=$cache_image:centos-final,mode=min,image-manifest=true,oci-mediatypes=true,ignore-error=true" \
    -t tdesktop:centos_env --load -f "$generated" .; then
  echo "=== Final image ready from cache/final assembly; stage loop skipped ==="
  if docker buildx imagetools inspect "$cache_image:centos-final" >/dev/null 2>&1; then
    echo "GHCR centos-final manifest verified"
  else
    echo "WARNING: GHCR centos-final export not verified; legacy cache must be kept" >&2
  fi
  finish_image
  exit 0
fi
echo "=== Final-first attempt did not finish; per-stage checkpointing ==="
for stage in "${stages[@]}"; do
  # Import this stage's own checkpoint (hit = skip) plus every earlier
  # stage it may depend on; later stages are not needed yet.
  cache_from+=(--cache-from "type=registry,ref=$cache_image:centos-$stage")
  echo "=== Stage $stage: build + checkpoint to $cache_image:centos-$stage ==="
  docker buildx build --progress=plain "${cache_from[@]}" \
    --cache-to "type=registry,ref=$cache_image:centos-$stage,mode=min,image-manifest=true,oci-mediatypes=true,ignore-error=true" \
    --target "$stage" --output type=cacheonly -f "$generated" .
  echo "=== Stage $stage checkpointed ==="
done
echo "=== Final image assembly (all libraries checkpointed) ==="
docker buildx build --progress=plain "${cache_from[@]}" \
  --cache-from "type=registry,ref=$cache_image:centos-final" \
  --cache-to "type=registry,ref=$cache_image:centos-final,mode=min,image-manifest=true,oci-mediatypes=true,ignore-error=true" \
  -t tdesktop:centos_env --load -f "$generated" .
if docker buildx imagetools inspect "$cache_image:centos-final" >/dev/null 2>&1; then
  echo "GHCR centos-final manifest verified"
else
  echo "WARNING: GHCR centos-final export not verified; legacy cache must be kept" >&2
fi
finish_image
