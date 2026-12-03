extends CharacterBody2D
class_name Player

#region State Machinery 1: The Variables
@export_category('State Machinery')
@export var stateMachine:PlayerStateMachine
var curState:PlayerStatePattern = null
var prevState:PlayerStatePattern = null
#endregion

#region Technical
@export_category('Technical')
@export var plySprite:AnimatedSprite2D
@export var plyCam: Camera2D
@export var inpReader: InputReader

@export_group("Player Collisions")
@export var defaultColl:CollisionShape2D
@export var rollingColl:CollisionShape2D
@export var currentColl:String = "default"
@export_group("")

@export_group("Rotative Nodes")
@export var rotateable_things_node: Marker2D
@export var ignore_rotation_node: Marker2D
@export_group("")
#endregion

#region Stats
## now beware! we are using Subpixels for this
@export_category('Stats')
@export var NORMAL_FRICTION:int = 12
@export var ROLL_FRICTION:int = 6
@export var ACCEL:int = 12
@export var AIR_ACCEL:int = 24
@export var DECEL:int = 128
@export var ROLL_DECEL:int = 32
@export var TOP_SPEED:int = 1536
@export var JUMP_FORCE:int = 1664
@export var GRAVITY:int = 56

@export var SLOPE_FACTOR:int = 32

@export var CAN_SPIN:bool = true
@export var CAN_SPINDASH:bool = true
#endregion

#region Uhhhhhhhhhhhhh lol
var motion:Vector2 = Vector2.ZERO
var prevAirMotion:Vector2 = Vector2.ZERO

var practicalAngle:float = 0
var jumping:bool = false
var holdingJump:bool = false
var skidding:bool = false

var spinning:bool = false

var controlLock:int = 0

var landedFrames:int = 0
#endregion

func _ready() -> void:
	for state in stateMachine.get_children():
		state.machine = stateMachine
		state.player = self
		state.stateName = state.name
	curState = stateMachine.stateIndex['Floor']
	prevState = stateMachine.stateIndex['Default']
	pass

#region Here be Physix
var cameFromAir:bool = false

func handlePhysics(controllable = true, grav = GRAVITY):
	var canControl = controllable and controlLock <= 0
	
	var accelCool = Maths.desubpixel(ACCEL)
	var decelCool = Maths.desubpixel(DECEL)
	
	var FRICTION = NORMAL_FRICTION
	
	if spinning:
		decelCool = Maths.desubpixel(ROLL_DECEL)
		FRICTION = ROLL_FRICTION
	
	if not is_on_floor():
		accelCool = Maths.desubpixel(AIR_ACCEL)
		decelCool = Maths.desubpixel(AIR_ACCEL)
	
	if canControl:
		var axis = inpReader.get_horizontal_axis()
		
		if spinning:
			if axis != 0.0:
				if motion.x * axis < 0.0:
					motion.x += axis * decelCool

					if sign(motion.x) != sign(motion.x - axis * decelCool):
						motion.x = axis * 0.5
		else:
			# manually transcribed from sonic retro's sonic physics guide
			if Input.is_action_pressed("down") and CAN_SPIN:
				if abs(motion.x) >= Maths.desubpixel(128):
					spinning = true
			if Input.is_action_pressed("left"):
				if Input.is_action_just_pressed("left"):
					skidding = (motion.x > 4)
				if (motion.x > 0):
					motion.x -= decelCool
					if (motion.x <= 0):
						motion.x = -0.5 # deceleration quirk
				elif (motion.x > Maths.desubpixel(-TOP_SPEED)):
					skidding = false
					motion.x -= accelCool
					if (motion.x <= Maths.desubpixel(-TOP_SPEED)):
						motion.x = Maths.desubpixel(-TOP_SPEED)
			if Input.is_action_pressed("right"):
				if Input.is_action_just_pressed("right"):
					skidding = (motion.x < -4)
				if (motion.x < 0):
					motion.x += decelCool
					if (motion.x >= 0):
						motion.x = 0.5 # deceleration quirk
				elif (motion.x < Maths.desubpixel(TOP_SPEED)):
					skidding = false
					motion.x += accelCool
					if (motion.x >= Maths.desubpixel(TOP_SPEED)):
						motion.x = Maths.desubpixel(TOP_SPEED)
	
	if is_on_floor():
		landedFrames += 1
		setCurrentCollision("rolling" if spinning else "default")
		if (abs(motion.x) < Maths.desubpixel(128)):
			spinning = false
			
		up_direction = get_floor_normal()
		practicalAngle = get_floor_normal().angle() + PI/2
		motion.x += Maths.desubpixel(SLOPE_FACTOR) * get_floor_normal().x
		
		# Go from The Air into The Slope
		if cameFromAir:
			if jumping:
				jumping = false
				holdingJump = false
				onLand()
			print(landedFrames)
			motion = prevAirMotion.rotated(-(get_floor_normal().angle() + PI/2))
			cameFromAir = false
			# position += get_floor_normal() * -2
			
		# SLIP LOGIC...
		if landedFrames > 10:
			var angleToCompare = Maths.angle_fixer_deg(rad_to_deg(up_direction.angle()) + 90) 
			# print(angleToCompare)
			if Maths.angle_fixer_deg(angleToCompare) > 46 \
			and Maths.angle_fixer_deg(angleToCompare) < 315:
				if (abs(motion.x) + abs(motion.y)) < Maths.desubpixel(128, 2):
					controlLock = 15
					motion.y = 0
					up_direction = Vector2(0.0, -1.0)
		
		if (not Input.is_action_pressed("right") \
		and not Input.is_action_pressed("left")) \
		or not canControl:
			if abs(motion.x) < 0.001:
				skidding = false
			motion.x -= min(abs(motion.x), Maths.desubpixel(FRICTION)) * sign(motion.x) # decelerate
		
		# Little additional thing just so that physics dont suck shit
		if motion.y > 0:
			motion.y = 1
	else:
		# Get Launched by A Slope !!!
		if up_direction != Vector2(0.0, -1.0):
			var prevmotion := Vector2(
				motion.x * -up_direction.y - motion.y * up_direction.x,
				motion.y * -up_direction.y + motion.x * up_direction.x,
				)
			up_direction = Vector2(0.0, -1.0)
			motion = prevmotion
		motion.y += Maths.desubpixel(grav)
		cameFromAir = true
		landedFrames = 0
		if prevAirMotion != motion: prevAirMotion = motion
	
	handleJump(canControl)
	# Sonic the Rotationhog
	var deg90 = (PI/2)
	var deg45 = (PI/4)
	
	velocity = motion.rotated(up_direction.angle() + deg90) * 60.0
	
	var rotationhog_value = round((up_direction.angle() + deg90) / deg90) * -deg90
	
	defaultColl.rotation = rotationhog_value
	rollingColl.rotation = rotationhog_value
	rotateable_things_node.rotation = rotationhog_value
	
	# print("vel: ", motion, " | vel(air): ", prevAirMotion, " | angle: ", rad_to_deg(rotation), " | floor: ", is_on_floor())
	# and for my next trick i will indent an expression
	if save_engine.current_rotation_type == save_engine.rotation_types.ORIGINAL:
		plySprite.rotation = (
								round(
									(up_direction.angle() + deg90) / deg45
								) 
								* deg45
							) - rotation
	else:
		plySprite.rotation = lerp_angle(
			plySprite.rotation,
			(up_direction.angle() + deg90),
			(30.0 if is_on_floor() else 5.0) * get_physics_process_delta_time()
		)
	
	if is_on_wall():
		if (is_on_floor() and landedFrames > 10) or not is_on_floor():
			print("Wall push")
			motion.x = clampf(motion.x, -1 / 256.0, 1 / 256.0)
	
	# ceiling
	if is_on_ceiling():
		if motion.y < 0.0:
			motion.y = 0.0
	
	move_and_slide()

func handleJump(controllable = true):
	# jump!
	if is_on_floor():
		# ignore if holding up or down, for custom abilities!
		if inpReader.get_vertical_axis() != 0.0:
			return
			
		if Input.is_action_just_pressed("gen_a") and controllable:
			# print('pressed')
			jumping = true
			holdingJump = true
			spinning = false
			motion.y = Maths.desubpixel(-JUMP_FORCE)
			onJump()
	else:
		if Input.is_action_just_released("ui_up") and holdingJump:
			# print('lifted')
			holdingJump = false
			if motion.y < -4:
				motion.y = -4

func debugFuckery():
	if Input.is_action_pressed("ui_accept"):
		motion.x = motion.x  * 1.02
#endregion

func _physics_process(delta: float) -> void:
	#control lock
	if controlLock > 0:
		controlLock -= 1
		
	breno_camera(delta)
	md_camera(delta)
	handlePhysics()
	debugFuckery()
	curState.update()

#region Camera Fucks
func breno_camera(delta: float) -> void:
	var camera_offset_calculation = sign(get_real_velocity().x) * 100.0
	var offset_speed_calculation = 2.5 * delta
	
	if abs(motion.x) > 5.0:
		plyCam.position.x = lerp(plyCam.position.x, camera_offset_calculation, offset_speed_calculation)
	else:
		if is_on_floor():
			plyCam.position.x = lerp(plyCam.position.x, 0.0, offset_speed_calculation)

func md_camera(delta: float) -> void:
	# todo: implement camera falling behind when you go too fast
	if is_on_floor():
		if plyCam.drag_top_margin > 0: 
			plyCam.drag_top_margin -= delta * 2
		if plyCam.drag_bottom_margin > 0: 
			plyCam.drag_bottom_margin -= delta * 2
	else:
		plyCam.drag_top_margin = 0.2
		plyCam.drag_bottom_margin = 0.2

#endregion

#region Utilitary functions
func toggleCurrentCollision():
	match currentColl:
		"rolling":
			setCurrentCollision("default")
		_:
			setCurrentCollision("rolling")

func setCurrentCollision(which:String):
	# Ideally both of em should be on the center
	rollingColl.disabled = (which != "rolling")
	
	var defSize = defaultColl.shape.get_rect().size.y
	var rollSize = rollingColl.shape.get_rect().size.y
	var theDifference = defSize / 2 - rollSize / 2
	match which:
		"rolling":
			if currentColl != "rolling":
				position += Vector2(0, theDifference).rotated(up_direction.angle() + (PI/2))
		_:
			if currentColl == "rolling":
				position += Vector2(0, -theDifference).rotated(up_direction.angle() + (PI/2))
	
	defaultColl.disabled = (which == "rolling")
	
	currentColl = which
#endregion

#region Scripting assist
func onJump():
	pass

func onLand():
	pass
#endregion

#region State Machinery 2: The Functions
func changeState(new_state:Variant):
	if new_state is PlayerStatePattern:
		changeStateByPattern(new_state)
	else:
		changeStateByName(str(new_state))

func changeStateByPattern(new_state:PlayerStatePattern):
	if curState == new_state:
		return
	
	if new_state != null:
		prevState = curState
		curState = new_state
		prevState.exitState()
		curState.enterState()

func changeStateByName(new_state:String):
	changeStateByPattern(stateMachine.stateIndex[new_state])
#endregion
