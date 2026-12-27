class_name MovingLadder extends Node2D

@export var down_speed    : float   = 25
@export var up_speed      : float   = 50
@export var move_distance : float   = 48
@export var wait_timer    : int     = 255

@onready var ladder            = $Ladder
@onready var collision_shape_1 = $CollisionShape2D
@onready var moving_ladder     = $"."

enum LadderState {
	UP, 
	MOVING_DOWN, 
	DOWN, 
	MOVING_UP,
	STOP
}

var _state    = LadderState.UP
var WaitTimer : int
var TargetTop : Vector2 = Vector2(0, 0)
var TargetBot : Vector2
var speed     = 25
var frozen    : bool = false

func _ready():
	Global.player_die.connect(stop_ladder.bind())
	Global.stage_finished.connect(stop_ladder.bind())
	randomize()
	TargetBot = Vector2(0, move_distance)
	WaitTimer = wait_timer
	collision_shape_1.disabled = true

func stop_ladder():
	_state = LadderState.STOP
	
func _process(delta):
	if frozen:
		return
		
	match _state:
		
		# ladder is all the way up
		LadderState.UP:
			WaitTimer -= 1
			if WaitTimer == 0:
				collision_shape_1.disabled = false
				_state = LadderState.MOVING_DOWN
			
		# ladder is moving down
		LadderState.MOVING_DOWN:
			ladder.position = ladder.position.move_toward(TargetBot, delta * down_speed)
			if ladder.position == TargetBot:
				WaitTimer = wait_timer
				_state = LadderState.DOWN

		# ladder is all the way down
		LadderState.DOWN:
			if randi() & 60 == 0:
				_state = LadderState.MOVING_UP
				
		# ladder is mobing up
		LadderState.MOVING_UP:
			ladder.position = ladder.position.move_toward(TargetTop, delta * up_speed)
			if ladder.position == TargetTop:
				collision_shape_1.disabled = true
				WaitTimer = wait_timer
				_state = LadderState.UP
		
		LadderState.STOP:
			pass
			
func freeze(should_freeze: bool):
	frozen = should_freeze	
