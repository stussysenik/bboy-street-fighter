extends Node2D

const FighterScript = preload("res://scripts/fighter/Fighter.gd")

## Main stage. Hosts both fighters, manages round flow, camera, and UI layer.

@export var p1_is_ai: bool = false
@export var p2_is_ai: bool = true

var _fighter_scenes: Dictionary = {
	0: preload("res://scenes/fighter/Vortex.tscn"),
	1: preload("res://scenes/fighter/Minx.tscn"),
}

var _shake_amount: float = 0.0
var _shake_decay: float = 0.9

@onready var _camera: Camera2D = %Camera2D
@onready var _spawn_p1: Marker2D = %SpawnP1
@onready var _spawn_p2: Marker2D = %SpawnP2
@onready var _ui: Control = %UI

func _ready() -> void:
	add_to_group("stage")
	_spawn_fighters()
	_connect_signals()
	await get_tree().create_timer(0.5).timeout
	GameManager.start_match()

func _spawn_fighters() -> void:
	var p1 := _fighter_scenes[0].instantiate() as Fighter
	var p2 := _fighter_scenes[1].instantiate() as Fighter
	p1.player_id = 0
	p2.player_id = 1
	p1.global_position = _spawn_p1.global_position
	p2.global_position = _spawn_p2.global_position
	p1.set_stage_bounds(Vector2(500, 0))
	p2.set_stage_bounds(Vector2(500, 0))
	p1.set_opponent(p2)
	p2.set_opponent(p1)
	add_child(p1)
	add_child(p2)
	p1.reset_for_round()
	p2.reset_for_round()
	# AI setup
	if p1_is_ai:
		p1.ai_controlled = true
		var ai := FighterAI.new()
		ai.aggression = 0.5
		p1.add_child(ai)
		ai.activate()
	if p2_is_ai:
		p2.ai_controlled = true
		var ai2 := FighterAI.new()
		ai2.aggression = 0.7
		p2.add_child(ai2)
		ai2.activate()
	# Register with GameManager
	GameManager.fighters = [p1, p2]

func _connect_signals() -> void:
	for f in GameManager.fighters:
		f.health_changed.connect(_on_health_changed)
		f.fighter_ko.connect(_on_fighter_ko)
		f.state_changed.connect(_on_state_changed)
	# GameManager
	if not GameManager.round_started.is_connected(_on_round_started):
		GameManager.round_started.connect(_on_round_started)
	if not GameManager.round_ended.is_connected(_on_round_ended):
		GameManager.round_ended.connect(_on_round_ended)
	if not GameManager.match_ended.is_connected(_on_match_ended):
		GameManager.match_ended.connect(_on_match_ended)
	if not GameManager.flow_changed.is_connected(_on_flow_changed):
		GameManager.flow_changed.connect(_on_flow_changed)
	# CombatResolver for counter-hit slow-mo
	if not CombatResolver.counter_hit.is_connected(_on_counter_hit):
		CombatResolver.counter_hit.connect(_on_counter_hit)

func _process(delta: float) -> void:
	# Camera shake
	if _shake_amount > 0.1:
		_camera.offset = Vector2(randf_range(-_shake_amount, _shake_amount),
								  randf_range(-_shake_amount, _shake_amount))
		_shake_amount *= _shake_decay
	else:
		_shake_amount = 0.0
		_camera.offset = Vector2.ZERO

func shake(amount: float) -> void:
	_shake_amount = max(_shake_amount, amount)

func _on_round_started(round_number: int) -> void:
	_ui.show_intro(round_number)
	# UI handles the "ROUND N" + "FIGHT!" timing (1.5s total)
	await get_tree().create_timer(1.5).timeout
	# Set fighters to neutral state after intro
	for f in GameManager.fighters:
		f.reset_for_round()
		f._transition_to(f.State.IDLE)
		f._face_opponent()
	GameManager.begin_fighting()

func _on_round_ended(winner_id: int) -> void:
	# Set winner/loser states
	if GameManager.fighters.size() >= 2:
		var winner: Fighter = GameManager.fighters[winner_id]
		var loser: Fighter = GameManager.fighters[1 - winner_id]
		winner._transition_to(FighterScript.State.WIN)
		loser._transition_to(FighterScript.State.LOSE)
	_ui.show_round_end(winner_id)

func _on_match_ended(winner_id: int) -> void:
	_ui.show_match_end(winner_id)
	# Wait for rematch input
	await get_tree().create_timer(1.0).timeout
	while true:
		if Input.is_action_pressed("ui_accept") or Input.is_key_pressed(KEY_ENTER):
			get_tree().reload_current_scene()
			return
		await get_tree().process_frame

func _on_health_changed(player_id: int, new_health: int, max_health: int) -> void:
	_ui.update_health(player_id, new_health, max_health)

func _on_flow_changed(player_id: int, new_value: int, max_value: int) -> void:
	_ui.update_flow(player_id, new_value, max_value)

func _on_fighter_ko(player_id: int) -> void:
	shake(12.0)
	# Slow-mo on final KO: 0.2x speed for 20 frames per spec
	CombatResolver._apply_slowmo(20, 0.2)
	# Report the KO to GameManager
	GameManager.report_knockout(player_id)

func _on_state_changed(_new_state: String) -> void:
	pass

func _on_counter_hit(_attacker: Node, _defender: Node, _frame: FrameData) -> void:
	# Spec: slow-motion (0.3x) for 8 frames on counter-hit
	CombatResolver._apply_slowmo(8, 0.3)
