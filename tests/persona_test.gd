extends SceneTree
## Tests for Helder's persona (Oxypetalum): it is summoned in front of him for every Alteration.
##   godot --headless --path . --script res://tests/persona_test.gd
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
	var hero: BattleUnit = bm.player_team[0]
	var foe: BattleUnit = bm.enemy_team[0]

	var stage: BattleStage = BattleStage.new()
	stage.battle_manager = bm
	holder.add_child(stage)
	await process_frame
	await process_frame

	var hero_fig: UnitVisual = stage._figures[hero]
	var persona: AnimatedSprite2D = hero_fig.get_node("PersonaSprite")

	# --- the data
	check("Helder has a persona", hero_fig.has_persona())
	check("... with a 'cast' animation", persona.sprite_frames.has_animation("cast"))
	check("... hidden until an Alteration is used", not persona.visible)
	check("... with an appear effect and a vanish effect", hero_fig.persona_appear_vfx != null and hero_fig.persona_vanish_vfx != null)
	check("... and it is see-through", hero_fig.persona_alpha > 0.0 and hero_fig.persona_alpha < 1.0)

	# --- an Alteration summons it
	var rejuvenate: Skill = load("res://data/skills/helder/h_rejuvenate.tres")
	var move: Move = rejuvenate.build_moves()[0]
	hero.alteration_moves.append(move)
	stage._on_action_announced(hero, move.move_name)
	check("an Alteration summons the persona (still invisible, it fades in)", persona.visible and persona.modulate.a < 0.1)
	check("... and its appear effect plays", VfxPlayer.playing_count() >= 1)
	stage._on_action_targeted(hero, [foe])
	check("the manager is asked to wait until the persona releases the spell",
		bm.visual_lead_in > 0.3 and absf(bm.visual_lead_in - hero_fig.persona_impact_seconds()) < 0.001)
	check("... and until the persona has faded away",
		absf(bm.visual_lead_in + bm.visual_follow_through - hero_fig.persona_total_seconds()) < 0.001)
	bm.visual_lead_in = 0.0
	bm.visual_follow_through = 0.0

	await wait(hero_fig.persona_fade_seconds + 0.2)
	check("it has faded in to its see-through alpha", absf(persona.modulate.a - hero_fig.persona_alpha) < 0.05)
	check("... and plays its cast animation", persona.animation == &"cast")
	check("it stands in front of the character, towards the enemies", persona.position.x > 40.0)

	await wait(hero_fig.persona_total_seconds())
	check("then it fades away and hides", not persona.visible)

	# --- a defeated character loses its persona at once
	stage._on_action_announced(hero, move.move_name)
	await wait(0.1)
	stage._on_unit_defeated(hero)
	check("a defeated character's persona disappears at once", not persona.visible)

	print("")
	if fails == 0:
		print("ALL PASSED")
		quit(0)
	else:
		print("FAILED: %d" % fails)
		quit(1)
