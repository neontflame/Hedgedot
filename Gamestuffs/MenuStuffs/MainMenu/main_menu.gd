extends Control
class_name MainMenu

@export_category("Music")
@export var menu_music: AudioStream
@export_category("")

@export_category("Buttons")
@export var button_vbox: VBoxContainer
@export_group("Play Button")
@export var play_button: Button
@export_group("")
@export_group("Settings Button")
@export var settings_button: Button
@export var settings_screen: PackedScene
@export_group("")
@export_category("")

@export_category("Components")
@export var menu_content_control: Control
@export_category("")

var menu_tween: Tween

func _ready() -> void:
	connect_button_signals()
	
	music_engine.play_music(menu_music)
	
	if SonicGame.playerObject or SonicGame.zoneObject:
		SonicGame.release_player()
		SonicGame.release_zone()
	
	menu_content_control.position.y = 320.0
	
	transitions.black_in()
	
	global_commands.kill_tween(menu_tween)
	menu_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	menu_tween.tween_property(menu_content_control, "position:y", 0.0, 1.0)
	
	play_button.grab_focus()

func connect_button_signals() -> void:
	play_button.pressed.connect(on_play_pressed)
	settings_button.pressed.connect(on_settings_pressed)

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
func on_play_pressed() -> void:
	get_viewport().gui_release_focus()
	global_commands.kill_tween(menu_tween)
	menu_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	menu_tween.tween_property(menu_content_control, "position:y", 320.0, 0.5)
	
	music_engine.fade_out_music(1.0)
	
	await menu_tween.finished
	
	transitions.black_out(1)

func on_settings_pressed() -> void:
	get_viewport().gui_release_focus()
	
	var new_settings = settings_screen.instantiate() as SettingsMenu
	new_settings.settings_finished.connect(on_settings_finished)
	add_child(new_settings)
	
	global_commands.kill_tween(menu_tween)
	menu_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	menu_tween.tween_property(menu_content_control, "position:y", 320.0, 0.5)

func on_settings_finished() -> void:
	settings_button.grab_focus()
	
	global_commands.kill_tween(menu_tween)
	menu_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	menu_tween.tween_property(menu_content_control, "position:y", 0.0, 0.5)
#endregion
