extends Node

## Resolves hitbox vs hurtbox overlaps. Applies damage, hitstun, knockback,
## hitstop, screenshake, and flow. Called by Hitbox nodes.

signal hit_connected(attacker: Node, defender: Node, frame: FrameData, is_blocked: bool)
signal counter_hit(attacker: Node, defender: Node, frame: FrameData)

# Track which (hitbox, defender) pairs already connected so one active window
# doesn't multi-hit unless the move allows it.
var _connected_pairs: Array[Dictionary] = []

var _hitstop_remaining: float = 0.0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS

var _slowmo_timer: float = 0.0
var _slowmo_active: bool = false

func _process(delta: float) -> void:
	if _hitstop_remaining > 0.0:
		_hitstop_remaining -= delta
		if _hitstop_remaining <= 0.0:
			if not _slowmo_active:
				Engine.time_scale = 1.0
			_hitstop_remaining = 0.0
	if _slowmo_active:
		_slowmo_timer -= delta
		if _slowmo_timer <= 0.0:
			_slowmo_active = false
			Engine.time_scale = 1.0
	_cleanup_pairs()

## Apply hitstop — freezes the game briefly for impact.
func apply_hitstop(frames: int) -> void:
	if frames <= 0:
		return
	_hitstop_remaining = maxf(_hitstop_remaining, frames / 60.0)
	Engine.time_scale = 0.0001  # near-freeze; we restore it via timer

## Apply slow-motion effect (for counter-hit and KO emphasis)
func _apply_slowmo(frames: int, scale: float) -> void:
	_slowmo_active = true
	_slowmo_timer = frames / 60.0
	Engine.time_scale = scale

## Called by a Hitbox when overlapping a Hurtbox.
func resolve_hit(hitbox: Area2D, hurtbox: Area2D, frame: FrameData) -> void:
	var attacker: Node = _find_fighter(hitbox)
	var defender: Fighter = hurtbox.get_parent() as Fighter
	if attacker == null or defender == null:
		return
	if attacker == defender:
		return

	# Prevent multi-hit from the same move unless allowed
	var pair_key: String = "%s_%s" % [hitbox.get_instance_id(), defender.get_instance_id()]
	if not frame.allow_multi_hit:
		for p in _connected_pairs:
			if p.key == pair_key:
				return

	# Check if defender is parrying
	var is_parried := false
	if defender.is_parrying():
		is_parried = true

	# Check if defender is blocking correctly
	var is_blocked := false
	if not is_parried and defender.is_blocking():
		is_blocked = defender.is_block_valid(frame)

	# Counter hit: defender is in startup of their own move
	var is_counter := defender.is_in_startup()

	_connected_pairs.append({"key": pair_key, "frame": Engine.get_physics_frames()})

	# Handle parry — no damage, reward defender
	if is_parried:
		apply_hitstop(max(frame.hitstop_frames, 6))
		defender.defend_parry(attacker)
		hit_connected.emit(attacker, defender, frame, false)
		return

	# Apply hitstop
	apply_hitstop(frame.hitstop_frames)

	# Screenshake
	attacker.request_screenshake(frame.screenshake_amount)

	# Hit flash
	defender.flash_hit()

	# Compute damage/stun/knockback
	var kb := Vector2(frame.knockback_x * attacker.get_facing_direction(), frame.knockback_y)
	var stun: int = frame.hitstun_frames if not is_blocked else frame.blockstun_frames
	var dmg: float = frame.damage if not is_blocked else frame.chip_damage

	if is_counter:
		stun = int(stun * 1.5)
		dmg *= 1.25

	defender.receive_hit(dmg, stun, kb, frame.causes_knockdown, is_blocked)

	# Slow-motion on counter-hit (spec: 0.3x for 8 frames)
	if is_counter:
		_apply_slowmo(8, 0.3)

	# Flow & game manager bookkeeping
	var attacker_id: int = attacker.get_player_id()
	var is_repeat: bool = GameManager.is_move_repeated(attacker_id)
	if not is_blocked:
		GameManager.on_hit_landed(attacker_id, frame.move_name, frame.flow_gain, is_repeat)
	else:
		# Still register move use for anti-mash tracking
		pass
	GameManager.register_move_use(attacker_id, frame.move_name)

	if not is_blocked:
		var defender_id: int = defender.get_player_id()
		GameManager.on_hit_taken(defender_id)

	hit_connected.emit(attacker, defender, frame, is_blocked)
	if is_counter:
		counter_hit.emit(attacker, defender, frame)

## Walk up the tree to find the Fighter ancestor.
func _find_fighter(node: Node) -> Fighter:
	var current: Node = node
	while current:
		if current is Fighter:
			return current
		current = current.get_parent()
	return null

## Clean up stale pair records.
func _cleanup_pairs() -> void:
	var current: int = Engine.get_physics_frames()
	_connected_pairs = _connected_pairs.filter(func(p: Dictionary) -> bool:
		return (current - p.frame) < 30
	)
