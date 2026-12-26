#!/usr/bin/env bash
# Builds the site on Netlify, which has no Flutter of its own.
set -euo pipefail

FLUTTER_VERSION=3.47.7

git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" \
  https://github.com/flutter/flutter.git "$HOME/flutter"
export PATH="$HOME/flutter/bin:$PATH"

flutter build web --release
