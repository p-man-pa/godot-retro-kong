class_name FreezeFreezeState extends MarioBaseState

func enter():
	anim_hammer.pause()
	anim_player.pause()
	
func exit():
	anim_hammer.play()
	anim_player.play()
