extends Node2D

const OFF_TEXT : String = "OFF"
const ON_TEXT  : String = "ON"

const OFF_COLOR : Color = Color.RED
const ON_COLOR  : Color = Color.GREEN

@onready var infinite_lives = $CanvasLayer/MenuItems/VBoxContainer2/InfiniteLives
@onready var starting_level = $CanvasLayer/MenuItems/VBoxContainer2/StartingLevel
@onready var invincibility = $CanvasLayer/MenuItems/VBoxContainer2/Invincibility
@onready var skip_intro = $CanvasLayer/MenuItems/VBoxContainer2/SkipIntro
@onready var freeze_bonus_timer = $CanvasLayer/MenuItems/VBoxContainer2/FreezeBonusTimer

func _ready():
	
	if Global.StartLives == Global.DEFAULT_INFINITE_LIVES:
		_on_infinite_lives_toggled(true)
	else:
		_on_infinite_lives_toggled(false)
	
	_on_invincibility_toggled(Global.StartInvincible)
	_on_skip_intro_toggled(Global.StartSkipIntro)
	_on_freeze_bonus_timer_toggled(Global.StartFreezeBonus)
	
func _on_back_pressed():
	Global.goto_scene(Global.main_menu)

func _on_infinite_lives_toggled(toggled_on):
	if toggled_on:
		infinite_lives.text = ON_TEXT
		infinite_lives.modulate = ON_COLOR
		Global.StartLives = Global.DEFAULT_INFINITE_LIVES
	else:
		infinite_lives.text = OFF_TEXT
		infinite_lives.modulate = OFF_COLOR
		Global.StartLives = Global.DEFAULT_START_LIVES

func _on_starting_level_toggled(toggled_on):
	pass

func _on_invincibility_toggled(toggled_on):
	invincibility.text = ON_TEXT if toggled_on else OFF_TEXT
	invincibility.modulate = ON_COLOR if toggled_on else OFF_COLOR
	Global.StartInvincible = toggled_on

func _on_skip_intro_toggled(toggled_on):
	skip_intro.text = ON_TEXT if toggled_on else OFF_TEXT
	skip_intro.modulate = ON_COLOR if toggled_on else OFF_COLOR
	Global.StartSkipIntro = toggled_on

func _on_freeze_bonus_timer_toggled(toggled_on):
	freeze_bonus_timer.text = ON_TEXT if toggled_on else OFF_TEXT
	freeze_bonus_timer.modulate = ON_COLOR if toggled_on else OFF_COLOR
	Global.StartFreezeBonus = toggled_on

