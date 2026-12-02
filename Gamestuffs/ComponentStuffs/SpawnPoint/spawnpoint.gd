extends Node2D
class_name SpawnPoint

@export var reference_sprite: AnimatedSprite2D

func _ready() -> void:
	reference_sprite.visible = false
