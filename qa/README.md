# SOUNDSCAPE v1.6 pre-release QA

A manual pre-release test run of SOUNDSCAPE V1.6 BETA: 30 test cases (TC-01 to TC-30), run on 12/7/2026 by Gavin M.

| Cases | Pass | Fail | Bugs logged |
|---|---|---|---|
| 30 | 27 | 3 | 6 (BUG-001 to BUG-006) |

## Failed cases

| Case | Title | Bug |
|---|---|---|
| TC-22 | A damaged settings file is recovered from its backup | BUG-002 |
| TC-24 | Tear a tab off into its own window and dock it back | BUG-003 |
| TC-28 | 20,000-track library scans, searches and scrolls smoothly | BUG-005, BUG-006 |

BUG-001 (TC-08) and BUG-004 (TC-25) were logged against cases that passed. All six bugs are listed as open in the bug reports.

BUG-007 was found later, outside the 30-case run, by `test_wav_native.gd`: the ffmpeg bundled with the release has no soxr, so the playbar waveform overview can't be built. It's in the same bug files.

## Files

| File | What |
|---|---|
| [SOUNDSCAPE_Test_Plan.pdf](SOUNDSCAPE_Test_Plan.pdf) | the test plan: scope, test data and the 30 cases |
| [SOUNDSCAPE_Test_Cases.csv](SOUNDSCAPE_Test_Cases.csv) | the 30 cases with steps, expected and actual results, status, bug ID, tester and date |
| [SOUNDSCAPE_Bugs.md](SOUNDSCAPE_Bugs.md) | the bug reports (BUG-001 to BUG-007) |
| [SOUNDSCAPE_Bugs.csv](SOUNDSCAPE_Bugs.csv) | the same bug reports as a spreadsheet |

The two CSVs hold the same data as the Google Sheets the run was recorded in: [test cases](https://docs.google.com/spreadsheets/d/1sac3GFTcM_-pl4LDeL1uymMQfvtEF8JMg11OTo_0Jok/edit?usp=sharing) and [bug reports](https://docs.google.com/spreadsheets/d/1ALgMLawrmvEn4uxlYY6fxWWhqlO-ZrrLZpoNHSCN9B8/edit).

## The plan and the run

The plan and the run are the same 30 cases: the plan PDF defines TC-01 to TC-30, and the results CSV records one result for each.

`.gdignore` keeps Godot from importing the CSVs as translations and keeps this folder out of the app build.
