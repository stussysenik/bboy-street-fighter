extends Area2D

## Active during a move's active frames. Reports overlaps to CombatResolver.
## Parented to a Move scene; the Move toggles monitoring on/off.

@export var frame_data: FrameData

var _fighter: Node

func _ready() -> void:
	monitoring = false  # only active during active frames
	area_entered.connect(_on_area_entered)

func set_fighter(fighter: Node) -> void:
	_fighter = fighter

func activate() -> void:
	monitoring = true

func deactivate() -> void:
	monitoring = false

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("hurtbox") and frame_data:
		CombatResolver.resolve_hit(self, area, frame_data)
