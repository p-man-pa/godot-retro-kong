extends Node2D

@onready var start_button = $CanvasLayer/MenuItems/VBoxContainer/StartButton
@onready var startup = $Audio/Startup
@onready var coin = $Audio/Coin
@onready var jump = $Audio/Jump

func _ready():
	Global.resize_screen()
	$TitleGraphic.position.x = Global.viewport_center.x
	startup.play()
	start_button.grab_focus()
	
	Global.level = Global.StartLevel
	Global.stage = Global.StartStage
	Global.lives = Global.StartLives
	Global.PlayerInvincible = Global.StartInvincible

	Global.score = Global.StartScore

func _input(event):
	if event.is_action("down") or event.is_action("up"):
		coin.stop()
		coin.play()

func _on_start_button_pressed():
	
	if Global.StartSkipIntro == false:
		Global.goto_scene(Global.cut_scene_intro)
	else:
		Global.goto_scene(Global.cut_scene_how_high)

func _on_options_button_pressed():
	Global.goto_scene(Global.main_options)

func _on_instructions_button_pressed():
	pass # Replace with function body.

func _on_exit_button_pressed():
	get_tree().quit()

