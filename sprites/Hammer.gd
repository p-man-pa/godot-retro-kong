extends Area2D

# Called when the node enters the scene tree for the first time.
func _ready():
	Global.player_die.connect(pickup.bind())
	Global.stage_finished.connect(pickup.bind())

# Called whenever a hammer is picked up by a player
func pickup():
	queue_free()
