# SOUNDSCAPE

A two-deck music player and mixer built in Godot 4.7, with its playback path in C++. Windows 64-bit. Version V1.6 BETA (`config/version` in `project.godot`).

## The problem

Godot can't play FLAC or DSD, caps WAV at 16-bit and resamples with a 4-point cubic. That's fine for game audio and not for a music player. SOUNDSCAPE replaces the playback path with a GDExtension, `libsoundscape_dsp`: native FLAC, WAV and DSD decoders, a windowed-sinc resampler and the real-time DSP, called from the mixer's own audio callback. The UI, library, decks, FX rack, MIDI mapping and visualizers are GDScript.

Without the extension the project still opens and runs, but FLAC and DSD don't play and WAV falls back to Godot's decoder.

## Quickstart

Download the Windows build from [itch.io](https://zfactorpsx.itch.io/soundscape), unzip it and run the exe. ffmpeg and ffprobe are bundled.

From source:

```bash
git clone https://github.com/Tune-0-Matic/SOUNDSCAPE-CURRENT
cd SOUNDSCAPE-CURRENT
godot --path .                 # Godot 4.7; the built Windows DLLs are already in bin/
```

`ffmpeg` and `ffprobe` must be on `PATH` when running from source (tags, lengths, APE/TAK and MP4 audio). A release looks in `<exe dir>/ffmpeg/` first; see `AudioEngine.tool_path()`.

## Building the extension

The compiled libraries are tracked in `bin/` (`libsoundscape_dsp.*.dll` and, from CI, `*.so`), so you only need this to change the C++. The full record, including how the binding signatures were verified, is [extension/STEP0.md](extension/STEP0.md).

```bash
# godot-cpp has no 4.7 branch; this is the master commit the libraries were built from
git clone https://github.com/godotengine/godot-cpp C:/dev/godot-cpp
git -C C:/dev/godot-cpp checkout 6cceaf6a5f8b0d78ac5d71c139fd7fabba43b918

cd extension
pip install scons
scons godot_cpp_dir=C:/dev/godot-cpp platform=windows use_mingw=yes target=template_debug
scons godot_cpp_dir=C:/dev/godot-cpp platform=windows use_mingw=yes target=template_release
```

The Windows build uses w64devkit (MinGW) or MSVC. Linux libraries are built by [.github/workflows/build-linux.yml](.github/workflows/build-linux.yml) with the same pinned godot-cpp: download the `linux-dsp-libraries` artifact and put both `.so` files in `bin/`.

## Tests

Each test is a standalone script in the project root:

```bash
godot --headless --path . --script res://test_<name>.gd
```

| Exit code | Last line | Meaning |
|---|---|---|
| 0 | `RESULT PASS` | every check passed |
| 1 | `RESULT FAIL` | at least one check failed; the lines above say which |
| 2 | `RESULT SKIPPED` | `libsoundscape_dsp` isn't built for this platform, so the native test can't run; `test_wav_native.gd` also exits 2 when steps 1-7 pass but the ffmpeg it finds has no soxr for step 8 (BUG-007) |

## Releasing

```bash
python export_release.py "<output folder>"
```

Exports the "Windows Desktop" preset and adds `ffmpeg.exe`, `ffprobe.exe` and their `LICENSE` from `build/ffmpeg/windows/` (not tracked; see the script's docstring for the source). It refuses to finish if the DSP DLL is missing from the zip.

## QA

[qa/](qa/) holds the v1.6 pre-release test plan (PDF), the 30 test cases with their results, and the bug reports logged from them. `qa/.gdignore` keeps Godot from importing the CSVs.

## Layout

| Path | What |
|---|---|
| `player.gd`, `player.tscn` | the app: UI, decks, library view, tools, settings |
| `audio_engine.gd` | decoding, the queue, metadata (ffprobe), worker tasks |
| `library_model.gd` | folder scan, search, sort |
| `fx_rack.gd`, `equalizer.gd`, `deck_controller.gd`, `midi_map.gd` | rack, EQ, deck state, MIDI |
| `extension/` | `libsoundscape_dsp` source (C++, GDExtension) |
| `bin/` | built extension libraries |
| `test_*.gd` | tests |
| `docs/` | design notes |

Third-party code and binaries: [THIRD_PARTY.md](THIRD_PARTY.md).
