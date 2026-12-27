extends Node2D

const TOP = Vector2(312, 265)
const BOT = Vector2(120, 739)

@export var speed       = 3.0
@export var direction   = Vector2.ZERO
@export var destination = Vector2.ZERO

#var tile_size = Vector2(Global.TILE_SIZE, Global.TILE_SIZE)
var move_to   = Vector2.ZERO
var is_reset  = false
var tween     = null

#@onready var platform = $Platform
@onready var elevator_platform = $"."
@onready var platform = $Platform
@onready var player = $"../../Player"

# Called when the node enters the scene tree for the first time.
func _ready():
	start_tween()

func start_tween():
	if direction == Vector2.UP: 
		move_to = destination - elevator_platform.position - Vector2(0, Global.TILE_SIZE/2)
	elif direction == Vector2.DOWN:
		move_to = destination - elevator_platform.position + Vector2(0, Global.TILE_SIZE/2)
	
	var duration = (elevator_platform.position - destination).length() / float(speed * Global.TILE_SIZE)
	tween = get_tree().create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.connect("finished", _on_tween_finished.bind())
	tween.tween_property(platform, "position", move_to, duration).set_trans(Tween.TRANS_LINEAR)
	
func reset_location():
	if direction == Vector2.UP:
		elevator_platform.position = BOT + Vector2(0, Global.TILE_SIZE/2)
		platform.position = BOT - elevator_platform.position + Vector2(0, Global.TILE_SIZE/2)
	elif direction == Vector2.DOWN:
		elevator_platform.position = TOP + Vector2(0, Global.TILE_SIZE/2)
		platform.position = TOP - elevator_platform.position + Vector2(0, Global.TILE_SIZE/2)

func _on_tween_finished():
	if !is_reset:
		tween.kill()
		reset_location()
		start_tween()

func _on_player_die():
	tween.kill()
	
func _on_stage_finished():
	tween.kill()

func freeze(should_freeze: bool):
	if should_freeze:
		tween.pause()
	else:
		tween.play()
