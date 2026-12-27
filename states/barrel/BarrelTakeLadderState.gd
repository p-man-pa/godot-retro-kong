class_name BarrelTakeLadderState extends BarrelBaseState

@onready var barrel = $"../.."

func enter():
	actor.set_collision_mask_value(2, false)
	actor.velocity = Vector2.ZERO
	anim_sprite.play(actor.BarrelTypes.keys()[actor.type_drop])
	
func exit():
	actor.set_collision_mask_value(2, true)
	actor.move_direction.x *= -1
	
func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	actor.velocity = Vector2(0, actor.move_speed)
	actor.move_and_slide()
	if self.floor_checker.is_colliding() and self.ladder_bot_checker.is_colliding():
		transition_to.emit("Roll")
