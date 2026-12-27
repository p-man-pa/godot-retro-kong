extends StaticBody2D

@export var play_dir      = 1      # conveyor move direction: -1 = left, 1 = right
@export var tile_length   = 1      # length of the conveyor belt in tiles
@export var extend_left   = 2      # number of extra sections to extend left 
@export var extend_right  = 2      # number of extra sections to extend right

@onready var conveyor_belt = $"."
@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

var prev_velocity_x

# Called when the node enters the scene tree for the first time.
func _ready():
	# build the conveyor based on the length of tiles specified length
	for idx in range (tile_length):
		var node : Sprite2D = sprite.duplicate()
		node.name = node.name + str(idx+1)
		node.position = Vector2((idx * Global.TILE_SIZE) + sprite.position.x, sprite.position.y)
		node.visible = true
		sprite.get_parent().add_child(node)
		
	# update the collision shape to cover the length plus any extra
	var extend_amount =  extend_left + extend_right
	var x_offset = ((extend_left - extend_right) * Global.TILE_SIZE) / 2 * -1
	
	collision_shape.shape.size.x = ((tile_length + extend_amount) * Global.TILE_SIZE)
	collision_shape.position.x = \
	  collision_shape.shape.size.x / 2 - ((Global.TILE_SIZE * extend_amount) / 2) + x_offset
	
	# set the conveyor direction
	if play_dir == -1:
		FlipPlayDirection()
		
func FlipPlayDirection():
	conveyor_belt.constant_linear_velocity.x *= -1

func stop():
	conveyor_belt.constant_linear_velocity.x = 0

func freeze(shouldFreeze : bool):
	if shouldFreeze:
		prev_velocity_x = conveyor_belt.constant_linear_velocity.x
		conveyor_belt.constant_linear_velocity.x = 0
	else:
		conveyor_belt.constant_linear_velocity.x = prev_velocity_x 
