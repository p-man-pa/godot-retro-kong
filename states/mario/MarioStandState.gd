class_name MarioStandState extends MarioBaseState

func enter():
	print("STAND")
	actor.velocity = Vector2.ZERO
	anim_player.pause()

func exit():
	pass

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
	actor.velocity.y += actor.gravity * _delta
	actor.move_and_slide()
