# SOUNDSCAPE v1.6 performance

All numbers come from **one older machine**, listed below. No other hardware was tested.

## Machine

| | |
|---|---|
| CPU | Intel Core i7-860, 2.80 GHz, 4 cores / 8 threads |
| GPU | NVIDIA GeForce GTX 1050 Ti |
| RAM | 16 GB DDR3 (reported at 1333 MHz) |
| Disk | Seagate ST500VT000-1DK142, 500 GB, the system drive (C:). Windows reports it only as "fixed hard disk media"; **spinning drive: to be confirmed by Gavin** |
| OS | Microsoft Windows 10 IoT Enterprise LTSC, 10.0.19044 |
| Godot | 4.7.2.stable.official.ed1daf0bf (`Godot_v4.7.2-stable_win64_console.exe`) |
| Code | commit `8e7df6c`, except where a section names another |

All measurements were taken on 7 Dec 2026, one run at a time.

Every test was run as:

```bash
godot --headless --path . --script res://<test>.gd
```

Values are **min / median / max** over the runs in each session. A single value means every run printed the same number.

### Sessions

| Session | Runs | Other processes |
|---|---|---|
| A | 5 of each test | a SOUNDSCAPE instance launched from the Godot editor was open throughout |
| B | 5 of `test_callback_budget` and 5 of `test_beat_sync` | none: the process list showed no other Godot, SOUNDSCAPE, ffmpeg or ffprobe process |

An earlier single run of the callback test gave **0.69 ms / 13%**. It was first withdrawn because it overlapped with another test, but it falls **within the spread later observed** (session B reached 0.7076 ms / 13.27% with nothing else running), so it was not an error.

## Native decode + resample, main thread (`test_callback_budget.gd`)

Times only the extension's own decode and resample path, on the main thread, rendered in 512-frame blocks at a 96 kHz mix (one block = 5.33 ms). Godot's own effects and the mix itself are not included.

| Measured | Session A | Session B |
|---|---|---|
| Deck A, DSD128 to 96 kHz, ms per block | 0.4052 / 0.4107 / 0.4247 | 0.4367 / 0.5141 / 0.6593 |
| Deck B, FLAC 24-bit/44.1 kHz noise to 96 kHz, ms per block | 0.0351 / 0.0369 / 0.0391 | 0.0403 / 0.0483 / 0.0562 |
| Both decks, ms per block | 0.4441 / 0.4458 / 0.4624 | 0.4781 / 0.5544 / 0.7076 |
| Both decks, share of the 5.33 ms block | 8.33% / 8.36% / 8.67% | 8.96% / 10.39% / 13.27% |

**Across all 10 runs: 0.4441 to 0.7076 ms per block, 8.33% to 13.27% of the block.** Pass line: under 25%. 10/10 PASS.

## Beat sync (`test_beat_sync.gd`)

Two 120 BPM click tracks, deck B started 150 ms out of phase.

| Measured | Session A | Session B |
|---|---|---|
| Time until both decks locked, s | 3.8 / 3.8 / 4.8 | 3.8 / 4.3 / 4.4 |
| Grid gap before sync, ms | 150.0 | 150.0 |
| Grid gap after sync, ms (signed) | -7.0 / -3.6 / +2.7 | -7.3 / -0.8 / +8.0 |
| Grid gap after sync, ms (absolute) | 0.7 / 3.6 / 7.0 | 0.2 / 6.8 / 8.0 |
| Median nudge applied to deck B, ms | -157.0 / -153.6 / -147.2 | -157.3 / -150.8 / -142.0 |

**Across all 10 runs: grid gap after sync 0.2 to 8.0 ms (absolute).** Pass line: under 15 ms plus one frame (about 32 ms in these runs). 10/10 PASS.

## FLAC decode and resampler (`test_flac_native.gd`), session A

| Measured | Result (same in all 5 runs) |
|---|---|
| Samples compared with ffmpeg's decode | 576,000, 0 mismatches |
| 1 kHz tone, 44.1 to 96 kHz: level / THD+N | -0.00000 dB / -139.1 dB |
| 18 kHz tone, 44.1 to 96 kHz: level / THD+N | +0.00001 dB / -124.3 dB |
| 96 kHz at a 96 kHz mix vs decode_frames | bit-identical, 576,000 samples |

5/5 PASS.

## WAV decode and resampler (`test_wav_native.gd`), session A

| Source to 96 kHz | 441 Hz THD+N | 660 Hz THD+N | Pass bound |
|---|---|---|---|
| 24-bit, 96 kHz | -140.2 dB | -135.6 dB | -110 dB |
| 32-bit float, 44.1 kHz | -135.8 dB | -136.7 dB | -110 dB |
| 16-bit, 48 kHz | -92.1 dB | -87.7 dB | -85 dB |
| 24-bit, 192 kHz | -141.6 dB | -138.0 dB | -110 dB |

The same in all 5 runs. Each WAV matched ffmpeg's decode with 0 mismatches.

Steps 1 to 7 passed in all 5 runs. Step 8 (the playbar waveform overview) failed in all 5, because the ffmpeg used has no soxr resampler ([BUG-007](SOUNDSCAPE_Bugs.md)). With the fix in commit `7221752` (the overview now uses ffmpeg's default resampler), step 8 passes with the same ffmpeg: 2048 buckets, left -0.50..0.50, right -0.30..0.30. The fix has not yet been confirmed in a release build.

### Not measured

These figures appear in the app's TRACK INFO text and in this test's output, but they are **constants in `player.gd`**, not measurements. The test only checks that the text is shown.

| Figure | Where it comes from |
|---|---|
| "THD+N -124 DB (TESTED)" for the C++ sinc resampler | `AUTOPSY_SINC_THDN_DB := -124`. **Not measured** by this test. `test_flac_native.gd` does measure -124.3 dB for an 18 kHz tone, above |
| "THD+N -26 DB @ 10 KHZ (TESTED)" for Godot's 4-point cubic | `AUTOPSY_CUBIC_THDN_DB := -26`. **Not measured**: no test measures Godot's resampler |

## Tempo detection (`test_director.gd`), session A

Synthesised click tracks, headless (Dummy audio driver).

| Track | Locked tempo, BPM | Phase median, ms | Phase sd, ms | Confidence |
|---|---|---|---|---|
| 90 BPM | 90.00 | -0.3 / 1.1 / 3.3 | 4.4 / 4.8 / 5.3 | 0.99 |
| 120 BPM | 119.75 / 120.00 / 120.00 | 0.2 / 0.7 / 1.6 | 4.2 / 12.6 / 42.2 | 0.98 / 0.99 / 0.99 |
| 128 BPM | 127.75 / 127.75 / 128.50 | -4.3 / 2.7 / 20.5 | 8.6 / 9.0 / 48.1 | 0.98 / 1.00 / 1.00 |
| 174 BPM | 174.00 | -2.7 / 2.4 / 6.9 | 2.4 / 4.0 / 5.7 | 0.97 / 0.97 / 0.98 |

5/5 PASS.

## 20,000-track library: first scan

Each run below is a separate measurement with its own conditions. **None of them is "the" scan time.** The library (20,000 MP3 copies) is on C:, the drive listed above.

| Run | Time | Conditions | C: disk during the scan | CPU, all cores |
|---|---|---|---|---|
| TC-28, manual test run (12/7/2026) | 6.9 min | as recorded in [SOUNDSCAPE_Test_Cases.csv](SOUNDSCAPE_Test_Cases.csv); cache state and other load not recorded | not logged | not logged |
| Re-run 1, 7 Dec | 9.1 s | new user-data folder; the same files had been scanned earlier that day; session A conditions | not logged for the scan window | not logged for the scan window |
| Re-run 2, 7 Dec | 9.1 s | new user-data folder; files scanned earlier that day; nothing else running | idle 0.0 / 0.0 / 0.1%, 1.2 / 3.2 / 8.4 MB/s, queue 2.2 / 3.0 / 3.2 | 35.6 / 42.7 / 49.2% |
| Re-run 3, 7 Dec | 8.6 s | as re-run 2, 15 s later | idle 89.3 / 97.1 / 97.7%, 0.0 / 0.1 / 0.2 MB/s, queue 0.0 | 37.6 / 43.8 / 87.5% |
| Re-run 4, 7 Dec | 8.8 s | as re-run 2, 15 s later | idle 83.7 / 93.3 / 97.6%, 0.0 / 0.1 / 0.5 MB/s, queue 0.0 | 37.6 / 43.2 / 86.7% |

- **How the times were taken:** from the folder being added until the scan finished, plus a 0.5 s settle (`add_scan` in the test harness).
- **How the disk and CPU were sampled:** once a second, inside each scan's window, with `typeperf`.
- **Disk activity was per drive, not per process.** In re-run 2, C: was busy for the whole scan; in re-runs 3 and 4 it was almost idle. These measurements don't show whether that activity came from SOUNDSCAPE.
- **File cache: warm, not cold.** Every re-run read files that had been scanned earlier the same day, and the cache was never cleared. No cold-cache run has been made.
- The difference between 6.9 min and about 9 s was not investigated.

### How to get a cold-cache run

A restart clears Windows' file cache, so the scan has to be the first thing that reads the library after one.

1. Restart Windows and log in. Don't open File Explorer on the library folder, the Godot editor or SOUNDSCAPE.
2. Open Git Bash and start the disk and CPU log:
   ```bash
   typeperf "\Processor(_Total)\% Processor Time" "\PhysicalDisk(1 C:)\% Idle Time" "\PhysicalDisk(1 C:)\Disk Bytes/sec" "\PhysicalDisk(1 C:)\Avg. Disk Queue Length" -si 1 -o cold_scan_perf.csv -f CSV -y &
   ```
3. Run the scan with a new user-data folder:
   ```bash
   S="C:/Users/Gavin/AppData/Local/Temp/claude/s/418630689920/scratchpad/sstest"
   cd "C:/Users/Gavin/AppData/Local/Temp/claude/s/418630689920/scratchpad/headcopy"
   APPDATA="$S/appdata_cold" "C:/Users/Gavin/Documents/Apps/Godot/Godot_v4.7.2-stable_win64_console.exe" --path . -s res://harness/run.gd -- "$S/TestData" SCANONLY | grep '^SCAN'
   ```
   It prints one line: `SCAN ok true paths 20000 start <unix time> end <unix time> secs <seconds>`.
4. Stop the log with `taskkill //IM typeperf.exe //F`.
5. Keep `cold_scan_perf.csv` and the SCAN line, and add the run as a new row above.

The harness, `BigLib` and the scratch copy of the project are in a temporary folder. Copy them somewhere permanent before the restart, in case Windows clears temporary files, and change the two paths in step 3 to match.

## Search and double-click with 20,000 tracks

From TC-28 in [SOUNDSCAPE_Test_Cases.csv](SOUNDSCAPE_Test_Cases.csv): typing one letter in search froze the UI for 2.9 s ([BUG-005](SOUNDSCAPE_Bugs.md)). Double-clicking a track gave no playback within 45 s, then the app stopped responding and was still frozen 4 min later ([BUG-006](SOUNDSCAPE_Bugs.md)).

## Finding: playback during a rescan, 20,000 tracks

| Run | Code | Track started | Rescan time | Playback moved | Longest silence |
|---|---|---|---|---|---|
| Re-run 1 of the first-scan table (TC-28 harness) | `8e7df6c` | not checked by the harness | 4.2 s | 0.0 s | 4,149 ms |
| Check 1, with a start check | `8e7df6c` | **no** | 4.4 s | 0.0 s | 4,299 ms |
| Check 2, with a start check | `7221752` (includes the BUG-006 fix, `35a4fec`) | yes | 4.4 s | 4.4 s | 0 ms |
| Check 3, with a start check | `7221752` | yes | 4.5 s | 4.5 s | 0 ms |

- **How it was measured:** each run scans the 20,000 tracks, starts a 120 s test tone, then rescans the library. Silence is the longest run of zero samples captured on the master bus, read every second from a 4 s buffer. Output was muted at the bus.
- **The 4,149 ms of silence was not a rescan dropout.** On `8e7df6c` the tone never started, because of [BUG-006](SOUNDSCAPE_Bugs.md): after the scan, the picked track's decode queued behind the library-wide background jobs. With the BUG-006 fix, playback continued through the whole rescan with no silence. No separate rescan bug was found.
