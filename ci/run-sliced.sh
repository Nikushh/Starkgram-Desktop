#!/usr/bin/env bash
# Run a build command for at most $1 minutes, then stop it and report
# complete=false (exit 0) so the workflow can checkpoint out/ and resume
# in the next slice / next run instead of losing hours to the 6h job
# limit. A command that finishes on its own reports complete=true and
# its real exit code is propagated.
set -uo pipefail
minutes="$1"; shift
timeout --signal=TERM --kill-after=60s "${minutes}m" bash -c "$*"
rc=$?
if [ "$rc" -eq 124 ] || [ "$rc" -eq 137 ]; then
  echo "Slice budget of ${minutes} minutes reached; stopping for checkpoint."
  docker kill starkgram-app-build >/dev/null 2>&1 || true
  echo "complete=false" >> "$GITHUB_OUTPUT"
  exit 0
fi
echo "complete=true" >> "$GITHUB_OUTPUT"
echo "Slice finished on its own, exit code $rc"
exit "$rc"
