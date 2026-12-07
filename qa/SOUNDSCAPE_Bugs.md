# SOUNDSCAPE v1.6 pre-release: bug reports

Source: `SOUNDSCAPE v1.6 Pre-Release QA Check - Test Cases.csv` and github.com/Tune-0-Matic/SOUNDSCAPE-CURRENT. Expected and actual results are copied from the linked test case. Severities are proposed; the sheet has none.

## BUG-001: "Ü" in a file name displays as "ü"

**Test Case:** TC-08

**Environment:** App: SOUNDSCAPE V1.6 BETA (config/version in project.godot). OS, hardware and exact build tested: unknown - Gavin to fill in.

**Steps to Reproduce:**

Preconditions: TestData\Names: 東京.flac (with a Japanese Album tag), Café Ü.mp3, 🎵 song.ogg, 'Hello, World.wav' and a .wav with a 200-character name.
1. Add TestData\Names and scan.
2. Find each file in TRK A and play it.
3. Right-click 東京.flac > TRACK INFO.
Trigger (from the Actual Result): the file name "Café Ü.mp3" from the preconditions.

**Expected Result:** Every file is listed and plays. Japanese and accented names display exactly (no ? or garbled letters). TRACK INFO shows the Japanese album name correctly. (If only the emoji shows as a box, note it: that is the font.)

**Actual Result:** All 5 names list and play, Japanese tags show. Small glitch: "Ü" displays as "ü".

**Severity:** Trivial (proposed)

**Evidence:** none attached

**Root Cause:** unknown

**Fix:** open (no commit in the repo after the 12/7/2026 test date; latest is b0450df, 2026-12-06)

**Retest:** not documented


## BUG-002: Junk on line 1 of the settings file skips recovery: library folders, RENAME TAGs and the backup are lost

**Test Case:** TC-22

**Environment:** App: SOUNDSCAPE V1.6 BETA (config/version in project.godot). OS, hardware and exact build tested: unknown - Gavin to fill in.

**Steps to Reproduce:**

Preconditions: At least one playlist and one RENAME TAG saved, and the app closed and reopened once since (so a backup exists).
1. Close the app.
2. Open %APPDATA%\Godot\app_userdata\SOUNDSCAPE. Open library.cfg in Notepad, type: this is not valid [ on the first line, and save.
3. Start the app.
4. Look in the same folder again.

**Expected Result:** Step 3: no crash. The playlists and RENAME TAGs are still there (loaded from library.cfg.bak). Step 4: the damaged file was kept as library.cfg.corrupt-<number>.

**Actual Result:** DATA LOSS: junk typed on line 1 of the settings file slips past the app's recovery. It starts on defaults, loses the library folders and RENAME TAGs, then saves over both the settings file and its backup. A cut-off file is recovered correctly.

**Severity:** Critical (proposed): data loss

**Evidence:** none attached

**Root Cause:** unknown. Repo note: recovery only runs when the settings file fails to load (player.gd, load_cfg_safe: renames it .corrupt-<time> and loads the .bak); the repo does not show why this file did not trigger it.

**Fix:** open (no commit in the repo after the 12/7/2026 test date; latest is b0450df, 2026-12-06)

**Retest:** not documented


## BUG-003: SEPARATE OUT on a tab that isn't the one being viewed opens a blank window

**Test Case:** TC-24

**Environment:** App: SOUNDSCAPE V1.6 BETA (config/version in project.godot). OS, hardware and exact build tested: unknown - Gavin to fill in.

**Steps to Reproduce:**

Preconditions: A track playing. A second monitor if available.
1. Right-click the FX A tab > SEPARATE OUT.
2. Move the new window (to the second monitor if there is one) and drag its edges to make it as small as possible.
3. Add an effect in it.
4. Press DOCK in its header.
5. Drag the FX A tab out of the sidebar to tear it off again, then close that window with its X.
Trigger (from the Actual Result): right-click a tab that isn't the one being viewed, then SEPARATE OUT.

**Expected Result:** Step 1: FX A opens in its own window with the same controls. Step 2: it cannot be made smaller than its content and stays fully on screen. Step 3 works. Steps 4-5: the tab returns to the sidebar each time, with the effect still in it.

**Actual Result:** SEPARATE OUT on a tab that isn't the one being viewed opens a blank window, which stays blank until docked. Right-clicking a tab doesn't select it, so most users will hit this. Works fine on the tab being viewed.

**Severity:** Major (proposed)

**Evidence:** none attached

**Root Cause:** unknown. Repo note: in player.gd (_hook_tab_menu) a right-click records the tab for the menu but does not select it, matching "Right-clicking a tab doesn't select it" in the Actual Result.

**Fix:** open (no commit in the repo after the 12/7/2026 test date; latest is b0450df, 2026-12-06)

**Retest:** not documented


## BUG-004: Second F11 restores a normal window, not maximized

**Test Case:** TC-25

**Environment:** App: SOUNDSCAPE V1.6 BETA (config/version in project.godot). OS, hardware and exact build tested: unknown - Gavin to fill in.

**Steps to Reproduce:**

Preconditions: A track playing.
1. Minimize the window from the title bar and wait 1 minute.
2. Restore it. Drag its edges to about half the screen, then maximize it.
3. Press F11, then F11 again.

**Expected Result:** The audio never stops or stutters. After restoring and resizing, no controls overlap or are cut off. F11 makes the window fullscreen, and F11 again brings it back.

**Actual Result:** Audio carries on for 60 s while minimized; F11 works. Small issue: the second F11 restores to a normal window, not maximized.

**Severity:** Trivial (proposed); may be intended, see root cause

**Evidence:** none attached

**Root Cause:** player.gd, _leave_window_fullscreen: "Leaving goes straight to WINDOWED". The code comment says this is deliberate: the old MAXIMIZED-first step "is what kept F11 stuck".

**Fix:** open (no commit in the repo after the 12/7/2026 test date; latest is b0450df, 2026-12-06)

**Retest:** not documented


## BUG-005: With 20,000 tracks, typing one letter in search freezes the UI for 2.9 s

**Test Case:** TC-28

**Environment:** App: SOUNDSCAPE V1.6 BETA (config/version in project.godot). OS, hardware and exact build tested: unknown - Gavin to fill in.

**Steps to Reproduce:**

Preconditions: C:\BigLib with 20,000 tracks (see section 5).
1. In DIRS, add C:\BigLib and scan. Note the scan time.
2. In TRK A, scroll quickly from top to bottom with the scrollbar.
3. Type a search, one letter at a time.
4. Play a track, then press SCAN SONGS again and keep listening until it finishes.
Trigger (from the Actual Result): step 3, typing the first letter of a search.

**Expected Result:** Step 1: the scan finishes (record the time). Step 2: no visible stutter. Step 3: the list updates as you type, with no pause longer than about a second. Step 4: no dropouts while the scan runs.

**Actual Result:** With 20,000 tracks: first scan takes 6.9 min, scrolling is smooth, but typing one letter in search freezes the UI for 2.9 s. Double-clicking a track froze the app: no playback within 45 s, then it stopped responding and was still frozen 4 min later. Note: the sheet lists "BUG-005, BUG-006" on TC-28 without saying which is which; they are assigned here in the order the Actual Result describes them. Gavin to confirm.

**Severity:** Major (proposed)

**Evidence:** none attached

**Root Cause:** unknown

**Fix:** open (no commit in the repo after the 12/7/2026 test date; latest is b0450df, 2026-12-06)

**Retest:** not documented


## BUG-006: With 20,000 tracks, double-clicking a track freezes the app

**Test Case:** TC-28

**Environment:** App: SOUNDSCAPE V1.6 BETA (config/version in project.godot). OS, hardware and exact build tested: unknown - Gavin to fill in.

**Steps to Reproduce:**

Preconditions: C:\BigLib with 20,000 tracks (see section 5).
1. In DIRS, add C:\BigLib and scan. Note the scan time.
2. In TRK A, scroll quickly from top to bottom with the scrollbar.
3. Type a search, one letter at a time.
4. Play a track, then press SCAN SONGS again and keep listening until it finishes.
Trigger (from the Actual Result): double-clicking a track in the 20,000-track list.

**Expected Result:** Step 1: the scan finishes (record the time). Step 2: no visible stutter. Step 3: the list updates as you type, with no pause longer than about a second. Step 4: no dropouts while the scan runs.

**Actual Result:** With 20,000 tracks: first scan takes 6.9 min, scrolling is smooth, but typing one letter in search freezes the UI for 2.9 s. Double-clicking a track froze the app: no playback within 45 s, then it stopped responding and was still frozen 4 min later. Note: the sheet lists "BUG-005, BUG-006" on TC-28 without saying which is which; they are assigned here in the order the Actual Result describes them. Gavin to confirm.

**Severity:** Critical (proposed): freeze

**Evidence:** none attached

**Root Cause:** unknown

**Fix:** open (no commit in the repo after the 12/7/2026 test date; latest is b0450df, 2026-12-06)

**Retest:** not documented

