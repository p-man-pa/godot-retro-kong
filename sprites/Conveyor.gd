extends StaticBody2D

const RIGHT = 1
const LEFT = -1

@export var face_dir = 1
@export var play_dir = 1

@onready var conveyor = $"."
@onready var sprite = $AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
func _ready():
	
	# Face Right / Play Right = flip_h = false, flip_v = false
	# Face Right / Play Left  = flip_h = false, flip_v = true
	# Face Left  / Play Right = flip_h = true,  flip_v = true
	# Face Left  / Play Left  = flip_h = true,  flip_v = false

	sprite.flip_h = true if face_dir == LEFT else false
	if (face_dir == RIGHT and play_dir == LEFT):
		sprite.flip_v = true
	elif (face_dir == LEFT and play_dir == RIGHT):
		sprite.flip_v = true 
	else:
		sprite.flip_v = false
		
func FlipPlayDirection():
	sprite.flip_v = !sprite.flip_v
	
func stop():
	sprite.stop()

func freeze(shouldFreeze : bool):
	if shouldFreeze:
		sprite.pause()
	else:
		sprite.play() 
