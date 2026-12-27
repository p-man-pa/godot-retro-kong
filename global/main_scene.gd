extends Control

func _ready():
	pass
	
func load_stage(stage_num : int):
	var stage_path = 'res://stages/stage_'+str(stage_num).pad_zeros(2)+'.tscn'
	Global.goto_scene(stage_path)

func _on_barrels_pressed():
	load_stage(1)

func _on_conveyor_pressed():
	load_stage(2)

func _on_elevator_pressed():
	load_stage(3)

func _on_rivet_pressed():
	load_stage(4)
