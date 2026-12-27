class_name Stage04 extends StageBase

@onready var fire_timer   = $FireBallSpawns/FireBallTimer
@onready var tile_map_inner = $TileMapInner
@onready var tile_map_finish_1 = $TileMapFinish1
@onready var tile_map_finish_2 = $TileMapFinish2
@onready var kong : DonkeyKong = $Kong
@onready var pauline : Pauline = $Pauline
@onready var rivit : Rivit = $Rivits/RivitSprite1


func _ready():
	#score_area._ready()
	#print_debug("BONUS AT START: ", Global.BonusTimer)
	
	Global.StageNumber = Global.STAGE_RIVITS # must be done first
	super()
	background_loop_4.play()
	await get_tree().create_timer(Global.LevelStartDelay).timeout

	Global.rivits_deployed = Global.rivits_max
	Global.stage_finished.connect(_on_stage_finished)
	
	kong.position = Vector2(335, 211)
	kong._ready()
	kong.kong_fell_to_ground.connect(_on_kong_fell_to_ground)
	kong.kong_animations_complete.connect(_on_kong_animations_complete)
	
	set_fire_timer()

func _process(delta):
	pass

func _process_physics(delta):
	pass

func set_fire_timer():
	match Global.LevelNumber:
		1, 2:
			fire_timer.wait_time = 4.0
		3, 4:
			fire_timer.wait_time = 2.0
		5:
			fire_timer.wait_time = 1.0
	fire_timer.start()

func _on_fire_ball_timer_timeout():
	if Global.StageComplete:
		return
	var rnd   = randi_range(1, 4)
	var spawn = null
	var side  = Global.player.side_of_screen  
	if side == Global.LEFT:
		spawn = $FireBallSpawns.find_child(str("FireBallSpawnR", rnd), false, true)
	else:
		spawn = $FireBallSpawns.find_child(str("FireBallSpawnL", rnd), false, true)	
	Global.spawn_fireball(self, spawn.position, Vector2(side, 0), FireFox.FireTypes.FireFoxRed)

func _on_stage_finished():
	super()
	fire_timer.stop()
	tile_map_inner.visible = false
	tile_map_finish_1.visible = true
	kong.play_fall()
	
func _on_kong_fell_to_ground():
	tile_map_finish_1.visible = false
	tile_map_finish_2.visible = true
	Global.player.set_stand_direction()
	if Global.player.side_of_screen == Global.LEFT:
		Global.player.direction.scale.x = 1.0
		Global.player.position = player_goal_1.position
	else:
		Global.player.position = player_goal_2.position
		Global.player.direction.scale.x = -1.0
	pauline._on_player_changed_sides(Global.player.side_of_screen)
	pauline.position.y = Global.player.position.y - 10

func _on_kong_animations_complete():
	next_stage()



func _on_rivit_sprite_1_body_exited(body):
	pass # Replace with function body.
