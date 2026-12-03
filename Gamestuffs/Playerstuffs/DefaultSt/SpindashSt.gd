extends PlayerStatePattern

var side: float
var spin_rev: float

func enterState():
	# set player to spinning
	player.plySprite.play("spindash")
	
	side = -1.0 if player.plySprite.flip_h else 1.0

func update():
	player.setCurrentCollision("rolling")
	
	# default air things
	if not player.is_on_floor():
		player.spinning = true
		player.changeState("Air")
	
	# rev removal over time
	spin_rev -= (((spin_rev / 0.125) / 256)) * get_physics_process_delta_time()
	spin_rev = clampf(spin_rev, 0.0, 8.0)
	
	# spin dash charge and release
	charge_up_spindash()
	release_spindash()
	
	print((8.0 + (spin_rev / 2.0)) * side)

func charge_up_spindash() -> void:
	if Input.is_action_just_pressed("gen_a"):
		spin_rev += 2.0

func release_spindash() -> void:
	if Input.is_action_just_released("down"):
		player.motion.x = (8.0 + (spin_rev / 2.0)) * side
		player.spinning = true
		player.changeState("Floor")
