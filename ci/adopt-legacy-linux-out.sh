#!/usr/bin/env bash
# Adopt a legacy Actions-cache Linux out/ checkpoint (run #13 slices,
# patch hash predating patch 0026) without shipping stale objects.
#
# Why mtime surgery: sources are fetched fresh every job, so every
# source file is NEWER than the restored objects and ninja would
# rebuild the world, throwing away the checkpoint. The upstream tree
# is pinned and patches 0001-0025 are unchanged since the checkpoint,
# so unpatched sources are backdated below the objects (objects stay
# valid), while every file any Starkgram patch touches is touched to
# now: ninja rebuilds exactly the patched translation units plus
# whatever depends on patched headers (via depfiles). The final
# binary is deleted so packaging can never pick up a pre-0026 binary;
# relinking is forced. CMakeCache is kept: the build runs in the
# centos_env container with the source mounted at the same
# /usr/src/tdesktop path the checkpoint was built with.
set -euo pipefail
src="$RUNNER_TEMP/starkgram-desktop-src"
out="$src/out"
[ -d "$out" ] || { echo "No restored out/ to adopt"; exit 0; }
echo "Adopting legacy Linux out/ checkpoint:"
du -sh "$out" || true
# Backdate every source file (not out/, not .git) below restored objects.
find "$src" -path "$out" -prune -o -path "$src/.git" -prune -o \
  -type f -exec touch -d '2000-01-01 UTC' {} +
# Touch every file any patch touches: those objects must rebuild.
patched=0
for patch in "$GITHUB_WORKSPACE"/patches/*.patch; do
  while IFS= read -r file; do
    if [ -f "$src/$file" ]; then
      touch "$src/$file"
      patched=$((patched + 1))
    fi
  done < <(sed -nE 's|^\+\+\+ b/(.+)$|\1|p' "$patch" | sort -u)
done
echo "Touched $patched patched source files for rebuild"
# Never package a stale binary: force relink.
find "$out" -type f \( -name Telegram -o -name Starkgram -o -name 'Telegram.exe' -o -name 'Starkgram.exe' \) -delete
echo "Legacy out/ adopted; patched objects and final link will rebuild"
