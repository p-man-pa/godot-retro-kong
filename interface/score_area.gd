class_name ScoreArea extends CanvasLayer

enum BonusTimer { Blue = 0, Orange, Red }

@onready var score_1up    = $Player1/VBoxContainer/Score1UP
@onready var score_2up    = $Player2/VBoxContainer/Score2UP
@onready var score_hs     = $HighScore/VBoxContainer/ScoreHS
@onready var score_lives  = $Lives/HBoxContainer
@onready var score_level  = $Level/HBoxContainer/ScoreLevel
@onready var score_stage = $Level/HBoxContainer/ScoreStage
@onready var score_bonus  = $Bonus/ScoreBonus
@onready var sprite_bonus = $Bonus/SpriteBonus
@onready var bonus_timer  = $Timers/BonusTimer
@onready var kill_timer   = $Timers/KillTimer
@onready var internal_difficulty = $Timers/InternalDifficulty

@onready var hurry_audio  = $"Audio/hurry-up"
@onready var bonus_box    = $Bonus

func start_bonus_timer():
	if Global.StartFreezeBonus == false:
		bonus_timer.start()
	internal_difficulty.start()
	
func stop_bonus_timer():
	bonus_timer.stop()
	internal_difficulty.stop()

func show_bonus_timer(should_show:bool):
	bonus_box.visible = should_show

#-------------------------------------------------------------------------------
# FUNCTIONS
#-------------------------------------------------------------------------------

func _ready():
	Global.stage_finished.connect(_on_stage_finished)
	
	Global.score_changed.connect(_update_score)
	Global.lives_changed.connect(_update_lives)
	Global.level_changed.connect(_update_level)
	Global.stage_changed.connect(_update_stage)
	Global.bonus_changed.connect(_update_bonus)
	
	_update_score(Global.score)
	_update_lives(Global.lives)
	_update_level(Global.level)
	_update_stage(Global.stage)
	_update_bonus(Global.StartBonus)

#-------------------------------------------------------------------------------
# HELPER FUNCTIONS
#-------------------------------------------------------------------------------

func _update_score(new_value : int):
	score_1up.text = "%06d" % new_value
	
func _update_lives(new_value : int):
	var lives = clamp(0, 6, new_value)
	for i in 6:
		if lives <= i:
			score_lives.get_child(i).visible = true
		else:
			score_lives.get_child(i).visible = false
			
func _update_level(new_value : int):
	score_level.text = "%02d" % new_value
	match new_value:
		0, 1:
			Global.StartBonus = 5000
			bonus_timer.wait_time = 2.0
		2: 
			Global.StartBonus = 6000
			bonus_timer.wait_time = 1.667
		3: 
			Global.StartBonus = 7000
			bonus_timer.wait_time = 1.33
		_: 
			Global.StartBonus = 8000
			bonus_timer.wait_time = 1.0
	Global.BonusTimer = Global.StartBonus
	
#; #62B3 = controls the timers for all levels except girders.  Is #78 (120), #64 (100), #50,(80) or #3C (60) depending on level.
#; level 1 rivets 5000 bonus lasts 99 seconds (say 100) =  100 bonus every 2 seconds
#; level 2 rivets 6000 bonus lasts 99 seconds = 100 bonus every 5/3 (1.66666...) seconds
#; level 3 rivets 7000 bonus lasts 92 seconds = 100 bonus every 4/3 (1.3333...) seconds
#; level 4 rivets 8000 bonus lasts 80 seconds = 100 bonus every 1 seconds
#
#; level 1 barrels 4700 bonus lasts 94 seconds = 100 bonus every 2 seconds
#; level 2 barrels 5700 bonus lasts 105 seconds = 100 bonus every 1.842 seconds ???
#; level 3 barrels 6700 bonus lasts 93 seconds = 100 bonus every 1.388 seconds
#; level 4 barrels 7700 bonus lasts 130 seconds = 100 bonus every 5/3 seconds 1.666 ?

func _update_stage(new_value : int):
	score_stage.text = "%01d" % new_value
	match Global.get_stage_index():
		1, 3: 
			sprite_bonus.frame = BonusTimer.Red
			score_bonus.label_settings.set_font_color(Color("14F3FF"))
		2: 
			sprite_bonus.frame = BonusTimer.Orange
			score_bonus.label_settings.set_font_color(Color("FFFFFF"))
		4: 
			sprite_bonus.frame = BonusTimer.Blue
			score_bonus.label_settings.set_font_color(Color("F4BA15"))

func _update_bonus(new_value : int):
	score_bonus.text = "%04d" % new_value
	print_debug("Bonus: ", Global.BonusTimer)

#-------------------------------------------------------------------------------
# SIGNAL CALBACK  FUNCTIONS
#-------------------------------------------------------------------------------

func _on_bonus_timer_timeout():
	Global.BonusTimer -= Global.BonusTimerDec
	_update_bonus(Global.BonusTimer)
	if Global.BonusTimer == 0:
		bonus_timer.stop()
		kill_timer.start()
	elif Global.BonusTimer < 1000:
		match Global.stage:
			1, 3: score_bonus.label_settings.set_font_color(Color("EC3194"))
			2: score_bonus.label_settings.set_font_color(Color("EE7511"))
			4: score_bonus.label_settings.set_font_color(Color("0403FF"))
		hurry_audio.play()

func _on_kill_timer_timeout():
	hurry_audio.stop()
	kill_timer.stop()
	if Global.player != null:
		Global.player.kill()

func _on_internal_difficulty_timeout():
	# update the internal difficulty - counter increases by one every 34 seconds
	if (Global.InternalDifficulty < 5):
		Global.InternalDifficulty += 1
		#print_debug("Internal Difficulty: ", Global.InternalDifficulty)

func _on_stage_finished():
	hurry_audio.stop()
	bonus_timer.stop()
	kill_timer.stop()
	internal_difficulty.stop()
