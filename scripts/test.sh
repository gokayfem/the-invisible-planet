set -eo pipefail
mkdir -p frames
h=${3:-540}
w=$((h*16/9))
f=$(python3 -c "print(round($2*24))")
build/screen "$h" "$f" 1 "src/$1.metal" | ffmpeg -loglevel error -f rawvideo -pix_fmt p010le -s ${w}x${h} -i - -vf "scale=in_color_matrix=bt709" -frames:v 1 -y -q:v 2 "frames/$1-$2.jpg"
