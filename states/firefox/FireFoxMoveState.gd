class_name FireFoxMoveState extends FireFoxBaseState

var reverse_timer : int = 43 # of frames it takes to reverse direction

func enter():
	randomize()
	actor.move_speed = 160 # <-- TODO: make this configurable

func exit():
	pass
	
func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	move()
	actor.velocity.y = actor.gravity * _delta

#--------------------------------------------------------------------------------
# Determine when and if the enemy moves
#--------------------------------------------------------------------------------
func move():
	var can_move = true
	var frame_count = Engine.get_frames_drawn()

	# use the internal difficulty to determine if it's time to move
	match Global.InternalDifficulty:
		0, 1: can_move = true if (frame_count % 2) == 0 else false # move every other frame
		2:    can_move = true if (frame_count & 7) < 5  else false # move for 5 consecutive frames out of every 8
		3, 4: can_move = true if (frame_count & 3) < 3  else false # move 3 out of every 4 frames
		_:    can_move = true if (frame_count & 7) < 7  else false # level 5 and above move 7 out of 8 frames

	# make sure can move
	if can_move:
		
		if floor_ray.is_colliding():
			handle_freezing()
			handle_reversing()
			
			# check the ladders 25% of the time
			var rnd = randf()
			if rnd < 0.25:
#			var rnd = (randi() % 256) & 0x18
#			if !rnd:
				# left moving enemies never check the ladders or move 25% of time
				if actor.move_direction.x == Global.LEFT:
					return
				else:
					handle_ladder_check()
		else:
			# change direction when we hit a platform edge
			actor.move_direction *= -1

		# move
		actor.velocity.x = actor.move_speed * actor.move_direction.x
	else:
		# stop all movement
		actor.velocity = Vector2.ZERO
		
#--------------------------------------------------------------------------------
# Randomly reverses direction of a fireball
#--------------------------------------------------------------------------------
func handle_reversing() -> void:
	if reverse_timer == 0: # check if the firefox reverse direction timer has reached 0
		reverse_timer = 43 # the direction reverse timer back to 43
		if randf() > 0.5:  # 50/50 chance of reversal
			actor.move_direction.x *= -1
	else:
		reverse_timer -= 1
		
#--------------------------------------------------------------------------------
# Determine if a fireball should be frozen for a specified amount of time
# (check every 256 frames and no freezers are allowed until difficulty 3)
#--------------------------------------------------------------------------------
func handle_freezing() -> void:
	if Global.InternalDifficulty >= 3:
		if Engine.get_frames_drawn() % 256 == 0:
			# 25% probability every 256 frames of entering freezer mode
			if randf() > 0.75:
				transition_to.emit("freeze")

#--------------------------------------------------------------------------------
# Determine if a fireball should check for ascending or descending a ladder
#--------------------------------------------------------------------------------
func handle_ladder_check():

	# dip if climbing is disabled
	if Global.StageNumber == 2:
		if actor.position.y > Global.conveyor_top_ypos:
			return
	
	# check if at the top of a ladder
	if floor_checker.is_colliding() and ladder_top_checker.is_colliding():
		# start down the ladder if player is below enemy
		if actor.position.y < Global.player.position.y:
			actor.move_direction = Vector2(0, Global.DOWN)
			transition_to.emit("climb")

	# check if at bottom of the ladder
	if floor_checker.is_colliding() and ladder_bot_checker.is_colliding():
#		# start up the ladder
		actor.move_direction = Vector2(0, Global.UP)
		transition_to.emit("climb")
