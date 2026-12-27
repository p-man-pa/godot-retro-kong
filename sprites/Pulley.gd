extends Node2D

@export var dir = Vector2.DOWN

# Called when the node enters the scene tree for the first time.
func _ready():
	if dir == Vector2.UP:
		$Sprite2D.flip_v = true
	else:
		$Sprite2D.flip_v = false
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if Global.pulley_collision_enabled:
		$CollisionShape2D.set_deferred("disabled", false)
	else:
		$CollisionShape2D.set_deferred("disabled", true)
