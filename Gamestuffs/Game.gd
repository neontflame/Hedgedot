extends Node2D

#region Staticness
static var info:Dictionary = {
	"player": "Sonic",
	"zone": "Test1"
}
static var playerObject:Player
static var zoneObject:Zone
static var lives:int = 3
#endregion

@export var playersNode:Node2D
@export var zonesNode:Node2D

var player: Player
var zone: Zone

#region Make shit
func makePlayer(character:String):
	release_player()
	
	player = GameUtils.get_char_asset(character, character + ".tscn").instantiate()
	playersNode.add_child(player)
	
	playerObject = player

func release_player():
	if player != null:
		player.free()

func makeZone(zoneName:String):
	release_zone()
		
	zone = GameUtils.get_zone_scene(zoneName).instantiate()
	zonesNode.add_child(zone)
	
	zoneObject = zone
	
	playerGotoSpawn()

func release_zone():
	if zone != null:
		zone.free()

func playerGotoSpawn(spawnNode:String = "Spawnpoint"):
	if player != null and zone != null:
		player.global_position = zone.get_node(spawnNode).global_position
#endregion

func _ready() -> void:
	if get_tree().current_scene.name != name: return
	
	makePlayer(info["player"])
	makeZone(info["zone"])
	transitions.black_in()
