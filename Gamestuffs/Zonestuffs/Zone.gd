extends Node2D
class_name Zone

@export var info: Dictionary = {
	"name": "Idk",
	"act": 1,
	"music": "MusicFilenameHere.ogg"
}

@export var bgm: AudioStream

func _ready() -> void:
	if get_tree().current_scene.name == name:
		save_engine.load_configs()
		SonicGame.info["zone"] = name
		transitions.black_out("res://Gamestuffs/Game.tscn")
		return
		
	if bgm:
		music_engine.play_music(bgm)
