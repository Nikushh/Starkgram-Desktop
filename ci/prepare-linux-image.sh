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
# Registry cache, NOT type=gha: the finished image layers alone exported
# a 9.2GB blob into the repo's shared 10GB Actions cache (2026-12-29),
# evicting the 2.6GB Windows libraries checkpoint. GHCR storage does not
# count against the Actions cache quota, so Linux layers can never evict
# Windows checkpoints again. mode=min per target is enough (the target
# image layers are exported; dependency stages have their own tags) and
# registry blobs are deduplicated by digest across tags.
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
for stage in "${stages[@]}"; do
  # Import this stage's own checkpoint (hit = skip) plus every earlier
  # stage it may depend on; later stages are not needed yet.
  cache_from+=(--cache-from "type=registry,ref=$cache_image:centos-$stage")
  echo "=== Stage $stage: build + checkpoint to $cache_image:centos-$stage ==="
  docker buildx build "${cache_from[@]}" \
    --cache-to "type=registry,ref=$cache_image:centos-$stage,mode=min,image-manifest=true,oci-mediatypes=true,ignore-error=true" \
    --target "$stage" --output type=cacheonly -f "$generated" .
  echo "=== Stage $stage checkpointed ==="
done
echo "=== Final image assembly (all libraries checkpointed) ==="
docker buildx build "${cache_from[@]}" \
  --cache-from "type=registry,ref=$cache_image:centos-final" \
  --cache-to "type=registry,ref=$cache_image:centos-final,mode=min,image-manifest=true,oci-mediatypes=true,ignore-error=true" \
  -t tdesktop:centos_env --load -f "$generated" .
docker buildx prune -af || true
rm -rf "$RUNNER_TEMP/docker-cache" "$RUNNER_TEMP/docker-cache-new"
docker system df || true
df -h / "$RUNNER_TEMP" || df -h
