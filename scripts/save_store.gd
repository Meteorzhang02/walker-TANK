class_name SaveStore
extends RefCounted
## A10 persistence of the best round time (CHANGE-BRIEF.md section 3).
##
## File: UTF-8 JSON, one object { "version": 1, "best_time_s": <finite number > 0 or null> }.
## `path` is injectable; an empty path means "save nothing" (test mode without a path).
##
## load(): `version` is read before any other field. The whole file is validated into a candidate;
## only a fully valid candidate replaces the live best. A failed load never resets the live best
## (a fresh store starts at the defaults, best = null).
##   MISSING     no file; no warning.
##   LOADED      version 1 and every field valid.
##   CORRUPT     not JSON, not an object, version missing / not an integer / <= 0, or a version-1 field
##               invalid: push_warning, the bad bytes are copied once to save.corrupt.json, writes allowed.
##   NEWER       version > 1: push_warning, no write for the rest of this session.
##   UNREADABLE  the file exists but cannot be opened: push_warning, no write for the rest of this session.
##
## save(): writes <path>.tmp, closes it, renames it over <path>. On any failure: push_warning, the value
## stays in memory, the game keeps playing. save() is only called from offer(), i.e. once per won round.

enum Status { MISSING, LOADED, CORRUPT, NEWER, UNREADABLE }

const VERSION := 1
const DEFAULT_PATH := "user://save.json"

var path: String = ""

## The live best round time in seconds, or null for "no best yet". Read-only.
var best_time_s:
	get:
		return _best
	set(_v):
		push_error("SaveStore.best_time_s is read-only; use offer()")

var _best = null
var _may_write := true          # false after NEWER or UNREADABLE, for the rest of the session
var _corrupt_copied := false    # the bad file is copied once per SaveStore instance


## A10 run 2: the one path rule, used by main.gd and menu.gd. An injected path (non-null, set by a test
## before the scene enters the tree) wins; otherwise "" (save nothing) in a test session, DEFAULT_PATH in
## the game.
static func resolve_path(tree: SceneTree, injected) -> String:
	if injected != null:
		return String(injected)
	return "" if is_test_session(tree) else DEFAULT_PATH


## Test mode: every test extends SceneTree (so the tree has a script), or the process was started with
## --script / -s (CHANGE-BRIEF.md R1).
static func is_test_session(tree: SceneTree) -> bool:
	var args := OS.get_cmdline_args()
	return tree.get_script() != null or args.has("--script") or args.has("-s")


func load() -> Status:
	if path == "":
		return Status.MISSING
	if not FileAccess.file_exists(path):
		return Status.MISSING
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		_may_write = false
		push_warning("save: %s exists but cannot be opened (error %d); defaults, no save this session" % [path, FileAccess.get_open_error()])
		return Status.UNREADABLE
	var bytes := f.get_buffer(f.get_length())
	f.close()

	var json := JSON.new()
	if json.parse(bytes.get_string_from_utf8()) != OK:
		return _corrupt(bytes, "not valid JSON (line %d: %s)" % [json.get_error_line(), json.get_error_message()])
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY:
		return _corrupt(bytes, "not a JSON object")

	# version first, before any other field.
	if not data.has("version"):
		return _corrupt(bytes, "version missing")
	var v = data["version"]
	if not _is_integer(v):
		return _corrupt(bytes, "version is not an integer")
	var version := int(v)
	if version > VERSION:
		_may_write = false
		push_warning("save is from a newer version; it will not be changed")
		return Status.NEWER
	if version < 1:
		return _corrupt(bytes, "version %d is not a known version" % version)

	# version 1: validate every field into a candidate. Extra fields are ignored.
	if not data.has("best_time_s"):
		return _corrupt(bytes, "best_time_s missing")
	var b = data["best_time_s"]
	var candidate = null
	match typeof(b):
		TYPE_NIL:
			candidate = null
		TYPE_INT, TYPE_FLOAT:
			var x := float(b)
			if not is_finite(x) or x <= 0.0:
				return _corrupt(bytes, "best_time_s is not a finite number > 0")
			candidate = x
		_:
			return _corrupt(bytes, "best_time_s has the wrong type")

	_best = candidate
	return Status.LOADED


## A won round's time. Updates the live best if it beats it (or there is none) and, if this session may
## write, saves. Returns true if time_s is a new best.
func offer(time_s: float) -> bool:
	if not is_finite(time_s) or time_s <= 0.0:
		return false
	if _best != null and time_s >= float(_best):
		return false
	_best = time_s
	if path != "" and _may_write:
		save()
	return true


func save() -> Error:
	if path == "":
		return ERR_UNCONFIGURED
	if not _may_write:
		return ERR_UNAUTHORIZED
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())   # failure shows up as the open error below
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		var oe := FileAccess.get_open_error()
		push_warning("save: cannot open %s for writing (error %d); best kept in memory for this session" % [tmp, oe])
		return oe
	f.store_string(JSON.stringify({"version": VERSION, "best_time_s": _best}, "", false))
	var we := f.get_error()
	f.close()
	if we != OK:
		push_warning("save: writing %s failed (error %d); best kept in memory for this session" % [tmp, we])
		return we
	var re := DirAccess.rename_absolute(tmp, path)
	if re != OK:
		push_warning("save: renaming %s over %s failed (error %d); best kept in memory for this session" % [tmp, path, re])
		return re
	return OK


func _is_integer(v) -> bool:
	if typeof(v) == TYPE_INT:
		return true
	if typeof(v) == TYPE_FLOAT:
		return is_finite(v) and v == floorf(v)   # the JSON parser may return 1 as 1.0 (decision 4)
	return false


func _corrupt(bytes: PackedByteArray, why: String) -> Status:
	push_warning("save: %s is corrupt (%s); defaults" % [path, why])
	if not _corrupt_copied:
		_corrupt_copied = true
		var cp := corrupt_path()
		var f := FileAccess.open(cp, FileAccess.WRITE)
		if f == null:
			push_warning("save: cannot copy the corrupt file to %s (error %d)" % [cp, FileAccess.get_open_error()])
		else:
			f.store_buffer(bytes)
			f.close()
	return Status.CORRUPT


## save.json -> save.corrupt.json, in the same folder.
func corrupt_path() -> String:
	return path.get_base_dir().path_join(path.get_file().get_basename() + ".corrupt.json")
