extends Node2D

@onready var score_area : ScoreArea = $ScoreArea
@onready var how_high = $Audio/HowHigh
@onready var canvas_layer = $CanvasLayer

func _ready():
	#print_debug("L-", Global.level, " S-", Global.stage)
	score_area.show_bonus_timer(false)
	show_height()
	how_high.play()
	await how_high.finished
	var stage_path = Global.get_stage_path()
	Global.goto_scene(stage_path)

func show_height():
	for i in Global.stage:
		canvas_layer.get_child(i).visible = true
