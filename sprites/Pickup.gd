extends Area2D
 
@export_enum("hat", "purse", "umbrella") var item_name: String = "hat"
@export var location : Vector2 = Vector2.ZERO

var textures = {
	'hat'      : preload('res://assets/objects/SpriteHat.png'),
	'purse'    : preload('res://assets/objects/SpritePurse.png'),
	'umbrella' : preload('res://assets/objects/SpriteUmbrella.png')
	}

var points: int:
	get:
		return points
	set(value):
		points = value

@onready var sprite = $PickupItem

# Called when the node enters the scene tree for the first time.
func _ready():
	Global.player_die.connect(pickup.bind())
	Global.stage_finished.connect(pickup.bind())
	set_value()
	position = location
	sprite.texture = textures[item_name]
	sprite.visible = true

func pickup():
	sprite.visible = false
	queue_free()

func set_value():
	match Global.LevelNumber:
		0, 1: 
			points = 300
		2:
			points = 500
		_:
			points = 800
