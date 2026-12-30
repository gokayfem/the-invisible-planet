# The Invisible Planet

[**Watch the film**](https://gokayfem.github.io/the-invisible-planet/) · [Field notes and sources](Field-Notes.md) · [Measurements](tables/) · [Shaders](src/)

[![The Invisible Planet, a golden pressure front crossing Earth at sunrise](docs/assets/cover.jpg)](https://gokayfem.github.io/the-invisible-planet/)

A pressure sensor in Louisiana picks up a signal. Five minutes later, we know why it came back.

Every one of the 7,200 frames was drawn in code. The film follows a rising layer of ocean echoes, a night of bird migration, the ground moving under the weight of the Amazon and a pressure wave from Tonga. [Field notes](Field-Notes.md) explain which parts are measurements and how the reconstructions work.

## Render the second cut

This repository contains the Metal renderer, nine scene shaders, the title artwork in code, derived numerical inputs, score and mix scripts, English screenplay, subtitles and 20 narration takes. Rendering the film requires no source images or footage.

This edition was rendered on an M4 with macOS, Xcode Command Line Tools, FFmpeg with VideoToolbox, Python 3.9 and the pinned dependencies. Allow about 9 GB for intermediate media and exports. All commands run from the repository root.

```sh
python3 -m pip install --target lib -r requirements.txt
bash scripts/remake.sh
python3 scripts/verify.py exports
```

The build reuses the supplied numerical fields and voice recordings. It needs no API key and makes no network requests after dependency installation. It writes an HEVC Main 10 UHD master, an H.264 1080p copy, an English SRT file, a 4K PNG cover and a JPEG thumbnail under `exports/`. Both films carry a selectable English subtitle track. Hardware encoders and floating-point arithmetic may differ between machines.

For a quick look at one shot, try these commands.

```sh
mkdir -p build frames
bash scripts/compile.sh
bash scripts/test.sh planet 260 1080
```

This writes `frames/planet-260.jpg`. The preview helper accepts scene name, time in seconds on the full film clock and an optional height. The sequences in `scripts/remake.sh` give their valid time ranges. Shader edits are compiled at runtime. After changing a C++ header, run the compile script again.

## Shot map

| Film time | Scene | What to change |
| --- | --- | --- |
| 00:00 to 00:02 | poster | Orbital cover, pressure front and custom Roman lettering |
| 00:02 to 00:15 | sensor | Macro lens, pressure port and signal on the board |
| 00:15 to 01:23 | ocean | Fish surfaces, fins, jellyfish, particles and sonar |
| 01:23 to 01:45 | birds | Sea lighting, wing motion and migration radar |
| 01:45 to 01:57.5 | macro | Leaf optics, drop growth, detachment and refraction |
| 01:57.5 to 02:20 | forest | Cameras, water, reflected rays and mist |
| 02:20 to 02:55 | rain | Manaus map, seven-day medians and monthly markers |
| 02:55 to 03:05 | planet | Earth sunrise |
| 03:05 to 03:24 | volcano | 3D density field, lighting, flash timing and overhead orbit |
| 03:24 to 04:40 | planet | Relief, weather, station plot, wave and routes |
| 04:40 to 05:00 | sensor | Return and credits |

Each name maps to a file in `src/` with the `.metal` extension. For a full sequence preview with two temporal samples per frame, use `SAMPLES=2 bash scripts/render.sh forest 117.5 140 preview 1080` after compiling. Times must fall on frame boundaries. The output is `build/preview.mp4`. The master generally uses two samples across a 0.48-frame exposure. The prologue uses four samples and the eruption uses one jittered ray per pixel with up to 168 integration steps.

## Opening artwork

Run `bash scripts/cover.sh` after compiling to produce the artwork alone. Set `CLEAN=1` for a version without lettering, and pass a different destination directory to preserve earlier files. The artwork uses the Earth material functions in `planet.metal`, a separate camera, a pressure-front motif, procedural glints and original letter outlines defined in `cover.hpp`. The camera, light and ring continue moving for the next 47 frames. First-frame content is identical in the two resolutions apart from sampling and encoding.

## Inside the film

- `src/engine.mm` submits a ring of Metal command buffers, composites generated lettering and sends P010 frames to FFmpeg. `src/base.metal` and `src/finish.metal` wrap the selected scene. Rendering is frame-indexed at 24 fps. The final transfer is SDR BT.709.
- `sensor` uses distance fields. `ocean` combines swimming silhouettes, close-up surface shading and acoustic profiles. `birds` switches from parametric wings to an altitude grid. `grove.hpp` builds a deterministic stand of 1,396,000 triangles on the CPU. `grove.metalinc` supplies ray intersections, shadow tests and surface lighting to both `macro` and `forest`. `rain` turns the river distance field into a height record. `volcano` integrates a turbulent ash volume. `planet` projects coastlines onto a rotating sphere. `projection.hpp` handles the camera and the station positions.
- `cache/measure.bin` uses native little-endian float32 values. Slots 4 onward hold station longitude, latitude and two arrival times in hours. Slot 0 holds the count. Slot 1024 starts the daily height record, 1400 the monthly medians, 2048 the 145 × 20 radar field and 5004 the 21 day/night pairs. The 3072 × 3072 river distance grid starts at 16384. `land.raw` holds rasterized land coverage and `noise.raw` a seeded random field. `elevation.bin` is a 7200 by 3600 half-float grid of ETOPO1 elevations in meters. `cloud.raw` holds four generated density channels on a 128-cubed lattice.
- `scripts/score.py` synthesizes the instruments, spaces and effects from equations at 24 kHz. `scripts/environment.py` generates sound effects at 48 kHz. `scripts/mix.py` resamples the score and mixes narration at 48 kHz. `scripts/cues.py` is the shared time base. `scripts/subtitles.py` checks the caption text against the screenplay.
- A new reading is optional. `scripts/voice.py` sends only missing takes to the configured fal endpoint, using `FAL_KEY` from the process environment. Rerecording may incur charges and change timing. Keep the supplied files for the original cut.
- To inspect primary data, run `bash scripts/raw.sh` in a separate copy. The script checks downloaded bytes against `SHA256SUMS`. Live time series can change. After review, `PYTHONPATH=lib python3 scripts/data.py` followed by `PYTHONPATH=lib python3 scripts/rivers.py` regenerates the measurements, random field and land mask. This replaces fields in that copy. Run `PYTHONPATH=lib python3 scripts/volume.py` for the volume lattice and `PYTHONPATH=lib python3 scripts/terrain.py` to retrieve and filter the NOAA elevation data. The latter downloads about 395 MB and expands it locally.

The five CSV files under `tables/` are readable exports of the exact scientific arrays in the snapshot. Run `PYTHONPATH=lib python3 scripts/tables.py` to regenerate them.

## Web player

[GitHub Pages](https://gokayfem.github.io/the-invisible-planet/) plays a 1080p H.264 encode of the 4K render with stereo AAC sound, selectable English captions and four chapter buttons. The shaders run offline on the production machine. The browser only needs a video player.

The [Pages workflow](.github/workflows/pages.yml) downloads the [web edition](https://github.com/gokayfem/the-invisible-planet/releases/tag/v1.0.0), verifies its SHA-256 digest and publishes the contents of `docs/`. The movie stays out of Git history. To preview it locally from the repository root, run the following commands and open [localhost](http://127.0.0.1:8000/).

```sh
curl -fL https://github.com/gokayfem/the-invisible-planet/releases/download/v1.0.0/film-1080.mp4 -o docs/assets/film.mp4
python3 -m http.server --bind 127.0.0.1 --directory docs 8000
```

## Citation

If you use this repository in your work, please cite it using the BibTeX below or the [citation metadata](CITATION.cff). Please also cite any third-party work you use.

Repository maintained by [Gökay Aydoğan](https://www.researchgate.net/profile/Goekay-Aydogan-2) at [fal.ai](https://fal.ai) ([ORCID](https://orcid.org/0000-0002-2343-9433) · [gokay@fal.ai](mailto:gokay@fal.ai)).

<details>
<summary>📚 <i>BibTeX</i></summary>

```bibtex
@misc{aydogan2026theinvisibleplanet,
  author       = {Gökay Aydoğan},
  title        = {{The Invisible Planet}},
  year         = {2026},
  howpublished = {\url{https://github.com/gokayfem/the-invisible-planet}},
  note         = {GitHub repository, fal.ai},
  url          = {https://github.com/gokayfem/the-invisible-planet}
}
```

</details>
