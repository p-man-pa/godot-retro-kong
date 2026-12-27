extends Node

#-------------------------------------------------------------------------------
# CONSTANTS
#-------------------------------------------------------------------------------------------------

const DEBUG_STATS  = false        # display stats overlay

const LEFT         = -1           # direction left
const RIGHT        = 1            # direction right
const UP           = -1           # direction up
const DOWN         = 1            # direction down

const STRETCH      = 2.25         # screen size multiplier
const TILE_SIZE    = 24           # the size of each tile
const FLOOR        = Vector2.UP   # floor is the top of the tile
const MAX_FALL     = 48           # max distance player can fall before death

const STAGE_MAX : int = 6
const LEVEL_MAX : int = 5

const STAGE_BARRELS  : int = 1
const STAGE_CONVEYOR : int = 2
const STAGE_ELEVATOR : int = 3
const STAGE_RIVITS   : int = 4

const DEFAULT_INFINITE_LIVES : int = 9999
const DEFAULT_START_LIVES    : int = 3

#-------------------------------------------------------------------------------
# CUSTOM SIGNALS
#-------------------------------------------------------------------------------------------------

signal player_die       # subscribe to know when the player dies
signal stage_finished   # subscribe to know when the stage is finished
signal deploy_fireball  # subscribe to know when to deploy a fireball
signal rivit_pickup     # subscribe to know when the player picks up a rivit

#-------------------------------------------------------------------------------
# SCORE VARIABLES
#-------------------------------------------------------------------------------------------------

signal lives_changed(new_value) # emitted when the player lives updates
signal level_changed(new_value) # emitted when the player level updates
signal stage_changed(new_value) # emitted when the player stage updates
signal score_changed(new_value) # emitted when the player score updates
signal bonus_changed(new_value) # emitted when the player bonus updates

var lives : int = 0:
	get:
		return lives
	set(value):
		lives = value
		emit_signal('lives_changed', lives)

var level : int = 0:
	get:
		return level
	set(value):
		level = value
		emit_signal('level_changed', level)

var stage : int = 0:
	get:
		return stage
	set(value):
		stage = value
		emit_signal('stage_changed', stage)

var score : int = 0:
	get:
		return score
	set(value):
		score = value
		emit_signal('score_changed', score)

var bonus : int = 0:
	get:
		return Global.BonusTimer
	set(value):
		BonusTimer = value
		emit_signal('bonus_changed', BonusTimer)

#-------------------------------------------------------------------------------
# GLOBAL VARIABLES
#-------------------------------------------------------------------------------------------------

var viewport_center : Vector2 = Vector2.ZERO  # defines the center of the playable area  

# game options
var StartScore      : int = 0        # starting score (always zero)
var StartLevel      : int = 1        # starting game level 1-99
var StartStage      : int = 1        # starting stage 1-4
var StartLives      : int = 3        # how many lives to start with
var StartBonus      : int = 5000     # bonus timer starting value
var StartSkipIntro  : bool = false   # skip the intro screen
var StartInvincible : bool = false   # does the play start invincible
var StartFreezeBonus: bool = false   # freeze bonus timer

# global player info
var player           : Mario         # so player can be accessed globally
var PlayerInvincible : bool = false  # player invincible
var PlayerDead       : bool = false  # player dead flag

var main_scene                    # so main scene can be accessed globally
var pauline            : Pauline  # so we can access pauline globally

var LevelNumber           : int = 1      # current level
var LevelStartDelay       : float = 2.0  # delay before level starts

var StageNumber           : int = 1      # the stage within the level
var StageComplete         : bool = false # the stage is completed

var InternalDifficulty    : int = 1      # varies from 1 to 5

var BonusTimer            : int = 5000   # current bonus timer value
var BonusTimerDec         : int = 100    # current bonus timer decrement

var main_menu             = "res://interface/main_menu.tscn"
var main_options          = "res://interface/main_options.tscn"

var cut_scene_intro       = "res://stages/cut_scene_intro.tscn"
var cut_scene_how_high    = "res://stages/cut_scene_how_high.tscn"

var fireballs             = preload("res://sprites/FireFox.tscn")
var fireballs_deployed    = 0            # number of fireballs deployed
var fireballs_max         = 5            # max number of fireballs allowed

var cement_tray           = preload("res://sprites/Cement.tscn")
var cement_deployed       = 0            # number of pies deployed
var cement_max            = 6            # max number of pies allowed

var rivit                 = preload("res://sprites/Rivit.tscn")
var rivits_deployed       = 8            # number of rivits left on sreen
var rivits_max            = 8            # max number of rivits allowed

var barrel_scene          = preload("res://sprites/Barrel.tscn")
var barrels_deployed      = 0            # number of barrels deployed
var barrels_max           = 10           # max number of barrels allowed
var barrels_thrown        = 0            # tracks total number of barrels
var barrel_bottom_drop_y  = 700          # last beam location for dropped barrels

var oil_can_on_fire       = false        # is the oil can on fire?

var score_scene           = preload("res://sprites/Score.tscn")
var explode_scene         = preload("res://sprites/Explode.tscn")

var pulley_collision_enabled = false

var SoundOn               = true

var conveyor_top_ypos     = 265

var all_levels = [
	[0,0,0,0,0,0,0,0], # level 0
	[0,1,4,0,0,0,0,0], # level 1
	[0,1,3,4,0,0,0,0], # level 2
	[0,1,2,3,4,0,0,0], # level 3
	[0,1,2,1,3,4,0,0], # level 4
	[0,1,2,1,3,1,4,0], # level 5+ 
]
#-------------------------------------------------------------------------------
# FUNCTIONS
#-------------------------------------------------------------------------------

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS # allows us to toggle pause
	viewport_center = get_viewport().size / 2
	
	var root = get_tree().root
	current_scene = root.get_child(root.get_child_count() - 1)
	
	# set defaults
	level = StartLevel
	stage = StartStage
	lives = StartLives
	score = StartScore
	
	#print_debug(current_scene.get_path())

func _input(event):
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused

#-------------------------------------------------------------------------------
# HELPER FUNCTIONS
#-------------------------------------------------------------------------------

func get_stage_path():
	var current_index = get_stage_index()
	var stage_path = 'res://stages/stage_'+str(current_index).pad_zeros(2)+'.tscn'
	return stage_path
	
func get_stage_index():
	var current_stage = min(Global.stage, STAGE_MAX+1) # only support N number of stages	
	var current_level = min(Global.level, LEVEL_MAX) # board order for level 5 and above stay the same 
	var current_index = all_levels[current_level][current_stage]
	return current_index
	
func resize_screen():
	var viewport = get_viewport()
	viewport.size.x = 672*STRETCH
	viewport.size.y = 768*STRETCH
	viewport_center = get_viewport().size / STRETCH / 2

func spawn_fireball(node, start_position, move_dir, sprite_type):
	if fireballs_deployed < fireballs_max and not PlayerDead:
		var fireball : FireFox = fireballs.instantiate() as FireFox
		fireball.position = start_position
		fireball.move_direction = move_dir
		fireball.fire_type = sprite_type
		node.add_child(fireball)
		node.move_child(fireball, -1)
		
func deploy_cement(node, start_position):
	if cement_deployed < cement_max and not PlayerDead:
		var cement : Cement = cement_tray.instantiate() as Cement
		cement.name = "CementTray"
		cement.position = start_position
		node.add_child(cement)

func show_score(node, value, pos, offset):
	var points : Score = score_scene.instantiate() as Score
	points.position = pos + offset
	points.points = value
	node.add_child(points)

func explode_item(node, value, pos, offset):
	var explode : Explode = explode_scene.instantiate() as Explode
	explode.position = pos + offset
	node.add_child(explode)
	Global.score += value
	
func freeze_objects(should_freeze : bool):
	for node in get_tree().get_nodes_in_group("freezable"):
		node.freeze(should_freeze)
		
#-------------------------------------------------------------------------------------------------
# Global scene changing code. 
# Call goto_scene to change the scene
#-------------------------------------------------------------------------------------------------

var current_scene = null

func goto_scene(path):
	# The solution is to defer the load to a later time, when
	# we can be sure that no code from the current scene is running:
	call_deferred("_deferred_goto_scene", path)

func _deferred_goto_scene(path):
	# It is now safe to remove the current scene.
	current_scene.free()

	# Load the new scene.
	var s = ResourceLoader.load(path)

	# Instance the new scene.
	current_scene = s.instantiate()

	# Add it to the active scene, as child of root.
	get_tree().root.add_child(current_scene)

	# Optionally, to make it compatible with the SceneTree.change_scene_to_file() API.
	get_tree().current_scene = current_scene
