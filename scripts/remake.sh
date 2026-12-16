#!/bin/bash
# Offline build with the included recordings and derived measurements.
set -euo pipefail
cd "$(dirname "$0")/.."
export PYTHONPATH="$PWD/lib${PYTHONPATH:+:$PYTHONPATH}"
mkdir -p build frames
bash scripts/compile.sh
export SAMPLES=2
SAMPLES=4 bash scripts/render.sh poster 0 2 prologue
bash scripts/render.sh sensor 2 15 a
bash scripts/render.sh ocean 15 33 b0
bash scripts/render.sh ocean 33 83 b
bash scripts/render.sh birds 83 105 c
bash scripts/render.sh macro 105 117.5 d1
bash scripts/render.sh forest 117.5 140 d2
bash scripts/render.sh rain 140 175 d3
bash scripts/render.sh planet 175 185 e
SAMPLES=1 bash scripts/render.sh volcano 185 204 v
bash scripts/render.sh planet 204 280 g
bash scripts/render.sh sensor 280 300 f
python3 scripts/score.py
python3 scripts/environment.py
python3 scripts/mix.py
bash scripts/deliver.sh
bash scripts/cover.sh
