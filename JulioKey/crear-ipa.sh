#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ $# != 2 ]]; then
  echo "Uso: bash crear-ipa.sh EQUIPO_APPLE com.tunombre.juliokey"
  exit 1
fi
[[ "$1" =~ ^[A-Z0-9]{10}$ && "$2" =~ ^[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$ ]] || { echo "Revisa el equipo y el identificador."; exit 1; }
bash comprobar.sh
out="$PWD/Salida/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
xcodebuild -project JulioKey.xcodeproj -scheme JulioKey -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$out/JulioKey.xcarchive" \
  DEVELOPMENT_TEAM="$1" PRODUCT_BUNDLE_IDENTIFIER="$2" archive
cat > "$out/ExportOptions.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>method</key><string>debugging</string>
<key>signingStyle</key><string>automatic</string>
<key>teamID</key><string>$1</string>
</dict></plist>
EOF
xcodebuild -exportArchive -archivePath "$out/JulioKey.xcarchive" \
  -exportOptionsPlist "$out/ExportOptions.plist" -exportPath "$out/IPA"
echo "Busca la IPA en $out/IPA"
