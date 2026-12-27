class_name Pauline extends Node2D

@export var track_player_position = false
@export_enum("Blue:0", "Cyan:2", "White:4") var help_color: int

@onready var anim_player = $Sprite/AnimationPlayer
@onready var help_timer = $Sprite/HelpTimer
@onready var help_l = $HelpL
@onready var help_r = $HelpR

var anim_side  = Global.LEFT
var anim_help  : String = "help_right"
var anim_stand : String = "stand_right"
var anim_heart : String = "heart_right"

func _ready():
	if Global.player != null:
		Global.player.player_changed_sides.connect(_on_player_changed_sides.bind())
	Global.player_die.connect(stop)
	Global.stage_finished.connect(stop)
	Global.pauline = self
	anim_player.play(anim_stand)
	help_r.frame = help_color
	help_l.frame = help_color+1

func stop():
	help_timer.stop()
	anim_player.play(anim_stand)
	anim_player.stop()

func _on_help_timer_timeout():
	anim_player.play(anim_help)

func _on_player_changed_sides(side):
	if track_player_position:
		anim_side = side
		if anim_side == Global.LEFT:
			anim_help  = "help_left"
			anim_stand = "stand_left"
			anim_heart = "heart_left"
		else:
			anim_help  = "help_right"
			anim_stand = "stand_right"
			anim_heart = "heart_right"
		
		if anim_player.is_playing():
			var cur_pos = anim_player.current_animation_position
			anim_player.play(anim_help)
			anim_player.seek(cur_pos)
		else:
			anim_player.play(anim_stand)
			anim_player.stop()

@warning_ignore("unused_parameter")
func _on_animation_player_animation_finished(anim_name):
	anim_player.play(anim_stand)
	anim_player.stop()

func freeze(should_freeze : bool):
	if should_freeze:
		anim_player.pause()
		help_timer.paused = true
	else:
		help_timer.paused = false
		anim_player.play()
