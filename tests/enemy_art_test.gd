extends SceneTree
## Tests for the enemies' hand-drawn art: Sloppy Altered and Aggressive Altered jump to their target,
## attack, and jump back, with their own effects.
##   godot --headless --path . --script res://tests/enemy_art_test.gd
## Open the project in the editor once first, so the new PNGs get imported.
## Prints PASS / FAIL for each check and ends with ALL PASSED.

var fails: int = 0

func check(name: String, ok: bool) -> void:
	if ok:
		print("PASS ", name)
	else:
		print("FAIL ", name)
		fails += 1

func wait(seconds: float) -> void:
	await create_timer(seconds).timeout

func _move_named(enemy_type: EnemyType, move_name: String) -> Move:
	for move in enemy_type.moves:
		if move.move_name == move_name:
			return move
	return null

func _init() -> void:
	var state: GameState = GameState.new()
	state.ensure_defaults()
	var mission: Mission = MissionLibrary.build_all()[1]
	var sloppy_type: EnemyType = EnemyLibrary.type_for_id("sloppy_altered")
	var aggressive_type: EnemyType = EnemyLibrary.type_for_id("aggressive_altered")

	var holder: Node = Node.new()
	root.add_child(holder)
	var bm: BattleManager = BattleManager.new()
	bm.player_team = UnitFactory.make_player_team(state, mission.party_ids)
	var sloppy: BattleUnit = sloppy_type.build_unit()
	var aggressive: BattleUnit = aggressive_type.build_unit()
	var enemies: Array[BattleUnit] = [sloppy, aggressive]
	bm.enemy_team = enemies
	bm.wave_count = 1
	holder.add_child(bm)
	for unit in bm.player_team + bm.enemy_team:
		holder.add_child(unit)
	var hero: BattleUnit = bm.player_team[0]
	var ally: BattleUnit = bm.player_team[1]

	var stage: BattleStage = BattleStage.new()
	stage.battle_manager = bm
	holder.add_child(stage)
	await process_frame
	await process_frame

	var sloppy_fig: UnitVisual = stage._figures[sloppy]
	var aggressive_fig: UnitVisual = stage._figures[aggressive]
	var hero_fig: UnitVisual = stage._figures[hero]
	var ally_fig: UnitVisual = stage._figures[ally]
	var sprite: Sprite2D = sloppy_fig.get_node("Sprite")
	var slosh: Move = _move_named(sloppy_type, "Slosh")
	var scatter: Move = _move_named(sloppy_type, "Scatter")
	var claw: Move = _move_named(aggressive_type, "Clawing")

	# --- the data
	check("Sloppy Altered shows its drawing instead of the stick figure", sloppy_fig.has_art() and sprite.visible)
	check("... mirrored, so it faces the party", sprite.flip_h)
	check("Aggressive Altered shows its drawing", aggressive_fig.has_art())
	check("both can jump and attack", sloppy_fig.can_lunge() and aggressive_fig.can_lunge())
	check("idle and attack pictures have the same canvas size (Sloppy)",
		sloppy_type.idle_texture.get_size() == sloppy_type.attack_texture.get_size())
	check("idle and attack pictures have the same canvas size (Aggressive)",
		aggressive_type.idle_texture.get_size() == aggressive_type.attack_texture.get_size())
	check("both have an Attack Vfx", sloppy_type.attack_vfx != null and aggressive_type.attack_vfx != null)
	check("Scatter (hits everybody, hurts nobody) has its own Vfx Hit", scatter != null and scatter.vfx_hit != null)

	# --- Slosh: one target. Jump to the right of it, show the attack picture, jump back.
	var home: Vector2 = sloppy_fig.position
	var stand_off: float = sloppy_fig.lunge_distance * sloppy_fig.figure_scale / 0.65
	stage._on_action_announced(sloppy, slosh.move_name)
	stage._on_action_targeted(sloppy, [hero])
	check("a lunging enemy asks the manager to wait until its hit lands",
		bm.visual_lead_in > 0.2 and absf(bm.visual_lead_in - sloppy_fig.lunge_impact_seconds()) < 0.001)
	check("... and until it is back home",
		absf(bm.visual_lead_in + bm.visual_follow_through - sloppy_fig.lunge_total_seconds()) < 0.001)
	bm.visual_lead_in = 0.0
	bm.visual_follow_through = 0.0
	await wait(0.1)
	check("it jumps, in front of the others", sloppy_fig.z_index == 1)
	await wait(sloppy_fig.lunge_jump_seconds + 0.05)
	check("it lands to the right of its target",
		absf(sloppy_fig.position.x - (hero_fig.position.x + stand_off)) < 4.0 and absf(sloppy_fig.position.y - hero_fig.position.y) < 4.0)
	check("... and shows its attack picture", sprite.texture == sloppy_type.attack_texture)
	await wait(sloppy_fig.lunge_total_seconds())
	check("then it is back home on its idle picture",
		sloppy_fig.position.distance_to(home) < 1.0 and sprite.texture == sloppy_type.idle_texture and sloppy_fig.z_index == 0)

	# --- Scatter: several targets. Land in front of the whole group, at its average height.
	stage._on_action_announced(sloppy, scatter.move_name)
	stage._on_action_targeted(sloppy, [hero, ally])
	bm.visual_lead_in = 0.0
	bm.visual_follow_through = 0.0
	var front_x: float = maxf(hero_fig.position.x, ally_fig.position.x)
	var middle_y: float = (hero_fig.position.y + ally_fig.position.y) / 2.0
	await wait(0.1 + sloppy_fig.lunge_jump_seconds + 0.05)
	check("for several targets it lands in front of the whole group",
		absf(sloppy_fig.position.x - (front_x + stand_off)) < 4.0 and absf(sloppy_fig.position.y - middle_y) < 4.0)
	stage._on_action_landed(sloppy, [hero, ally], scatter)
	check("its move's Vfx Hit plays on every target", VfxPlayer.playing_count() == 2)
	await wait(sloppy_fig.lunge_total_seconds() + 1.6)
	check("it is back home again", sloppy_fig.position.distance_to(home) < 1.0)

	# --- the Attack Vfx plays on whoever loses HP
	stage._on_action_announced(sloppy, slosh.move_name)
	stage._on_hp_changed(hero, stage._last_hp[hero] - 5)
	check("Slosh hurting somebody plays the enemy's Attack Vfx on them", VfxPlayer.playing_count() == 1)
	await wait(1.6)
	stage._on_action_announced(aggressive, claw.move_name)
	stage._on_hp_changed(hero, stage._last_hp[hero] - 3)
	stage._on_hp_changed(hero, stage._last_hp[hero] - 3)
	check("Clawing (2 hits) plays the Attack Vfx twice", VfxPlayer.playing_count() == 2)

	print("")
	if fails == 0:
		print("ALL PASSED")
		quit(0)
	else:
		print("FAILED: %d" % fails)
		quit(1)
