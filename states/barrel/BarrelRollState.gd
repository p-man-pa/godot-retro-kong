class_name BarrelRollState extends BarrelBaseState

var over_ladder = false

func enter():
	actor.velocity.x = actor.move_direction.x * actor.move_speed
	if actor.velocity.x < 0:
		anim_sprite.play_backwards(actor.BarrelTypes.keys()[actor.type_roll])
	else:
		anim_sprite.play(actor.BarrelTypes.keys()[actor.type_roll])

func exit():
	pass
	
func update(_delta: float):
	check_for_fall()
	check_for_ladder_drop()
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	actor.velocity.y += actor.gravity * _delta
	actor.move_and_slide()

func check_for_fall():
	if floor_l_checker.is_colliding() or floor_r_checker.is_colliding():
		return
	transition_to.emit("Fall")

func check_for_ladder_drop():
	
	if ladder_top_checker.is_colliding() and not over_ladder:

		# TODO: the first thing that is checked is whether or not the oil can is on fire.
		# if the oil can is not yet on fire, then the barrel will take the ladder every time.
		if Global.oil_can_on_fire == false:
			snap_to_center_of_ladder(ladder_top_checker)
			transition_to.emit("TakeLadder")
			over_ladder = true
			return
			
		# if the barrel is near the same level or below player, never take ladder
		if actor.position.y > Global.player.position.y:
			return

		var R1 = randi() & 255 # random number between 0 and 255 inclusive
		var R2 = R1 & 3        # random number between 0 and 3 inclusive, based on R1

		# if the random number is greater or equal, the barrel will never go down the ladder (1,2, or 3)
		if (R2 >= ((Global.InternalDifficulty/2.0)+1)):
			return
 
		var xaxis = Input.get_axis("left", "right")
		if actor.position.x == Global.player.position.x or \
		   actor.position.x < Global.player.position.x and (xaxis == Global.LEFT) or \
		   actor.position.x > Global.player.position.x and (xaxis == Global.RIGHT) or \
		   R1 & 24 == 0:
			snap_to_center_of_ladder(ladder_top_checker)
			transition_to.emit("TakeLadder")
	
	over_ladder = ladder_top_checker.is_colliding()

# Moves Barrel to line up with the center of a ladder
func snap_to_center_of_ladder(checker: RayCast2D):
	var tile_map : TileMap = checker.get_collider()
	var rid = checker.get_collider_rid()
	var tile_coord = tile_map.get_coords_for_body_rid(rid)
	actor.position.x = (tile_coord.x + 0.5) * tile_map.tile_set.tile_size.x + tile_map.position.x

