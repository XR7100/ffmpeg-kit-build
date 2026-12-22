#!/bin/bash
# Usage: ios-ffkit-rename.sh <dir containing the *.xcframework bundles>
# Post-build rename of every FFmpeg framework to lib*_ffkit so it can coexist with
# another bundled FFmpeg (frameworks of the same name). install_name_tool rewrites the
# install ids and every cross-reference; the xcframework Info.plist is updated to match.
set -euo pipefail
cd "$1"
LIBS="libavcodec libavdevice libavfilter libavformat libavutil libswresample libswscale"

# 1. rename xcframework dirs, framework dirs, binaries, ids, plists
for L in $LIBS; do
  [ -d "$L.xcframework" ] || { echo "missing $L.xcframework"; exit 1; }
  N="${L}_ffkit"
  mv "$L.xcframework" "$N.xcframework"
  # LibraryPath and BinaryPath: the framework folder, then the binary inside it.
  sed -i '' -e "s#$L\.framework#$N.framework#g" -e "s#$N\.framework/$L<#$N.framework/$N<#g" "$N.xcframework/Info.plist"
  for S in "$N.xcframework"/*/; do
    [ -d "$S$L.framework" ] || { echo "missing $S$L.framework"; exit 1; }
    mv "$S$L.framework" "$S$N.framework"
    mv "$S$N.framework/$L" "$S$N.framework/$N"
    install_name_tool -id "@rpath/$N.framework/$N" "$S$N.framework/$N"
    plutil -replace CFBundleExecutable -string "$N" "$S$N.framework/Info.plist"
    plutil -replace CFBundleName -string "$N" "$S$N.framework/Info.plist"
  done
done

# 2. rewrite references in every Mach-O (ffmpegkit + the libs themselves)
for B in $(find . -path '*.framework/*' -type f ! -name '*.plist' ! -name '*.h' ! -name 'LICENSE*' ! -name '*.modulemap'); do
  file "$B" | grep -q 'Mach-O' || continue
  for L in $LIBS; do
    if otool -L "$B" | grep -q "@rpath/$L.framework/$L "; then
      install_name_tool -change "@rpath/$L.framework/$L" "@rpath/${L}_ffkit.framework/${L}_ffkit" "$B"
    fi
  done
done

# 3. install_name_tool invalidates signatures; re-sign ad hoc (the app re-signs on embed)
for F in $(find . -name '*.framework' -type d); do
  codesign --force --sign - "$F"
done
echo "ios rename done"
