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

- [ ] Implement player movement, input mappings, and resident interaction.
- [ ] Integrate Member B corridor, HUD, and animation only against `INTERFACES.md`.
- [ ] Preserve Member B-owned files and inspect integration diffs.

## A6 — Release

- [ ] Run full gameplay/playability checks.
- [ ] Verify Windows and Web exports.
- [ ] Finalize AI disclosure and freeze the submission build.
