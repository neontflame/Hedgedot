extends CanvasLayer
class_name SettingsMenu

@export_category("Buttons")
@export var button_vbox: VBoxContainer

@export_group("Resolution Type Button")
@export var res_type_button: Button
@export_group("")

@export_group("Stretch Mode Button")
@export var stretch_mode_button: Button
@export_group("")

@export_group("Window Size Button")
@export var window_size_button: Button
@export_group("")

@export_group("Rotation Type Button")
@export var rotation_type_button: Button
@export_group("")

@export_group("Exit Button")
@export var exit_settings_button: Button
@export_group("")

@export_category("")

@export_category("Components")
@export var menu_content: Control
@export var scroller: CenterOnScrollContainer
@export_category("")

var options_tween: Tween

signal settings_finished

#region Setup
func _ready() -> void:
	menu_content.position.y = 320.0
	
	connect_button_signals()
	
	set_settings_text()
	
	global_commands.kill_tween(options_tween)
	options_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	options_tween.tween_property(menu_content, "position:y", 0.0, 0.5)
	
	res_type_button.grab_focus()

func connect_button_signals() -> void:
	res_type_button.pressed.connect(on_res_type_pressed)
	stretch_mode_button.pressed.connect(on_st_mode_pressed)
	window_size_button.pressed.connect(on_window_size_button_pressed)
	rotation_type_button.pressed.connect(on_rotation_type_button_pressed)
	exit_settings_button.pressed.connect(on_exit_settings_pressed)
	
	for button: Button in button_vbox.get_children():
		button.focus_entered.connect(func():
			scroller.center_on_control(button))
#endregion

#region Text Updates
func set_settings_text() -> void:
	var res_type_button_label: Label = res_type_button.get_node("Label")
	if res_type_button_label:
		res_type_button_label.text = str("Resolution Type: ", get_resolution_type_name())
	
	var st_mode_button_label: Label = stretch_mode_button.get_node("Label")
	if st_mode_button_label:
		st_mode_button_label.text = str("Stretch Mode: ", get_stretch_mode_name())
	
	var window_size_label: Label = window_size_button.get_node("Label")
	if window_size_label:
		window_size_label.text = str("Window Size: ", save_engine.window_size_value, "x")
	
	var rotation_type_label: Label = rotation_type_button.get_node("Label")
	if rotation_type_label:
		rotation_type_label.text = str("Rotation Type: ", get_rotation_mode_name())

func get_resolution_type_name() -> String:
	match save_engine.current_resolution_type:
		save_engine.resolution_types.ORIGINAL:
			return "Original"
		save_engine.resolution_types.WIDE:
			return "Wide"
	
	return "Not Found"

func get_stretch_mode_name() -> String:
	match save_engine.current_stretch_mode:
		save_engine.stretch_modes.CANVAS:
			return "Clean"
		save_engine.stretch_modes.VIEWPORT:
			return "Pixelated"
	
	return "Not Found"

func get_rotation_mode_name() -> String:
	match save_engine.current_rotation_type:
		save_engine.rotation_types.ORIGINAL:
			return "Original"
		save_engine.rotation_types.SMOOTH:
			return "Smooth"
	
	return "Not Found"
#endregion

func _process(delta: float) -> void:
	for button: Button in button_vbox.get_children():
		var label: Label = button.get_node("Label")
		if button.has_focus():
			label.position.x = lerp(label.position.x, 16.0, 10.0 * delta)
			if Input.is_action_just_pressed("gen_a"):
				button.pressed.emit()
		else:
			label.position.x = lerp(label.position.x, 0.0, 10.0 * delta)

#region Buttons Pressed
func on_button_pressed(button_pressed: Button) -> void:
	var label: Label = button_pressed.get_node("Label")
	label.position.x = 0.0

func on_res_type_pressed() -> void:
	on_button_pressed(res_type_button)
	
	match save_engine.current_resolution_type:
		save_engine.resolution_types.ORIGINAL:
			save_engine.current_resolution_type = save_engine.resolution_types.WIDE
		save_engine.resolution_types.WIDE:
			save_engine.current_resolution_type = save_engine.resolution_types.ORIGINAL
	
	save_engine.apply_settings()
	set_settings_text()

func on_st_mode_pressed() -> void:
	on_button_pressed(stretch_mode_button)
	
	match save_engine.current_stretch_mode:
		save_engine.stretch_modes.CANVAS:
			save_engine.current_stretch_mode = save_engine.stretch_modes.VIEWPORT
		save_engine.stretch_modes.VIEWPORT:
			save_engine.current_stretch_mode = save_engine.stretch_modes.CANVAS
	
	save_engine.apply_settings()
	set_settings_text()

func on_window_size_button_pressed() -> void:
	on_button_pressed(window_size_button)
	var test_value = save_engine.window_size_value
	test_value += 1
	if test_value > 4:
		test_value = 1
	
	save_engine.window_size_value = test_value
	
	save_engine.apply_settings()
	set_settings_text()

func on_rotation_type_button_pressed() -> void:
	on_button_pressed(rotation_type_button)
	
	match save_engine.current_rotation_type:
		save_engine.rotation_types.ORIGINAL:
			save_engine.current_rotation_type = save_engine.rotation_types.SMOOTH
		save_engine.rotation_types.SMOOTH:
			save_engine.current_rotation_type = save_engine.rotation_types.ORIGINAL
	
	save_engine.apply_settings()
	set_settings_text()

func on_exit_settings_pressed() -> void:
	get_viewport().gui_release_focus()
	
	global_commands.kill_tween(options_tween)
	options_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	options_tween.tween_property(menu_content, "position:y", 320.0, 0.5)
	
	settings_finished.emit()
	
	await options_tween.finished
	
	queue_free()
#endregion
