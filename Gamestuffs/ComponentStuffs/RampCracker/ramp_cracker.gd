extends Area2D
class_name RampCracker

var original_player_snap: float

func _ready() -> void:
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)

func on_body_entered(body: Node2D) -> void:
	if body is Player:
		original_player_snap = body.floor_snap_length
		body.floor_snap_length = 1.0

func on_body_exited(body: Node2D) -> void:
	if body is Player:
		body.floor_snap_length = 32.0
