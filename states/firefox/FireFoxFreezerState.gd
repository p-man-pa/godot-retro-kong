class_name FireFoxFreezerState extends FireFoxBaseState

var freezer_timer : int

func enter():
	freezer_timer = 255  # of frames to freeze for
	
func exit():
	pass
	
func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	actor.velocity = Vector2.ZERO
	freezer_timer -= 1
	if freezer_timer == 0:
		transition_to.emit("move")
