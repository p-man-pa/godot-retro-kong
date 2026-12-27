class_name MarioClimbState extends MarioBaseState

@export var climbing_audio_player : AudioStreamPlayer

@export var ladder_top_checker: RayCast2D
@export var ladder_bottom_checker: RayCast2D
@export var floor_checker: RayCast2D
@export var climb_over_checker: Area2D

var is_end_of_ladder  := false
var should_climb_over := false

func enter():
	print("CLIMB")
	should_climb_over = false
	climb_over_checker.body_entered.connect(_on_climb_over_checker_body_entered.bind())
	
	# Stop checking for platform collisions while climbing
	actor.set_collision_mask_value(2, false)
	actor.set_collision_mask_value(13, false)
	
	# Turn off horizontal movement
	actor.velocity.x = 0
	
	# start climbing audio
	climbing_audio_player.play()
	
	# if climbing down, start climbing over
	var y_axis = Input.get_axis("up", "down")
	if (y_axis == 1):
		should_climb_over = true
	
func exit():

	# Resume checking for platform collisions
	actor.set_collision_mask_value(2, true)
	actor.set_collision_mask_value(13, true)
	
	# stop climbing audio
	climbing_audio_player.stop()

	climb_over_checker.body_entered.disconnect(_on_climb_over_checker_body_entered.bind())
#
#func update(_delta: float):
	#if actor.frozen:
		#return
	#super(_delta)

func physics_update(_delta: float):
	if actor.frozen:
		return
	super(_delta)

	is_end_of_ladder = (
		floor_checker.is_colliding() and
		(ladder_bottom_checker.is_colliding() or ladder_top_checker.is_colliding())
	)
	
	# Get the state of the up and down keys
	var y_axis = Input.get_axis("up", "down")
	
	if (
		((y_axis == -1 and not ladder_top_checker.is_colliding()) or
		(y_axis == 1 and not ladder_bottom_checker.is_colliding())) and
		not stuck_on_moving_ladder()
	):
		actor.velocity.y = y_axis * actor.climb_speed
		if should_climb_over:
			change_anim_dir(ANIM.CLIMB_OVER, y_axis * -1)
		else:
			change_anim(ANIM.CLIMB)
		climbing_audio_player.stream_paused = false
	else:
		actor.velocity.y = 0
		anim_player.pause()
		climbing_audio_player.stream_paused = true

	actor.move_and_slide()

	if is_end_of_ladder:
		change_anim(ANIM.CLIMB_END)
		transition_to.emit("stand")

# note sure if this is the best way to check this, but if the player is stuck
# on a moving ladder, return true so we can do something
func stuck_on_moving_ladder():
	for idx in range(actor.get_slide_collision_count()):
		var collision = actor.get_slide_collision(idx)
		if collision:
			if collision.get_collider().name.to_lower().contains("movingladder"):
				return true
	return false

@warning_ignore("unused_parameter")
func _on_climb_over_checker_body_entered(body):
	var y_axis = Input.get_axis("up", "down")
	if y_axis == -1:
		should_climb_over = true
	elif y_axis == 1:
		should_climb_over = false
