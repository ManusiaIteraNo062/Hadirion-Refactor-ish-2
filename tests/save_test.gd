extends SceneTree
## Tests for saving and loading the game, including a save that was cut off or damaged.
##   godot --headless --path . --script res://tests/save_test.gd
## Prints PASS / FAIL for each check and ends with ALL PASSED.
## It only uses its own files (user://save_test.json...), never your real save.

const PATH := "user://save_test.json"

var fails: int = 0

func check(name: String, ok: bool) -> void:
	if ok:
		print("PASS ", name)
	else:
		print("FAIL ", name)
		fails += 1

func remove_all() -> void:
	for suffix in ["", ".tmp", ".broken"]:
		if FileAccess.file_exists(PATH + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH + suffix))

func write_text(path: String, text: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _init() -> void:
	remove_all()

	# --- a normal save and load
	var state: GameState = GameState.new()
	state.save_path = PATH
	state.fragments = 123
	state.mark_cleared("permulaan_baru")
	state.save()
	var loaded: GameState = GameState.load_or_new(PATH)
	check("a saved game loads back (fragments)", loaded.fragments == 123)
	check("a saved game loads back (cleared missions)", loaded.is_cleared("permulaan_baru"))
	check("saving leaves no temporary file behind", not FileAccess.file_exists(PATH + ".tmp"))

	# --- the game stops half-way through writing the NEXT save
	var good_text: String = FileAccess.get_file_as_string(PATH)
	write_text(PATH + ".tmp", good_text.substr(0, good_text.length() / 2))
	loaded = GameState.load_or_new(PATH)
	check("a cut-off temporary file does not touch the real save", loaded.fragments == 123)
	state.fragments = 200
	state.save()
	loaded = GameState.load_or_new(PATH)
	check("the next save works normally", loaded.fragments == 200)
	check("... and cleans up the leftover temporary file", not FileAccess.file_exists(PATH + ".tmp"))

	# --- the real save is damaged (cut off)
	good_text = FileAccess.get_file_as_string(PATH)
	var damaged: String = good_text.substr(0, good_text.length() / 2)
	write_text(PATH, damaged)
	loaded = GameState.load_or_new(PATH)
	check("a damaged save starts a new game", loaded.fragments == 0)
	check("... the damaged file is kept as .broken, not lost", FileAccess.get_file_as_string(PATH + ".broken") == damaged)
	check("... and it no longer looks like a save exists", not GameState.save_exists(PATH))
	loaded.fragments = 5
	loaded.save()
	check("... a new save does not erase the .broken file", FileAccess.file_exists(PATH + ".broken"))

	# --- an empty save file (what the first instant of the OLD way of saving looked like)
	write_text(PATH, "")
	loaded = GameState.load_or_new(PATH)
	check("an empty save file starts a new game", loaded.fragments == 0)

	remove_all()
	print("")
	if fails == 0:
		print("ALL PASSED")
	else:
		print("FAILED: %d" % fails)
	quit()
