class_name DonkeyKong extends CharacterBase

signal kong_changed_sides       # when kong crosses the mid screen point
signal kong_fell_to_ground      # when kong falls to the ground
signal kong_jump_on_platform    # when kong jumps across the platform
signal kong_remove_ladder       # when kong climbs, remove ladders behind him
signal kong_animations_complete # when kong animations are complete

@onready var ending_odd  = $Audio/stage_end_04_1 # plays on odd levels
@onready var ending_even = $Audio/stage_end_04_2 # plays on even levels

@export var barrel_node : Node

@onready var anim_player = $AnimationPlayer
@onready var stomp_timer = $StompTimer
@onready var barrel_timer = $BarrelTimer

var new_barrel : Barrel

func jump_on_platform(val : int):
	kong_jump_on_platform.emit(val)
	
func into_remove_ladder(val : int):
	kong_remove_ladder.emit(val)

func _ready():
	super()
	Global.player_die.connect(stop)
	Global.stage_finished.connect(stop)
	stop()
	if Global.StageNumber == Global.STAGE_BARRELS:
		$BarrelTimer.start()
		$StompTimer.stop()
	elif Global.StageNumber in [Global.STAGE_CONVEYOR, Global.STAGE_ELEVATOR, Global.STAGE_RIVITS]:
		$BarrelTimer.stop()
		$StompTimer.start()

func play_intro():
	$BarrelTimer.stop()
	$StompTimer.stop()
	anim_player.play("climb")

func play_jump_left():
	anim_player.play("jump_left")

func stop():
	$BarrelTimer.stop()
	$StompTimer.stop()
	play_default()

func play_default():
	anim_player.play("RESET")
	await anim_player.animation_finished	
	anim_player.play("stand")
	
func roll_barrel():
	anim_player.play("roll_barrel")

func drop_barrel():
	anim_player.play("drop_barrel")
	
func play_fall():
	anim_player.play("fall")
	
func play_start_climb_off_screen():
	anim_player.play("RESET")
	await anim_player.animation_finished
	anim_player.play("start_climb_off_screen")
	
func play_stomp():
	anim_player.play("stomp")
	
func grab_girl():
	Global.pauline.visible = false
	
func climb_off_screen():
	anim_player.play("climb_off_screen")

func check_position():
	# did kong change sides of the board
	if position.x < Global.viewport_center.x and side_of_screen != Global.LEFT:
		side_of_screen = Global.LEFT
		kong_changed_sides.emit(side_of_screen)
	elif position.x > Global.viewport_center.x and side_of_screen != Global.RIGHT:
		side_of_screen = Global.RIGHT
		kong_changed_sides.emit(side_of_screen)

func _physics_process(delta):
	if frozen:
		return
	#velocity.y += gravity * delta
	check_position()
	move_and_slide()

func _on_animation_player_animation_finished(anim_name):
	anim_player.pause()

# called from animation player
func _on_kong_fell_to_ground():
	kong_fell_to_ground.emit()
	velocity = Vector2.ZERO
	gravity = 0
	await get_tree().create_timer(0.5).timeout
	if Global.level % 2 == 0:
		ending_even.play()
	else:
		ending_odd.play()

# called from animation player
func _on_kong_animations_complete():
	play_default()
	kong_animations_complete.emit()
	
func freeze(should_freeze : bool):
	super(should_freeze)
	if frozen:
		anim_player.pause()
		stomp_timer.paused = true
		barrel_timer.paused = true
	else:
		anim_player.play()
		stomp_timer.paused = false
		barrel_timer.paused = false

func deploy_barrel_roll(pos : Vector2):
	barrel_node.add_child(new_barrel)
	new_barrel.global_position = position + pos
	new_barrel.state_machine.current_state.transition_to.emit("roll")
	
func deploy_barrel_drop(pos : Vector2):
	barrel_node.add_child(new_barrel)
	new_barrel.global_position = position + pos 
	new_barrel.state_machine.current_state.transition_to.emit("drop")

func deploy_barrel():
	new_barrel = Global.barrel_scene.instantiate()
	if new_barrel.deploy_type == Barrel.DeployTypes.Drop:
		if new_barrel.type_drop == Barrel.BarrelTypes.BlueDrop:
			anim_player.play("drop_barrel_blue")
		else:
			anim_player.play("drop_barrel")
	else:
		if new_barrel.type_roll == Barrel.BarrelTypes.BlueRoll:
			anim_player.play("roll_barrel_blue")
		else:
			anim_player.play("roll_barrel")
	
func _on_barrel_timer_timeout():
	if Global.barrels_deployed < Global.barrels_max and Global.StageComplete == false:
		deploy_barrel()

func _on_stomp_timer_timeout():
	if Global.StageComplete == false:
		anim_player.play("stomp")

