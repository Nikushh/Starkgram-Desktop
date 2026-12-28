#!/usr/bin/env bash
# Build the centos_env libraries image; BuildKit layers are checkpointed
# in the remote GHA cache backend (mode=min) so a restart reuses them.
set -euo pipefail
cd "$RUNNER_TEMP/starkgram-desktop-src"
git submodule update --init --recursive
pipx install poetry || python3 -m pip install --user poetry
export PATH="$HOME/.local/bin:$PATH"
poetry --version
df -h / "$RUNNER_TEMP" || df -h
docker buildx create --use --name starkgram-builder 2>/dev/null || docker buildx use starkgram-builder
cache_from=(--cache-from "type=gha,scope=starkgram-centos-env")
if [ -d "$RUNNER_TEMP/docker-cache" ] && [ -n "$(ls -A "$RUNNER_TEMP/docker-cache" 2>/dev/null)" ]; then
  cache_from+=(--cache-from "type=local,src=$RUNNER_TEMP/docker-cache")
fi
(cd Telegram/build/docker/centos_env && poetry install && poetry run gen_dockerfile | docker buildx build "${cache_from[@]}" --cache-to "type=gha,scope=starkgram-centos-env,mode=min,ignore-error=true" -t tdesktop:centos_env --load -)
docker buildx prune -af || true
rm -rf "$RUNNER_TEMP/docker-cache" "$RUNNER_TEMP/docker-cache-new"
docker system df || true
df -h / "$RUNNER_TEMP" || df -h
