extends Node
# Autoload bernama "Music" (Project Settings > Globals). Dipakai dengan: Music.play("battle")
#
# Lagu pindah dengan crossfade, dan lagu yang sama (file yang sama) tidak diulang dari awal.
# Konteks yang dipakai game: "title", "menu", "dialogue", "battle", "boss".
# Lagu yang filenya tidak ketemu = diam (tidak error), jadi boleh diisi satu-satu.

# Folder yang dicari (urut). Cukup taruh lagu di salah satunya.
const FOLDERS: Array[String] = [
	"res://assets/music/",
	"res://assets/Music/",
	"res://Music/",
	"res://music/",
]
const FADE_SECONDS := 1.0
const DEBUG := true   # true = Output menampilkan lagu yang diputar. Set false kalau sudah beres.

# Tambahan volume untuk SEMUA lagu (dB). Negatif = lebih pelan. Volume antar lagu sudah
# diratakan otomatis lewat `loudness_lufs` di bawah, jadi ini cuma buat atur keseluruhan.
var volume_db: float = 0.0

# Target loudness semua lagu (LUFS). Makin kecil = makin pelan.
const TARGET_LUFS := -22.0
# Kalau loudness sebuah lagu belum dicatat di bawah, dipakai pengurangan ini (dB).
const UNKNOWN_GAIN_DB := -8.0

# nama lagu -> nama file (persis seperti di folder). Mau ganti lagu, ganti nama filenya di sini.
# Spasi dan garis bawah dianggap sama ("Snow 02.ogg" = "Snow_02.ogg").
var tracks := {
	"title": "silver_lining_2025_loop.ogg",       # main menu (satu file dengan menu: tidak restart)
	"menu": "silver_lining_2025_loop.ogg",        # lobby, mission board, workshop, ensiklopedia
	"dialogue": "flaremain.ogg",                  # dialog cerita
	"battle": "fight.ogg",                        # battle biasa misi 1-6
	"battle_late": "8bit_action_boss_battle_bpm145.ogg",  # battle biasa misi 7 ke atas (bukan boss)
	"boss": "battleThemeB.mp3",                   # cadangan untuk misi boss tanpa lagu khusus
	"boss_stage3": "battleThemeB.mp3",            # misi 3  (Suara Merdu, H.P.A Seaside)
	"boss_stage8": "The_Promise.ogg",             # misi 8  (Kemacetan Kota, H.P.A Dawnbreak)
	"boss_stage12": "Snow 02.ogg",                # misi 12 (Akhir Tahun, H.P.A Red Sleigh)
}

# Loudness asli tiap file (LUFS, hasil pengukuran). Dipakai untuk meratakan volume.
# Lagu baru: ukur loudness-nya (Audacity > Analyze, atau minta gw) lalu tambah di sini.
var loudness_lufs := {
	"silver_lining_2025_loop.ogg": -8.4,
	"flaremain.ogg": -18.9,
	"fight.ogg": -8.2,
	"8bit_action_boss_battle_bpm145.ogg": -10.3,
	"battleThemeB.mp3": -12.8,
	"The_Promise.ogg": -23.2,
	"Snow 02.ogg": -10.9,
}

# Lagu khusus per misi. Kuncinya id misi (lihat `id =` di data/missions/<misi>/mission.tres),
# isinya {konteks: nama lagu di `tracks`}. Yang tidak ditulis memakai lagu default konteksnya.
var mission_tracks := {
	# boss
	"suara_merdu": {"battle": "boss_stage3"},
	"kemacetan_kota": {"battle": "boss_stage8"},
	"akhir_tahun_dan_tahun_baru": {"battle": "boss_stage12"},
	# battle biasa misi 7 ke atas
	"karnival_mimpi_buruk": {"battle": "battle_late"},
	"angin_laut": {"battle": "battle_late"},
	"kota_pelajar": {"battle": "battle_late"},
	"masalah_di_musim_matoa": {"battle": "battle_late"},
}

# Misi boss ditentukan otomatis dari musuh yang is_boss (Seaside, Dawnbreak, Red Sleigh = misi 3, 8, 12).
# Kalau mau memaksa misi lain jadi "boss", tulis id misinya di sini:
var extra_boss_missions: Array[String] = []

var _players: Array[AudioStreamPlayer] = []
var _tweens: Array = [null, null]
var _active: int = 0
var _current: String = ""   # file (atau nama lagu kalau tidak ada filenya) yang sedang diputar
var _cache: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	if DEBUG:
		_print_status()

# Putar lagu bernama `track` (kunci di `tracks`). Lagu yang sedang main tidak diulang.
func play(track: String, fade: float = FADE_SECONDS) -> void:
	# Lagu dibedakan lewat FILE-nya: "title" dan "menu" satu file, jadi pindah di antara
	# keduanya tidak memulai lagu dari awal.
	var id: String = String(tracks.get(track, track))
	if id == _current:
		return
	_current = id
	if DEBUG:
		print("[Music] play: ", track, " (", id, ")")
	var stream: AudioStream = _stream_for(track)
	var old: int = _active
	_active = 1 - _active
	_fade_out(old, fade)
	if stream == null:
		return
	var p: AudioStreamPlayer = _players[_active]
	_kill_tween(_active)
	p.stream = stream
	p.volume_db = -80.0
	p.play()
	var tw := create_tween()
	tw.tween_property(p, "volume_db", _gain_for(id), fade)
	_tweens[_active] = tw

# Hentikan lagu dengan fade out.
func stop(fade: float = FADE_SECONDS) -> void:
	if _current == "":
		return
	_current = ""
	if DEBUG:
		print("[Music] stop")
	_fade_out(_active, fade)

# Lagu untuk satu misi. `context` = "dialogue" atau "battle".
# Urutan: lagu khusus misi, lalu "boss" untuk battle di misi boss, lalu lagu default konteksnya.
func play_for_mission(mission: Mission, context: String) -> void:
	var special: Dictionary = mission_tracks.get(String(mission.id), {})
	if special.has(context):
		play(special[context])
	elif context == "battle" and _is_boss_mission(mission):
		play("boss")
	else:
		play(context)

func _is_boss_mission(mission: Mission) -> bool:
	if String(mission.id) in extra_boss_missions:
		return true
	for wave in mission.waves:
		if wave == null:
			continue
		for enemy in wave.enemies:
			if enemy != null and enemy.is_boss:
				return true
	return false

# Volume (dB) yang dipakai untuk file ini: diratakan ke TARGET_LUFS.
func _gain_for(file: String) -> float:
	if loudness_lufs.has(file):
		return TARGET_LUFS - float(loudness_lufs[file]) + volume_db
	return UNKNOWN_GAIN_DB + volume_db

# Cari file di FOLDERS. Spasi dan garis bawah dianggap sama. Hasilnya "" kalau tidak ketemu.
func _find_path(file: String) -> String:
	var names: Array[String] = [file, file.replace("_", " "), file.replace(" ", "_")]
	for folder in FOLDERS:
		for n in names:
			var path: String = folder + n
			if ResourceLoader.exists(path):
				return path
	return ""

func _stream_for(track: String) -> AudioStream:
	if _cache.has(track):
		return _cache[track]
	var stream: AudioStream = null
	if tracks.has(track):
		var path: String = _find_path(tracks[track])
		if path != "":
			stream = load(path) as AudioStream
			# lagu diulang terus
			if stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = true
			elif stream is AudioStreamMP3:
				(stream as AudioStreamMP3).loop = true
		elif DEBUG:
			print("[Music] file tidak ketemu: ", tracks[track], " (diam). Dicari di: ", ", ".join(FOLDERS))
	elif DEBUG:
		print("[Music] lagu '", track, "' belum didaftarkan di `tracks`")
	_cache[track] = stream
	return stream

# Cek semua file lagu dan tulis hasilnya di Output (saat game mulai).
func _print_status() -> void:
	print("[Music] script hidup. Cek file lagu:")
	var shown := {}
	for key in tracks:
		var file: String = tracks[key]
		if shown.has(file):
			continue
		shown[file] = true
		var path: String = _find_path(file)
		print("   ", file, "  ->  ", path if path != "" else "TIDAK KETEMU !!!")

func _fade_out(index: int, fade: float) -> void:
	var p: AudioStreamPlayer = _players[index]
	_kill_tween(index)
	if not p.playing:
		return
	var tw := create_tween()
	tw.tween_property(p, "volume_db", -80.0, fade)
	tw.tween_callback(p.stop)
	_tweens[index] = tw

func _kill_tween(index: int) -> void:
	var tw = _tweens[index]
	if tw != null and tw.is_valid():
		tw.kill()
	_tweens[index] = null
