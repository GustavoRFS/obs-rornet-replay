#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DIST_DIR="$ROOT_DIR/dist"
STAGE_DIR="$DIST_DIR/rornet-replay"

if [ ! -f "$ROOT_DIR/src/video.mp4" ]; then
	printf 'Required local asset is missing.\n' >&2
	exit 1
fi

rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/src"
cp "$ROOT_DIR/README.md" "$ROOT_DIR/LICENSE" "$STAGE_DIR/"
cp "$ROOT_DIR/src/rornet-replay.lua" "$ROOT_DIR/src/video.mp4" "$STAGE_DIR/src/"
rm -f "$DIST_DIR/rornet-replay.zip"
(
	cd "$DIST_DIR"
	zip -qr rornet-replay.zip rornet-replay
)
rm -rf "$STAGE_DIR"
printf 'Created %s\n' "$DIST_DIR/rornet-replay.zip"
