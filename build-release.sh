#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DIST_DIR="$ROOT_DIR/dist"
STAGE_DIR="$DIST_DIR/rornet-replay"

if [ ! -f "$ROOT_DIR/assets/libffmpeg.so" ] && [ ! -f "$ROOT_DIR/assets/video.mp4" ]; then
	printf 'Required local asset is missing.\n' >&2
	exit 1
fi

rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/src" "$STAGE_DIR/assets"
cp "$ROOT_DIR/README.md" "$ROOT_DIR/LICENSE" "$STAGE_DIR/"
cp "$ROOT_DIR/src/rornet-replay.lua" "$STAGE_DIR/src/"
if [ -f "$ROOT_DIR/assets/libffmpeg.so" ]; then
	cp "$ROOT_DIR/assets/libffmpeg.so" "$STAGE_DIR/assets/"
else
	cp "$ROOT_DIR/assets/video.mp4" "$STAGE_DIR/assets/libffmpeg.so"
fi
rm -f "$DIST_DIR/rornet-replay.zip"
(
	cd "$DIST_DIR"
	zip -qr rornet-replay.zip rornet-replay
)
rm -rf "$STAGE_DIR"
printf 'Created %s\n' "$DIST_DIR/rornet-replay.zip"
