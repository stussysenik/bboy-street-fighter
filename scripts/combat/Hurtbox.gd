extends Area2D

## Always-active collision area defining where a fighter can be hit.
## Shape can be adjusted by Fighter state (crouching = smaller, etc.).

@export var base_shape: RectangleShape2D

func _ready() -> void:
	add_to_group("hurtbox")
	if base_shape:
		$CollisionShape2D.shape = base_shape

## Fighter calls this to resize the hurtbox (e.g., crouching).
func set_extents(extents: Vector2) -> void:
	if $CollisionShape2D.shape is RectangleShape2D:
		($CollisionShape2D.shape as RectangleShape2D).size = extents
