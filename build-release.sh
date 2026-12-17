#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DIST_DIR="$ROOT_DIR/dist"
STAGE_DIR="$DIST_DIR/rornet-replay"

rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR"
cp "$ROOT_DIR/rornet-replay.lua" "$ROOT_DIR/README.md" "$ROOT_DIR/LICENSE" "$STAGE_DIR/"
rm -f "$DIST_DIR/rornet-replay.zip"
(
	cd "$DIST_DIR"
	zip -qr rornet-replay.zip rornet-replay
)
rm -rf "$STAGE_DIR"
printf 'Created %s\n' "$DIST_DIR/rornet-replay.zip"
