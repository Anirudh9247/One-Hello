**Keep the work divided between Member A and Member B. Do not take responsibility for both.** The architecture we selected for ONE HELLO is specifically suited to parallel development.

Your concern about integration breaking is valid. However, the solution is to establish a strict interface contract between the gameplay engine and the visual components, not to develop the entire game individually.

With a 48-hour Game Jam, making yourself the sole developer would create an unnecessary bottleneck.

# **1. Final team responsibility division**

## **Member A — You**

Gameplay Engineer & Integration Lead

- Project configuration
- Resident data
- Friendship graph
- GameManager
- Energy management
- Player movement
- Action validation
- Night ripple algorithm
- Victory conditions
- Automated testing
- Final integration
- Windows and Web exports

## **Member B — Teammate**

World & Experience Developer

- Hostel environment
- Resident doors
- Character sprites
- Character portraits
- HUD
- Dialogue panels
- Action menu
- String lights
- Night animations
- Audio effects
- Ending visuals
- Asset attribution

This follows our existing ownership contract. Your teammate does not need the completed gameplay engine to begin developing the visual components.&#x20;

Pasted text(20261211-115647).txt



# **2. How both components will work together**

ONE HELLO — Integration architecture

MEMBER A

**Gameplay engine**

GameManager

ResidentData

RelationshipGraph

MEMBER B

**Experience layer**

HUD & Action Menu

Corridor & Doors

Lights & Animations

**Integration contract — INTERFACES.md**

Function calls · Signals · Resident IDs · State snapshots

**hostel.tscn**

Final integrated playable game — owned by Member A

The fundamental rule is **Member A controls what happens; Member B controls how it looks and feels.**

For example, when a player clicks Help:

**Player clicks Help**

Member B — HUD

`GameManager.help_resident("arjun")`

Member A — Public interface

Validate energy and trust → update state

Member A — Gameplay logic

Emit state changes and action feedback

Signals

Display updated energy, trust and dialogue

Member B — Visual response

Your teammate should never independently implement trust calculations, energy deduction or friendship creation.

# **3. Shared interface contract — freeze this first**

Before both Codex agents begin implementation, agree on the following proposed public interfaces.

### **GameManager functions**

| Function            | Purpose                          |
| ------------------- | -------------------------------- |
| `start_game()`      | Initialize or restart the game   |
| `listen(id)`        | Discover resident interests      |
| `help_resident(id)` | Increase trust                   |
| `introduce(a, b)`   | Attempt friendship creation      |
| `sleep()`           | Begin night phase                |
| `complete_night()`  | Finish night and advance         |
| `get_view_state()`  | Return player-visible game state |

### **Signals**

| Signal                           | Purpose                   |
| -------------------------------- | ------------------------- |
| `day_changed(day)`               | Update day counter        |
| `energy_changed(energy)`         | Update remaining energy   |
| `action_completed(result)`       | Show action feedback      |
| `night_completed(connections)`   | Animate night friendships |
| `game_finished(won, statistics)` | Display ending            |
| `friendship_created(a, b)`       | Display new friendship    |

The `friendship_created` signal belongs to RelationshipGraph under our original specification. The others belong to GameManager.

The exact result dictionary, state snapshot schema and night animation sequencing must be documented before integration. These are not yet verified implementation contracts.

### **Locked resident identifiers**

| Room | Resident | ID      |
| ---- | -------- | ------- |
| 101  | Arjun    | `arjun` |
| 102  | Kabir    | `kabir` |
| 103  | Meera    | `meera` |
| 104  | Rohan    | `rohan` |
| 105  | Diya     | `diya`  |
| 106  | Sana     | `sana`  |

Both agents must use these exact identifiers.

# **4. Member A — Your complete development roadmap**

## **Member A development tracker**

## **0%**

0 / 38 tasks completed

**A0 — Project foundation**

0/6

Audit existing Godot workspace

Verify Godot version and Compatibility renderer

Configure 1280 × 720 resolution

Establish Git repository and gameplay branch

Create persistent Codex context files

Freeze shared interface contract

**A1 — Resident data**

0/4

Implement resident_data.gd

Configure all six residents

Initialize trust and hidden interests

Implement reset and runtime state isolation

**A2 — Relationship engine**

0/5

Implement relationship_graph.gd

Validate compatibility and trust

Implement symmetric friendship edges

Implement snapshot-based night ripple

Implement BFS connectivity and victory validation

**A3 — GameManager**

0/6

Implement seven-day progression

Implement three energy points per day

Implement Listen, Help and Introduce

Implement DAY, NIGHT and FINISHED phases

Implement restart and game statistics

Implement public signals and get_view_state()

**A4 — Testing and balancing**

0/6

Create automated gameplay tests

Verify energy and trust rules

Verify single-round ripple propagation

Verify victory and failure scenarios

Test full puzzle with Listen costs

Create temporary debug UI

**A5 — Player and scene integration**

0/5

Implement player movement

Configure input mappings

Implement resident interaction

Integrate teammate corridor scene

Integrate teammate HUD and animations

**A6 — Final release**

0/6

Run complete gameplay tests

Resolve integration bugs

Test Windows executable

Test Web browser export

Finalize documentation and AI disclosure

Freeze submission build

# **5. Complete Member A master prompt for Codex**

Save the original handoff as `GAME_SPEC.md` in your Godot project folder and give Codex the following instructions.

This prompt establishes its complete responsibility without allowing it to interfere with Member B.

# ONE HELLO v1.2.1 — MEMBER A DEVELOPMENT DIRECTIVE

Act as a senior Godot gameplay engineer, technical architect, integration engineer and testing specialist.

We are participating in Game Jam Hyderabad 2026, developing ONE HELLO under the theme SMALL BEGINNINGS.

Read GAME_SPEC.md completely before making implementation decisions. It is the authoritative project specification.

## TEAM STRUCTURE

I am Member A, responsible for gameplay engineering, project configuration, testing and final integration.

Member B is developing the visual and experience layer independently in parallel.

Do not assume that Member B's components are available yet.

## PRIMARY OBJECTIVE

Build a complete, deterministic, tested and playable seven-day social strategy puzzle that can later be integrated with Member B's visual scenes without rewriting gameplay logic.

The game must remain compatible with Godot 4.x, the Compatibility renderer, Windows desktop export and Web export.

## NON-NEGOTIABLE GAMEPLAY RULES

- Six residents with the exact IDs, interests and trust thresholds defined in GAME_SPEC.md.
- Seven in-game days.
- Three energy points per day.
- Unused energy does not carry over.
- Listen reveals both resident interests.
- Help increases trust.
- Introductions require compatibility and sufficient trust.
- Friendships are undirected and symmetric.
- Invalid introductions do not consume energy.
- Valid but incompatible introductions consume one energy.
- No trust penalty for incompatible introductions.
- Exactly one deterministic propagation round per night.
- Evaluate night ripple candidates before adding new friendships.
- Newly created edges cannot propagate again during the same night.
- Victory requires all six residents to be connected and every resident to have at least two friends.
- The protagonist is not a friendship graph node.
- Do not implement unvalidated conflict penalties.

## FILE OWNERSHIP

Member A owns:

- project.godot
- export_presets.cfg
- scenes/hostel.tscn
- scenes/player.tscn
- scripts/player.gd
- scripts/resident_data.gd
- scripts/relationship_graph.gd
- scripts/game_manager.gd
- tests/

Member B owns:

- scenes/corridor.tscn
- scenes/resident_door.tscn
- scenes/hud.tscn
- scenes/ending.tscn
- scripts/resident_door.gd
- scripts/ui_manager.gd
- scripts/string_lights.gd
- assets/
- data/dialogue.json
- CREDITS.md

Do not modify Member B's files without explicit approval.

Temporary debug scenes and scripts may be created under tests/ to validate gameplay independently.

Coordinate changes to shared documentation.

## ARCHITECTURE REQUIREMENTS

GameManager is the single authority for gameplay state.

ResidentData maintains resident configuration and mutable resident state.

RelationshipGraph maintains friendships, compatibility checks, trust gating, night propagation and victory validation.

The visual layer must not independently modify gameplay state.

Expose public gameplay methods:

- start_game()
- listen(id)
- help_resident(id)
- introduce(a, b)
- sleep()
- complete_night()
- get_view_state()

Preserve the GameManager signals and RelationshipGraph friendship_created signal defined in GAME_SPEC.md.

Document exact parameter types, return values, signal payloads, state snapshot structure and night lifecycle in INTERFACES.md.

The UI snapshot must never expose undiscovered interests.

Use detached state snapshots where appropriate to prevent UI scripts from mutating authoritative state.

Provide a documented completion mechanism for night animations and protect against duplicate completion calls.

Do not hardcode visual node paths into core gameplay algorithms.

## MILESTONE A0 — AUDIT AND FOUNDATION

1. Inspect the actual workspace.
2. Identify the existing project.godot and project root.
3. Verify Godot version and executable availability.
4. Inspect all existing scripts and scenes.
5. Check Git branch, remotes and uncommitted changes.
6. Preserve existing work.
7. Configure the project only where necessary.
8. Establish AGENTS.md, PROGRESS.md, INTERFACES.md and TASKS.md.
9. Define and freeze the proposed public integration contract.
10. Report all blockers and unverified assumptions.

Do not overwrite the entire project or recreate an existing Godot project.

## MILESTONE A1 — RESIDENT DATA

Implement resident_data.gd.

Use the exact dataset from GAME_SPEC.md.

Ensure deep-copy initialization, independent runtime state, correct trust thresholds, hidden interests and reliable reset behavior.

Test the implementation before proceeding.

## MILESTONE A2 — RELATIONSHIP GRAPH

Implement relationship_graph.gd.

Provide compatibility checks, trust validation, symmetric friendships, duplicate prevention, deterministic snapshot-based night propagation, BFS connectivity and minimum degree validation.

Test disconnected triangles, incompatible friendships, insufficient trust, duplicate edges and single-round propagation.

## MILESTONE A3 — GAME MANAGER

Implement game_manager.gd.

Manage day progression, energy, action validation, feedback, phase transitions, statistics, restart and final outcomes.

Implement the agreed integration interface.

Ensure actions are blocked during NIGHT and FINISHED phases.

Ensure the seventh night ends the game.

## MILESTONE A4 — INDEPENDENT PLAYABLE PROTOTYPE

Create a temporary debug interface inside tests/ that can operate the entire game without Member B's components.

It must support all six residents, Listen, Help, Introduce, Sleep, restart and final outcome display.

The debug prototype must allow testing the complete seven-day puzzle.

Run automated tests where possible using Godot's headless execution.

Verify actual solvability with the full resource constraints, including Listen costs.

Do not claim a test passed unless it was executed successfully.

## MILESTONE A5 — PLAYER AND FINAL INTEGRATION

Implement player movement and interaction.

Keep movement simple and compatible with the fixed side-view hostel corridor.

Integrate Member B's scenes using the frozen interface contract.

Do not replace or rewrite teammate scenes unnecessarily.

Review Git diffs before integration.

Validate all signals, resident identifiers and scene references.

## MILESTONE A6 — RELEASE

Run complete gameplay tests.

Verify no crashes, softlocks, incorrect energy deductions or hidden information leaks.

Test Windows and Web export compatibility.

Update README.md, PROGRESS.md and AI_DISCLOSURE.md with factual implementation details.

Do not publish or push without approval.

## DEVELOPMENT PROTOCOL

Work milestone by milestone.

At each milestone:

1. Inspect the current state.
2. Explain the implementation plan briefly.
3. Implement the required changes.
4. Run available tests.
5. Inspect Git diffs.
6. Update PROGRESS.md.
7. Report modified files, executed tests, results, blockers and next steps.
8. Stop at the milestone boundary for review.

Avoid unnecessary dependencies, overengineering, unrelated refactoring and additional gameplay mechanics.

Do not introduce backend services, databases, multiplayer, LLM integration or network dependencies.

Record all actual AI contributions for mandatory Game Jam disclosure.

## IMMEDIATE TASK

Begin with Milestone A0 only.

Inspect the existing project, establish the integration contract and identify the first unfinished implementation task.

Preserve Member B's independent work.

Do not assume any previously drafted script has been saved, compiled or tested.

The final objective is ONE HELLO, not a different game.

Small human actions must create friendships that continue growing independently of the player.

# **6. Send this message to your teammate immediately**

Continue working on Member B's tasks independently. I'll handle the core gameplay engine, relationship graph, energy system, player movement, testing and final integration.

Please keep your implementation modular and avoid editing project.godot, hostel.tscn, game_manager.gd, resident_data.gd or relationship_graph.gd.

Use the exact six resident IDs: arjun, kabir, meera, rohan, diya and sana.

Build your corridor, resident doors, HUD, dialogue, string lights and animations as independent reusable scenes.

You can use temporary mock data and a separate preview scene to test the visuals until my gameplay engine is ready.

I'll provide INTERFACES.md containing the exact functions, signals and state structures that your UI will connect to. Do not independently implement energy, trust or friendship logic.

We'll work on separate Git branches and integrate frequently rather than combining everything at the end.

Please maintain the same Godot version, Compatibility renderer and 1280 × 720 design resolution.

The priority is a functional, polished and integrated playable game.

# **7. Preventing Git conflicts**

Both of you should work within the same repository, but on separate branches.

feature/gameplay

feature/experience

Your branch:

```
git switch -c feature/gameplay
```

Teammate's branch:

```
git switch -c feature/experience
```

These commands assume that Git is initialized and the respective branches do not already exist.

Merge reviewed changes frequently, ideally every one or two hours when meaningful changes are ready. You remain responsible for approving integration into `main`.

# **8. Suggested parallel development schedule**

Relative to the start of implementation, not the official competition start

0h3h6h9h12h15h

A: Foundation

A: Core engine

A: Tests & UI

A: Integration

B: Corridor

B: HUD

B: Animation

B: Integration

Joint testing

Illustrative targets only. Actual progress depends on implementation complexity, testing and time remaining.

# **9. Risk assessment**

| Risk                                  | Mitigation                                 |
| ------------------------------------- | ------------------------------------------ |
| Teammate's HUD doesn't connect        | Freeze interface contract first            |
| Both agents edit the same file        | Strict file ownership                      |
| Gameplay engine is unfinished         | Teammate uses mock data                    |
| Visual components are unfinished      | You use a temporary debug UI               |
| Different Godot versions              | Match exact installed versions             |
| Git merge conflicts                   | Small commits and frequent integration     |
| Night animation causes a softlock     | Defined night completion mechanism         |
| AI generates incorrect gameplay logic | Automated tests and manual playtesting     |
| Teammate's work is unusable           | Retain an independently playable prototype |

The last point is particularly important. Your gameplay prototype should work even if Member B delivers nothing. Equally, your teammate should be able to preview the visual experience without waiting for you.

That gives you a fallback without unnecessarily duplicating development.

# **10. What you should do right now**

**Immediate execution checklist**

0/7

Open the actual OneHello project in VS Code.

Save the existing master handoff as GAME_SPEC.md.

Paste the Member A master directive into Codex.

Send the coordination message to Member B.

Complete Milestone A0.

Share the finalized INTERFACES.md with Member B.

Proceed with core gameplay implementation.

**Final decision: lock the two-member parallel development approach.**

I cannot guarantee compatibility before inspecting both implementations and testing their integration. However, the architecture is compatible in principle, and the interface contract, file ownership boundaries and independent debug prototype substantially reduce the risk.

Do not spend your limited competition time doing Member B's work as a precaution. Build the core engine robustly, establish the integration contract, and retain control over the final playable build.
---

# Authoritative gameplay correction — Checkpoint A0

The following exact rules were supplied in the user's Checkpoint A0 corrective instructions on 2026-12-11. They supplement the original handoff above and are authoritative where the pasted handoff omitted detail.

## Resident dataset

| ID | Name | Room | Interests | Required trust |
|---|---|---:|---|---:|
| `arjun` | Arjun | 101 | music, gaming | 2 |
| `kabir` | Kabir | 102 | music, cricket | 1 |
| `meera` | Meera | 103 | music, art | 2 |
| `rohan` | Rohan | 104 | cricket, gaming | 1 |
| `diya` | Diya | 105 | reading, art | 1 |
| `sana` | Sana | 106 | art, gaming | 2 |

All residents start with trust 0, no friendships, and undiscovered interests. `listen` reveals both interests and costs one energy the first time; repeated listening is free. `help_resident` raises trust by exactly one and costs one energy until that resident reaches their required trust; help at the threshold is free and does not increase trust further. Two residents are compatible when they share at least one interest. Both must meet their own required trust for an introduction.

Invalid resident selections, self-introductions, duplicate friendships, and insufficient-trust attempts cost no energy. A valid but incompatible introduction costs one energy and applies no trust penalty. The game has seven days, three energy per day, no carryover, and exactly one deterministic night-ripple round based on a pre-addition graph snapshot. Victory requires all six residents to form a connected graph with minimum degree two. Do not add other gameplay mechanics.

## Night ripple candidate rule

An unordered pair qualifies if and only if both are distinct valid residents, are not already friends, share at least one interest, each meets their own trust threshold, and at least one mutual friend exists in the pre-night graph snapshot. Evaluate every unique pair against a deep snapshot, collect all candidates before adding edges, then add each symmetric edge once in deterministic resident-list order. Newly added edges cannot propagate until a later night. This runs once per night, costs no player energy, and does not require interests to be discovered. Add no randomness, trust penalty, or other condition. The user confirmed this as the exact v1.2.1 Section 8 rule.
