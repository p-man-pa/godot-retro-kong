class_name Stage01 extends StageBase

#-------------------------------------------------------------------------------
# VARIABLES
#-------------------------------------------------------------------------------

@onready var kong : DonkeyKong = $Kong
@onready var fire_ball_spawn   = $SpawnPoints/FireBallSpawn

#-------------------------------------------------------------------------------
# FUNCTION
#-------------------------------------------------------------------------------

# Called when the node enters the scene tree for the first time.
func _ready():
	
	#print_debug("BONUS AT START: ", Global.BonusTimer)
	
	Global.StageNumber = Global.STAGE_BARRELS # must be done first
	super()
	kong._ready()
	background_loop_1.play()
	await get_tree().create_timer(Global.LevelStartDelay).timeout

	Global.deploy_fireball.connect(_on_deploy_fireball)
	Global.stage_finished.connect(_on_stage_finished)

func _process(delta):
	pass

# called from a blue barrel when it its the oil barrel 
func _on_deploy_fireball():
	Global.spawn_fireball(self, fire_ball_spawn.position, \
	Vector2.RIGHT + Vector2.UP, FireFox.FireTypes.FireBallRed)

func _on_stage_finished():
	super()
	stage_clear_1.play()
	kong.play_start_climb_off_screen()
	await stage_clear_1.finished
	next_stage()
