set -e
act=$1
shift
for f in "$@"; do bash scripts/test.sh "$act" "$f"; done
