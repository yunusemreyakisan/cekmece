#!/bin/zsh
# Çekmece.app paketini build/ içinde oluşturur. İzinlerin her derlemede sıfırlanmaması için
# varsa Apple Development sertifikasıyla imzalar. CEKMECE_IDENTITY ile başka bir imza seçilebilir.
set -euo pipefail
cd "${0:A:h}"
app="build/Cekmece.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
if [[ ! -e Icon/Cekmece.icns || Icon/make-icon.swift -nt Icon/Cekmece.icns ]]; then
  swift Icon/make-icon.swift build/Cekmece.iconset
  iconutil -c icns build/Cekmece.iconset -o Icon/Cekmece.icns
fi
cp Icon/Cekmece.icns "$app/Contents/Resources/"
swiftc -O -swift-version 6 -target arm64-apple-macosx27.0 Sources/*.swift -o "$app/Contents/MacOS/Cekmece"
cp Info.plist "$app/Contents/Info.plist"
identity=${CEKMECE_IDENTITY-$(security find-identity -v -p codesigning | awk '/Apple Development/{print $2; exit}')}
# Hardened runtime: başka programlar uygulamaya kod yükleyip izinlerini kullanamasın.
codesign --force --options runtime --sign "${identity:--}" "$app"
echo "Hazır: $PWD/$app"
