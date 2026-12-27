class_name MarioGoalState extends MarioBaseState

func enter():
	anim_hammer.pause()
	anim_player.pause()	
	actor.velocity = Vector2.ZERO
	if Global.StageNumber != Global.STAGE_RIVITS:
		actor.set_stand_direction()
	anim_player.pause()
	actor.player_reached_goal.emit()

func exit():
	pass

func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	actor.velocity = Vector2.ZERO
	actor.move_and_slide()
