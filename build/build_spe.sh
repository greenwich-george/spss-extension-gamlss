#!/usr/bin/env bash
# Build the installable SPSS extension bundle dist/STATS_GAMLSS.spe.
#
# A .spe is a zip ("JAR") containing META-INF/MANIFEST.MF (the bundle metadata
# SPSS reads on install) plus the command spec and code. This produces a
# syntax-only bundle (no custom dialog — that's deferred; see docs/DIALOG.md).
#
# Reproduces what SPSS's "Create Extension Bundle" dialog would emit, so the
# release artifact can be built without opening SPSS. Verify the install on a
# real SPSS once per release (Extensions > Install Local Extension Bundle).
#
# Usage:  bash build/build_spe.sh [version]
set -euo pipefail

VERSION="${1:-1.0.0}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$(mktemp -d)"
OUT="$ROOT/dist/STATS_GAMLSS.spe"
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$STAGE/META-INF" "$ROOT/dist"
cp "$ROOT/src/STATS_GAMLSS.xml" "$ROOT/src/STATS_GAMLSS.R" "$STAGE/"

# Manifest keys mirror IBM's STATS_* bundles. Keep each line <= 72 bytes so no
# continuation-line wrapping is needed.
cat > "$STAGE/META-INF/MANIFEST.MF" <<EOF
Name: STATS_GAMLSS
Display-Name: GAMLSS Regression
Command-Specs: STATS_GAMLSS.xml
Code-Files: STATS_GAMLSS.R
Summary: GAMLSS distributional regression via the R gamlss package
Description: Fit GAMLSS models (location, scale and shape) in SPSS.
Author: George
Version: $VERSION
Product-Version: 29
Categories: statistics, regression
Plugins: R
R-Packages: gamlss
EOF

rm -f "$OUT"
( cd "$STAGE" && zip -X -r -q "$OUT" META-INF STATS_GAMLSS.xml STATS_GAMLSS.R )
echo "Built $OUT ($(stat -c%s "$OUT") bytes):"
unzip -l "$OUT"
