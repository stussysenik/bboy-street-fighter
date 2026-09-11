extends Control

## HUD: health bars, flow meters, timer, round intros, and result screens.

@onready var _p1_health: ProgressBar = %P1Health
@onready var _p2_health: ProgressBar = %P2Health
@onready var _p1_name: Label = %P1Name
@onready var _p2_name: Label = %P2Name
@onready var _timer_label: Label = %TimerLabel
@onready var _p1_flow: HFlowContainer = %P1Flow
@onready var _p2_flow: HFlowContainer = %P2Flow
@onready var _p1_rounds: HFlowContainer = %P1Rounds
@onready var _p2_rounds: HFlowContainer = %P2Rounds
@onready var _center_text: Label = %CenterText

var _flow_pips: Array[Array] = [[], []]
var _round_dots: Array[Array] = [[], []]

func _ready() -> void:
	_p1_name.text = "VORTEX"
	_p2_name.text = "MINX"
	_build_flow_pips()
	_build_round_dots()
	_center_text.visible = false
	_update_timer_display()

func _process(_delta: float) -> void:
	_update_timer_display()

func _update_timer_display() -> void:
	var t: int = int(GameManager.round_timer)
	_timer_label.text = "%d" % t
	# Flash red when low (spec: below 10 seconds)
	if t <= 10:
		_timer_label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
	else:
		_timer_label.remove_theme_color_override("font_color")

func _build_flow_pips() -> void:
	for pid in range(2):
		var container := _p1_flow if pid == 0 else _p2_flow
		_flow_pips[pid].clear()
		for i in range(GameManager.MAX_FLOW):
			var pip := ColorRect.new()
			pip.custom_minimum_size = Vector2(32, 12)
			pip.color = Color(0.2, 0.2, 0.2)
			container.add_child(pip)
			_flow_pips[pid].append(pip)

func _build_round_dots() -> void:
	for pid in range(2):
		var container := _p1_rounds if pid == 0 else _p2_rounds
		_round_dots[pid].clear()
		for i in range(GameManager.ROUNDS_TO_WIN):
			var dot := ColorRect.new()
			dot.custom_minimum_size = Vector2(12, 12)
			dot.color = Color(0.2, 0.2, 0.2)  # empty = dark gray
			container.add_child(dot)
			_round_dots[pid].append(dot)
	_update_round_display()

func _update_round_display() -> void:
	for pid in range(2):
		var wins: int = GameManager.p1_wins if pid == 0 else GameManager.p2_wins
		for i in range(_round_dots[pid].size()):
			_round_dots[pid][i].color = Color(1.0, 0.85, 0.2) if i < wins else Color(0.2, 0.2, 0.2)

func update_health(player_id: int, new_health: int, max_health: int) -> void:
	var bar := _p1_health if player_id == 0 else _p2_health
	bar.value = float(new_health) / float(max_health) * 100.0
	# P2 bar depletes from center (right side) — Godot ProgressBar direction
	if player_id == 1:
		bar.fill_mode = 0  # FILL_LEFT_TO_RIGHT

func update_flow(player_id: int, new_value: int, _max_value: int) -> void:
	for i in range(_flow_pips[player_id].size()):
		_flow_pips[player_id][i].color = Color(1.0, 0.85, 0.2) if i < new_value else Color(0.2, 0.2, 0.2)

func show_intro(round_number: int) -> void:
	_center_text.visible = true
	_center_text.text = "ROUND %d" % round_number
	_center_text.add_theme_font_size_override("font_size", 64)
	# Spec: show "ROUND N" for 0.75s, then "FIGHT!" for 0.75s
	await get_tree().create_timer(0.75).timeout
	_center_text.text = "FIGHT!"
	await get_tree().create_timer(0.75).timeout
	hide_intro()

func hide_intro() -> void:
	_center_text.visible = false

func show_round_end(winner_id: int) -> void:
	_center_text.visible = true
	_center_text.text = "%s WINS!" % ("VORTEX" if winner_id == 0 else "MINX")
	_update_round_display()

func show_match_end(winner_id: int) -> void:
	_center_text.visible = true
	_center_text.text = "%s WINS THE MATCH!\n\nPress ENTER for rematch" % ("VORTEX" if winner_id == 0 else "MINX")
