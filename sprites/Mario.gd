class_name Mario extends CharacterBase

#-------------------------------------------------------------------------------
# CUSTOM SIGNALS
#-------------------------------------------------------------------------------

signal player_changed_sides     # emitted when player crosses screen mid-point
signal player_died              # emitted when player loses a life
signal player_reached_goal      # emitted when player reaches the goal

#-------------------------------------------------------------------------------
# NODE POINTERS
#-------------------------------------------------------------------------------

@onready var ladder_top_checker = $LadderTopChecker
@onready var ladder_bot_checker = $LadderBotChecker
@onready var anim_player        = $Direction/AnimatedPlayer
@onready var anim_hammer        = $Direction/AnimatedHammer
@onready var direction          = $Direction
@onready var hammer_timer_1     = $Timers/HammerTimer1
@onready var hammer_timer_2     = $Timers/HammerTimer2
@onready var hammer_audio       = $Audio/hammer

#-------------------------------------------------------------------------------
# VARIABLES
#-------------------------------------------------------------------------------

@export var mario_gravity   : float = 1200
@export var mario_jump_speed: float = -333

var goal_position_1 : Vector2i  # ends the stage when player reaches this point
var goal_position_2 : Vector2i  # ends the stage when player reaches this point
var is_jumping      : bool  = false # auto set by state machine
var jump_start_pos  : Vector2i = Vector2i(0, 0) # auto set buy input code

#-------------------------------------------------------------------------------
# FUNCTIONS
#-------------------------------------------------------------------------------

func set_stand_direction():
	anim_player.play("stand")
	if side_of_screen == Global.LEFT: #and anim_player.scale.x < 0:
		direction.scale.x = 1.0
	elif side_of_screen == Global.RIGHT: #and actor.move_direction.x > 0:
		direction.scale.x = -1.

func _ready():
	super()
	self.gravity    = mario_gravity
	self.jump_speed = mario_jump_speed
	Global.player     = self
	set_stand_direction()
	freeze(true)

func handle_inputs():
	
	# check for skipping levels
	if Input.is_action_pressed('finish_level_now'):
		Global.player.state_machine.current_state.transition_to.emit("goal")
		return

	# If nothing is pressed, we should idle
	if not Input.is_anything_pressed() or Global.StageComplete:
		self.state_machine.current_state.transition_to.emit("stand")
		return

	# Check for attempts to jump
	if Input.is_action_just_pressed("jump"):
		jump_start_pos = position
		self.state_machine.current_state.transition_to.emit("jump")
		return

	# Check for attempts to run
	move_direction.x = Input.get_axis("left", "right")
	if move_direction.x:
		self.state_machine.current_state.transition_to.emit("run")
		return

	# Check for attempts to climb
	move_direction.y = Input.get_axis("up", "down")
	if move_direction.y == -1 and ladder_bot_checker.is_colliding():
		snap_to_center_of_ladder(ladder_bot_checker)
		self.state_machine.current_state.transition_to.emit("climb")
		return
	elif move_direction.y == 1 and ladder_top_checker.is_colliding():
		snap_to_center_of_ladder(ladder_top_checker)
		self.state_machine.current_state.transition_to.emit("climb")
		return

#-------------------------------------------------------------------------------
# HELPER FUNCTIONS
#-------------------------------------------------------------------------------

# Moves player to line up with the center of a ladder
func snap_to_center_of_ladder(checker: RayCast2D):
	var tile_map : TileMap = checker.get_collider()
	var rid = checker.get_collider_rid()
	var tile_coord = tile_map.get_coords_for_body_rid(rid)
	position.x = (tile_coord.x + 0.5) * tile_map.tile_set.tile_size.x + tile_map.position.x

# Flips the players current direction
func flip_dir():
	move_direction.x *= -1
	direction.scale.x = move_direction.x

# Kills the player
func kill():
	if Global.PlayerInvincible == false: 
		if Global.PlayerDead == false:
			self.state_machine.current_state.transition_to.emit("die")

# Freezes or Unfreezes the player
func freeze(should_freeze : bool):
	super(should_freeze)
	if should_freeze:
		anim_player.pause()
		if anim_hammer.visible:
			hammer_timer_1.paused = true
			hammer_timer_2.paused = true
			anim_hammer.pause()
			hammer_audio.stream_paused = true
	else:
		anim_player.play()
		if anim_hammer.visible:
			hammer_timer_1.paused = false
			hammer_timer_2.paused = false
			anim_hammer.play()
			hammer_audio.stream_paused = false

#-------------------------------------------------------------------------------
# SIGNAL HANDLER FUNCTIONS
#-------------------------------------------------------------------------------

func _on_player_hit_box_area_entered(area):
	
	# if an enemy hit the player
	if area.is_in_group("enemy"):
		kill()
	
	# if the player picked up an item
	elif area.is_in_group("pickups") && not Global.PlayerDead:
		Global.score += area.points
		Global.show_score(get_parent(), area.points, position, Vector2(0, -15))
		area.pickup()
