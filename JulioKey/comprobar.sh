#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
tmp="$(mktemp -d)"
trap 'rm -f "$tmp/pruebas"; rmdir "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 JulioKey/Licencias.swift Tests/main.swift -o "$tmp/pruebas"
"$tmp/pruebas"
xcodebuild -project JulioKey.xcodeproj -scheme JulioKey -configuration Debug -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
