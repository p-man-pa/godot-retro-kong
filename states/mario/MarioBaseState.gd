class_name MarioBaseState extends State

enum ANIM { 
	CLIMB, 
	CLIMB_END, 
	CLIMB_OVER, 
	DEAD,
	DIE, 
	HAMMER_RUN, 
	JUMP, 
	LAND, 
	RUN,
	SIT,
	STAND, 
}

@export var actor       : Mario
@export var anim_player : AnimatedSprite2D
@export var anim_hammer : AnimatedSprite2D
@export var floor_checker_l : RayCast2D 
@export var floor_checker_r : RayCast2D

var old_vel : float = 0.0

func _ready():
	pass

func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	check_position()
	#var diff = actor.velocity.y - old_vel
	#print_debug("Fall: ", diff)
	old_vel = actor.velocity.y

func change_anim(anim):
	change_anim_dir(anim, 1)

func change_anim_dir(_anim, dir):
	var new_anim : String
	match _anim:
		ANIM.CLIMB:      new_anim = "climb"
		ANIM.CLIMB_END:  new_anim = "climb_end"
		ANIM.CLIMB_OVER: new_anim = "climb_over"
		ANIM.DEAD:       new_anim = "dead"
		ANIM.DIE:        new_anim = "die"
		ANIM.HAMMER_RUN: new_anim = "hammer_run"
		ANIM.JUMP:       new_anim = "jump"
		ANIM.LAND:       new_anim = "land"
		ANIM.RUN:        new_anim = "run"
		ANIM.SIT:        new_anim = "sit"
		ANIM.STAND:      new_anim = "stand"
	if dir < 0:
		anim_player.play_backwards(new_anim)
	else:
		anim_player.play(new_anim)
		
func check_position():
	
	if not Global.StageComplete:
		
		# did player change sides of the board
		if actor.position.x < Global.viewport_center.x and actor.side_of_screen != Global.LEFT:
			actor.side_of_screen = Global.LEFT
			actor.player_changed_sides.emit(actor.side_of_screen)
		elif actor.position.x > Global.viewport_center.x and actor.side_of_screen != Global.RIGHT:
			actor.side_of_screen = Global.RIGHT
			actor.player_changed_sides.emit(actor.side_of_screen)

		# did player reach the goal
		var cur_pos = Vector2i(actor.position)
		if cur_pos == actor.goal_position_1 or cur_pos == actor.goal_position_2:
			transition_to.emit("Goal")
		
		# if on rivit stage, did the player collect all the rivits
		if Global.StageNumber == Global.STAGE_RIVITS:
			if Global.rivits_deployed == 0:
				transition_to.emit("Goal")

func check_for_fall():
	if floor_checker_l.is_colliding() or floor_checker_r.is_colliding():
		return
	transition_to.emit("Fall")
	
	
