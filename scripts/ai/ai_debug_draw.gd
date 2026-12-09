extends Node2D
## A9 debug view (CHANGE-BRIEF.md §4.6). Toggled by the "debug_ai" action (F3, main.gd _setup_input());
## hidden at start. Per living enemy: its state name above it, the 420 px sight circle and the 300 px
## attack circle, a line to YunqiZ (green = seen on the last decision tick, red = not), and a cross at
## the cover point while in TAKE_COVER.
##
## Presentation only (brief §4.6, R9): it reads main.enemies, main.player, main.level_won, e.state,
## e.is_dead, e.target, e.fsm.sees, e.fsm.has_cover and e.fsm.cover_point. It casts no ray of its own and writes
## no game state; the only things it writes are its own visible and draw_count.
## Added by main.gd under World, after the enemies.

const EnemyFSM := preload("res://scripts/ai/enemy_fsm.gd")

const STATE_COLORS := [
	Color(0.75, 0.75, 0.75),   # PATROL
	Color(1.0, 0.8, 0.2),      # CHASE
	Color(1.0, 0.3, 0.25),     # ATTACK
	Color(0.35, 0.7, 1.0),     # TAKE_COVER
]
const SEEN_COLOR := Color(0.2, 1.0, 0.3, 0.9)
const BLOCKED_COLOR := Color(1.0, 0.2, 0.2, 0.9)
const LABEL_SIZE := 14
const LABEL_RISE := 52.0           # px above the hull origin, clear of the turret sprite
const CROSS := 9.0

var main = null                    # set by main.gd before add_child; read only
## Number of _draw() calls so far (its own counter; tests read it to see the view really drew).
var draw_count := 0


func _ready() -> void:
	visible = false                              # off at start (brief §4.6)
	z_index = 30                                 # above World/FX (z 20)
	process_mode = Node.PROCESS_MODE_ALWAYS      # can be toggled and redrawn while paused


func _unhandled_input(event: InputEvent) -> void:
	# Not marked as handled: main.gd's own _unhandled_input still sees every event.
	if event.is_action_pressed("debug_ai"):
		visible = not visible


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	draw_count += 1
	if main == null:
		return
	var font: Font = ThemeDB.fallback_font
	var player = main.player
	var player_ok: bool = is_instance_valid(player) and not player.is_dead
	for e in main.enemies:
		if not is_instance_valid(e) or e.is_dead or e.fsm == null:
			continue
		var p := to_local(e.global_position)
		var st: int = e.state
		var col: Color = STATE_COLORS[st]
		draw_arc(p, EnemyFSM.SIGHT_RANGE, 0.0, TAU, 96, Color(col, 0.45), 1.5)
		draw_arc(p, EnemyFSM.ATTACK_RANGE, 0.0, TAU, 72, Color(col, 0.3), 1.0)
		if player_ok:
			var seen: bool = e.fsm.sees
			draw_line(p, to_local(player.global_position), SEEN_COLOR if seen else BLOCKED_COLOR, 1.5)
		if st == EnemyFSM.State.TAKE_COVER and e.fsm.has_cover:
			var c := to_local(e.fsm.cover_point)
			draw_line(c + Vector2(-CROSS, -CROSS), c + Vector2(CROSS, CROSS), col, 2.0)
			draw_line(c + Vector2(-CROSS, CROSS), c + Vector2(CROSS, -CROSS), col, 2.0)
		var text: String = EnemyFSM.State.keys()[st]
		# Priority 0 (enemy.gd guard): the FSM holds its last state but the tank is stopped.
		if not player_ok or main.level_won or e.target == null:
			text += " (stopped)"
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE).x
		var at := p + Vector2(-w * 0.5, -LABEL_RISE)
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE, 4, Color(0, 0, 0, 0.85))
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE, col)
