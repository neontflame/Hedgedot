extends Node2D
class_name Zone

@export var info: Dictionary = {
	"name": "Idk",
	"act": 1,
	"music": "MusicFilenameHere.ogg"
}

func _ready() -> void:
	transitions.black_in()
	
	if not SonicGame.playerObject:
		SonicGame.makePlayer(SonicGame.info["player"])
		
	if not SonicGame.zoneObject:
		SonicGame.makeZone(SonicGame.info["zone"])
