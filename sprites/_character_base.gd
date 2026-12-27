class_name CharacterBase extends CharacterBody2D

@onready var state_machine      = $StateMachine

@export var move_speed     : float   = 120.0
@export var jump_speed     : float   = -274
@export var climb_speed    : float   = 100.0
@export var gravity        : float   = 0.0
@export var move_direction : Vector2 = Vector2.RIGHT
@export var invincible     : bool    = false

var on_ladder        : bool   = false
var on_ladder_top    : bool   = false
var side_of_screen   : int    = Global.LEFT
var frozen           : bool   = false

# Called when the node enters the scene tree for the first time.
func _ready():
	if gravity == 0.0:
		gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func freeze(should_freeze : bool):
	frozen = should_freeze
