class_name Cement extends RigidBody2D

signal kill_cement

var points: int:
	get:
		return 100

func _ready():
	Global.cement_deployed += 1
	Global.player_die.connect(kill)
	Global.stage_finished.connect(kill)

func _on_cement_hit_box_body_entered(body):
	if body.is_in_group("oil") or body.is_in_group("fallarea"):
		print(body.name)
		kill()

func _on_hitbox_body_entered(body):
	if body.is_in_group("player") or body.is_in_group("hammers"):
		kill()

func kill():
	Global.cement_deployed -= 1
	queue_free()
