#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:-exports}
mkdir -p "$dest"
for part in prologue a b0 b c d1 d2 d3 e v g f; do
 ffprobe -v error -select_streams v -show_entries stream=nb_frames -of csv=p=0 "build/$part.mp4"
done | awk '{s+=$1} END {if(s!=7200) {print "Incomplete image sequence"; exit 1}}' 
srt=The-Invisible-Planet.en.srt
python3 scripts/subtitles.py
cp "build/$srt" "$dest/$srt"
printf "file '%s.mp4'\n" prologue a b0 b c d1 d2 d3 e v g f > build/list.txt
film="$dest/The-Invisible-Planet-4K.mp4"
ffmpeg -v warning -nostdin -y -f concat -safe 0 -i build/list.txt -i build/mix.wav -i "build/$srt" \
 -map 0:v -map 1:a -map 2:s -c:v copy -tag:v hvc1 -bsf:v hevc_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1 -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 320k -ar 48000 -af volume=-0.6dB \
 -c:s mov_text -metadata:s:s:0 language=eng -metadata:s:s:0 handler_name="English" -disposition:s:0 0 \
 -metadata:s:a:0 language=eng -metadata title="The Invisible Planet • Second Cut" -movflags +faststart+write_colr "$film"
if [[ ${SHARE:-1} == 1 ]]; then
ffmpeg -v warning -nostdin -y -hwaccel videotoolbox -i "$film" -map 0:v -map 0:a -map 0:s \
 -filter:v 'scale=1920:1080:flags=lanczos,format=yuv420p' -c:v h264_videotoolbox -bsf:v h264_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1 -b:v 14750k \
 -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv -profile:v high -g 48 \
 -c:a copy -c:s copy -disposition:s:0 0 -movflags +faststart+write_colr "$dest/The-Invisible-Planet-1080p.mp4"
fi
python3 scripts/subtrack.py "$film"
if [[ ${SHARE:-1} == 1 ]]; then
 python3 scripts/subtrack.py "$dest/The-Invisible-Planet-1080p.mp4"
fi
