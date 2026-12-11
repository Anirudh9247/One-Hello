# ONE HELLO — Gameplay / Experience Interface Contract

**Status:** Implemented and validated with Godot 4.8 tests. Member A owns this contract; changes that affect the HUD or animation should be coordinated with Member B.

## Integration boundary and binding

`GameManager` is a project autoload, available globally to GDScript as `GameManager`. UI scripts call its public methods and connect to its signals; they do not edit manager internals, resident data, or the graph. Use IDs `arjun`, `kabir`, `meera`, `rohan`, `diya`, and `sana`.

Example:

```gdscript
func _ready() -> void:
    GameManager.day_changed.connect(_on_day_changed)
    GameManager.energy_changed.connect(_on_energy_changed)
    GameManager.action_completed.connect(_on_action_completed)
    refresh(GameManager.get_view_state())

func on_help_pressed(resident_id: String) -> void:
    GameManager.help_resident(resident_id)
```

## Public methods

| Method | Signature | Contract |
|---|---|---|
| `start_game` | `start_game() -> void` | Reset state and begin day 1 with 3 energy. |
| `listen` | `listen(resident_id: String) -> Dictionary` | First listen reveals both interests and costs 1 energy. Repeated listen succeeds free. |
| `help_resident` | `help_resident(resident_id: String) -> Dictionary` | Adds exactly 1 trust and costs 1 energy until required trust is met; then succeeds free without increasing trust. |
| `introduce` | `introduce(first_id: String, second_id: String) -> Dictionary` | Invalid selections, self-pairs, duplicates, and insufficient trust cost 0. A trust-qualified valid incompatible pair costs 1 and creates no edge. A compatible, trust-qualified pair costs 1 and creates an undirected edge. |
| `sleep` | `sleep() -> Dictionary` | From DAY only, resolves exactly one night ripple and enters NIGHT. Returns new connections for animation; no energy is spent. |
| `complete_night` | `complete_night() -> bool` | Acknowledge night animation once. Returns false outside NIGHT or on duplicate calls. Advances/reset energy, or finishes after the seventh night / on victory. |
| `get_view_state` | `get_view_state() -> Dictionary` | Returns a detached display snapshot. Undiscovered interests are omitted entirely. |

Every attempted public action emits `action_completed(result)`, including rejected actions. `complete_night()` is the animation acknowledgement, not an action result.

## Action result schema

Every method returning a `Dictionary` returns a detached copy with these keys:

```gdscript
{
    "ok": bool,
    "action": String,
    "code": String,
    "resident_ids": Array[String],
    "energy_spent": int,
    "connections": Array[Dictionary]
}
```

`action` is `listen`, `help`, `introduce`, or `sleep`. Each connection is `{ "a": String, "b": String }`.

Stable codes:

- Listen: `interests_revealed`, `already_listened`, `invalid_resident`, `insufficient_energy`, `wrong_phase`.
- Help: `trust_increased`, `trust_already_sufficient`, `invalid_resident`, `insufficient_energy`, `wrong_phase`.
- Introduce: `friendship_created`, `incompatible`, `invalid_resident`, `self_introduction`, `duplicate_friendship`, `insufficient_trust`, `insufficient_energy`, `wrong_phase`.
- Sleep: `night_started`, `wrong_phase`.

## View-state schema

`get_view_state()` returns a detached snapshot:

```gdscript
{
    "day": int,
    "energy": int,
    "phase": String,
    "residents": Array[Dictionary],
    "friendships": Array[Dictionary],
    "statistics": Dictionary,
    "won": bool
}
```

`day` is 1..7 and stays 7 after game end; `energy` is 0..3; `phase` is `DAY`, `NIGHT`, or `FINISHED`. Each resident contains `id`, `name`, `room`, `required_trust`, `trust`, and `interests_discovered`; `interests` exists only after listening to that resident. Snapshot, nested resident dictionaries, arrays, statistics, and edge dictionaries are copies.

Statistics keys: `listen_actions`, `help_actions`, `introduction_attempts`, `friendships_created`, and `nights_completed`.

## Signals

| Owner | Signature | Emission |
|---|---|---|
| GameManager | `day_changed(day: int)` | On new game and each day advance. |
| GameManager | `energy_changed(energy: int)` | On new game, energy spend, and day reset. |
| GameManager | `action_completed(result: Dictionary)` | Once for each attempted gameplay action; detached result. |
| GameManager | `night_completed(connections: Array[Dictionary])` | When acknowledgement is accepted; detached connections resolved at `sleep()`. |
| GameManager | `game_finished(won: bool, statistics: Dictionary)` | Once at terminal victory/failure; detached statistics. |
| RelationshipGraph | `friendship_created(a: String, b: String)` | Once per new undirected friendship. Direct introductions preserve request order; ripple pairs use resident-list order. |

## Night ripple and animation lifecycle

1. UI calls `GameManager.sleep()` once during DAY.
2. RelationshipGraph deep-copies the pre-night adjacency graph and evaluates every unique unordered pair against that snapshot. A pair qualifies only when residents are distinct, not already friends, share an interest, both meet their trust thresholds, and share at least one mutual friend in the snapshot.
3. Gather every eligible pair before adding any edge. Then add each edge symmetrically once in resident-list order. New edges cannot propagate until a later night. Interests need not be revealed. Ripple edges cost no energy.
4. `sleep()` returns `connections` for visual animation. UI calls `GameManager.complete_night()` when playback ends.
5. A 30-second one-shot manager timer calls `complete_night()` if the visual layer does not acknowledge. The method is idempotent, so a late callback cannot advance twice.
6. Acknowledgement emits `night_completed`, then checks victory. If not won, night 7 finishes as a loss; otherwise the next day begins with 3 energy.

## Proposed player-to-door boundary — pending Member B coordination

This is the A5.1 placeholder contract. It is not production door integration and should be reviewed with Member B before their scenes are connected.

- **Player node:** `CharacterBody2D` root with `scripts/player.gd`, plus a child `Area2D` named `InteractionArea`. Its circle shape detects resident doors on physics collision layer 2. Horizontal movement uses `move_left` / `move_right`; `interact` is E.
- **Resident door node:** expected root type `Area2D`, in group `resident_door`, with its collision layer set to bit 2. Bind its exact resident ID through root metadata key `resident_id`, using only `arjun`, `kabir`, `meera`, `rohan`, `diya`, or `sana`. The Player ignores areas without the group and valid metadata ID.
- **Player signals:** `interaction_target_changed(resident_id: String)` emits the nearest resident ID, or `""` when there is no eligible target. `resident_interaction_requested(resident_id: String)` emits on E while that resident is in range and phase is DAY. If equally near, the Player selects the first ID in the locked resident order listed above; this does not depend on physics overlap callback order.
- **Action ownership:** the Player only requests the resident interaction. The UI/experience layer decides which action menu to show and calls the existing `GameManager` methods. The Player never changes trust, energy, interests, or friendships.
- **Dialogue/modal lock:** when the experience layer opens a conversation or modal action panel, it calls `Player.set_input_locked(true)`; when it closes, it calls `Player.set_input_locked(false)`. This blocks movement and E requests while keeping the gameplay phase unchanged. The Player does not open or close dialogue itself.
- **Phase behavior:** horizontal movement, target prompts, and E requests are disabled in NIGHT and FINISHED. DAY resumes after the manager's day-change signal. NIGHT/FINISHED locks remain authoritative even if the experience layer has not cleared its modal lock.
- **Facing and animation:** the Player root is a `CharacterBody2D`; its signed horizontal `velocity.x` indicates movement direction while moving and is zero while stationary or phase-locked. No animation signal or visual node path is part of this proposal. Member B should confirm whether reading velocity is sufficient or a direction signal is needed before production integration.
- **Door conversation lifecycle:** the door group/ID and target/request signals above are placeholders only. Member B should confirm their door node type, group or door-owned signal, ID binding, and how conversation open/close drives `set_input_locked`. No Member B door scene was available to inspect: the published repository currently exposes only `main` and `feature/gameplay`, with no `feature/experience` branch.

Member B should confirm the `resident_door` group, layer 2, metadata binding, and Player signal names before production integration. If their doors need an exported property or door-owned signal instead, agree on that before changing this proposal.

## A5.2 integration checklist — pending Member B coordination

This checklist is for review when Member B's components are available. It does not freeze any unconfirmed scene paths, signals, or door implementation details.

- [ ] Corridor: supply the fixed side-view walking area, player spawn point, floor/collision bounds, and connection point for the Player scene. Reuse Member B's corridor; do not add a second production corridor.
- [ ] Resident doors: confirm whether the root is `Area2D` or another node type, and confirm the overlap/group or door-owned interaction signal before wiring it to the Player.
- [ ] Detection and identity: agree on collision layer/mask, group name, and exact ID binding for the six locked resident IDs. The A5.1 placeholder expects door layer 2, group `resident_door`, and root `resident_id` metadata.
- [ ] Player events: agree on handling `interaction_target_changed` and `resident_interaction_requested`; the experience layer owns prompts, dialogue, and action selection.
- [ ] Modal behavior: open dialogue/action UI in response to the request and set `Player.set_input_locked(true)` until that UI closes, then set it false.
- [ ] HUD and dialogue: call existing `GameManager` methods and refresh from `get_view_state()`. Do not show undiscovered interests, compatibility predictions, or numerical friendship counts in the production HUD. Pass trust-qualified incompatible attempts to `introduce()` so the existing energy cost is applied.
- [ ] Night animation: animate the `connections` returned by `sleep()` and acknowledge playback once with `complete_night()`. Keep the existing timeout fallback and duplicate protection; do not advance the night directly from an animation script.
- [ ] Ending and restart: display the result from `game_finished(won, statistics)` and restart through `start_game()`. Confirm the visual flow without changing the victory rule or resident graph.

## Locked resident rules

Resident definitions, starting trust, hidden-interest state, and action rules are in the authoritative correction appendix in `GAME_SPEC.md`. Victory requires graph connectivity and degree at least 2 for every resident. The protagonist is not a graph node.
