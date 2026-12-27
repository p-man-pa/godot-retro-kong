class_name MarioRunState extends MarioBaseState

@export var running_audio_player : AudioStreamPlayer

func enter():
	print("RUN")
	running_audio_player.play()

func exit():
	running_audio_player.stop()
	anim_player.pause()
	
func update(_delta: float):
	if actor.frozen:
		return
	super(_delta)
	actor.handle_inputs()
	check_for_fall()

func physics_update(_delta: float):
	if actor.frozen:
		return
	super(_delta)
	actor.move_direction.x = Input.get_axis("left", "right")
	if actor.move_direction.x:
		actor.direction.scale.x = actor.move_direction.x
	actor.velocity.x = actor.move_direction.x * actor.move_speed
	actor.velocity.y += actor.gravity * _delta
	change_anim(ANIM.RUN)
	actor.move_and_slide()

