extends Sprite2D

@export var windmill: Sprite2D

func _physics_process(delta: float) -> void:
	windmill.rotate(1.0 * delta)
