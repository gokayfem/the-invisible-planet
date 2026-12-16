#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:-exports}
mkdir -p "$dest"
SAMPLES=4 build/screen 2160 0 1 src/poster.metal 2>build/cover.log | ffmpeg -nostdin -loglevel error -y -f rawvideo -pix_fmt p010le -s 3840x2160 -framerate 24 -i - -frames:v 1 -vf "scale=in_color_matrix=bt709:out_range=full,format=rgb24" "$dest/The-Invisible-Planet-Cover-4K.png"
SAMPLES=4 build/screen 1080 0 1 src/poster.metal 2>>build/cover.log | ffmpeg -nostdin -loglevel error -y -f rawvideo -pix_fmt p010le -s 1920x1080 -framerate 24 -i - -frames:v 1 -vf "scale=in_color_matrix=bt709:out_range=full,format=yuvj444p" -q:v 2 "$dest/The-Invisible-Planet-Thumbnail.jpg"
