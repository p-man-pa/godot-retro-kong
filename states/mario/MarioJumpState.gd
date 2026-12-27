class_name MarioJumpState extends MarioBaseState

@export var jumping_audio_player : AudioStreamPlayer
@export var hammer_sprite : Sprite2D
@export var hammer_collision : Area2D

@onready var jump_over_checker = $"../../JumpOverChecker"
@onready var pickup = $"../../Audio/pickup"

var is_jumping   : bool  = false
var is_bouncing  : bool  = false
var fetch_hammer : bool  = false
var old_y        : float = 0.0   # used to track fall distance

func enter():
	print("JUMP")
	# Apply velocity to jump only once when entering the state
	actor.velocity.y = actor.jump_speed
	change_anim(ANIM.JUMP)
	jumping_audio_player.play()
	is_jumping = true
	actor.is_jumping = true
	old_y  = actor.position.y # record where the jump started
	
func exit():
	jumping_audio_player.stop()
	is_bouncing = false
	hide_hammer()
	is_jumping = false
	actor.is_jumping = false
	
func update(_delta: float):
	if actor.frozen:
		return
	super(_delta)
	var diff = actor.position.y - old_y
	if diff > Global.MAX_FALL:
		transition_to.emit("die") 
		# TODO: should be a "fall to death" state

func physics_update(_delta: float):
	if actor.frozen:
		return
	super(_delta)
	actor.velocity.y += actor.gravity * _delta
	check_bounce()
	check_hammer()
	actor.move_and_slide()
	check_landing()

func check_bounce():
	if !is_bouncing:
		for idx in range(actor.get_slide_collision_count()):
			var collision = actor.get_slide_collision(idx)
			if collision:
				if collision.get_collider().name.to_lower() == "walls":
					is_bouncing = true
					actor.flip_dir()
					actor.velocity.y *= -1
					actor.velocity.x = actor.move_speed * actor.move_direction.x
					return

func check_hammer():
	if fetch_hammer:
		hammer_sprite.visible = true

func hide_hammer():
	hammer_sprite.visible = false
	fetch_hammer = false

func check_landing():
	if actor.is_on_floor():
		if fetch_hammer:
			transition_to.emit("hammer")
		else:
			transition_to.emit("land")
		
func _on_player_hit_box_area_entered(area):
	if area.is_in_group("hammers"):
		area.pickup()
		fetch_hammer = true

@warning_ignore("unused_parameter")
func _on_jump_over_checker_area_exited(area):
	pass

func _on_jump_over_checker_body_exited(body):
	if is_jumping and body.is_in_group("enemy"):
		Global.show_score(get_parent(), body.points, body.position, Vector2(0,-15))
		Global.score += body.points
		
