# ONE HELLO — Member B handoff

## Branch and scope

This worktree is on `feature/experience`, based on `bf941a9` (`A4-debug-prototype-playthrough`). Member A gameplay scripts, `project.godot`, `scenes/hostel.tscn`, tests, and `INTERFACES.md` are unchanged. Member B files are local and uncommitted; the branch has not been pushed.

## Scene map

- `scenes/corridor.tscn` — `Node2D`; background SVG, ambient tint, six door instances, friendship lights, and walkable floor collider.
- `scenes/resident_door.tscn` — `Node2D`; interaction `Area2D`, room/name labels, E prompt, and selected outline.
- `scenes/hud.tscn` — `CanvasLayer`; `scripts/ui_manager.gd` builds HUD and notebook controls.
- `scenes/effects/dialogue_panel.tscn` — `PanelContainer`; resident information, actions, and second-resident selector.
- `scenes/effects/friendship_light.tscn` — `Node2D` friendship renderer.
- `scenes/effects/notification_popup.tscn` — `PanelContainer` action feedback.
- `scenes/ending.tscn` — `Control` outcome screen.
- `scenes/characters/protagonist_visual.tscn`, `resident_sprite.tscn`, `resident_portrait.tscn` — independent character visuals.
- `preview/experience_preview.tscn` — real GameManager with preview-only A/D and arrow movement.

## Customize the UI

Most HUD layout is in `scripts/ui_manager.gd`: edit `_build_header`, `_build_footer`, `_build_notebook`, `_make_label`, `_make_button`, and `_apply_panel_style` for layout, wording, sizes, and colors. Conversation layout is in `scenes/effects/dialogue_panel.tscn`; `scripts/effects/dialogue_panel.gd` controls its signals and dynamic resident content. Presentation dialogue is in `data/dialogue.json`.

Corridor colors and furnishings are in `assets/backgrounds/hostel_corridor.svg`. Door positions and colors are in `scenes/corridor.tscn`. Resident palettes and drawing are in `scripts/characters/resident_visual.gd`; protagonist drawing is in `scripts/characters/protagonist_visual.gd`.

Keep game rules in GameManager. The HUD calls its documented methods, handles `action_completed` once, and reads `get_view_state()`. Do not duplicate trust, energy, compatibility, or friendship logic. Interests remain hidden until the snapshot contains them.

## Integration with Member A

Instance `corridor.tscn` and `hud.tscn` under `hostel.tscn`; instance `protagonist_visual.tscn` under the production player. A door emits `resident_interacted(resident_id)` when a `CharacterBody2D` is inside its area and E is pressed; `interact()` is available for a player-side detector. Door exports: `resident_id`, `room_number`, `resident_name`, `door_color`, `interaction_collision_mask` (default 1). Align the player collision layer and floor height before integration.

The HUD expects `/root/GameManager` and the exact contract in `INTERFACES.md`. Sleep animation starts from an accepted sleep action result, animates only its returned `connections`, and calls `complete_night()` once. Day changes and restart invalidate pending callbacks. Ending restart calls `GameManager.start_game()`.

No project settings or main-scene config were changed. `preview/preview_player.gd` is preview-only and must not be used as production movement.
