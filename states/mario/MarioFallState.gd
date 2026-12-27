class_name MarioFallState extends MarioBaseState

func enter():
	actor.velocity.x = 0
	
func exit():
	pass
	
func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	actor.velocity.y += actor.gravity * _delta
	actor.move_and_slide()
	if actor.is_on_floor():
		transition_to.emit("Die")
