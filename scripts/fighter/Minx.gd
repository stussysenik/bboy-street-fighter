@tool
class_name Minx
extends Fighter

## Minx — Toprock / Rushdown specialist. Fast, flow-building, tricky angles.

func _ready() -> void:
	fighter_color = Color(1.0, 0.4, 0.2)  # warm red/orange
	walk_speed = 230.0  # faster
	super._ready()

func _register_moves() -> void:
	moves = {
		&"light": _make_fd("Quick tap", 4, 3, 7, 25, 10, 9, false, 1,
			{"hitbox_size": Vector2(40, 30)}),
		&"medium": _make_fd("Salsa step kick", 8, 4, 12, 50, 13, 11, false, 1,
			{"hitbox_offset": Vector2(50, -10)}),
		&"heavy": _make_fd("Cross-step sweep", 12, 5, 16, 80, 15, 13, false, 0,
			{"knockback_x": 250, "causes_knockdown": true}),
		&"throw": _make_fd("Freeze shove", 5, 2, 10, 60, 14, 12, false, 0,
			{"type": "throw", "knockback_x": 300}),
		# Specials
		&"thread_needle": _make_fd("Thread Needle", 8, 6, 16, 70, 14, 12, false, 1,
			{"type": "special", "is_low": true, "knockback_x": 200,
			 "hitbox_offset": Vector2(55, 10), "hitbox_size": Vector2(70, 25)}),
		&"cartwheel": _make_fd("Cartwheel", 7, 5, 18, 60, 12, 10, false, 1,
			{"type": "special", "knockback_x": 180, "is_invincible": false}),
		&"chicken_wing": _make_fd("Chicken Wing", 10, 4, 14, 75, 14, 14, false, 1,
			{"type": "special", "knockback_x": 150}),  # plus on block (close range)
		# EX versions
		&"thread_needle_ex": _make_fd("Thread Needle EX", 6, 8, 14, 110, 16, 14, false, 0,
			{"type": "special", "flow_cost": 1, "is_low": true, "knockback_x": 250,
			 "hitbox_offset": Vector2(60, 10), "hitbox_size": Vector2(90, 30)}),
		# Super
		&"cypher_queen": _make_fd("Cypher Queen", 10, 12, 26, 250, 22, 18, false, 0,
			{"type": "super", "is_invincible": true, "flow_cost": 3, "knockback_x": 350,
			 "causes_knockdown": true, "allow_multi_hit": true, "hitbox_offset": Vector2(60, -20),
			 "hitbox_size": Vector2(100, 80), "hitstop_frames": 8, "screenshake_amount": 8}),
	}

func _get_motion_for_move(move_name: String) -> Array[int]:
	match move_name:
		"thread_needle", "thread_needle_ex":
			return [2, 3, 6]  # QCF
		"cartwheel":
			return [2, 1, 4]  # QCB
		"chicken_wing":
			return [6, 2, 3]  # DP-ish
		"cypher_queen":
			return [2, 3, 6, 2, 3, 6]  # double QCF
		_:
			return []

func _make_fd(name: String, startup: int, active: int, recovery: int,
		dmg: float, hitstun: int, blockstun: int, low: bool, flow_gain: int = 0,
		overrides: Dictionary = {}) -> FrameData:
	var fd := FrameData.new()
	fd.move_name = name
	fd.display_name = name
	fd.startup_frames = startup
	fd.active_frames = active
	fd.recovery_frames = recovery
	fd.damage = dmg
	fd.chip_damage = dmg * 0.1  # 10% chip damage on block
	fd.hitstun_frames = hitstun
	fd.blockstun_frames = blockstun
	fd.is_low = low
	fd.flow_gain = flow_gain
	fd.hitstop_frames = int(clamp(startup / 3, 3, 10))
	fd.screenshake_amount = clampf(dmg / 30.0, 2.0, 12.0)
	fd.hitbox_offset = Vector2(40, -20)
	fd.hitbox_size = Vector2(50, 40)
	for key: String in overrides:
		if key in fd:
			fd.set(key, overrides[key])
	return fd
