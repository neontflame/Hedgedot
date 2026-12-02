extends CanvasLayer

@export var black_top: ColorRect
@export var black_bottom: ColorRect

var transition_tween: Tween

func black_in():
	black_top.size.x = get_viewport().size.x
	black_bottom.size.x = get_viewport().size.x
	
	global_commands.kill_tween(transition_tween)
	transition_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	transition_tween.set_parallel(true)
	transition_tween.tween_property(black_top, "scale:y", 0.0, 1.0)
	transition_tween.tween_property(black_bottom, "scale:y", 0.0, 1.0)

func black_out(next_level_id: int):
	global_commands.kill_tween(transition_tween)
	transition_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	transition_tween.set_parallel(true)
	transition_tween.tween_property(black_top, "scale:y", 1.0, 1.0)
	transition_tween.tween_property(black_bottom, "scale:y", 1.0, 1.0)
	if get_tree().paused:
		get_tree().set_pause(false)
	for entry in global_commands.level_library:
		if entry.id == next_level_id:
			global_commands.current_level = next_level_id
			scene_loader.load_scene(entry.scene_path)
