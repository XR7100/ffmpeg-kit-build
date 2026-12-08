#!/usr/bin/env bash
# Usage: android-ffkit-suffix.sh <ffmpeg-kit-checkout>
# Renames every FFmpeg library to *_ffkit (coexist with another bundled FFmpeg) and
# links everything with 16 KB page alignment. Each edit is asserted so a script
# change upstream fails the build loudly instead of silently skipping a patch.
set -euo pipefail
K="$1"
must_change() { # file, sed-expr
  local f="$1"; shift
  local before; before=$(md5sum "$f" | cut -d' ' -f1)
  sed -E -i "$@" "$f"
  [ "$before" != "$(md5sum "$f" | cut -d' ' -f1)" ] || { echo "PATCH NO-OP: $f"; exit 1; }
}

# 1. FFmpeg itself: --build-suffix=_ffkit for every ABI (neon used _neon before; one ABI per dir so _ffkit alone is enough)
F="$K/scripts/android/ffmpeg.sh"
must_change "$F" 's/ --build-suffix=_neon//'
must_change "$F" 's/^  [$][{]ASM_OPTIONS[}] /  ${ASM_OPTIONS} --build-suffix=_ffkit /'

# 2. ndk-build module names / file names (prebuilt .mk files and the ffmpegkit link line)
LIBS='(libavcodec|libavfilter|libavdevice|libavformat|libavutil|libswresample|libswscale)'
for mk in "$K/android/jni/Android.mk" "$K/android/jni/ffmpeg/Android.mk" "$K/android/jni/ffmpeg/neon/Android.mk"; do
  must_change "$mk" "s/${LIBS}(_neon)?\b/\1_ffkit/g"
done

# 3. Java loader: only ever load the suffixed names
N="$K/android/ffmpeg-kit-android-lib/src/main/java/com/arthenica/ffmpegkit/NativeLoader.java"
must_change "$N" 's/\{"avutil", "swscale", "swresample", "avcodec", "avformat", "avfilter", "avdevice"\}/{"avutil_ffkit", "swscale_ffkit", "swresample_ffkit", "avcodec_ffkit", "avformat_ffkit", "avfilter_ffkit", "avdevice_ffkit"}/'
must_change "$N" 's/loadLibrary\(ffmpegLibrary \+ "_neon"\)/loadLibrary(ffmpegLibrary)/'

# 4. 16 KB page size on every native link (external libs are static; ffmpeg + ffmpegkit are the shared links)
S="$K/scripts/function-android.sh"
must_change "$S" 's/-Wl,--hash-style=both/-Wl,--hash-style=both -Wl,-z,max-page-size=16384/g'
echo "android patches applied"
