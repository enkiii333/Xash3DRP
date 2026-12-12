#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="$SCRIPT_DIR/dmrp"
SERVER_TS_DIR="$SCRIPT_DIR/../server/hlds/ts"
OUTPUT_DIR="$SCRIPT_DIR/public/game"
OUTPUT="$OUTPUT_DIR/dmrp.zip"
CLIENT_ASSET_DIRS=(events gfx models resource sound sprites)
CLIENT_WADS=(decals.wad downtown_goldsrc.wad specialists.wad)

if [[ ! -d "$GAME_DIR" ]] || [[ -z "$(find "$GAME_DIR" -type f -print -quit)" ]]; then
  printf 'No game files found in %s\n' "$GAME_DIR" >&2
  exit 1
fi

if [[ ! -d "$SERVER_TS_DIR" ]]; then
  printf 'The TS server assets directory was not found: %s\n' "$SERVER_TS_DIR" >&2
  exit 1
fi

if ! command -v zip >/dev/null 2>&1; then
  printf 'The zip utility is required to build %s\n' "$OUTPUT" >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"
TEMP_OUTPUT="$OUTPUT.tmp.$$"
STAGING_DIR="$(mktemp -d "${TMPDIR:-/tmp}/xash3drp-dmrp.XXXXXX")"
trap 'rm -f "$TEMP_OUTPUT"; rm -rf "$STAGING_DIR"' EXIT

# Bundle the client-facing TS files the server precaches. This keeps them
# local to the DMRP search path, avoiding one-at-a-time server downloads.
# Server DLLs, plugins, configs, and unrelated maps are deliberately omitted.
for asset_dir in "${CLIENT_ASSET_DIRS[@]}"; do
  if [[ ! -d "$SERVER_TS_DIR/$asset_dir" ]]; then
    printf 'Missing TS client asset directory: %s\n' "$SERVER_TS_DIR/$asset_dir" >&2
    exit 1
  fi
  mkdir -p "$STAGING_DIR/$asset_dir"
  cp -a "$SERVER_TS_DIR/$asset_dir/." "$STAGING_DIR/$asset_dir/"
done

for asset in "${CLIENT_WADS[@]}"; do
  if [[ ! -f "$SERVER_TS_DIR/$asset" ]]; then
    printf 'Missing TS client asset: %s\n' "$SERVER_TS_DIR/$asset" >&2
    exit 1
  fi
  cp -a "$SERVER_TS_DIR/$asset" "$STAGING_DIR/$asset"
done

# DMRP's own files take precedence where paths overlap with TS assets.
cp -a "$GAME_DIR/." "$STAGING_DIR/"

(
  cd "$STAGING_DIR"
  zip -q -r -9 "$TEMP_OUTPUT" .
)
mv -f "$TEMP_OUTPUT" "$OUTPUT"
printf 'Created %s\n' "$OUTPUT"
