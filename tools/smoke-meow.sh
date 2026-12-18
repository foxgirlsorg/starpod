#!/usr/bin/env bash
# Exercise Starpod's real supervisor on Linux without using an installed engine.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
archive=meow-v0.29.0-x86_64-unknown-linux-gnu.tar.gz
sha=688778d86557b71e952812644e092c91b8e5f3ed1ac98a0dbb097bfb6023f328
curl -fsSL --retry 3 "https://github.com/meow-rs/meow-rs/releases/download/v0.29.0/$archive" -o "$work/$archive"
(
    cd "$work"
    echo "$sha  $archive" | sha256sum -c -
    tar -xzf "$archive"
)
STARPOD_SMOKE_MEOW=$(find "$work" -type f -name meow -print -quit)
test -x "$STARPOD_SMOKE_MEOW"
export STARPOD_SMOKE_MEOW
# meow may write logbook/traffic databases relative to its working directory.
# Run the test binary there, not Cargo itself (which needs the workspace).
export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUNNER="env --chdir=$work HOME=$work XDG_CACHE_HOME=$work/cache XDG_CONFIG_HOME=$work/config XDG_DATA_HOME=$work/data"
timeout 10m cargo test --locked -p starpod-engine --lib -- --ignored --exact meow::tests::real_meow_lifecycle | tee "$work/result"
grep -q 'test result: ok. 1 passed;' "$work/result"
