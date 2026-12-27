class_name Explode extends Node2D

@onready var explode = $"."
@onready var anim_player = $AnimationPlayer

func _ready():
	Global.freeze_objects(true)
	anim_player.play("default")

@warning_ignore("unused_parameter")
func _on_animation_player_animation_finished(anim_name):
	Global.freeze_objects(false)
	queue_free()
