class_name StageBase extends Node2D

#-------------------------------------------------------------------------------
# NODE POINTERS
#-------------------------------------------------------------------------------

@onready var score_area : ScoreArea  = $ScoreArea
@onready var player_spawn  = $SpawnPoints/PlayerSpawn
@onready var player_goal_1 = $SpawnPoints/PlayerGoal1
@onready var player_goal_2 = $SpawnPoints/PlayerGoal2
@onready var background_loop_1 = $Audio/background_loop_1
@onready var background_loop_2 = $Audio/background_loop_2
@onready var background_loop_4 = $Audio/background_loop_4
@onready var stage_clear_1 = $Audio/stage_clear_1

#-------------------------------------------------------------------------------
# VARIABLES
#-------------------------------------------------------------------------------

var changing_scenes = false

#-------------------------------------------------------------------------------
# FUNCTIONS
#-------------------------------------------------------------------------------

func _ready():
	randomize()
	Global.resize_screen()
	Global.player.visible  = false
	Global.player.position = player_spawn.position
	
	Global.barrels_deployed = 0
	Global.barrels_thrown   = 0
	
	# initialize the score area, but don't start level until initial delay is over
	score_area.show_bonus_timer(true)
	score_area._ready()   

	await get_tree().create_timer(Global.LevelStartDelay).timeout
	spawn_player()
	score_area.start_bonus_timer()

func _process(delta):
	pass

#-------------------------------------------------------------------------------
# HELPER FUNCTIONS
#-------------------------------------------------------------------------------

func spawn_player():
	Global.player.goal_position_1 = player_goal_1.position
	Global.player.goal_position_2 = player_goal_2.position
	Global.player.player_reached_goal.connect(_on_player_reached_goal)
	Global.player.player_died.connect(_on_player_died)
	Global.player.freeze(false)
	Global.player.visible = true

func new_game():
	next_level()

func next_level():
	Global.level += 1
	Global.stage = 1
	Global.InternalDifficulty = Global.level #defaults to the number of the current level
	
func next_stage():
	Global.score = Global.score + int(score_area.score_bonus.text)
	Global.player.visible = false
	Global.stage = Global.stage + 1
	if Global.get_stage_index() == 0:
		next_level()
	Global.StageComplete = false
	changing_scenes = false
	#print("L=", Global.level, "-", Global.stage, " : ", Global.get_stage_path())
	Global.goto_scene(Global.cut_scene_how_high)

func replay_stage():
	Global.goto_scene(Global.cut_scene_how_high)

func stop_all_background_music_and_timers():
	score_area.stop_bonus_timer()
	background_loop_1.stop()
	background_loop_2.stop()
	background_loop_4.stop()
	
func _on_player_died():
	stop_all_background_music_and_timers()
	
func _on_player_reached_goal():
	Global.StageComplete = true
	Global.stage_finished.emit()
	
func _on_stage_finished():
	stop_all_background_music_and_timers()
	Global.StageComplete = true
