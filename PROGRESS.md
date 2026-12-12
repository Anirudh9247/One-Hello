# ONE HELLO — Project Progress

**Updated:** 2026-12-12 (Asia/Calcutta)
**Scope completed:** A0-A4, A5.1, A5.2 integration, A7.1–A7.3, Stage D prep, and Web-safe glyph verification on `integration/one-hello`.

## Web-safe UI glyph verification — 2026-12-12

- Verified that Stage B's custom vector `ChaiEnergyMeter` (`scripts/ui/chai_energy_meter.gd`) paired with `"3 / 3 Energy"` already replaced the old Unicode energy circles (`●` / `○`) that rendered as missing-glyph squares in Web browsers.
- Replaced all remaining non-ASCII UI glyphs (`→`, `←`, `·`, `•`, `—`) across `scripts/ui_manager.gd`, `scripts/effects/dialogue_panel.gd`, and `scripts/ending.gd` with pure ASCII (`->`, `Left / Right`, `|`, `-`) so Godot's default Web fallback font renders every label, button, and selector option without missing-glyph boxes (`NON_ASCII_COUNT=0` across `scripts/`, `scenes/`, and `data/`).
- Added Web-safe ASCII and `ChaiEnergyMeter` regression checks to `tests/test_production_integration.gd`:
  - `test_gameplay.gd`: 196 assertions passed (exit 0).
  - `test_player.gd`: 16 assertions passed (exit 0).
  - `test_production_integration.gd`: 104 assertions passed (exit 0). Total: 316 passing assertions.

## A7.3 closure & Stage D preparation — 2026-12-12

- **Dynamic Introduce & action energy labels (`scripts/effects/dialogue_panel.gd`, `scripts/ui_manager.gd`):** Passed current `energy` into `DialoguePanel.present()`; `_introduce_button` now displays `"Introduce (0 Energy)"` when either resident lacks trust, `"Already Friends (0)"` for existing friendships, `"Need 1 Energy"` when energy is `0`, and `"Introduce (1 Energy)"` when eligible. `Listen`/`Help` also show `"Need 1 Energy"` at `0` energy while keeping `"Recall Chat (Free)"` and `"Spend Time (Free)"` free.
- **Onboarding & selector clarity (`scripts/ui_manager.gd`, `scripts/effects/dialogue_panel.gd`):** Onboarding explicitly notes `(mismatches still spend 1 Energy)` for incompatible introductions. Simplified selector rows (`Room · Name · Ready/Needs trust · Interests · Friends`) removing redundant duplicate trust text.
- **Dense friendship arc separation & warmer victory (`scripts/string_lights.gd`, `scripts/ending.gd`):** Stratified `StringLights` arcs across distinct height tiers and endpoint insets so dense multi-edge networks stay readable. Victory ending now uses a lighter warm twilight veil (`alpha = 0.42`) and `margin_top = 128` so all completed golden friendship arcs remain clearly visible above the Victory card.
- **Stage D portrait optimization & protagonist walk/scale fix (`scripts/characters/resident_visual.gd`, `scripts/characters/resident_portrait.gd`, `scripts/characters/protagonist_visual.gd`, `scripts/player.gd`):**
  - Disabled `_process()` on `ResidentVisual` in `portrait_mode` and when hidden (`NOTIFICATION_VISIBILITY_CHANGED`). Measured `0.5s` visible portrait redraws dropped from `11` (`process_active = true`) to `0` (`process_active = false`).
  - Fixed `player.gd` horizontal scale flip so `ProtagonistVisual` preserves its `0.72` scale magnitude (`±0.72`) instead of stretching to `±1.0`, and added `set_moving(bool)` driving both `SpriteFrames` (`walk`/`idle` with bottom-center ground anchor) and the procedural stride fallback.

### A7.3 closure & Stage D prep validation

- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_gameplay.gd`: 196 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_player.gd`: 16 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_production_integration.gd`: 100 assertions passed (exit 0), adding checks for dynamic Introduce energy labels, static portrait `_process` disabled, uniform left/right sprite scale, `SpriteFrames` idle/walk + bottom-center anchor, and warmer Victory presentation. Total: 312 passing assertions.
- Non-headless `1280×720` GL Compatibility captures verified onboarding, concise selector, dense night arcs, and Victory screen with visible lights.

## A7.3 (Stage C) visual preparation & lighting layer fix — 2026-12-12

- Fixed the night lighting layer defect: moved `NightVeil` into `Corridor` (`scenes/corridor.tscn`, `scripts/corridor.gd`, group `night_veil`) at `z_index = 3` behind `FriendshipLights` (`z_index = 5`), and bound it in `scripts/ui_manager.gd`. Night now cools/darkens the hallway, doors, and protagonist in Night Indigo (`#1B263B`, `0.68` alpha) while keeping golden friendship lights vivid and undimmed.
- Added qualitative door progress cues in `scripts/resident_door.gd` and `scripts/ui_manager.gd`: a small pinned note slip indicates discovered interests (without revealing them), a muted-amber threshold glint indicates partial trust (`Warming Up`), and a Sage welcome badge + doorknob halo + full golden threshold bar indicates sufficient trust. Door interaction geometry and prompt synchronization remain unchanged.
- Added lightweight asset-ready integration slots (keeping current procedural visuals active until inspected replacement assets are delivered): `@export var door_texture: Texture2D` on `ResidentDoor`, `@export var portrait_texture: Texture2D` + optional `res://assets/portraits/<id>.png` lookup on `ResidentPortrait`, and `@export var sprite_frames: SpriteFrames` with bottom-center ground anchor on `ProtagonistVisual`.

### A7.3 validation

- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_gameplay.gd`: 196 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_player.gd`: 16 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_production_integration.gd`: 88 assertions passed (exit 0), including Stage C lighting-layer ordering (`NightVeil.z_index < FriendshipLights.z_index`) and door progress state checks. Total: 300 passing assertions.
- Non-headless `1280×720` GL Compatibility captures verified daytime corridor, door progress cues, nighttime corridor with undimmed ripple lights, and multi-friendship day/night views (`CAPTURE_EXIT=0`).

## A7.2 (Stage B) UI/UX upgrade — 2026-12-12

- Added a shared hostel-journal design system (`scripts/ui/journal_theme.gd`) using the approved Parchment (`#FAF3E6`), Walnut (`#5B3E2B`), Honey Oak (`#8C6239`), Warm Amber (`#E59A3C`), Night Indigo (`#1B263B`), Sage (`#7BA05B`), and Espresso (`#2D221C`) palette across HUD, modals, journal, notifications, and endings.
- Added a lightweight opening title and onboarding overlay (`OpeningOverlay` with `"Six rooms. Six strangers. One quiet corridor."`, 7-day / 3-energy rules, victory conditions, and `Move In` button) over the live corridor with safe input locking (`A/D`, arrows, `E`, and `Sleep` blocked until dismissed).
- Upgraded the top/bottom HUD in `scripts/ui_manager.gd`: compact TopBar clearing the background bulletin board, custom 3-chai-cup `ChaiEnergyMeter` (`scripts/ui/chai_energy_meter.gd`) paired with numeric `X / 3 Energy`, persistent controls hint footer, and viewport-responsive centering.
- Fixed `DialoguePanel` (`scenes/effects/dialogue_panel.tscn`, `scripts/effects/dialogue_panel.gd`) portrait clipping and empty vertical padding; added `"Listen (1 Energy)"` / `"Recall Chat (Free)"`, `"Help (1 Energy)"` / `"Spend Time (Free)"`, `"Ready to Meet Others"` cue, partner selector persistence across refreshes with live qualitative trust/discovered-interest/friendship cues, and eliminated redundant double `present()` calls.
- Upgraded `ResidentNotebook` into a scrollable `HOSTEL JOURNAL` showing all six resident profiles with qualitative trust, discovered interests only, and existing friend names without numerical friendship counts.
- Added `SleepConfirmOverlay` warning when unused energy remains while allowing instant sleep at `0` energy, mutual exclusivity across modals, and `Esc` dismissal.
- Repositioned and wrapped `NotificationPopup` (`scenes/effects/notification_popup.tscn`, `scripts/effects/notification_popup.gd`) below the TopBar, suppressed redundant toasts while `DialoguePanel` is open, added concise overnight ripple friend summaries, and cancelled active toasts on modal open, finish, and restart.
- Upgraded `StringLights` (`scripts/string_lights.gd`) to render distinct quadratic Bezier arcs by door span with endpoint anchor bulbs on connected doors only, and moved door `ResidentName` onto upper door nameplates with `[E]  Talk` pill prompts (`scenes/resident_door.tscn`, `scripts/resident_door.gd`).

### A7.2 validation

- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_gameplay.gd`: 196 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_player.gd`: 16 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_production_integration.gd`: 80 assertions passed (exit 0), including opening overlay lock, modal exclusivity, `Esc` handling, partner selection persistence, energy-cost labels, hidden-interest protection, notebook friendship accuracy, sleep confirmation/cancellation, notification suppression/cancellation, and preserved Stage A night timings (`2.04s` no-ripple, `1.96s` with-ripple). Total: 292 passing assertions.
- Non-headless GL Compatibility runtime captures verified all 13+ Stage B states at `1280×720` and `960×540` with zero runtime errors.

## A7.1 (Stage A) night lifecycle & interaction prompt corrections — 2026-12-12

- Fixed P0 30-second night hang in `scripts/ui_manager.gd`: `_run_night_sequence` previously awaited `_night_veil_tween.finished` after `light_tween` (`1.5s`) or the `1.0s` timer had already outlasted the `0.65s` veil tween, causing every night to stall until `GameManager`'s 30-second emergency timeout. Replaced the post-completion await with signal/timer-driven completion (`_night_sequence_timer`, generation token `_night_generation`, and `is_running()` checks). `GameManager`'s 30-second fallback remains untouched.
- Synchronized door selection and `"E   TALK"` prompt authority in `scripts/resident_door.gd`, `scripts/player.gd`, `scenes/resident_door.tscn`, and `scripts/ui_manager.gd`: `ResidentDoor._prompt.visible` is now driven strictly by `Player`'s target (`set_selected` + `_interaction_enabled`) rather than independent `body_entered` detection. Adjusted `ResidentDoor/InteractionArea` width from `170` to `80` (`±98px` combined reach with `Player`'s `58px` sensor) so spawn `(640, 566)` and mid-door gaps start unselected with no prompt, while `Player` collision dimensions and all door IDs/groups/metadata remain unchanged.
- Guarded `UIManager._sync_modal_lock` and `_sync_door_selection` with `is_inside_tree()` to prevent teardown `get_tree()` null errors during scene exit.

### A7.1 validation

- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_gameplay.gd`: 196 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_player.gd`: 16 assertions passed (exit 0).
- `..\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/test_production_integration.gd`: 57 assertions passed (exit 0), covering all six resident prompt/highlight mappings, neutral spawn/gap deselection, modal/phase prompt suppression, night with/without ripple through the UI lifecycle (`2.05s` and `1.96s`), duplicate acknowledgement rejection, and stale callback rejection after restart and simulated timeout. Total: 269 passing assertions.
- Non-headless `1280×720` GL Compatibility runtime capture verified all 7 Stage A states with zero errors and measured `1.963s` (night without ripple) and `1.898s` (night with ripple).

## A5.2 integration checkpoint — 2026-12-12

- Verified starting refs: `main` at `bf941a9`, `feature/gameplay` at `d57dcaf`, and `origin/feature/experience` at `1c2577e`. Created local `integration/one-hello` from the Member A branch and merged Member B's feature branch there; original feature branches were not modified or pushed.
- Preserved the previously uncommitted `project.godot` and untracked root `node_2d.tscn` before restoring project configuration. Both are recoverable from `.godot/pre_a52_backup/` and the pre-integration stash. The root temporary scene was not incorporated.
- Fixed five invalid `Color("hex-without-#")` values in `scenes/corridor.tscn` by serializing equivalent RGBA colors. Fixed the inferred `active` local in `scripts/ui_manager.gd` with an explicit `bool` type.
- Assembled `scenes/hostel.tscn` from Member B's corridor, HUD and existing player scene. The player now uses Member B's protagonist visual, is clamped to the corridor walk span, and faces its movement direction. The test scene retains its simple placeholder body.
- Adapted door binding without changing the gameplay API: Member B door roots remain `Node2D` in `resident_doors`; their child `InteractionArea` nodes are layer 2/mask 1, group `resident_door`, with matching `resident_id` metadata. UIManager opens dialogue from Player's interaction signal. Door-owned E handling was removed from the route, avoiding duplicate E requests; `interact()` remains for FriendshipLights discovery.
- UIManager locks Player during conversation, notebook and ending panels. Sleep is disabled while a modal is visible. Production notebook/dialogue trust is qualitative, interests stay hidden until discovered, and the ending no longer reports a numerical friendship total. GameManager data, public methods/signals, balance, resident IDs and puzzle rules are unchanged.
- Updated the interface checklist to distinguish verified bindings from outstanding Member B review. Export presets now omit `preview/*` in addition to tests and build outputs.

### A5.2 validation

- Ran the Godot 4.8 headless editor import after integration changes: exit 0. The only environment warning is `Failed to read the root certificate store`.
- Ran `..\Godot_v4.8-stable_win64_console.exe --headless --path . --log-file .godot/a52-gameplay.log --script res://tests/test_gameplay.gd`: 196 gameplay assertions passed (197 PASS lines including the suite completion line).
- Ran `..\Godot_v4.8-stable_win64_console.exe --headless --path . --log-file .godot/a52-player.log --script res://tests/test_player.gd`: 16 player assertions passed (17 PASS lines including the suite completion line).
- Added and ran `..\Godot_v4.8-stable_win64_console.exe --headless --path . --log-file .godot/a52-integration-final.log --script res://tests/test_production_integration.gd`: 20 production scene/door binding/player E conversation/Listen/modal/hidden-interest/relationship-light assertions passed (21 PASS lines including suite completion).
- Ran the integrated main scene with `--headless --path . --quit-after 3`: exit 0, no scene/script/resource errors. The full game's visible window was not manually inspected in this environment; the computer-use screenshot service returned the Codex desktop surface for Godot window handles.
- Windows Desktop and single-thread Web release exports both exited 0 with the installed Godot 4.8 templates. Outputs: `builds/OneHello.exe` and `builds/web/index.html` plus JS/WASM/PCK assets. Running the Windows executable with `--headless --quit-after 3` exited 0 but printed a separate inability to create `user://logs` in this sandbox. Web was not served in a browser, so browser controls/focus/resizing remain unverified.

### Verified puzzle solution sequence

1. Day 1: Listen to Arjun, Kabir, Meera.
2. Day 2: Listen to Rohan, Diya, Sana.
3. Day 3: Help Arjun twice and Kabir once.
4. Day 4: Help Meera twice and Rohan once.
5. Day 5: Help Diya once and Sana twice.
6. Day 6: Introduce Arjun–Kabir, Kabir–Meera, Meera–Diya; the night ripple adds Arjun–Meera.
7. Day 7: Introduce Diya–Sana, Sana–Rohan, Rohan–Arjun; acknowledge the seventh night to win.

### Remaining A5.2/A6 work

- Finish final post-edit reruns, inspect the complete Git diff, and create the authorized local integration commit. No push or merge to `main` is planned.
- Member B review of their scene adaptations and an actual desktop visual playthrough remain outstanding. Web must be served and tested in a browser. Exports are pipeline smoke artifacts, not a release-ready submission.
- Exact production launch from the repository root: `..\Godot_v4.8-stable_win64.exe --path .` (configured main scene: `res://scenes/hostel.tscn`).

## Earlier checkpoints (historical; superseded by the A5.2 checkpoint above)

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
