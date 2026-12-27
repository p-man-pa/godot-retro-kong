extends Node2D

var start_pos = Vector2i(0,0)
var in_air = false
var jump_speed
var jump_height = 104

func _ready():
	Global.resize_screen()
	Global.player.freeze(false)
	Global.PlayerInvincible = true
	jump_speed = -sqrt(2 * Global.player.mario_gravity * (jump_height / Global.STRETCH))
	#print(jump_speed)

func _process(delta):
	
	if Global.player.is_jumping and in_air == false:
		in_air = true
		start_pos = Global.player.jump_start_pos
	elif in_air and Global.player.is_jumping == false:
		in_air = false
	elif in_air == false and start_pos > Vector2i.ZERO:
		print("S: ", start_pos, " E: ", Vector2i(Global.player.position))
		start_pos = Vector2i.ZERO
	
