class_name Fighter
extends CharacterBody2D

## Base fighter class. Handles state machine, physics, health, and move execution.
## Subclassed per-character (Vortex, Minx) which supply the move set.

signal health_changed(player_id: int, new_health: int, max_health: int)
signal fighter_ko(player_id: int)
signal state_changed(new_state: String)
signal move_started(move_name: StringName)
signal move_ended(move_name: StringName)

@export var player_id: int = 0
@export var max_health: float = 1000.0
@export var walk_speed: float = 200.0
@export var dash_speed: float = 500.0
@export var jump_velocity: float = -600.0
@export var gravity: float = 1800.0
@export var fighter_color: Color = Color.WHITE

var health: float
var facing: int = 1  # 1 = right, -1 = left
var opponent: Fighter = null

# State machine
enum State {
	IDLE, WALK, CROUCH, JUMP, DASH,
	ATTACK, BLOCK, PARRY,
	HITSTUN, BLOCKSTUN, KNOCKDOWN, WAKEUP,
	THROW, THROWN,
	WIN, LOSE, INTRO
}
var current_state: State = State.INTRO
var previous_state: State = State.INTRO

# Move execution
var _active_move_name: StringName = &""
var _move_frame: int = 0
var _move_phase: StringName = &""  # startup, active, recovery

# Status flags
var _is_blocking: bool = false
var _stun_frames: int = 0
var _invincible: bool = false
var _grounded: bool = true
var _knockdown_timer: float = 0.0
var _wakeup_timer: float = 0.0
var _dash_timer: float = 0.0  # double-tap detection
var _last_tap_direction: int = 0
var _dash_invuln: bool = false
const KNOCKDOWN_DURATION := 0.8  # seconds
const WAKEUP_DURATION := 0.3  # seconds
const DASH_WINDOW := 0.18  # seconds for double-tap detection
const DASH_INVULN_FRAMES := 4  # invuln frames on backdash
const DASH_SPEED := 500.0
const DASH_DURATION := 0.2  # seconds

# Move registry — populated by subclass
var moves: Dictionary = {}  # move_name -> FrameData

# Node refs
@onready var _hurtbox: Area2D = %Hurtbox
@onready var _hitbox_holder: Node2D = %HitboxHolder
@onready var _sprite: Sprite2D = %Sprite2D
@onready var _shadow: Sprite2D = %Shadow
@onready var _anim_player: AnimationPlayer = %AnimationPlayer

var _stage_bounds: Vector2 = Vector2(500, 0)
var ai_controlled: bool = false  # when true, skip real input tracking

func _ready() -> void:
	health = max_health
	add_to_group("fighter")
	_setup_greybox()
	_register_moves()
	# Face center by default (P1 faces right, P2 faces left)
	facing = 1 if player_id == 0 else -1
	_setup_collision_layers()
	# Face opponent if available
	_face_opponent()

func _setup_greybox() -> void:
	# Greybox: a colored rectangle stand-in. Art pass replaces $Sprite2D texture.
	var img := Image.create(48, 96, false, Image.FORMAT_RGBA8)
	img.fill(fighter_color)
	_sprite.texture = ImageTexture.create_from_image(img)
	var shadow_img := Image.create(64, 12, false, Image.FORMAT_RGBA8)
	shadow_img.fill(Color(0, 0, 0, 0.3))
	_shadow.texture = ImageTexture.create_from_image(shadow_img)
	_shadow.position = Vector2(0, 48)

func _setup_collision_layers() -> void:
	# Fighter body: collide with World layer (1) for floor and walls
	set_collision_layer_value(1, true)  # fighter is on world layer
	set_collision_mask_value(1, true)   # detect world (floor)
	# Also collide with other fighter's body to prevent overlap
	set_collision_mask_value(1, true)
	# Hurtbox uses layer 2 (P1) or 4 (P2)
	var hurtbox_layer: int = 2 if player_id == 0 else 4
	_hurtbox.collision_layer = 0
	_hurtbox.collision_mask = 0  # hurtbox doesn't detect, it gets detected
	_hurtbox.set_collision_layer_value(hurtbox_layer, true)
	_hurtbox.monitorable = true
	_hurtbox.monitoring = not _invincible

## OVERRIDE in subclass: populate `moves` dictionary with FrameData resources.
func _register_moves() -> void:
	pass

func _physics_process(delta: float) -> void:
	# Tick down stun
	if _stun_frames > 0:
		_stun_frames -= 1
		if _stun_frames == 0 and current_state in [State.HITSTUN, State.BLOCKSTUN]:
			_transition_to(State.IDLE)

	# Tick down move frames
	if current_state == State.ATTACK:
		_tick_move()

	# Tick throw animation (attacker)
	if current_state == State.THROW:
		_tick_throw()

	# Tick parry window
	if current_state == State.PARRY:
		_tick_parry()

	# Tick throw tech window
	if current_state == State.THROWN:
		_tick_throw_tech()

	# Tick knockdown / wakeup timers
	if current_state == State.KNOCKDOWN:
		_knockdown_timer -= delta
		if _knockdown_timer <= 0.0:
			_transition_to(State.WAKEUP)
			_wakeup_timer = WAKEUP_DURATION
	elif current_state == State.WAKEUP:
		_wakeup_timer -= delta
		if _wakeup_timer <= 0.0:
			_transition_to(State.IDLE)

	# State-specific physics
	match current_state:
		State.IDLE, State.WALK, State.CROUCH:
			_ground_physics(delta)
		State.BLOCK:
			_block_physics(delta)
		State.JUMP:
			_air_physics(delta)
		State.DASH:
			_dash_physics(delta)
		State.HITSTUN, State.BLOCKSTUN, State.THROWN:
			_apply_knockback_decay(delta)
		State.KNOCKDOWN:
			_apply_knockback_decay(delta)

	# Gravity when airborne (not during knockdown which has its own arc)
	if not _grounded and current_state not in [State.HITSTUN, State.BLOCKSTUN, State.KNOCKDOWN]:
		velocity.y += gravity * delta

	move_and_slide()
	var was_grounded := _grounded
	_grounded = is_on_floor()
	if _grounded and not was_grounded and current_state == State.JUMP:
		_transition_to(State.IDLE)

	_clamp_to_stage()
	_update_input_tracking()
	_update_sprite()
	# Always face opponent during neutral states
	if current_state in [State.IDLE, State.WALK, State.BLOCK, State.CROUCH, State.INTRO]:
		_face_opponent()

# ─── PHYSICS HELPERS ───

func _ground_physics(delta: float) -> void:
	var dir := _get_input_direction()
	# Tick dash timer
	if _dash_timer > 0.0:
		_dash_timer -= delta

	if _get_jump_input():
		velocity.y = jump_velocity
		_transition_to(State.JUMP)
		return

	var want_block := _wants_block()
	if want_block:
		_transition_to(State.BLOCK)
		return

	# Check for dash (double-tap forward or back)
	if dir.x != 0 and _try_dash(dir.x):
		return

	if dir.x != 0:
		velocity.x = dir.x * walk_speed
		if current_state == State.IDLE:
			_transition_to(State.WALK)
		_face_opponent()
	else:
		velocity.x = move_toward(velocity.x, 0, walk_speed * 4.0 * delta)
		if current_state == State.WALK and abs(velocity.x) < 10:
			_transition_to(State.IDLE)

	if dir.y > 0:
		if current_state != State.CROUCH:
			_transition_to(State.CROUCH)
		_hurtbox.set_extents(Vector2(48, 50))
	else:
		_hurtbox.set_extents(Vector2(48, 96))

	_check_attack_input()

func _air_physics(delta: float) -> void:
	var dir := _get_input_direction()
	velocity.x = dir.x * walk_speed
	_check_attack_input()

func _block_physics(_delta: float) -> void:
	# Check for pushblock (press special while blocking)
	if InputBuffer.is_just_pressed(player_id, "btn_special"):
		_try_pushblock()
	# Check if still holding block
	if not _wants_block():
		_transition_to(State.IDLE)
	# Allow canceling block into attacks
	_check_attack_input()

func _try_dash(dir_x: float) -> bool:
	# dir_x is relative to player input (not facing)
	# Forward = same direction as facing, back = opposite
	var input_dir: int = sign(dir_x) as int
	if input_dir == 0:
		return false

	if _dash_timer > 0.0 and input_dir == _last_tap_direction:
		# Double-tap detected — DASH!
		_dash_timer = 0.0
		_last_tap_direction = 0
		# Determine if forward or back dash
		var is_backdash: bool = (input_dir != facing)
		_start_dash(input_dir, is_backdash)
		return true
	else:
		_dash_timer = DASH_WINDOW
		_last_tap_direction = input_dir
		return false

func _start_dash(direction: int, is_back: bool) -> void:
	_transition_to(State.DASH)
	velocity.x = direction * DASH_SPEED
	# Backdash grants brief invulnerability
	if is_back:
		_dash_invuln = true
		_invincible = true
		_hurtbox.monitoring = false
	_dash_duration_timer = DASH_DURATION

var _dash_duration_timer: float = 0.0

func _dash_physics(delta: float) -> void:
	_dash_duration_timer -= delta
	if _dash_invuln and _dash_duration_timer <= (DASH_DURATION - DASH_INVULN_FRAMES / 60.0):
		_dash_invuln = false
		_invincible = false
		_hurtbox.monitoring = true
	if _dash_duration_timer <= 0.0:
		_dash_invuln = false
		_invincible = false
		_hurtbox.monitoring = true
		_transition_to(State.IDLE)
	velocity.x = move_toward(velocity.x, 0, 800.0 * delta)
	if abs(velocity.x) < 50 and current_state == State.DASH:
		_transition_to(State.IDLE)

func _apply_knockback_decay(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 600.0 * delta)
	velocity.y += gravity * delta

# ─── STATE MACHINE ───

func _transition_to(new_state: State) -> void:
	if current_state == new_state:
		return
	previous_state = current_state
	current_state = new_state
	state_changed.emit(State.keys()[new_state])
	match new_state:
		State.BLOCK:
			_is_blocking = true
			velocity.x = 0
		State.IDLE:
			_is_blocking = false
		State.CROUCH:
			_is_blocking = false
		State.KNOCKDOWN:
			_invincible = true
			_hurtbox.monitoring = false
			_knockdown_timer = KNOCKDOWN_DURATION
		State.WAKEUP:
			_invincible = true
			_hurtbox.monitoring = true
			_wakeup_timer = WAKEUP_DURATION
		State.WIN:
			velocity = Vector2.ZERO
		State.LOSE:
			velocity = Vector2.ZERO
		State.THROWN:
			_is_blocking = false
			_invincible = true
			_hurtbox.monitoring = false
		State.THROW:
			_is_blocking = false
			_deactivate_hitbox()

# ─── ATTACKS ───

func _check_attack_input() -> void:
	# Can't act during THROWN state (except throw tech)
	if current_state == State.THROWN:
		if InputBuffer.is_just_pressed(player_id, "btn_throw"):
			_try_throw_tech()
		return
	# Can't start new actions during THROW animation
	if current_state == State.THROW:
		return
	if _try_special_move():
		return
	if InputBuffer.is_just_pressed(player_id, "btn_light"):
		_start_move(&"light")
	elif InputBuffer.is_just_pressed(player_id, "btn_medium"):
		_start_move(&"medium")
	elif InputBuffer.is_just_pressed(player_id, "btn_heavy"):
		_start_move(&"heavy")
	elif InputBuffer.is_just_pressed(player_id, "btn_special"):
		_start_move(&"special")
	elif InputBuffer.is_just_pressed(player_id, "btn_throw"):
		_try_throw()
	elif InputBuffer.is_just_pressed(player_id, "btn_parry"):
		_try_parry()

func _try_special_move() -> bool:
	# Collect all matching specials/supers for the detected motion
	var candidates: Array[Dictionary] = []  # [{name: StringName, fd: FrameData}]
	for move_name: StringName in moves:
		var fd: FrameData = moves[move_name]
		if fd.type != "special" and fd.type != "super":
			continue
		var motion := _get_motion_for_move(String(move_name))
		if motion.is_empty():
			continue
		if InputBuffer.detect_motion(player_id, motion, "btn_special"):
			candidates.append({"name": move_name, "fd": fd})
	if candidates.is_empty():
		return false
	# Priority: Super (if can afford) > EX (if can afford) > Normal
	for c in candidates:
		if c.fd.type == "super" and c.fd.flow_cost > 0:
			if GameManager.try_spend_flow(player_id, c.fd.flow_cost):
				_start_move(c.name)
				return true
	for c in candidates:
		if c.fd.flow_cost > 0:  # EX move
			if GameManager.try_spend_flow(player_id, c.fd.flow_cost):
				_start_move(c.name)
				return true
	# Fall back to normal (no flow cost)
	for c in candidates:
		if c.fd.flow_cost == 0:
			_start_move(c.name)
			return true
	return false

## OVERRIDE in subclass: return numpad motion array for a named special.
func _get_motion_for_move(_move_name: String) -> Array[int]:
	return []

func _start_move(move_name: StringName) -> void:
	if not moves.has(move_name):
		return
	if current_state == State.ATTACK and not _can_cancel_into(move_name):
		return
	if current_state in [State.HITSTUN, State.BLOCKSTUN, State.THROWN, State.KNOCKDOWN, State.WAKEUP, State.THROW]:
		return
	var fd: FrameData = moves[move_name]
	_active_move_name = move_name
	_move_frame = 0
	_move_phase = &"startup"
	_transition_to(State.ATTACK)
	move_started.emit(move_name)
	_invincible = fd.is_invincible
	if _invincible:
		_hurtbox.monitoring = false
	_configure_hitbox(fd)

func _tick_move() -> void:
	var fd: FrameData = moves[_active_move_name]
	_move_frame += 1
	if _move_frame <= fd.startup_frames:
		_move_phase = &"startup"
		_deactivate_hitbox()
	elif _move_frame <= fd.startup_frames + fd.active_frames:
		_move_phase = &"active"
		_activate_hitbox()
	else:
		_move_phase = &"recovery"
		_deactivate_hitbox()
	if _move_frame >= fd.total_frames:
		_end_move()

func _end_move() -> void:
	_deactivate_hitbox()
	_invincible = false
	_hurtbox.monitoring = true
	var finished := _active_move_name
	_active_move_name = &""
	_move_frame = 0
	_move_phase = &""
	move_ended.emit(finished)
	_transition_to(State.IDLE)

func _can_cancel_into(target_move: StringName) -> bool:
	if _active_move_name == &"" or not moves.has(_active_move_name):
		return false
	var fd: FrameData = moves[_active_move_name]
	if not fd.cancelable:
		return false
	return target_move in fd.cancel_into

# ─── HITBOX ───

func _configure_hitbox(fd: FrameData) -> void:
	var hitbox: Area2D
	if _hitbox_holder.has_node("ActiveHitbox"):
		hitbox = _hitbox_holder.get_node("ActiveHitbox")
	else:
		hitbox = Area2D.new()
		hitbox.name = "ActiveHitbox"
		hitbox.set_script(preload("res://scripts/combat/Hitbox.gd"))
		_hitbox_holder.add_child(hitbox)
		var cs := CollisionShape2D.new()
		cs.name = "Collision"
		hitbox.add_child(cs)
		hitbox.area_entered.connect(_on_hitbox_area_entered.bind(hitbox))
	# Hitbox: layer 3 (P1) or 5 (P2), detects opponent's hurtbox
	var hitbox_layer: int = 3 if player_id == 0 else 5
	var opponent_hurtbox_layer: int = 4 if player_id == 0 else 2
	hitbox.collision_layer = 0
	hitbox.collision_mask = 0
	hitbox.set_collision_layer_value(hitbox_layer, true)
	hitbox.set_collision_mask_value(opponent_hurtbox_layer, true)
	hitbox.monitorable = true
	hitbox.position = Vector2(fd.hitbox_offset.x * facing, fd.hitbox_offset.y)
	var col: RectangleShape2D
	if hitbox.get_node("Collision").shape:
		col = hitbox.get_node("Collision").shape
	else:
		col = RectangleShape2D.new()
	col.size = fd.hitbox_size
	hitbox.get_node("Collision").shape = col
	hitbox.frame_data = fd
	hitbox.set_fighter(self)
	hitbox.monitoring = false

func _on_hitbox_area_entered(area: Area2D, hitbox: Area2D) -> void:
	if hitbox.frame_data:
		CombatResolver.resolve_hit(hitbox, area, hitbox.frame_data)

func _activate_hitbox() -> void:
	if _hitbox_holder.has_node("ActiveHitbox"):
		var hitbox: Area2D = _hitbox_holder.get_node("ActiveHitbox")
		var fd: FrameData = moves[_active_move_name]
		hitbox.position = Vector2(fd.hitbox_offset.x * facing, fd.hitbox_offset.y)
		hitbox.monitoring = true

func _deactivate_hitbox() -> void:
	if _hitbox_holder.has_node("ActiveHitbox"):
		_hitbox_holder.get_node("ActiveHitbox").monitoring = false

# ─── RECEIVING HITS ───

func receive_hit(damage: float, stun_frames: int, knockback: Vector2,
		knockdown: bool, is_blocked: bool) -> void:
	if _invincible and not is_blocked:
		return
	health = max(0.0, health - damage)
	health_changed.emit(player_id, int(health), int(max_health))
	if is_blocked:
		_transition_to(State.BLOCKSTUN)
		_stun_frames = stun_frames
		velocity.x = knockback.x * 0.3
	else:
		_transition_to(State.HITSTUN)
		_stun_frames = stun_frames
		velocity = knockback
		if knockdown:
			_transition_to(State.KNOCKDOWN)
			_grounded = false
	if health <= 0.0:
		_ko()

func _ko() -> void:
	_transition_to(State.LOSE)
	fighter_ko.emit(player_id)
	_deactivate_hitbox()

# ─── DEFENSE QUERIES ───

func is_blocking() -> bool:
	# Can only block when grounded and holding back
	if not _grounded:
		return false
	return _is_blocking and current_state in [State.BLOCK, State.CROUCH]

func is_parrying() -> bool:
	return _parry_active and current_state == State.PARRY

func is_block_valid(frame: FrameData) -> bool:
	if frame.is_overhead and current_state == State.CROUCH:
		return false
	if frame.is_low and current_state == State.BLOCK and _get_input_direction().y <= 0:
		return false
	return true

func is_in_startup() -> bool:
	return current_state == State.ATTACK and _move_phase == &"startup"

signal parry_success(defender: Fighter)
var _parry_active: bool = false
var _parry_frame_count: int = 0
const PARRY_DURATION_FRAMES: int = 6  # exactly 6 frames per spec

func _tick_parry() -> void:
	_parry_frame_count += 1
	if _parry_frame_count >= PARRY_DURATION_FRAMES:
		_parry_active = false
		if current_state == State.PARRY:
			_transition_to(State.IDLE)

## Called by CombatResolver when an attack is parried.
func defend_parry(attacker: Fighter) -> void:
	if not _parry_active:
		return
	_parry_active = false
	# Reward: full flow + stagger opponent
	GameManager.flow[player_id] = min(GameManager.MAX_FLOW, GameManager.flow[player_id] + 2)
	GameManager.flow_changed.emit(player_id, GameManager.flow[player_id], GameManager.MAX_FLOW)
	# Stagger the attacker (push them back)
	attacker._stun_frames = 24
	attacker._transition_to(State.HITSTUN)
	attacker.velocity.x = -attacker.facing * 250.0
	parry_success.emit(self)
	_transition_to(State.IDLE)

# ─── THROW ───

signal throw_tech(attacker: Fighter, defender: Fighter)

var _throw_tech_window: int = 8  # frames to tech a throw
var _throw_tech_counter: int = 0

func _try_throw() -> void:
	if opponent == null:
		return
	if opponent.current_state in [State.KNOCKDOWN, State.WAKEUP, State.THROWN, State.THROW]:
		return
	var dist := global_position.distance_to(opponent.global_position)
	if dist > 80:
		return
	# Command grab: beats block, doesn't use hitbox/hurtbox
	# Cannot throw opponent who is invincible
	if opponent._invincible:
		return
	# Put opponent in THROWN state and start throw animation
	opponent._be_thrown(self)
	_transition_to(State.THROW)
	_active_move_name = &"throw"
	_move_frame = 0
	_move_phase = &"startup"

func _be_thrown(attacker: Fighter) -> void:
	_transition_to(State.THROWN)
	_throw_tech_counter = _throw_tech_window
	# Push away from attacker
	velocity.x = -facing * 100.0

func _try_throw_tech() -> void:
	if current_state != State.THROWN:
		return
	if _throw_tech_counter <= 0:
		return
	# Tech successful — both fighters bounce off
	_transition_to(State.IDLE)
	velocity.x = -facing * 150.0
	if opponent:
		opponent._transition_to(State.IDLE)
		opponent.velocity.x = opponent.facing * 150.0
	throw_tech.emit(opponent, self)

func _tick_throw() -> void:
	# Attacker's throw animation tick
	_move_frame += 1
	var throw_fd: FrameData = moves[&"throw"]
	if throw_fd and _move_frame >= throw_fd.total_frames:
		# Throw animation complete
		_active_move_name = &""
		_move_frame = 0
		_move_phase = &""
		_transition_to(State.IDLE)

func _tick_throw_tech() -> void:
	if current_state == State.THROWN:
		_throw_tech_counter -= 1
		if _throw_tech_counter <= 0:
			# Throw connects fully after tech window expires
			if opponent and opponent.moves.has(&"throw"):
				var throw_fd: FrameData = opponent.moves[&"throw"]
				receive_hit(throw_fd.damage, throw_fd.hitstun_frames,
					Vector2(throw_fd.knockback_x * -facing, throw_fd.knockback_y),
					throw_fd.causes_knockdown, false)

# ─── PARRY ───

func _try_parry() -> void:
	if not _grounded:
		return
	if current_state in [State.HITSTUN, State.BLOCKSTUN, State.THROWN, State.KNOCKDOWN, State.WAKEUP, State.ATTACK]:
		return
	_transition_to(State.PARRY)
	_parry_active = true
	_parry_frame_count = 0

# ─── PUSH BLOCK ───

const PUSH_BLOCK_COST := 1  # 1 flow segment (round up from 0.5 since we use ints)
const PUSH_BLOCK_DISTANCE := 150.0

func _try_pushblock() -> void:
	if current_state != State.BLOCK and current_state != State.BLOCKSTUN:
		return
	if GameManager.flow[player_id] < PUSH_BLOCK_COST:
		return
	GameManager.try_spend_flow(player_id, PUSH_BLOCK_COST)
	# Push both fighters apart
	var away_dir: int = -facing  # away from opponent
	velocity.x = away_dir * PUSH_BLOCK_DISTANCE
	if opponent:
		opponent.velocity.x = facing * PUSH_BLOCK_DISTANCE * 0.7
	_transition_to(State.IDLE)

# ─── INPUT HELPERS ───

func _get_input_direction() -> Vector2:
	var x := 0.0
	var y := 0.0
	if InputBuffer.is_pressed(player_id, "move_left"):  x -= 1.0
	if InputBuffer.is_pressed(player_id, "move_right"): x += 1.0
	if InputBuffer.is_pressed(player_id, "move_up"):    y -= 1.0
	if InputBuffer.is_pressed(player_id, "move_down"):  y += 1.0
	return Vector2(x, y)

func _get_jump_input() -> bool:
	return InputBuffer.is_just_pressed(player_id, "move_up") and _grounded

func _wants_block() -> bool:
	if opponent == null or not _grounded:
		return false
	var away_dir: int = sign(opponent.global_position.x - global_position.x) as int
	var holding_away: bool = (away_dir > 0 and InputBuffer.is_pressed(player_id, "move_left")) or \
							 (away_dir < 0 and InputBuffer.is_pressed(player_id, "move_right"))
	return holding_away

func _face_opponent() -> void:
	if opponent == null:
		return
	var new_facing: int = sign(opponent.global_position.x - global_position.x) as int
	if new_facing != 0:
		facing = new_facing
		InputBuffer.set_facing(player_id,
			InputBuffer.Facing.RIGHT if facing > 0 else InputBuffer.Facing.LEFT)

func get_facing_direction() -> int:
	return facing

func _clamp_to_stage() -> void:
	# Clamp within stage bounds (walls provide collision as backup)
	position.x = clamp(position.x, -_stage_bounds.x + 24, _stage_bounds.x - 24)

# ─── VISUALS ───

func _update_sprite() -> void:
	_sprite.flip_h = (facing < 0)

func flash_hit() -> void:
	_sprite.modulate = Color.WHITE
	# Spec: flash white for 3 frames
	await get_tree().create_timer(3.0 / 60.0).timeout
	_sprite.modulate = fighter_color

func request_screenshake(amount: float) -> void:
	var stage := get_tree().get_first_node_in_group("stage")
	if stage and stage.has_method("shake"):
		stage.shake(amount)

# ─── INPUT TRACKING ───

func _update_input_tracking() -> void:
	if ai_controlled:
		return  # AI feeds inputs directly to InputBuffer
	var dir := _get_input_direction()
	var pressed := PackedStringArray()
	for a in ["move_left", "move_right", "move_up", "move_down",
			  "btn_light", "btn_medium", "btn_heavy", "btn_special", "btn_throw", "btn_parry"]:
		if Input.is_action_pressed(a):
			pressed.append(a)
	InputBuffer.update(player_id, dir, pressed, Engine.get_physics_frames())

# ─── PUBLIC ───

func reset_for_round() -> void:
	health = max_health
	_transition_to(State.INTRO)
	_stun_frames = 0
	_invincible = false
	_is_blocking = false
	velocity = Vector2.ZERO
	_deactivate_hitbox()
	_active_move_name = &""
	_move_frame = 0
	_move_phase = &""
	_parry_active = false
	_parry_frame_count = 0
	_throw_tech_counter = 0
	_dash_timer = 0.0
	_last_tap_direction = 0
	_dash_invuln = false
	_hurtbox.monitoring = true

func get_player_id() -> int:
	return player_id

func set_opponent(other: Fighter) -> void:
	opponent = other

func set_stage_bounds(bounds: Vector2) -> void:
	_stage_bounds = bounds
