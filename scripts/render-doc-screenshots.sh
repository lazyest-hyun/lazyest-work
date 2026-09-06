#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE_DIR="$ROOT_DIR/macos/LazyestWork"
OUTPUT_DIR="${1:-$ROOT_DIR/docs/screenshots}"
# This flag substitutes an offscreen renderer for AppDelegate. It never
# launches the menu app or loads credentials. Release builds omit the flag.
swift build --package-path "$PACKAGE_DIR" -j "${LAZYEST_BUILD_JOBS:-4}" -Xswiftc -DLAZYEST_WORK_PREVIEW
"$PACKAGE_DIR/.build/debug/LazyestWork" "$OUTPUT_DIR"
# Do not leave a documentation renderer at the normal debug executable path.
swift build --package-path "$PACKAGE_DIR" -j "${LAZYEST_BUILD_JOBS:-4}"
