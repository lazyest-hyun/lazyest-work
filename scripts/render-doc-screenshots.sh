#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE_DIR="$ROOT_DIR/macos/LazyestWork"
OUTPUT_DIR="${1:-$ROOT_DIR/docs/screenshots}"
restore_debug_build() {
  local preview_result=$?
  trap - EXIT
  # Keep a failed layout audit's result, while restoring the normal entry point.
  if ! swift build --package-path "$PACKAGE_DIR" -j "${LAZYEST_BUILD_JOBS:-4}"; then
    echo "Could not restore the normal debug build." >&2
    exit 1
  fi
  exit "$preview_result"
}
trap restore_debug_build EXIT
# This flag substitutes an offscreen renderer for AppDelegate. It never
# launches the menu app or loads credentials. Release builds omit the flag.
swift build --package-path "$PACKAGE_DIR" -j "${LAZYEST_BUILD_JOBS:-4}" -Xswiftc -DLAZYEST_WORK_PREVIEW
"$PACKAGE_DIR/.build/debug/LazyestWork" "$OUTPUT_DIR"
