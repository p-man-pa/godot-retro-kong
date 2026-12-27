class_name FireFoxSpawnState extends FireFoxBaseState

func enter():
	# Apply velocity to jump only once when entering the state
#	actor.velocity = Vector2(actor.move_speed, actor.jump_speed) * actor.move_direction
	actor.velocity.y = actor.move_direction.y * actor.jump_speed
	actor.velocity.x = actor.move_direction.x * actor.move_speed
	
func exit():
	pass
	
func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	if actor.is_on_floor():
		transition_to.emit("move")
	else:
		actor.velocity.y += actor.gravity * _delta
