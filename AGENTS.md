# ONE HELLO — Agent Instructions

## Authority and scope

- `GAME_SPEC.md` is the supplied project handoff. Treat its locked gameplay rules and resident IDs as authoritative. The Checkpoint A0 correction appended to `GAME_SPEC.md` supplies the exact resident data, action rules, and deterministic snapshot-based triadic-closure ripple rule. Follow that appendix exactly.
- `INTERFACES.md` contains a proposed gameplay/experience boundary. Treat any item marked proposed or unresolved as not yet verified against implementation.
- Member A owns gameplay, project configuration, tests, and final integration. Member B owns the corridor, doors, HUD, dialogue, visual assets, lights, animation, audio, ending visuals, and credits listed in the handoff. Do not modify Member B-owned files without explicit coordination.
- Keep gameplay state authoritative in GameManager, resident state in ResidentData, and relationship rules in RelationshipGraph. Visual scripts call public interfaces; they do not implement energy, trust, compatibility, or friendship rules.

## Locked gameplay constraints

- Six residents use exactly: `arjun`, `kabir`, `meera`, `rohan`, `diya`, `sana`.
- Seven days; three energy per day; unused energy does not carry over.
- Listen reveals both interests. Help increases trust. Introductions require compatibility and sufficient trust.
- Friendships are undirected and symmetric. Invalid introductions do not consume energy; valid but incompatible attempts consume one energy and do not reduce trust.
- Each night has exactly one deterministic propagation round using a pre-round snapshot; edges added during that round cannot propagate again that night.
- Win only when the six-resident graph is connected and every resident has at least two friends. The protagonist is not a graph node.
- Do not add unvalidated conflict penalties or other gameplay mechanics.

## Work protocol

- Inspect before editing. Preserve existing work and report uncertainty.
- Keep changes within the requested milestone. A0-A4 are complete. A5.1 player movement/door-request foundation is authorized; stop before production corridor, resident door, HUD, artwork, or other Member B integration unless separately requested.
- Do not delete files, push, publish, or overwrite teammate work without authorization.
- Do not claim tests, engine availability, or implementation status without direct verification.
- Keep project documents factual and update progress only from observed state.


