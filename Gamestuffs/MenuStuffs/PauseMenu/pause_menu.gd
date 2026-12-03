extends CanvasLayer
class_name PauseMenu

@export_category("Buttons")
@export var button_vbox: VBoxContainer
@export_group("Resolution Type Button")
@export var resume_game_button: Button
@export_group("")
@export_group("Settings Button")
@export var settings_button: Button
@export var settings_screen: PackedScene
@export_group("")
@export_group("Exit Button")
@export var exit_game_button: Button
@export_group("")
@export_category("")

@export_category("Components")
@export var scroller: CenterOnScrollContainer
@export var menu_content: Control
@export_category("")

var pause_tween: Tween

#region Setup
func _ready() -> void:
	menu_content.position.y = 320.0
	
	connect_button_signals()
	
	global_commands.kill_tween(pause_tween)
	pause_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	pause_tween.tween_property(menu_content, "position:y", 0.0, 0.5)
	
	resume_game_button.grab_focus()

func connect_button_signals() -> void:
	resume_game_button.pressed.connect(on_resume_pressed)
	settings_button.pressed.connect(on_settings_pressed)
	exit_game_button.pressed.connect(on_exit_game_pressed)
	
	for button: Button in button_vbox.get_children():
		button.focus_entered.connect(func():
			scroller.center_on_control(button))
#endregion

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause") and not pause_tween.is_running():
		on_resume_pressed()
	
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

func on_resume_pressed() -> void:
	get_viewport().gui_release_focus()
	
	global_commands.kill_tween(pause_tween)
	pause_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	pause_tween.tween_property(menu_content, "position:y", 320.0, 0.5)
	
	get_tree().set_pause(false)
	
	await pause_tween.finished
	
	queue_free()

func on_settings_pressed() -> void:
	get_viewport().gui_release_focus()
	
	var new_settings = settings_screen.instantiate() as SettingsMenu
	new_settings.settings_finished.connect(on_settings_finished)
	add_child(new_settings)
	
	global_commands.kill_tween(pause_tween)
	pause_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	pause_tween.tween_property(menu_content, "position:y", 320.0, 0.5)

func on_settings_finished() -> void:
	settings_button.grab_focus()
	
	global_commands.kill_tween(pause_tween)
	pause_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	pause_tween.tween_property(menu_content, "position:y", 0.0, 0.5)

func on_exit_game_pressed() -> void:
	get_viewport().gui_release_focus()
	
	global_commands.kill_tween(pause_tween)
	pause_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	pause_tween.tween_property(menu_content, "position:y", 320.0, 0.5)
	
	get_tree().set_pause(false)
	
	music_engine.stop_music(true)
	
	transitions.black_out(0)
#endregion
