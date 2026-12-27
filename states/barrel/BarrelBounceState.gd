class_name BarrelBounceState extends BarrelBaseState

func enter():
	actor.velocity = Vector2(0, actor.jump_speed)

	# if player is below the barrel change direction so it keeps rolling down;
	# otherwise, just let it roll off the screen--blue barrels always keep rolling
	# we do adjust the players Y pos by 2x the tile size to prevent the barrels 
	# from rolling off the screen when mario is jumping as the barrel falls
	if (actor.position.y < Global.player.position.y + (Global.TILE_SIZE * 2)) or \
	   (actor.type_roll == actor.BarrelTypes.BlueRoll):
		actor.move_direction *= -1

	if actor.velocity.x < 0:
		anim_sprite.play_backwards(actor.BarrelTypes.keys()[actor.type_roll])
	else:
		anim_sprite.play(actor.BarrelTypes.keys()[actor.type_roll])
			
func exit():
	pass
	
func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	actor.velocity.x = actor.move_direction.x * actor.move_speed * 0.6
	actor.velocity.y += actor.gravity * _delta
	actor.move_and_slide()
	if actor.is_on_floor():
		transition_to.emit("Roll")
