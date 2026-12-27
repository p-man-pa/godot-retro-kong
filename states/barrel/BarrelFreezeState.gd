class_name BarrelFreezeState extends BarrelBaseState

func enter():
	anim_sprite.pause()
	
func exit():
	anim_sprite.play()

func update(_delta: float):
	pass

func physics_update(_delta: float):
	pass
