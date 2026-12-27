class_name BarrelDropState extends BarrelBaseState

var frame_count     = 0
var last_platform_y = 0
var wild_max_xvel   = 170
var xvel            = 0

func enter():
	frame_count = 0
	actor.set_collision_mask_value(2, false)
	anim_sprite.play(actor.BarrelTypes.keys()[actor.type_drop])
	xvel = get_x_velocity()
	actor.velocity = Vector2(xvel, actor.move_speed)

func get_x_velocity() -> float:
	var vel = 0
	match actor.wild_type:

		Barrel.WildTypes.WildL1First:
			vel = 0

		Barrel.WildTypes.WildL2First:
			vel = 117

		Barrel.WildTypes.WildL3First:
			vel = 157

		# Type 1 wild barrels randomly bounce left and right without being
		# influenced by player position by using a random number between 
		# -wild_max_xvel and wild_max_xvel
		Barrel.WildTypes.WildType1:
			vel = randf_range(wild_max_xvel * -1, wild_max_xvel)

		# Type 2 wild barrels bounce left and right and are programmed to 
		# bounce in the players direction (their potential to bounce right
		# is twice their potential to bounce left, but if they bounce right,
		# they must bounce right at least the distance of its maximum 
		# potential to move left -i.e -x to 0 on the left, and x to 2x on 
		# the right)
		Barrel.WildTypes.WildType2:
			# bounce in the direction of the player
			if (Global.player.position.x < actor.position.x):
				# bounce left between -BarrelWildMaxXVel and 0
				vel = randf_range(wild_max_xvel * -1, 0)
			else:
				# bounce right between BarrelWildMaxXVel and 2*BarrelWildMaxXVel
				vel = randf_range(wild_max_xvel, wild_max_xvel * 2)

		# Type 3 wild barrels always bounce towards the player, however, they 
		# are programmed to traverse exactly half the remaining horizontal 
		# distance to player (as measured at time of bounce) between each bounce
		Barrel.WildTypes.WildType3:
			#TODO: need to figure this out, for now just do type 2
			
			# bounce in the direction of the player
			if (Global.player.position.x < actor.position.x):
				# bounce left between -BarrelWildMaxXVel and 0
				vel = randf_range(wild_max_xvel * -1, 0)
			else:
				# bounce right between BarrelWildMaxXVel and 2*BarrelWildMaxXVel
				vel = randf_range(wild_max_xvel, wild_max_xvel * 2)
		
		Barrel.WildTypes.WildBomb:
			vel = 0

		# if the last wild barrel left the screen or was smashed before reaching 
		# the lowest girder then kong will throw a Bomb Transitional Barrel which
		# drops one girder lower than the last girder hit by a wild barrel, then 
		# it will transition to a regular wild barrel
		Barrel.WildTypes.WildBombTransitional:
			# TODO: DO THIS LATER
			#if (Last Girder Hit != Bottom Girder)
			# drop bomb barrel to girder after last hit
			#else
			
			# for now, just do a bomb
			vel = 0
			actor.wild_type = Barrel.WildTypes.WildBomb

	return vel
	
func exit():
	pass
	
func update(_delta: float):
	#if actor.frozen:
		#return
	if frame_count > 15:
		if actor.wild_type == Barrel.WildTypes.WildBomb and \
		actor.position.y < Global.barrel_bottom_drop_y:
			actor.set_collision_mask_value(2, false)
		else:
			actor.set_collision_mask_value(2, true)
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	frame_count += 1
	actor.velocity.x = xvel
	actor.velocity.y += (actor.gravity * 0.75) * _delta
	actor.move_and_slide()
	if actor.is_on_floor():
		# store Y value when it hits a platform
		last_platform_y = actor.position.y
		if last_platform_y > Global.barrel_bottom_drop_y:
			actor.move_direction.x = 1
			transition_to.emit("Bounce")
		else:
			# don't bounce bombs
			#if actor.wild_type != Barrel.WildTypes.WildBomb:
			#	actor.velocity = Vector2(0, actor.jump_speed * 0.3)
			actor.set_collision_mask_value(2, false)
			frame_count = 0
			xvel = get_x_velocity()
