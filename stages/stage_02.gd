class_name Stage02 extends StageBase

#-------------------------------------------------------------------------------
# CONSTANTS
#-------------------------------------------------------------------------------

const CONVEYOR_SPEED : float = 90    # speed of the conveyor belt
const LADDER_CENTER  : float = 228   # center of the double ladder
const MAX_PIES       : int   = 6     # max pies allowed on the screen

#-------------------------------------------------------------------------------
# NODE POINTERS
#-------------------------------------------------------------------------------

@onready var kong                = $Kong
@onready var fire_timer          = $FireTimer
@onready var cement_timer        = $CementTimer
@onready var fire_ball_spawn     = $Markers/FireBallSpawn
@onready var conveyor_belt_top   = $ConveyorBelts/ConveyorBeltTop
@onready var conveyor_belt_mid_l = $ConveyorBelts/ConveyorBeltMidL
@onready var conveyor_belt_mid_r = $ConveyorBelts/ConveyorBeltMidR
@onready var conveyor_belt_bot   = $ConveyorBelts/ConveyorBeltBot
@onready var kong_spawn          = $Markers/KongSpawn

#-------------------------------------------------------------------------------
# VARIABLES
#-------------------------------------------------------------------------------

#var time : float          = 0
var ladder_middle : float = LADDER_CENTER # center of double ladder
var kong_at_ladder_center = false         # if kong at  center of doulbe ladders 
var kong_off_screen       = false         # if kong is off screen
var flip_middle_conveyor  = false         # if middle conveyor should flip
var frame_count           = 0             # unsed instead of a timer

#-------------------------------------------------------------------------------
# FUNCTIONS
#-------------------------------------------------------------------------------

func _ready():
	#score_area._ready()
	#print_debug("BONUS AT START: ", Global.BonusTimer)
	
	Global.StageNumber = Global.STAGE_CONVEYOR  # must be done first
	super()
	background_loop_2.play()
	await get_tree().create_timer(Global.LevelStartDelay).timeout
	
	Global.stage_finished.connect(_on_stage_finished)
	kong._ready()
	kong.kong_changed_sides.connect(_on_kong_changed_sides.bind())
	
	
@warning_ignore("unused_parameter")
func _process(delta):
	var deploy_fireball = false
	frame_count += 1
	
	# if we complete the stage, start the cut scene 
	if Global.StageComplete and not kong_at_ladder_center:
		MoveKongToCenter()
		return
	
	# once kong gets to the ladder, finish the cut scene
	if Global.StageComplete and kong_at_ladder_center and not kong_off_screen:
		kong.climb_off_screen()
		kong_off_screen = true
		return
	
	# spawn number of fires == internal difficulty
	if Global.fireballs_deployed < Global.InternalDifficulty and \
	   not deploy_fireball and fire_timer.is_stopped():
		match Global.InternalDifficulty:
			1, 2: deploy_fireball = true if (frame_count % 128) == 0 else false
			3, 4: deploy_fireball = true if (frame_count %  64) == 0 else false
			5:    deploy_fireball = true if (frame_count %  32) == 0 else false
		if deploy_fireball:
			Global.spawn_fireball(self, fire_ball_spawn.position, \
			Vector2(Global.player.side_of_screen, 0) + Vector2.UP, FireFox.FireTypes.FireBallRed)
			deploy_fireball = false
	else:
		# deploy the rest every 30 seconds
		if fire_timer.is_stopped() and Global.fireballs_deployed < Global.fireballs_max:
			fire_timer.start()
			cement_timer.start()
	
	# reverse top conveyor every 240 frames ~4.1 seconds
	if frame_count > 0 and (frame_count % 240) == 0:
		conveyor_belt_top.FlipPlayDirection()
		$ConveyorBelts/ConveyorUL.FlipPlayDirection()
		$ConveyorBelts/ConveyorUR.FlipPlayDirection()
		
		# bottom conveyor only changes direction whenever Kong reaches left side of the screen
		if kong.position.x < Global.viewport_center.x:
			conveyor_belt_bot.FlipPlayDirection()
			$ConveyorBelts/ConveyorLL.FlipPlayDirection()
			$ConveyorBelts/ConveyorLR.FlipPlayDirection()
	
	# if mario is above bottom third of the screen, conveyors always move towad oil can
	if Global.player.position.y < Global.viewport_center.y + (Global.viewport_center.y / 2):
		if conveyor_belt_mid_l.constant_linear_velocity.x < 0:
			conveyor_belt_mid_l.constant_linear_velocity.x = CONVEYOR_SPEED
			conveyor_belt_mid_r.constant_linear_velocity.x = -CONVEYOR_SPEED
	elif flip_middle_conveyor:
		flip_middle_conveyor = false
		# two smaller conveyors change direction when kong crosses oil can
		conveyor_belt_mid_l.FlipPlayDirection() 
		conveyor_belt_mid_r.FlipPlayDirection()
		$ConveyorBelts/ConveyorML.FlipPlayDirection()
		$ConveyorBelts/ConveyorMR.FlipPlayDirection()
	
# TODO: The two smaller conveyors in the middle only change direction when
# Jumpman is below a certain vertical position on the screen, and, in which case, will
# change direction when Kong passes over the oil can. For practical purposes, just note
# that by the time Jumpman is more than halfway up the ladders connecting the bottom
# conveyor to middle platform, these middle conveyors will always be moving towards the oil can.

#-------------------------------------------------------------------------------
# HELPER FUNCTIONS
#-------------------------------------------------------------------------------

func MoveKongToCenter():
	# change conveyor belt so kong starts moving toward the ladder
	if (kong.position.x > LADDER_CENTER and conveyor_belt_top.constant_linear_velocity.x > 0) \
	or (kong.position.x < LADDER_CENTER and conveyor_belt_top.constant_linear_velocity.x < 0):
		conveyor_belt_top.FlipPlayDirection()
	
	# stop the conveyors and belt once at center
	if  kong.position.x == LADDER_CENTER:
		conveyor_belt_top.stop()
		$ConveyorBelts/ConveyorUL.stop()
		$ConveyorBelts/ConveyorUR.stop()
		kong_at_ladder_center = true

func _on_stage_finished():
	super()
	background_loop_2.stop()
	score_area.stop_bonus_timer()
	stage_clear_1.play()
	
	# stop the conveyors except for the top
	conveyor_belt_bot.stop()
	conveyor_belt_mid_l.stop()
	conveyor_belt_mid_r.stop()
	
	$ConveyorBelts/ConveyorUL.stop()
	$ConveyorBelts/ConveyorUR.stop() 
	$ConveyorBelts/ConveyorML.stop()
	$ConveyorBelts/ConveyorMR.stop()
	$ConveyorBelts/ConveyorLL.stop()
	$ConveyorBelts/ConveyorLR.stop()

@warning_ignore("unused_parameter")
func _on_kong_changed_sides(side):
	flip_middle_conveyor = true
	
func _on_cement_timer_timeout():

	# only a limited number of trays allowed on the screen
	if Global.cement_deployed >=  Global.cement_max:
		return
		
	# we will deply cement trays in one of 4 locations every time the timer fires
	if not Global.StageComplete:
		var pos = Vector2.ZERO
		
		# middle conveyors are moving inwards
		var rnd = randi_range(1, 255)
		if rnd >= 96 and conveyor_belt_mid_l.constant_linear_velocity.x > 1:
			# pick a side
			if randi_range(1, 255) > 103:
				pos = $Markers/CementSpawnUL.position
			else:
				pos = $Markers/CementSpawnUR.position
		# middle conveyors moving outwards
		else:
			# place on correct side
			if conveyor_belt_bot.constant_linear_velocity.x > 1:
				pos = $Markers/CementSpawnLL.position
			else:
				pos = $Markers/CementSpawnLR.position

		# deploy the cement tray
		Global.deploy_cement(self, pos)
	
func _on_fire_timer_timeout():
	if not Global.StageComplete:
		Global.spawn_fireball(self, fire_ball_spawn.position, \
		Vector2(Global.player.side_of_screen, 0) + Vector2.UP, FireFox.FireTypes.FireBallRed)

