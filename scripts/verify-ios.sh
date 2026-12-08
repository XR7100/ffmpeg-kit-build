#!/bin/bash
# Usage: verify-ios.sh <dir containing the renamed *.xcframework bundles>. Fails on any violation.
set -uo pipefail
cd "$1"
FAIL=0
bad() { echo "FAIL: $*"; FAIL=1; }
LIBS="libavcodec libavdevice libavfilter libavformat libavutil libswresample libswscale"
echo "== xcframeworks:"; ls -d *.xcframework
for L in $LIBS; do
  [ -d "${L}_ffkit.xcframework" ] || bad "missing ${L}_ffkit.xcframework"
  [ -e "$L.xcframework" ] && bad "unsuffixed $L.xcframework present"
done
for X in *.xcframework; do
  echo "== $X slices: $(ls $X | grep -v Info.plist | tr '\n' ' ')"
done
for X in lib*_ffkit.xcframework; do
  for S in "$X"/*/; do
    N=$(basename "$X" .xcframework)
    FW="$S$N.framework"
    [ -d "$FW" ] || { bad "$FW missing"; continue; }
    ID=$(otool -D "$FW/$N" | tail -1)
    [ "$ID" = "@rpath/$N.framework/$N" ] && echo "ok id    $FW -> $ID" || bad "id $FW = $ID"
    EXE=$(plutil -extract CFBundleExecutable raw "$FW/Info.plist"); NAME=$(plutil -extract CFBundleName raw "$FW/Info.plist")
    [ "$EXE" = "$N" ] && [ "$NAME" = "$N" ] && echo "ok plist $FW exe=$EXE name=$NAME" || bad "plist $FW exe=$EXE name=$NAME"
    MIN=$(plutil -extract MinimumOSVersion raw "$FW/Info.plist"); [ "$MIN" = "15.1" ] || bad "$FW MinimumOSVersion=$MIN"
    grep -q "$N.framework" "$X/Info.plist" || bad "$X/Info.plist lacks $N.framework"
    # no reference to unsuffixed FFmpeg frameworks
    if otool -L "$FW/$N" | grep -E '@rpath/lib(avcodec|avdevice|avfilter|avformat|avutil|swresample|swscale)\.framework'; then bad "$FW references unsuffixed framework"; fi
  done
done
for S in ffmpegkit.xcframework/*/; do
  B="${S}ffmpegkit.framework/ffmpegkit"
  [ -f "$B" ] || continue
  echo "== otool -L $B"; otool -L "$B"
  if otool -L "$B" | grep -E 'lib(avcodec|avdevice|avfilter|avformat|avutil|swresample|swscale)' | grep -v '_ffkit.framework/lib[a-z]*_ffkit '; then bad "$B has non-_ffkit FFmpeg dependency"; fi
  plutil -extract MinimumOSVersion raw "${S}ffmpegkit.framework/Info.plist" | grep -qx 15.1 || bad "ffmpegkit MinimumOSVersion"
done
[ $FAIL -eq 0 ] && echo "IOS ACCEPTANCE CHECKS PASSED" || { echo "IOS ACCEPTANCE CHECKS FAILED"; exit 1; }
