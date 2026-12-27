class_name MarioLandState extends MarioBaseState

func enter():
	actor.velocity = Vector2.ZERO

func exit():
	pass

func update(_delta: float):
	if actor.frozen:
		return
	super(_delta)

func physics_update(_delta: float):
	if actor.frozen:
		return
	super(_delta)
	actor.velocity.y += actor.gravity * _delta
	change_anim(ANIM.LAND)
	actor.move_and_slide()
	change_anim(ANIM.STAND)
	transition_to.emit("stand")

