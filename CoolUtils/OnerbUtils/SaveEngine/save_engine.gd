extends Node

#region Window Resolution and Stretch Mode
enum stretch_modes {
	CANVAS,
	VIEWPORT
}

var current_stretch_mode: stretch_modes = stretch_modes.CANVAS

enum resolution_types {
	ORIGINAL,
	WIDE
}

var current_resolution_type: resolution_types = resolution_types.WIDE

var window_size_value: int = 1
#endregion

func save_configs():
	var file := FileAccess.open("user://config.bin", FileAccess.WRITE)
	if file:
		file.close()

func load_configs():
	var file := FileAccess.open("user://config.bin", FileAccess.READ)
	if not file:
		load_default_configs()
		return
	
	apply_settings()

func load_default_configs():
	apply_settings()

func apply_settings() -> void:
	set_window_size()
	save_configs()

func set_window_size():
	match current_stretch_mode:
		stretch_modes.VIEWPORT:
			get_tree().root.set_content_scale_mode(Window.CONTENT_SCALE_MODE_VIEWPORT)
		stretch_modes.CANVAS:
			get_tree().root.set_content_scale_mode(Window.CONTENT_SCALE_MODE_CANVAS_ITEMS)
	
	# then the resolution type
	match current_resolution_type:
		resolution_types.ORIGINAL:
			get_viewport().content_scale_size = Vector2i(320, 240)
		resolution_types.WIDE:
			get_viewport().content_scale_size = Vector2i(427, 240)
	
	get_viewport().size = get_viewport().content_scale_size * window_size_value
	
	center_window()
	
	global_commands.handle_fullscreen_toggle()

func center_window() -> void:
	var screen_id := DisplayServer.window_get_current_screen()
	var screen_size := DisplayServer.screen_get_size(screen_id)
	var window_size := DisplayServer.window_get_size()

	var screen_position := DisplayServer.screen_get_position(screen_id)
	var centered_position := screen_position + (screen_size - window_size) / 2
	
	DisplayServer.window_set_position(centered_position)
