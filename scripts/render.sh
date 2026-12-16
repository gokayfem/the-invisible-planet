#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")/.."
name=$1; start=$2; end=$3; out=$4; h=${5:-2160}
w=$((h*16/9));frame=$(awk "BEGIN{printf \"%d\",24*$start}")
n=$(awk "BEGIN{printf \"%d\",24*($end-$start)}")
build/screen "$h" $frame $n "src/$name.metal" 2>build/$out.log | ffmpeg -nostdin -loglevel error -f rawvideo -pix_fmt p010le -s "${w}x${h}" -framerate 24 -i - -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv -c:v hevc_videotoolbox -b:v 75600k -profile:v main10 -tag:v hvc1 -g 48 -y "build/$out.mp4"
tail -2 build/$out.log
