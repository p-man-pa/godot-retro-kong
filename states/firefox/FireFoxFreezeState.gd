class_name FireFoxFreezeState extends FireFoxBaseState

@export var anim_player : AnimationPlayer
@export var anim_sprite : AnimatedSprite2D

func enter():
	anim_sprite.pause()
	anim_player.pause()
	
func exit():
	anim_sprite.play()
	anim_player.play()
