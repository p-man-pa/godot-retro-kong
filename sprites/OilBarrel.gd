extends StaticBody2D

#-------------------------------------------------------------------------------
# NODE POINTERS
#-------------------------------------------------------------------------------

@onready var anim = $AnimatedSprite2D
@onready var hit_box_fire = $HitBoxFire
@onready var deploy_sound = $Audio/deploy_sound

#-------------------------------------------------------------------------------
# VARIABLES
#-------------------------------------------------------------------------------

var default_animation: String = "idle"
var frozen : bool = false

#-------------------------------------------------------------------------------
# FUNCTIONS
#-------------------------------------------------------------------------------

func _ready():
	
	# start the barrel out as not burning
	anim.play(default_animation)
	Global.oil_can_on_fire = false
	hit_box_fire.set_collision_layer_value(5, false)
	
	# subscribe to the deploy fireball signal
	Global.deploy_fireball.connect(_on_deploy_fireball)
	
@warning_ignore("unused_parameter")
func _process(delta):
	if frozen:
		return
	anim.play()

#-------------------------------------------------------------------------------
# HELPER FUNCTIONS
#-------------------------------------------------------------------------------

func freeze(should_freeze : bool):
	frozen = should_freeze
	if should_freeze:
		anim.pause()

func _on_deploy_fireball():
	deploy_sound.play()
	anim.play("spawning")
	Global.oil_can_on_fire = true
	hit_box_fire.set_collision_layer_value(5, true)
	await get_tree().create_timer(1.5).timeout
	anim.play("burning")
