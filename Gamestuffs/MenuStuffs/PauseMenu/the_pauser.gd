extends Node
class_name ThePauser

@export_category("Components")
@export var pause_menu: PackedScene
@export_category("")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		var new_pause = pause_menu.instantiate() as PauseMenu
		add_child(new_pause)
		get_tree().set_pause(true)
