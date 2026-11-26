extends SceneTree
## Tests for two battle fixes:
##   1. a revived party member comes back to its place (and its normal look)
##   2. an enemy action waits for its "visual_lead_in" before the turn goes on
##   godot --headless --path . --script res://tests/fix_test.gd
## Prints PASS / FAIL for each check and ends with ALL PASSED.

var fails: int = 0
var resolved_count: int = 0

func check(name: String, ok: bool) -> void:
	if ok:
		print("PASS ", name)
	else:
		print("FAIL ", name)
		fails += 1

func wait(seconds: float) -> void:
	await create_timer(seconds).timeout

func count_resolved(_unit, _text) -> void:
	resolved_count += 1

func _init() -> void:
	var state: GameState = GameState.new()
	state.ensure_defaults()
	var mission: Mission = MissionLibrary.build_all()[1]

	var holder: Node = Node.new()
	root.add_child(holder)
	var bm: BattleManager = BattleManager.new()
	bm.player_team = UnitFactory.make_player_team(state, mission.party_ids)
	var enemies: Array[BattleUnit] = []
	enemies.assign(mission.build_wave(0))
	bm.enemy_team = enemies
	bm.wave_count = mission.wave_count()
	holder.add_child(bm)
	for unit in bm.player_team + bm.enemy_team:
		holder.add_child(unit)

	# The second party member gets a name with no art, so it stays a stick figure.
	var hero: BattleUnit = bm.player_team[0]
	var plain: BattleUnit = bm.player_team[1]
	plain.stats.character_name = "Nobody NoArt"

	var stage: BattleStage = BattleStage.new()
	stage.battle_manager = bm
	holder.add_child(stage)
	await process_frame
	await process_frame

	var hero_fig: UnitVisual = stage._figures[hero]
	var plain_fig: UnitVisual = stage._figures[plain]
	check("the hero has art (the real data)", hero_fig.has_art())
	check("the 'Nobody' fighter is a stick figure", not plain_fig.has_art())

	# --- 1. revive
	hero.kill()
	await wait(1.3)
	check("(before the revive) the fallen party member is off-screen", hero_fig.position.x < 0.0 and hero_fig.gone)
	hero.current_health = 15
	hero.hp_changed.emit(hero, 15)   # this is what a revive item does
	await wait(0.8)
	check("a revived party member is no longer 'gone'", not hero_fig.gone)
	check("... and has run back to its place", hero_fig.position.is_equal_approx(hero_fig.home_position))
	check("... upright and fully visible", is_zero_approx(hero_fig.rotation) and hero_fig.modulate == Color.WHITE)
	if hero_fig.is_animated():
		check("... and plays the Idle animation again", hero_fig._anim.animation == &"idle")
	hero.kill()
	await wait(1.3)
	check("a second defeat drags them off again", hero_fig.position.x < 0.0 and hero_fig.gone)

	plain.kill()
	check("a stick figure goes grey when defeated", plain_fig.modulate == BattleStage.DEFEATED_TINT)
	plain.current_health = 10
	plain.hp_changed.emit(plain, 10)
	check("a revived stick figure is no longer grey", plain_fig.modulate == Color.WHITE)

	# --- 2. an enemy action waits for its lead-in
	var foe: BattleUnit = bm.enemy_team[0]
	bm.action_resolved.connect(count_resolved)
	bm.visual_lead_in = 0.5
	resolved_count = 0
	var start: int = Time.get_ticks_msec()
	await bm._process_enemy_turn(foe)
	var elapsed: int = Time.get_ticks_msec() - start
	check("an enemy turn with a lead-in waits for it (took %d ms)" % elapsed, elapsed >= 450)
	check("... and the action has landed when the turn is over", resolved_count >= 1)

	bm.visual_lead_in = 0.0
	resolved_count = 0
	start = Time.get_ticks_msec()
	await bm._process_enemy_turn(foe)
	elapsed = Time.get_ticks_msec() - start
	check("with no lead-in an enemy turn is still instant (took %d ms)" % elapsed, elapsed < 100)
	check("... and the action has landed", resolved_count >= 1)

	print("")
	if fails == 0:
		print("ALL PASSED")
	else:
		print("FAILED: %d" % fails)
	quit()
