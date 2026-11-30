#!/bin/sh
# Exports app drawings as website PNGs into site/assets.
#   tools/art-export/export.sh face dokter-ayu:jambu pak-ketut:kunyit
#   tools/art-export/export.sh place kafe rental pura
# Faces use the Scene's accent for the disc (see each Scene's `accent`). Add new place drawings to main.swift.
set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ILL="$ROOT/Bahasa/Features/Scene/Illustrations"
BIN="${TMPDIR:-/tmp}/bahasa-art-export"
xcrun -sdk macosx swiftc -O -o "$BIN" \
  "$ROOT/tools/content-export/Stub.swift" "$ROOT/tools/art-export/Shim.swift" \
  "$ILL/IllustrationKit.swift" "$ILL/Cast.swift" "$ILL"/*Drawing.swift \
  "$ROOT/tools/art-export/main.swift"
"$BIN" "$ROOT/site/assets" "$@"
