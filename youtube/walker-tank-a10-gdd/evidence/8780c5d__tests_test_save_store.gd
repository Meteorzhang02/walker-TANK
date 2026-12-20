extends SceneTree
## A10 persistence: scripts/save_store.gd against CHANGE-BRIEF.md section 3.
## Run: bash scripts/with-scratch.sh bash scripts/run-test.sh test_save_store.gd 60
##
## Every case has its own folder user://test-saves/<case>/ with the file save.json, so the side files are
## really save.json.tmp and save.corrupt.json. user://test-saves/ is deleted at the start.
## The test reads only the files at the paths it injected, the Status that load() returns and the public
## best_time_s. It never reads a private field.

const SaveStoreScript := preload("res://scripts/save_store.gd")
const ROOT := "user://test-saves"
const EPS := 1e-6

var passed := 0
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", name, (" | " + detail) if detail != "" else ""])
	if ok:
		passed += 1
	else:
		failed += 1


func _sname(s: int) -> String:
	return SaveStoreScript.Status.keys()[s]


func _dir(case_name: String) -> String:
	var d := ROOT.path_join(case_name)
	DirAccess.make_dir_recursive_absolute(d)
	return d


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _bytes(path: String):
	if not FileAccess.file_exists(path):
		return null
	return FileAccess.get_file_as_bytes(path)


func _rm_tree(dir_path: String) -> void:
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	d.include_hidden = true
	for f in d.get_files():
		d.remove(f)
	for sub in d.get_directories():
		_rm_tree(dir_path.path_join(sub))
	DirAccess.remove_absolute(dir_path)


func _store(path: String):
	var s = SaveStoreScript.new()
	s.path = path
	return s


func _near(a, b: float) -> bool:
	return a != null and absf(float(a) - b) < EPS


## Reads the version and best written in the file (the file at the injected path).
func _file_fields(path: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if typeof(d) == TYPE_DICTIONARY else {}


func _run() -> void:
	print("INFO  user data dir: %s" % OS.get_user_data_dir())
	_rm_tree(ROOT)
	_check("setup: user://test-saves/ cleaned", not DirAccess.dir_exists_absolute(ROOT))

	# ---- round trip ----
	var p := _dir("round_trip").path_join("save.json")
	var s = _store(p)
	var st: int = s.load()
	_check("round trip: fresh load is MISSING, best null", st == SaveStoreScript.Status.MISSING and s.best_time_s == null,
		"status %s best %s" % [_sname(st), str(s.best_time_s)])
	_check("round trip: offer(74.35) is a new best", s.offer(74.35))
	_check("round trip: save.json exists, no save.json.tmp left", FileAccess.file_exists(p) and not FileAccess.file_exists(p + ".tmp"))
	var fields := _file_fields(p)
	_check("round trip: file has version 1 and best_time_s 74.35", fields.has("version") and int(fields.version) == 1 and _near(fields.get("best_time_s"), 74.35),
		"file: %s" % FileAccess.get_file_as_string(p))
	var s2 = _store(p)
	st = s2.load()
	_check("round trip: a new store loads LOADED, best 74.35", st == SaveStoreScript.Status.LOADED and _near(s2.best_time_s, 74.35),
		"status %s best %s" % [_sname(st), str(s2.best_time_s)])

	# ---- F1: two saves in a row; the second rename replaces an existing save.json ----
	p = _dir("two_saves").path_join("save.json")
	s = _store(p)
	s.load()
	s.offer(80.0)
	var first_ok := FileAccess.file_exists(p)
	_check("F1: offer(60.0) after 80.0 is a new best", s.offer(60.0))
	s2 = _store(p)
	st = s2.load()
	_check("F1: two saves in a row read back the second value (60.0)", first_ok and st == SaveStoreScript.Status.LOADED and _near(s2.best_time_s, 60.0),
		"status %s best %s file %s" % [_sname(st), str(s2.best_time_s), FileAccess.get_file_as_string(p)])
	_check("F1: no save.json.tmp left after the second save", not FileAccess.file_exists(p + ".tmp"))
	var before = _bytes(p)
	_check("F1: offer(70.0) is not a new best", not s.offer(70.0))
	_check("F1: file unchanged after a worse offer", _bytes(p) == before)

	# ---- missing ----
	var d := _dir("missing")
	p = d.path_join("save.json")
	s = _store(p)
	st = s.load()
	_check("missing: MISSING, best null", st == SaveStoreScript.Status.MISSING and s.best_time_s == null, "status %s" % _sname(st))
	_check("missing: load created no file", DirAccess.get_files_at(d).size() == 0, "files %s" % str(DirAccess.get_files_at(d)))

	# ---- valid variants (decisions 4 and 5) ----
	for c in [["valid_null", '{"version": 1, "best_time_s": null}', null],
			["valid_version_float", '{"version": 1.0, "best_time_s": 20.5}', 20.5],
			["valid_extra_field", '{"version": 1, "best_time_s": 20.5, "note": "x"}', 20.5]]:
		p = _dir(c[0]).path_join("save.json")
		_write(p, c[1])
		s = _store(p)
		st = s.load()
		var best_ok: bool = s.best_time_s == null if c[2] == null else _near(s.best_time_s, c[2])
		_check("%s: LOADED, best %s" % [c[0], str(c[2])], st == SaveStoreScript.Status.LOADED and best_ok,
			"status %s best %s" % [_sname(st), str(s.best_time_s)])

	# ---- corrupt ----
	var corrupt_cases := [
		["not_json", '{version: 1,'],
		["not_object", '[1, 2]'],
		["version_missing", '{"best_time_s": 12.5}'],
		["version_string", '{"version": "1", "best_time_s": 12.5}'],
		["version_fraction", '{"version": 1.5, "best_time_s": 12.5}'],
		["version_zero", '{"version": 0, "best_time_s": 12.5}'],
		["best_string", '{"version": 1, "best_time_s": "abc"}'],
		["best_negative", '{"version": 1, "best_time_s": -3.0}'],
		["best_zero", '{"version": 1, "best_time_s": 0}'],
	]
	for c in corrupt_cases:
		p = _dir(c[0]).path_join("save.json")
		_write(p, c[1])
		var orig = _bytes(p)
		s = _store(p)
		st = s.load()
		var cp := p.get_base_dir().path_join("save.corrupt.json")
		_check("corrupt %s: CORRUPT, best null" % c[0], st == SaveStoreScript.Status.CORRUPT and s.best_time_s == null,
			"status %s best %s" % [_sname(st), str(s.best_time_s)])
		_check("corrupt %s: save.corrupt.json is a byte copy, save.json untouched by load" % c[0],
			_bytes(cp) == orig and _bytes(p) == orig)
		_check("corrupt %s: this session may write (offer 30.0 is saved)" % c[0], s.offer(30.0) and _near(_file_fields(p).get("best_time_s"), 30.0),
			"file %s" % FileAccess.get_file_as_string(p))

	# ---- a bad version-1 file leaves an already-loaded live best unchanged ----
	p = _dir("bad_reload").path_join("save.json")
	_write(p, '{"version": 1, "best_time_s": 50.0}')
	s = _store(p)
	st = s.load()
	_check("bad reload: first load LOADED, best 50.0", st == SaveStoreScript.Status.LOADED and _near(s.best_time_s, 50.0))
	_write(p, '{"version": 1, "best_time_s": -1}')
	st = s.load()
	_check("bad reload: second load CORRUPT, live best still 50.0", st == SaveStoreScript.Status.CORRUPT and _near(s.best_time_s, 50.0),
		"status %s best %s" % [_sname(st), str(s.best_time_s)])

	# ---- newer version (F4) ----
	for c in [["newer", '{"version": 2, "best_time_s": 99.0}'],
			["newer_bad_field", '{"version": 2, "best_time_s": "abc"}']]:
		d = _dir(c[0])
		p = d.path_join("save.json")
		_write(p, c[1])
		var orig = _bytes(p)
		s = _store(p)
		st = s.load()
		_check("%s: NEWER (version read before any other field), best null" % c[0],
			st == SaveStoreScript.Status.NEWER and s.best_time_s == null, "status %s best %s" % [_sname(st), str(s.best_time_s)])
		_check("%s: offer(1.0) is a new best in memory" % c[0], s.offer(1.0) and _near(s.best_time_s, 1.0))
		_check("%s: save.json byte-identical after a better offer" % c[0], _bytes(p) == orig)
		_check("%s: no save.json.tmp and no save.corrupt.json" % c[0],
			not FileAccess.file_exists(p + ".tmp") and not FileAccess.file_exists(d.path_join("save.corrupt.json")),
			"files %s" % str(DirAccess.get_files_at(d)))

	# ---- unwritable: the parent of the path is an existing file ----
	d = _dir("unwritable")
	var blocker := d.path_join("blocker")
	_write(blocker, "not a folder")
	var blocker_bytes = _bytes(blocker)
	p = blocker.path_join("save.json")
	s = _store(p)
	st = s.load()
	_check("unwritable: load MISSING", st == SaveStoreScript.Status.MISSING, "status %s" % _sname(st))
	_check("unwritable: offer(10.0) is a new best, kept in memory", s.offer(10.0) and _near(s.best_time_s, 10.0),
		"best %s" % str(s.best_time_s))
	_check("unwritable: offer(5.0) again, no crash, best 5.0", s.offer(5.0) and _near(s.best_time_s, 5.0))
	_check("unwritable: no save file, blocker file unchanged", not FileAccess.file_exists(p) and _bytes(blocker) == blocker_bytes)

	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
