class_name FireFox extends CharacterBase

@onready var anim_player = $Direction/AnimationPlayer
@onready var anim_sprite = $Direction/AnimatedSprite2D

enum FireTypes { FireBallRed, FireBallBlue, FireFoxRed, FireFoxBlue }

@export var fire_type : FireTypes = FireTypes.FireFoxRed

var points: int:
	get:
		return 100

func _ready():
	super()
	Global.fireballs_deployed += 1
	Global.player_die.connect(kill)
	Global.stage_finished.connect(kill)
	
@warning_ignore("unused_parameter")
func _physics_process(delta):
	if frozen:
		return
	ChangeSpriteType(fire_type)
	ChangeDirection()
	move_and_slide()
	
func ChangeSpriteType(type : FireTypes) -> void:
	anim_sprite.play(FireTypes.keys()[type])
	
func ChangeDirection() -> void:
	if velocity.x > 0:
		anim_player.play("bounce_right")
	elif velocity.x < 0:
		anim_player.play("bounce_left")
		
func _on_hitbox_body_entered(body):
	if body.is_in_group("player") or body.is_in_group("hammers"):
		if Global.PlayerInvincible == false:
			kill()

func kill():
	Global.fireballs_deployed -= 1
	queue_free()

func freeze(should_freeze: bool):
	super(should_freeze)
	if frozen:
		anim_sprite.pause()
		anim_player.pause()
	else:
		anim_sprite.play()
		anim_player.play()

func _on_visible_on_screen_notifier_2d_screen_exited():
	kill()
