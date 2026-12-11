# ONE HELLO — Project Progress

**Updated:** 2026-12-11 (Asia/Calcutta)  
**Scope completed:** A0-A4 plus the A5.1 independent player foundation, starting from shared baseline `bf941a9`.

## Verified foundation

- Project root: `C:\Users\aniru\OneDrive\Documents\classes\one-hello`.
- Godot console executable: `..\Godot_v4.8-stable_win64_console.exe`; `--version` reported `4.8.stable.official.6b1d9928d`.
- `project.godot` uses GL Compatibility, 1280×720 viewport/window, `canvas_items` stretch, `res://scenes/hostel.tscn` main scene, and the `GameManager` autoload. The current uncommitted `project.godot` edit removed the previous explicit `window/stretch/aspect="keep"`; confirm the intended aspect behavior before release.
- The original minimal `hostel.tscn` was moved into `scenes/` with its scene UID and node ID preserved.
- `.gitignore` excludes `.godot/`, `builds/`, and `exports/`.
- Git baseline `bf941a9` is synchronized locally: `main` and `feature/gameplay` both track their matching `origin` branches. A5.1 work is local and not pushed. The parent home repository was not modified.

## Implemented

- **A1 ResidentData:** exact six-resident dataset, trust 0, interests hidden, deep-copy reads, reset, interest discovery, compatibility, and trust capped at required thresholds.
- **A2 RelationshipGraph:** compatibility and trust gating, symmetric edge creation, duplicate/self/invalid checks, deterministic BFS connectivity and minimum-degree victory check, plus exactly one snapshot-based deterministic triadic-closure round per night. All candidates are collected before edge insertion; undiscovered interests work internally; new edges cannot cascade in the same night.
- **A3 GameManager:** seven-day progression, three energy per day without carryover, Listen/Help/Introduce rules, DAY/NIGHT/FINISHED phases, detached action results and view snapshots, required signals and statistics, restart, victory/failure handling, and a guarded `complete_night()` animation acknowledgement. A 30-second one-shot timeout prevents a stalled visual layer from permanently softlocking NIGHT.
- `INTERFACES.md` documents the exact API, result/view schemas, autoload binding, signal payloads, ripple rule, and animation lifecycle.
- **A5.1 player:** `scenes/player.tscn` and `scripts/player.gd` provide horizontal movement, a resident-door overlap detector, phase locks, and ID-based interaction-request signals. Keyboard mappings are A/D, Left/Right, and E.
- **A5.1 isolated fixture:** `tests/player_test.tscn` contains six temporary colored door placeholders and a small instruction/status label. Production corridor, door, HUD, and character visuals remain untouched.
- **A5.1 timeout safety:** GameManager binds each timer callback to a private generation token. Stale callbacks after timeout, restart, or a later night are ignored; the public interface is unchanged.

## Validation

- Ran `..\Godot_v4.8-stable_win64_console.exe --headless --path . --log-file .godot/a51-gameplay-final.log --script res://tests/test_gameplay.gd` — 116 assertions passed. This includes all 111 A4 checks and five stale-timeout regressions.
- Ran `..\Godot_v4.8-stable_win64_console.exe --headless --path . --log-file .godot/a51-player-final.log --script res://tests/test_player.gd` — 11 player assertions passed for key mapping, movement, nearest-door selection, E request, and NIGHT/FINISHED locks.
- Loaded `res://tests/player_test.tscn` headlessly without script errors.
- Ran the project headlessly with `--quit-after 2`; the configured main scene and autoload loaded and the process exited successfully.
- Godot prints a non-fatal `Failed to read the root certificate store` warning in this environment. No network functionality is used by the game.

## Remaining work / next milestone

- **A4 complete:** `tests/debug_ui.tscn` and `tests/debug_ui.gd` provide an isolated UI for all six residents, hidden/revealed interests, trust, Listen/Help/Introduce, current edges/degrees/connectivity, ripple results, ending conditions, restart, sleep, and night acknowledgement. No Member B assets or scenes are used.
- **A4 full solution verified:** Days 1–2 Listen to all residents; days 3–5 raise all trust thresholds; day 6 introduce Arjun–Kabir, Kabir–Meera, Meera–Diya, then the night ripple adds Arjun–Meera; day 7 introduce Diya–Sana, Sana–Rohan, Rohan–Arjun; acknowledge night 7 to win. Exactly 3 energy is spent each day, including Listen costs.
- Existing 56 checks plus A4 full playthrough, timeout, and UI regressions now pass: 111 passing assertions.
- Night timeout test triggers the actual Timer signal at a shortened test duration and confirms a late acknowledgement cannot advance twice.
- Stale callbacks from an earlier run or night are also invoked directly in tests while a restarted/subsequent NIGHT is active; they are ignored, while the current generation still advances.
- A4 exposed that resident view snapshots omitted `id`, even though `INTERFACES.md` already specifies it. `GameManager.get_view_state()` now supplies that documented field; the public contract itself did not change.
- A5.2: coordinate the documented player-to-door contract with Member B, then integrate their actual door/corridor/HUD scenes after approval.
- A6: Windows/Web exports and final disclosure/release checks.

The current hostel scene is still a minimal root scene; run the isolated A5.1 fixture with `..\Godot_v4.8-stable_win64_console.exe --path . res://tests/player_test.tscn`. Godot prints a non-fatal root certificate store warning in this environment.

## A5.1 follow-up validation — 2026-12-11

- Added deterministic nearest-door tie-breaking using the locked resident order and `Player.set_input_locked(bool)` for the experience layer to lock movement and interaction while a conversation/modal panel is open. The frozen `GameManager` interface and gameplay rules are unchanged.
- Extended player regression checks for overlapping equal-distance door targets, zero gameplay cost from walking/requesting an interaction, and the modal input lock.
- Extended the resource-constrained playthrough and A4 debugger tests to check that all six discovered-interest entries remain in detached GameManager snapshots and remain visible in debugger labels through later nights/day refreshes. The reported Day 5/Day 7 disappearance did not reproduce in the engine or debugger refresh path.
- GitHub read-only inspection found only `main` and `feature/gameplay`, both at shared A4 baseline `bf941a9`; the requested `feature/experience` branch is not currently published. No production door components were available to inspect or coordinate. The player/door contract remains explicitly proposed and pending Member B confirmation.
- Latest gameplay suite: 196 passing assertions, including the existing 111 A4/gameplay assertions, stale night-callback checks, complete successful puzzle, seventh-night failure, and interest-persistence regressions. Latest player suite: 16 passing assertions for controls, motion, target selection, no-target behavior, energy isolation, modal lock, NIGHT/FINISHED locks. Main scene also loaded headlessly with `--quit-after 2`.
- Godot emitted the same non-fatal Windows root certificate store warning; the game uses no network features.
- Local branch before this follow-up commit: `feature/gameplay`, at `912cb51`, one commit ahead of `origin/feature/gameplay`; this work remains local and is not pushed. An untracked root `hostel.tscn` was present before edits and has been left untouched and unstaged.

## A6 export readiness check — 2026-12-11

- Added Windows Desktop x86_64 and Web export presets. Both exclude development-only `tests/*`, ignored build/export outputs, and the untracked root `hostel.tscn`; the existing `scenes/hostel.tscn` remains the configured main scene. Presets write to ignored `builds/` paths. Web export is single-threaded, uses adaptive canvas sizing, and requests canvas focus for keyboard input. No GDExtension, custom HTML shell, signing identity, or credentials are configured.
- Project renderer is GL Compatibility; the project uses Godot 4.8, a 1280×720 viewport, and `canvas_items` stretch. Browser input remains keyboard-based A/D, arrow keys, and E; browser execution/focus behavior has not been tested in a browser.
- Scene/script references inspected: project icon, main scene, player scene/script, GameManager scripts, and test resources resolve to repository files. No external asset directory is present. The production main scene is still only a bare `Node2D`; the player, corridor, doors, HUD, and dialogue are not assembled into a complete game.
- No matching Godot 4.8 export-template folder was installed at inspection. Both CLI export attempts loaded their presets but failed because the matching templates were absent: Windows expected `windows_debug_x86_64.exe` and `windows_release_x86_64.exe`; Web expected `web_nothreads_debug.zip` and `web_nothreads_release.zip` under `%APPDATA%\Godot\export_templates\4.8.stable\`. No export artifact was produced, and no exported test-scene smoke run was possible.
- Manual prerequisite: in Godot Editor, open **Editor → Manage Export Templates…**, select the 4.8 stable Windows x86_64 and Web templates, then click **Install Selected Templates**. If download is unavailable, get the official 4.8 stable export-template TPZ and use **Install from File** in that manager. Then run the release exports below. Treat them only as export-pipeline checks until production integration is complete; the current main scene is not the full game.
- From the repository root, create the ignored output directories if absent, then run `..\Godot_v4.8-stable_win64_console.exe --headless --path . --export-release "Windows Desktop" builds\OneHello.exe` and `..\Godot_v4.8-stable_win64_console.exe --headless --path . --export-release Web builds\web\index.html`. The Web build must then be served over HTTPS (localhost is suitable for development); test canvas focus, keyboard input, and resizing in a browser.
- Web threads are disabled in the preset, avoiding SharedArrayBuffer/COOP/COEP deployment requirements. Host the Web export on HTTPS (or localhost during development); verify browser startup, canvas focus, keyboard controls, and resize behavior after export.
- The A5.2 checklist is in `INTERFACES.md` and remains pending Member B confirmation. GitHub has no published `feature/experience` branch, so no Member B production components were available. Do not begin production integration until those components and their actual binding contract are available.
