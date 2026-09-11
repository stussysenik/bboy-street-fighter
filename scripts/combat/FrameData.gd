class_name FrameData
extends Resource

## All the numbers that define a move. Lives in a .tres resource file,
## not in code — this is the balance/support layer. Tweak these, not scripts.

@export var move_name: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""

## Timing (in frames at 60fps)
@export var startup_frames: int = 6     # before hitbox is active
@export var active_frames: int = 3      # hitbox live
@export var recovery_frames: int = 10   # after hitbox, vulnerable

## Damage & scaling
@export var damage: float = 50.0
@export var chip_damage: float = 0.0    # damage on block (0 = no chip by default)
@export var hitstun_frames: int = 12    # opponent freeze when hit
@export var blockstun_frames: int = 8   # opponent freeze when blocked

## Knockback
@export var knockback_x: float = 200.0
@export var knockback_y: float = 0.0
@export var causes_knockdown: bool = false

## Hit feedback (the "feel")
@export var hitstop_frames: int = 4     # both fighters freeze on contact
@export var screenshake_amount: float = 3.0
@export var hit_flash: bool = true

## Flow meter
@export var flow_gain: int = 1
@export var flow_cost: int = 0          # for EX/special moves

## Hitbox geometry (relative to fighter origin, facing-right convention)
@export var hitbox_offset: Vector2 = Vector2(40, -20)
@export var hitbox_size: Vector2 = Vector2(50, 40)

## Move properties
@export var is_overhead: bool = false   # must block standing
@export var is_low: bool = false        # must block crouching
@export var is_invincible: bool = false # startup invuln
@export var is_armored: bool = false    # armor during startup
@export var cancelable: bool = false    # can cancel recovery into another move
@export var cancel_into: Array[String] = []  # which moves it can cancel into
@export var allow_multi_hit: bool = false  # can hit multiple times per active window
@export var type: String = "normal"     # normal, special, super, throw

## Total animation length (computed)
var total_frames: int:
	get:
		return startup_frames + active_frames + recovery_frames

func _init() -> void:
	pass
