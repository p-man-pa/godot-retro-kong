class_name Spring extends CharacterBase

@onready var anim_sprite = $AnimatedSprite2D

const MAX_DIST = 150  # max jump distance

# constant variables
var max_jump_height = 64
var jump_duration   = 0.20

# calculated variables
var max_jump_velocity
var startx            = -75
var starty            = 240
var xvel
var is_falling        = true
#var frozen : bool = false

func _ready():
	randomize()
	#Global.player_die.connect(_on_player_die.bind())
	#Global.stage_finished.connect(_on_stage_finished.bind())
	gravity = 2 * max_jump_height / pow(jump_duration, 2)
	max_jump_velocity = -sqrt(2 * gravity * max_jump_height)
	# there are 16 possible starting X locations, randomly pick one (mul by 3 to account for triple size compared to arcade)
	startx += (randi() % 16) * 3
	start(Vector2(startx, starty))

func start(pos):
	$CollisionShape2D.disabled = false
	position = pos
	is_falling = false
	xvel = MAX_DIST * gravity * 0.5 / abs(max_jump_velocity)
	velocity = Vector2(xvel, max_jump_velocity)
	show()
	
func _physics_process(delta):
	if self.frozen:
		return

	if is_on_floor():
		if Global.SoundOn: $Sounds/SpringBounce.play()
		velocity.y += max_jump_velocity
		position.x += 2
	else:
		# now check to see if it fell off the edge
		if !is_falling && position.x > 504 && position.y > starty:
			if Global.SoundOn: $Sounds/SpringFall.play()
			$CollisionShape2D.disabled = true
			xvel = 0
			velocity.x = 0
			is_falling = true

	if !is_falling:
		velocity.y += gravity * delta
	set_velocity(velocity)
	set_up_direction(Vector2.UP)
	move_and_slide()
	velocity = velocity

func _on_player_die():
	kill()
	
func _on_stage_finished(vstage):
	kill()

func _on_visible_on_screen_notifier_2d_screen_exited():
	kill()

func kill():
	queue_free()
	
func freeze(should_freeze : bool):
	self.frozen = should_freeze
	if should_freeze:
		anim_sprite.pause()
	else:
		anim_sprite.play()

