#!/usr/bin/env bash
set -euo pipefail

# Build the flashable module zip into build/

NAME=oxygenos16-ota-blocker
VERSION=$(grep '^version=' module.prop | cut -d= -f2)

mkdir -p build
OUT="build/${NAME}-${VERSION}.zip"
rm -f "$OUT"

zip -r9 "$OUT" \
  module.prop \
  customize.sh \
  service.sh \
  action.sh \
  uninstall.sh \
  META-INF \
  webroot

echo ""
echo "Built $OUT"
