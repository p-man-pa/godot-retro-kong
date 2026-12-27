class_name MarioDieState extends MarioBaseState

@onready var death = $"../../Audio/death"
@onready var stomp = $"../../Audio/stomp"

func enter():
	Global.PlayerDead = true # this will freeze all enemies on screen
	actor.velocity = Vector2.ZERO
	stomp.finished.connect(_on_stomp_finished.bind())
	death.finished.connect(_on_death_finished.bind())
	stomp.play()
	Global.freeze_objects(true)
	
	#set_physics_process(false)
	
func exit():
	stomp.finished.disconnect()
	death.finished.disconnect()

func update(_delta: float):
	pass
	
func physics_update(_delta: float):
	pass

func _on_death_finished():
	change_anim(ANIM.DEAD)
	await get_tree().create_timer(1.0).timeout
	Global.PlayerDead = false
	Global.goto_scene(Global.cut_scene_how_high)

func _on_stomp_finished():
	await get_tree().create_timer(1.0).timeout
	get_tree().call_group("enemy", "kill")
	change_anim(ANIM.DIE)
	death.play()
