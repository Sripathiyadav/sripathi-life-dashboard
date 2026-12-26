#!/bin/sh
# Rebuilds assets/fonts/emoji/AppEmoji.ttf: the emoji used in lib/, cut out of
# the Noto Color Emoji font that comes with the Flutter SDK. Run it after you
# add a new emoji. Until then that emoji is loaded from Google, which only
# takes a moment longer. Needs hb-subset (brew install harfbuzz).
set -e
cd "$(dirname "$0")/.."
flutter_root=$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")
codes=$(perl -CSD -ne \
  'printf "%x,", ord $1 while /([\x{200D}\x{203C}-\x{3299}\x{FE0F}\x{1F000}-\x{1FAFF}])/g' \
  $(find lib -name '*.dart'))
hb-subset "$flutter_root/engine/src/flutter/txt/third_party/fonts/NotoColorEmoji.ttf" \
  --unicodes="$codes" --output-file=assets/fonts/emoji/AppEmoji.ttf
ls -l assets/fonts/emoji/AppEmoji.ttf
