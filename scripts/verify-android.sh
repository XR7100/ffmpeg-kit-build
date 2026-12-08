#!/usr/bin/env bash
# Usage: verify-android.sh <ffmpeg-kit.aar>. Fails on any violation.
set -uo pipefail
AAR="$(readlink -f "$1")"; W=$(mktemp -d); cd "$W"; unzip -q "$AAR"
FAIL=0; bad() { echo "FAIL: $*"; FAIL=1; }
FF='lib(avcodec|avformat|avutil|swresample|avfilter|avdevice|swscale)'
for D in jni/*/; do
  echo "== $D"; ls "$D"
  for f in "$D"*.so; do
    b=$(basename "$f")
    if echo "$b" | grep -Eq "^${FF}(_neon)?\.so$"; then bad "unsuffixed FFmpeg lib $f"; fi
    # LOAD alignment 0x4000 on EVERY .so
    readelf -lW "$f" | awk '$1=="LOAD"{print $NF}' | sort -u | grep -qvx 0x4000 && bad "$f LOAD align: $(readelf -lW "$f" | awk '$1=="LOAD"{print $NF}' | sort -u | tr '\n' ' ')"
    # suffixed libs: SONAME == filename
    if echo "$b" | grep -Eq "^${FF}_ffkit\.so$"; then
      so=$(readelf -d "$f" | sed -n 's/.*SONAME.*\[\(.*\)\]/\1/p'); [ "$so" = "$b" ] || bad "$f SONAME=$so"
    fi
    # every FFmpeg NEEDED entry must be suffixed
    if readelf -d "$f" | sed -n 's/.*NEEDED.*\[\(.*\)\]/\1/p' | grep -E "^${FF}" | grep -Ev '_ffkit\.so$'; then bad "$f NEEDS unsuffixed FFmpeg lib"; fi
  done
  for f in "$D"libffmpegkit*.so; do
    echo "-- NEEDED of $f:"; readelf -d "$f" | sed -n 's/.*NEEDED.*\[\(.*\)\]/  \1/p'
  done
  for f in "$D"*.so; do echo "LOAD align $(basename $f): $(readelf -lW "$f" | awk '$1=="LOAD"{print $NF}' | sort -u | tr '\n' ' ')"; done
done
unzip -q classes.jar -d cj
javap -v -p -cp cj com.arthenica.ffmpegkit.NativeLoader | grep "= Utf8" | sed "s/^.*= Utf8 *//" | sort -u > utf8.txt
echo "-- NativeLoader constants mentioning av*/sw*/ffkit:"; grep -E "av|sw|ffkit" utf8.txt
for n in avutil avcodec avformat avfilter avdevice swscale swresample; do
  grep -qx "${n}_ffkit" utf8.txt || bad "NativeLoader lacks ${n}_ffkit"
  grep -qx "$n" utf8.txt && bad "NativeLoader has bare $n"
  grep -qx "${n}_neon" utf8.txt && bad "NativeLoader has ${n}_neon"
done
[ $FAIL -eq 0 ] && echo "ANDROID ACCEPTANCE CHECKS PASSED" || { echo "ANDROID ACCEPTANCE CHECKS FAILED"; exit 1; }
