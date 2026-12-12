# ONE HELLO — Task Plan

Member A roadmap, updated after A0 corrections and A1-A3 implementation. Member B retains ownership of the visual experience files listed in `GAME_SPEC.md`.

## A0 — Audit and foundation

- [x] Inspect actual project, config, scene, filesystem, and Git state.
- [x] Verify Godot 4.8 executable and command-line version.
- [x] Correct the project root configuration: Compatibility renderer, 1280×720, canvas-items/keep stretch, main scene, folders.
- [x] Preserve and relocate the minimal hostel scene into `scenes/` with UID intact.
- [x] Add persistent context docs and finalized gameplay/experience API contract.
- [x] Create isolated project-local `feature/gameplay` repository and point origin to the supplied private One-Hello repository.

## A1 — Resident data

- [x] Implement exact six-resident definitions from the Checkpoint A0 correction.
- [x] Verify trust=0, hidden interests, deep-copy reads, reset, compatibility, and capped trust.

## A2 — Relationship engine

- [x] Implement trust/compatibility gating, symmetric edges, duplicate prevention, and deterministic resident ordering.
- [x] Implement snapshot-based one-round triadic closure; collect candidates before adding edges.
- [x] Implement BFS connectivity and connected minimum-degree-two victory validation.
- [x] Verify no-mutual, incompatible, insufficient-trust, multiple-mutual, hidden-interest, and no-same-night-cascade cases.

## A3 — GameManager

- [x] Implement seven-day progression, three daily energy, no carryover, and all action cost rules.
- [x] Implement DAY/NIGHT/FINISHED phases, restart, statistics, public methods/signals, detached view state.
- [x] Implement duplicate-safe night acknowledgement with timeout fallback, victory, and seventh-night failure.
- [x] Execute Godot headless tests and verify configured main scene loads.

## A4 — Testing and independent prototype

- [x] Build isolated `tests/debug_ui.tscn` and `tests/debug_ui.gd` for six residents, state, actions, graph/degree diagnostics, ripple output, ending rule, restart, and night acknowledgement.
- [x] Verify complete puzzle solvability with Listen costs through a successful seven-day playthrough.
- [x] Verify the unsuccessful seventh-night path, duplicate acknowledgements, actual timeout fallback, and UI action/state refresh.
- [x] Rerun all 56 baseline checks and add A4 regression checks (111 total assertions pass).

## A5 — Player and integration

### A5.1 — Independent player foundation

- [x] Implement `scenes/player.tscn` and `scripts/player.gd` with horizontal movement and E interaction requests.
- [x] Add A/D, arrow-key, and E input actions to `project.godot`.
- [x] Lock movement and interaction during NIGHT and FINISHED.
- [x] Add dialogue/modal input lock and deterministic resident-order selection for equal-distance targets.
- [x] Add an isolated placeholder corridor and automated movement/interaction tests under `tests/`.
- [x] Guard night timeout callbacks across timeout, restart, and subsequent nights without changing the GameManager interface.
- [x] Document the pending player-to-door boundary for Member B coordination.

### A5.2 production integration

- [x] Integrate Member B corridor, resident doors, HUD, dialogue, friendship lights, and ending components on `integration/one-hello` without changing the original feature branches.
- [x] Resolve door collision/group/metadata and Player-owned E routing; bind HUD modal locks.
- [x] Add production-scene binding and interaction regression coverage.
- [ ] Member B review of the integration and final visual polish.

## A7 — Post-integration polish & validation

- [x] **A7.1 (Stage A):** Fix P0 night animation lifecycle hang and synchronize `Player` / `ResidentDoor` prompts and spawn state.
- [x] **A7.2 (Stage B):** Hostel-journal UI theme, opening onboarding overlay, chai-cup energy HUD, dialogue/selector fixes, scrollable journal with friend names, sleep confirmation, notification lifecycle, curved `StringLights`, and door nameplates.
- [x] **A7.3 (Stage C prep & closure):** Night lighting layer behind `FriendshipLights`, door progress cues, asset integration hooks, dynamic Introduce cost labels, onboarding mismatch note, concise selector, stratified dense arcs, and warmer Victory screen preserving lights.
- [~] **A7.4 (Stage D):** Completed static/hidden portrait redraw elimination and `Player` scale/walk-state hook (`SpriteFrames` + procedural stride); optional lightweight audio and final Member B art integration remain pending Member B delivery.
- [ ] **A8 / A9:** Full playthroughs, regenerated Windows/Web exports, browser verification, credits, and release freeze.

## A6 — Release

- [x] Prepare Windows x86_64 and single-thread Web export presets (export itself remains unverified).
- [x] Run full gameplay/playability checks after production integration.
- [x] Confirm Windows and Web export templates are installed and attempt smoke exports.
- [ ] Verify exported Windows runtime and serve/test Web build in a browser.
- [ ] Finalize AI disclosure and freeze the submission build.
