set -e
mkdir -p build frames
clang++ -O3 -std=c++17 -fobjc-arc -framework Foundation -framework Metal -framework CoreGraphics src/engine.mm -o build/screen
