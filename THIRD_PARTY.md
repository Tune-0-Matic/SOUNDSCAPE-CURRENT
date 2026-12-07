# Third-party software

What SOUNDSCAPE uses that it didn't write, where it comes from, and its licence. The licence texts themselves are in each source; they aren't copied here.

| Component | Used for | How it's included | Licence | Source |
|---|---|---|---|---|
| dr_flac 0.13.4 (David Reid) | FLAC decoding in `libsoundscape_dsp` | vendored: `extension/src/dr_flac.h` | your choice of public domain (Unlicense) or MIT No Attribution, as stated at the end of the header | https://github.com/mackron/dr_libs |
| dr_wav 0.14.6 (David Reid) | WAV reading and writing in `libsoundscape_dsp` | vendored: `extension/src/dr_wav.h` | your choice of public domain (Unlicense) or MIT No Attribution, as stated at the end of the header | https://github.com/mackron/dr_libs |
| godot-cpp, commit `6cceaf6a5f8b0d78ac5d71c139fd7fabba43b918` | C++ bindings the extension is built against | cloned at build time, not committed (see `extension/STEP0.md`) | MIT | https://github.com/godotengine/godot-cpp |
| Godot Engine 4.7 | the engine the app runs on, and the export templates in a release | not in the repo; the release exe is built from it | MIT | https://godotengine.org |
| FFmpeg 7.0.2 (`ffmpeg.exe`, `ffprobe.exe`), gyan.dev "essentials" build | tag and length reading, APE/TAK conversion, MP4 audio | not in the repo; `export_release.py` adds them to the Windows release under `ffmpeg/`, with their `LICENSE` | GPL v3 (the build is configured with `--enable-gpl --enable-version3`; its bundled `LICENSE` is the GPL v3) | binaries: https://www.gyan.dev/ffmpeg/builds/ ; source: https://ffmpeg.org/releases/ffmpeg-7.0.2.tar.xz |
