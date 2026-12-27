class_name Stage03 extends StageBase

@onready var spring = preload("res://sprites/Spring.tscn")

var spring_enabled     = true
var framecount         = 0
var spring_spawn_frame = 0

@onready var player_goal  = $Markers/PlayerGoal
@onready var kong         = $Kong
@onready var stage_clear  = $Audio/stage_clear

func _ready():
	#score_area._ready()
	#print_debug("BONUS AT START: ", Global.BonusTimer)
	
	Global.StageNumber = Global.STAGE_ELEVATOR # must be done first
	super()
	await get_tree().create_timer(Global.LevelStartDelay).timeout
	Global.stage_finished.connect(_on_stage_finished)
	Global.spawn_fireball(self, $Markers/FireBallSpawn1.position, Vector2.LEFT, "FireBallRed")
	Global.spawn_fireball(self, $Markers/FireBallSpawn2.position, Vector2.LEFT, "FireBallRed")

	kong._ready()

	# spring spawn times are based on level, starting L1 at 120 frames and going 
	# down 20 frames per level until L4
	spring_spawn_frame = 120 - (clamp(Global.LevelNumber-1, 0, 3)*20)
	framecount = spring_spawn_frame
	spring_enabled = true

func _process(delta):
	var frame_count = Engine.get_frames_drawn()

	if Global.StageComplete or Global.PlayerDead:
		return
		
	framecount -= 1
	if framecount == 0 && spring_enabled:
		framecount = spring_spawn_frame 
		var spawn = spring.instantiate()
		add_child(spawn, true)
	
	# stomp every 215 frames ~3.5 seconds
	if (frame_count % 215) == 0:
		kong.play_stomp()

func _on_stage_finished():
	super()
	stage_clear_1.play()
	kong.play_start_climb_off_screen()
	await stage_clear_1.finished
	next_stage()
	
