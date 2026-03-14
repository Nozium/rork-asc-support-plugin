#!/usr/bin/env bash
# generate-iap-screenshots.sh — Batch generate IAP review screenshots from source images
#
# Usage:
#   ./scripts/generate-iap-screenshots.sh <source_image> [output_dir] [sizes]
#
# Examples:
#   ./scripts/generate-iap-screenshots.sh paywall.png
#   ./scripts/generate-iap-screenshots.sh paywall.png screenshots "640x920,1290x2796"
#   ./scripts/generate-iap-screenshots.sh paywall.png screenshots all
#
# The source image should be a screenshot of your app's paywall or purchase screen.
# It will be resized/cropped to each required size for IAP review screenshots.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# ── Default sizes for IAP review screenshots ────────────────
# Apple accepts various sizes. These are the most common device screenshots.
DEFAULT_SIZES="640x920"
ALL_SIZES="640x920,1242x2208,1242x2688,1290x2796,2048x2732"

size_name() {
  case "$1" in
    640x920)    echo "iPhone 4s (3.5-inch)" ;;
    1242x2208)  echo "iPhone 6s Plus (5.5-inch)" ;;
    1242x2688)  echo "iPhone XS Max (6.5-inch)" ;;
    1290x2796)  echo "iPhone 15 Pro Max (6.7-inch)" ;;
    2048x2732)  echo "iPad Pro 12.9-inch" ;;
    *)          echo "custom" ;;
  esac
}

usage() {
  echo "Usage: $0 <source_image> [output_dir] [sizes]"
  echo ""
  echo "Arguments:"
  echo "  source_image  Path to source screenshot (PNG or JPG)"
  echo "  output_dir    Output directory (default: ./iap-screenshots)"
  echo "  sizes         Comma-separated WxH list, or 'all' (default: $DEFAULT_SIZES)"
  echo ""
  echo "Available sizes:"
  for size in ${ALL_SIZES//,/ }; do
    echo "  $size  $(size_name "$size")"
  done
  echo ""
  echo "Requires: sips (macOS built-in)"
  exit 1
}

# ── Parse arguments ─────────────────────────────────────────
SOURCE="${1:-}"
OUTPUT_DIR="${2:-./iap-screenshots}"
SIZE_ARG="${3:-$DEFAULT_SIZES}"

if [ -z "$SOURCE" ]; then
  usage
fi

if [ ! -f "$SOURCE" ]; then
  echo -e "${RED}Error: Source image not found: $SOURCE${NC}"
  exit 1
fi

if [ "$SIZE_ARG" = "all" ]; then
  SIZE_ARG="$ALL_SIZES"
fi

# ── Check tools ─────────────────────────────────────────────
if ! command -v sips &>/dev/null; then
  echo -e "${RED}Error: sips not found. This script requires macOS.${NC}"
  exit 1
fi

# ── Get source dimensions ──────────────────────────────────
SRC_WIDTH=$(sips -g pixelWidth "$SOURCE" | tail -1 | awk '{print $2}')
SRC_HEIGHT=$(sips -g pixelHeight "$SOURCE" | tail -1 | awk '{print $2}')
echo "Source: $SOURCE (${SRC_WIDTH}x${SRC_HEIGHT})"
echo ""

# ── Create output directory ─────────────────────────────────
mkdir -p "$OUTPUT_DIR"

# ── Generate each size ──────────────────────────────────────
COUNT=0

for SIZE in ${SIZE_ARG//,/ }; do
  TARGET_W="${SIZE%%x*}"
  TARGET_H="${SIZE##*x}"
  NAME="$(size_name "$SIZE")"
  OUT_FILE="${OUTPUT_DIR}/iap_review_${TARGET_W}x${TARGET_H}.jpg"

  echo -n "Generating ${TARGET_W}x${TARGET_H} (${NAME})... "

  # Copy source as working file
  TMP_FILE="${OUTPUT_DIR}/.tmp_work.png"
  cp "$SOURCE" "$TMP_FILE"

  # Calculate aspect ratios
  SRC_RATIO=$(echo "scale=4; $SRC_WIDTH / $SRC_HEIGHT" | bc)
  TGT_RATIO=$(echo "scale=4; $TARGET_W / $TARGET_H" | bc)

  # Resize to cover target dimensions, then crop
  if [ "$(echo "$SRC_RATIO > $TGT_RATIO" | bc)" -eq 1 ]; then
    # Source is wider — fit height, crop width
    SCALE_H=$TARGET_H
    SCALE_W=$(echo "$SRC_WIDTH * $TARGET_H / $SRC_HEIGHT" | bc)
    sips --resampleHeight "$SCALE_H" "$TMP_FILE" --out "$TMP_FILE" >/dev/null 2>&1
    if [ "$SCALE_W" -gt "$TARGET_W" ]; then
      sips --cropToHeightWidth "$TARGET_H" "$TARGET_W" "$TMP_FILE" --out "$TMP_FILE" >/dev/null 2>&1
    fi
  else
    # Source is taller — fit width, crop height
    SCALE_W=$TARGET_W
    SCALE_H=$(echo "$SRC_HEIGHT * $TARGET_W / $SRC_WIDTH" | bc)
    sips --resampleWidth "$SCALE_W" "$TMP_FILE" --out "$TMP_FILE" >/dev/null 2>&1
    if [ "$SCALE_H" -gt "$TARGET_H" ]; then
      sips --cropToHeightWidth "$TARGET_H" "$TARGET_W" "$TMP_FILE" --out "$TMP_FILE" >/dev/null 2>&1
    fi
  fi

  # Final exact resize (ensure pixel-perfect dimensions)
  sips --resampleHeightWidth "$TARGET_H" "$TARGET_W" "$TMP_FILE" --out "$TMP_FILE" >/dev/null 2>&1

  # Convert to JPEG
  sips --setProperty format jpeg --setProperty formatOptions 90 "$TMP_FILE" --out "$OUT_FILE" >/dev/null 2>&1
  rm -f "$TMP_FILE"

  # Verify
  ACTUAL_W=$(sips -g pixelWidth "$OUT_FILE" | tail -1 | awk '{print $2}')
  ACTUAL_H=$(sips -g pixelHeight "$OUT_FILE" | tail -1 | awk '{print $2}')

  if [ "$ACTUAL_W" = "$TARGET_W" ] && [ "$ACTUAL_H" = "$TARGET_H" ]; then
    echo -e "${GREEN}OK${NC} → $OUT_FILE"
    COUNT=$((COUNT + 1))
  else
    echo -e "${RED}FAIL${NC} (got ${ACTUAL_W}x${ACTUAL_H})"
  fi
done

echo ""
echo -e "${GREEN}Generated $COUNT screenshot(s) in ${OUTPUT_DIR}/${NC}"
echo ""
echo "Next steps:"
echo "  1. Review the generated screenshots"
echo "  2. Upload to ASC via 'In-App Purchases > Review Screenshot'"
echo "  3. Or use fastlane to verify: fastlane deep_iap_check"
