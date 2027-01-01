#!/bin/zsh
# Dağıtılacak .dmg dosyasını build/ içinde oluşturur: uygulama + Applications kısayolu.
# Geliştirici sertifikası kişisel ad içerdiği için paket yerel (ad hoc) imzalanır.
set -euo pipefail
cd "${0:A:h}"
rm -rf build/Cekmece.app build/dmg
CEKMECE_IDENTITY=- ./build.sh
version=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" Info.plist)
dmg="build/Cekmece-$version.dmg"
mkdir -p build/dmg
ditto build/Cekmece.app build/dmg/Cekmece.app
ln -s /Applications build/dmg/Applications
hdiutil create -quiet -ov -volname "Çekmece $version" -srcfolder build/dmg -format UDZO "$dmg"
rm -rf build/dmg
shasum -a 256 "$dmg"
