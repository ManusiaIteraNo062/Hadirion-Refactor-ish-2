extends Node
# Autoload bernama "Audio" (Project Settings > Globals). Dipakai dengan: Audio.play("swing")
#
# * Semua tombol di game otomatis dapat suara klik.
# * Mau ganti / nambah suara: ubah daftar `sounds` di bawah, taruh filenya di res://assets/sfx/.

const FOLDER := "res://assets/sfx/"

# true = Output menampilkan status audio saat game mulai dan tiap suara diminta.
# Set ke false kalau semuanya sudah beres.
const DEBUG := true

# nama suara di game -> nama file di assets/sfx/
var sounds := {
	"click": "click1.ogg",                 # tombol ditekan (otomatis)
	"sword": "swordMetal4.ogg",            # serangan basic pakai pedang / senjata tajam
	"club": "impactWood_heavy_004.ogg",    # serangan basic pakai pentungan
	"punch": "impactWood_heavy_004.ogg",   # serangan basic pakai tinju
	"alter_cast": "laserLarge_000.ogg",    # Alteration dipakai
	"guard": "forceField_001.ogg",         # Guard & semua defense (barrier, shield, block)
	"buff": "powerUp7.ogg",                # skill yang ngasih buff / regen / mana pickup
	"debuff": "lowRandom.ogg",             # kena debuff (Fire, Poison, Stun, Sapped...)
	"gloop": "slime_000.ogg",              # kena Gloop / slime / acid / blood splat
	"defeat": "jingles-saxophone_06.ogg",  # jingle kalah (akhir battle)
	"flame_burst": "flame_burst.ogg",      # ledakan api besar (Meteor Strike, Phoenix Burst, Cluster Bomb)
	"fire": "fire.ogg",                    # api (Incinerate, Punch Hit Fire, Fire Cast, Fire Breath)
	"haste_loop": "haste.ogg",             # angin haste (hasil cut - loop)
	"dash": "dash_dust.ogg",               # dash / whoosh cepat (hasil cut)
	"air_burst": "air_burst.ogg",          # ledakan tekanan udara (hasil cut)
	"vacuum": "vacuum_pull.ogg",           # hisapan angin (hasil cut)
	"hit_spark": "hit_spark.ogg",          # percikan hit spark / stun stars (hasil cut)
	"laser_hit": "laser_impact.ogg",       # laser impact spark (hasil cut)
	"plasma_hit": "plasma_impact.ogg",     # plasma impact spark (hasil cut)
	"whip": "whip_crack.ogg",              # cambuk 1x cetas (hasil cut)
	"whip3x": "whip_crack3x.ogg",          # cambuk 3x cetas beruntun (hasil cut)
	"magic_circle": "qubodup-PowerDrain.ogg", # lingkaran sihir / summon
	"time_stop": "time_stop.ogg",          # henti waktu (hasil cut)
	"holy": "853303__tommasomotteran__magic-healing-spell-sfx-fantasy-rpg-restore-effect.wav", # holy / heal / light / resurrect
	"slam": "ground_slam.ogg",             # hantaman tanah berat (hasil cut)
	"water_wave": "water_wave.ogg",        # deru air (convert dari .flac)
	"water_splash": "splash1.wav",         # cipratan air
	"gun_arrow": "gun-1a.wav",             # tembakan / panah menancap
}

# Suara serangan basic per karakter / musuh (nama persis seperti di game).
var attack_sounds := {
	"Dean": "sword",
	"Radik": "sword",
	"Helder": "club",
	"WYG-01": "punch",
}

# Suara otomatis untuk efek VFX: nama file scene efeknya (tanpa .tscn) -> nama suara di atas.
var vfx_sounds := {
	"meteor_strike": "flame_burst",
	"phoenix_burst": "flame_burst",
	"cluster_bomb": "flame_burst",
	"incinerate": "fire",
	"punch_hit_fire": "fire",
	"fire_cast": "fire",
	"fire_breath": "fire",
	"gloop_splash": "gloop",
	"slime_splat": "gloop",
	"acid_glob_impact": "gloop",
	"blood_splat": "gloop",
	"punch_hit": "punch",
	"haste": "haste_loop",
	"dash_dust": "dash",
	"air_burst": "air_burst",
	"vacuum_pull": "vacuum",
	"regen_aura": "buff",
	"buff_arrow": "buff",
	"power_up_aura": "buff",
	"mana_pickup": "buff",
	"hit_spark": "hit_spark",
	"stun_stars": "hit_spark",
	"laser_impact": "laser_hit",
	"plasma_impact": "plasma_hit",
	"barrier_block": "guard",
	"block_guard": "guard",
	"energy_shield": "guard",
	"mana_shield": "guard",
	"whip_crack": "whip",
	"whip_crack3x": "whip3x",
	"water_whip": "whip",
	"magic_circle": "magic_circle",
	"summon_circle": "magic_circle",
	"time_stop": "time_stop",
	"holy_nova": "holy",
	"holy_smite": "holy",
	"bloom_heal": "holy",
	"heal_plus": "holy",
	"ressurect": "holy",
	"vanish_light": "holy",
	"vanish_light_palesa": "holy",
	"vanish_light_taksaka": "holy",
	"magic_hit": "holy",
	"ground_slam": "slam",
	"crater_impact": "slam",
	"shadow_claw": "sword",
	"quickdraw_slash": "sword",
	"spin_slash": "sword",
	"crit_hit": "sword",
	"water_jet": "water_wave",
	"whirlpool": "water_wave",
	"water_geyser": "water_splash",
	"arrow_impact": "gun_arrow",
	"muzzle_flash": "gun_arrow",
}

# Jeda (detik) sebelum suara bunyi agar sinkron dengan frame impact VFX.
var vfx_delays := {
	"meteor_strike": 0.36,
	"fire_cast": 0.48,
}

# Suara yang sama dilewati kalau bunyi lagi dalam waktu sesingkat ini. Efek yang kena 4 target
# jadi bunyi sekali, bukan 4 kali lebih keras.
const MIN_GAP_SECONDS := 0.08

var players: Array[AudioStreamPlayer] = []
var loop_players: Dictionary = {}   # sfx_name -> AudioStreamPlayer
var cache: Dictionary = {}          # file yang sudah pernah di-load
var last_played: Dictionary = {}    # nama suara -> waktu (ms) terakhir bunyi

func _ready() -> void:
	for i in 12:   # 12 speaker, aman kalau beberapa suara bunyi barengan
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	# Semua tombol yang ada dan yang muncul nanti otomatis dapat suara klik
	get_tree().node_added.connect(_wire_button)
	_wire_existing(get_tree().root)
	if DEBUG:
		_print_status()

func _get_stream(sfx_name: String) -> AudioStream:
	if not sounds.has(sfx_name):
		push_warning("Suara '%s' belum didaftarkan" % sfx_name)
		return null
	var path: String = FOLDER + sounds[sfx_name]
	if not cache.has(path):
		cache[path] = load(path)
	var stream: AudioStream = cache[path]
	if stream == null:
		push_warning("[Audio] File suara tidak ketemu / belum di-import: %s" % path)
	return stream

func play(sfx_name: String, pitch_jitter: float = 0.0, volume_db: float = 0.0) -> void:
	if DEBUG:
		print("[Audio] diminta: ", sfx_name)
	var stream := _get_stream(sfx_name)
	if stream == null:
		return
	var now: int = Time.get_ticks_msec()
	if now - int(last_played.get(sfx_name, -100000)) < int(MIN_GAP_SECONDS * 1000.0):
		return
	last_played[sfx_name] = now
	for p in players:
		if not p.playing:   # pakai speaker yang lagi nganggur
			p.stream = stream
			p.volume_db = volume_db
			p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
			p.play()
			return

# Untuk VFX aura/status yang berulang (mis. haste).
# Pastikan file .ogg-nya sudah di-import dengan Loop = On di tab Import Godot.
func play_loop(sfx_name: String, volume_db: float = -4.0) -> void:
	if loop_players.has(sfx_name) and loop_players[sfx_name].playing:
		return
	var stream := _get_stream(sfx_name)
	if stream == null:
		return
	var p: AudioStreamPlayer = loop_players.get(sfx_name)
	if p == null:
		p = AudioStreamPlayer.new()
		add_child(p)
		loop_players[sfx_name] = p
	p.stream = stream
	p.volume_db = volume_db
	p.play()

func stop_loop(sfx_name: String) -> void:
	var p: AudioStreamPlayer = loop_players.get(sfx_name)
	if p != null and p.playing:
		p.stop()

func stop_all_loops() -> void:
	for p in loop_players.values():
		if p != null and p.playing:
			p.stop()

# Dipanggil battle_stage saat serangan basic dimulai.
func play_attack(attacker_name: String) -> void:
	var sfx_name: String = attack_sounds.get(attacker_name, "")
	if sfx_name != "":
		play(sfx_name, 0.08)

# Dipanggil VfxPlayer setiap ada efek VFX yang dimainkan.
func play_for_vfx(effect: PackedScene) -> void:
	if effect == null:
		return
	var key: String = effect.resource_path.get_file().get_basename()
	if not vfx_sounds.has(key):
		return
	var sfx_name: String = vfx_sounds[key]
	var delay: float = vfx_delays.get(key, 0.0)
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	play(sfx_name, 0.04)

# Cek semua file suara dan tulis hasilnya di Output.
func _print_status() -> void:
	print("[Audio] script hidup. Cek file suara di ", FOLDER)
	var problems := 0
	for key in sounds:
		var path: String = FOLDER + sounds[key]
		var status := "ok"
		if not ResourceLoader.exists(path):
			problems += 1
			if FileAccess.file_exists(path):
				status = "FILE ADA TAPI BELUM DI-IMPORT (klik jendela Godot, tunggu selesai)"
			else:
				status = "TIDAK ADA !!! (cek nama file / folder)"
		print("   ", key, " -> ", sounds[key], "  ", status)
	if problems == 0:
		print("[Audio] semua file beres.")
	else:
		push_warning("[Audio] %d file suara bermasalah, lihat daftar di atas." % problems)

# ---- klik tombol -------------------------------------------------------------

func _wire_existing(node: Node) -> void:
	_wire_button(node)
	for child in node.get_children():
		_wire_existing(child)

func _wire_button(node: Node) -> void:
	var button := node as BaseButton
	if button != null and not button.pressed.is_connected(_on_button_pressed):
		button.pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	play("click", 0.03)
