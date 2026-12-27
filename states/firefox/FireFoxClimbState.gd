class_name FireFoxClimbState extends FireFoxBaseState

func enter():
	# snap to center of ladder
	@warning_ignore("integer_division")
	actor.position = actor.position.snapped(Vector2(Global.TILE_SIZE/2, 0))
	# Stop checking for platform collisions while climbing down
	if actor.move_direction.y == Global.DOWN:
		actor.set_collision_mask_value(2, false)

func exit():
	# Resume checking for platform collisions
	actor.set_collision_mask_value(2, true)

func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	climb()

func climb():
	
	# if moving up and down the ladder / dismounting
	if floor_checker.is_colliding() and ladder_bot_checker.is_colliding() and actor.move_direction.y == Global.DOWN:
		actor.move_direction = Vector2(Global.LEFT, 0)
		transition_to.emit("move")
		return
		
	# dismount if just hit the top of a ladder
	if floor_checker.is_colliding() and ladder_top_checker.is_colliding() and actor.move_direction.y == Global.UP:
		actor.move_direction = Vector2(Global.LEFT, 0)
		transition_to.emit("move")
		return
	
	# move up or down the middle of a ladder
	if actor.move_direction.y == Global.UP:
		actor.velocity = Vector2(0, (actor.climb_speed / 3) * actor.move_direction.y)
	elif actor.move_direction.y == Global.DOWN:
		actor.velocity = Vector2(0, actor.climb_speed * actor.move_direction.y)

	# make sure collisisions are back on after starting down a ladder
	if !ladder_top_checker.is_colliding():
		actor.set_collision_mask_value(2, true)


