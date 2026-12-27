extends Node2D

@onready var score_area : ScoreArea = $ScoreArea
@onready var kong : DonkeyKong = $Kong
@onready var kong_anim : AnimationPlayer = $Kong/AnimationPlayer
@onready var tile_map = $TileMap
@onready var platforms = $Platforms
@onready var ladders = $Ladders
@onready var pauline = $Pauline

func _ready():
	kong.kong_jump_on_platform.connect(_on_kong_jump_on_platform)
	kong.kong_remove_ladder.connect(_on_kong_remove_ladder)
	score_area.show_bonus_timer(false)
	await get_tree().create_timer(Global.LevelStartDelay).timeout
	kong.play_intro()
	await kong_anim.animation_finished # wait for climb to finish
	ladders.visible = false
	pauline.visible = true
	kong.play_jump_left()
	await kong_anim.animation_finished # wait for jump to finish
	Global.goto_scene(Global.cut_scene_how_high)

func _on_kong_jump_on_platform(val : int):
	var count = platforms.get_child_count() - 1
	var level = count - val
	platforms.get_child(level).visible = false
	if (level>0): platforms.get_child(level-1).visible = true

func _on_kong_remove_ladder(val : int):
	ladders.get_child(val).visible = false
