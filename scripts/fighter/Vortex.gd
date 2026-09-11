@tool
class_name Vortex
extends Fighter

## Vortex — Power / Spin specialist. Big damage, space control via spin range.

func _ready() -> void:
	fighter_color = Color(0.3, 0.5, 1.0)  # cool blue
	walk_speed = 180.0  # slower
	super._ready()

func _register_moves() -> void:
	moves = {
		&"light": _make_fd("Jab tap", 5, 3, 8, 30, 10, 10, false),
		&"medium": _make_fd("Knee drop", 9, 4, 14, 60, 14, 12, false, 2),
		&"heavy": _make_fd("Windmill sweep", 14, 5, 20, 110, 18, 16, true, 0,
			{"knockback_x": 300, "causes_knockdown": true}),
		&"throw": _make_fd("Spin shove", 6, 2, 12, 80, 16, 14, false, 0,
			{"type": "throw", "knockback_x": 350}),
		# Specials
		&"flare_launch": _make_fd("Flare Launch", 10, 6, 18, 90, 16, 14, false, 1,
			{"type": "special", "allow_multi_hit": true, "knockback_x": 250, "hitbox_offset": Vector2(60, -10), "hitbox_size": Vector2(80, 50)}),
		&"airflare": _make_fd("Airflare", 6, 8, 24, 70, 14, 12, false, 0,
			{"type": "special", "is_invincible": true, "knockback_x": 150, "knockback_y": -200}),
		&"headspin": _make_fd("Headspin", 18, 4, 22, 120, 20, 16, true, 0,
			{"type": "special", "is_overhead": true, "causes_knockdown": true, "knockback_x": 350}),
		# EX versions (cost 1 flow)
		&"flare_launch_ex": _make_fd("Flare Launch EX", 8, 8, 16, 130, 18, 16, false, 0,
			{"type": "special", "flow_cost": 1, "allow_multi_hit": true, "knockback_x": 300, "hitbox_offset": Vector2(70, -10), "hitbox_size": Vector2(100, 60)}),
		# Super (costs full meter)
		&"black_hole": _make_fd("Black Hole", 12, 10, 30, 300, 24, 20, false, 0,
			{"type": "super", "is_invincible": true, "flow_cost": 3, "knockback_x": 400, "causes_knockdown": true,
			 "hitbox_offset": Vector2(80, -30), "hitbox_size": Vector2(120, 120), "hitstop_frames": 10, "screenshake_amount": 10}),
	}

func _get_motion_for_move(move_name: String) -> Array[int]:
	match move_name:
		"flare_launch", "flare_launch_ex":
			return [2, 3, 6]  # quarter-circle forward
		"airflare":
			return [2, 1, 4]  # quarter-circle back
		"headspin":
			return [6, 2, 3]  # dragon punch-ish
		"black_hole":
			return [2, 3, 6, 2, 3, 6]  # double QCF for super
		_:
			return []

## Factory helper to build FrameData with sensible defaults.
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
