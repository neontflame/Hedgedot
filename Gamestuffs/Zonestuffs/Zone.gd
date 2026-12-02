extends Node2D
class_name Zone

@export var info: Dictionary = {
	"name": "Idk",
	"act": 1,
	"music": "MusicFilenameHere.ogg"
}

func _ready() -> void:
	transitions.black_in()
	
	if not SonicGame.playerObject and not SonicGame.zoneObject:
		SonicGame.makePlayer(SonicGame.info["player"])
		SonicGame.makeZone(SonicGame.info["zone"])
	
	# get_tree().root.set_content_scale_mode(Window.CONTENT_SCALE_MODE_CANVAS_ITEMS)
	# DisplayServer.window_set_size(Vector2i(427, 240))
