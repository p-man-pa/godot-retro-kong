class_name MarioHammerState extends MarioBaseState

@export var hammer_audio_player : AudioStreamPlayer
@export var hammer_timer_1 : Timer
@export var hammer_timer_2 : Timer

@onready var hammer_collision = $"../../Direction/AnimatedHammer/HammerCollision"
@onready var hammer_collision_top = $"../../Direction/AnimatedHammer/HammerCollision/CollisionTop"
@onready var hammer_collision_bot = $"../../Direction/AnimatedHammer/HammerCollision/CollisionBot"

func enter():
	hammer_collision.monitoring = true
	hammer_collision.monitorable = true
	anim_hammer.visible = true
	anim_hammer.play("hammer1")
	hammer_audio_player.play()
	hammer_timer_1.start()
	
func exit():
	hammer_collision.monitoring = false
	hammer_collision.monitorable = false
	anim_hammer.visible = false
	anim_hammer.stop()
	hammer_audio_player.stop()
	
func update(_delta: float):
	if actor.frozen:
		return
	super(_delta)

	# if frame 0 then hammer is up, otherwise it's down
	if anim_player.frame == 0:
		hammer_collision_top.disabled = false
		hammer_collision_bot.disabled = true
	else:
		hammer_collision_top.disabled = true
		hammer_collision_bot.disabled = false
	
	
func physics_update(_delta: float):
	if actor.frozen:
		return
	super(_delta)
	actor.velocity.y += actor.gravity * _delta
	if actor.is_on_floor():
		actor.move_direction.x = Input.get_axis("left", "right")
		if actor.move_direction.x:
			actor.direction.scale.x = actor.move_direction.x
			actor.velocity.x = actor.move_direction.x * actor.move_speed
			change_anim(ANIM.HAMMER_RUN)
		else:
			actor.velocity.x = 0
			anim_player.pause()
	actor.move_and_slide()

#-------------------------------------------------------------------------------------------------

func _on_hammer_timer_1_timeout():
	anim_hammer.play("hammer2")
	hammer_timer_2.start()

func _on_hammer_timer_2_timeout():
	anim_hammer.visible = false
	if actor.velocity.x != 0:
		change_anim(ANIM.RUN)
		transition_to.emit("run")
	else:
		change_anim(ANIM.STAND)
		transition_to.emit("stand")

func _on_hammer_collision_body_entered(body):
	if body.is_in_group("enemy"):
		body.kill()
		Global.explode_item(get_parent(), body.points, body.position, Vector2(0, -15))
