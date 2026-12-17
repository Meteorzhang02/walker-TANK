extends Control
## A10 run 2: the start menu (scenes/menu.tscn, run/main_scene). Shows the best round time and starts the
## round. Reads the save through SaveStore.load() only; it never calls offer() or save().
## Path rule: SaveStore.resolve_path (shared with main.gd). A test may set save_path before the menu
## enters the tree; otherwise "" in test mode (shows "none yet"), user://save.json in the game.

const SaveStoreScript := preload("res://scripts/save_store.gd")
const MAIN_SCENE := "res://scenes/main.tscn"

var save_path = null
var save_store
var save_status := -1
var best_label: Label
var start_btn: Button
var quit_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	save_store = SaveStoreScript.new()
	save_store.path = SaveStoreScript.resolve_path(get_tree(), save_path)
	save_status = save_store.load()
	_build_ui()
	start_btn.grab_focus.call_deferred()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.11, 0.09)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var vb := VBoxContainer.new()
	vb.position = Vector2(440, 170)
	vb.custom_minimum_size = Vector2(400, 0)
	vb.add_theme_constant_override("separation", 14)
	add_child(vb)
	var title := Label.new()
	title.text = "walker-TANK"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	vb.add_child(title)
	best_label = Label.new()
	best_label.name = "BestLabel"
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best_label.add_theme_font_size_override("font_size", 24)
	best_label.text = best_text()
	vb.add_child(best_label)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 20)
	vb.add_child(spacer)
	var buttons := VBoxContainer.new()
	buttons.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons.custom_minimum_size = Vector2(220, 0)
	buttons.add_theme_constant_override("separation", 10)
	vb.add_child(buttons)
	start_btn = _menu_button(buttons, "StartButton", "Start", "Start the round", _on_start)
	quit_btn = _menu_button(buttons, "QuitButton", "Quit", "Quit the game", _on_quit)
	var hint := Label.new()
	hint.text = "Up / Down choose   Enter / Space select"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.modulate = Color(1, 1, 1, 0.7)
	vb.add_child(hint)


## "Best: 74.35 s" or "Best: none yet".
func best_text() -> String:
	var best = save_store.best_time_s
	return "Best: none yet" if best == null else "Best: %.2f s" % float(best)


func _menu_button(parent: Node, node_name: String, text: String, access_name: String, on_pressed: Callable) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.accessibility_name = access_name
	b.pressed.connect(on_pressed)
	parent.add_child(b)
	return b


func _on_start() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_SCENE)


func _on_quit() -> void:
	get_tree().quit()
