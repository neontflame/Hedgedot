extends CanvasLayer

@export_category("Level Library")
@export var level_library: Array[LevelEntry]

var is_fullscreen: bool = false:
	set(v):
		is_fullscreen = v
		fullscreen_changed.emit()
signal fullscreen_changed

var default_resolution: Vector2

var current_level: int

var final_level_done: bool = false
var using_gamepad: bool = false
signal input_device_changed(bool)

func _ready() -> void:
	fullscreen_changed.connect(handle_fullscreen_toggle)
	default_resolution = get_viewport().size
	save_engine.load_configs()
	
	Input.joy_connection_changed.connect(func(who: int, is_it: bool):
		using_gamepad = is_it
		input_device_changed.emit(using_gamepad))

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("fullscreen_toggle"):
		is_fullscreen = not is_fullscreen

func handle_fullscreen_toggle():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func kill_tween(tween: Tween) -> void:
	if tween and tween.is_valid():
		tween.kill()
