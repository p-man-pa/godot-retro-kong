class_name StateMachine
extends Node

# ----------------------------------------------------------------------------
# Each scene that wants to use the state machine should have a StateMachine 
# node and each state will be a child of that node.
# ----------------------------------------------------------------------------

# #export allows us to define current state from editor
@export \
var current_state : State           # represents the current state
var states        : Dictionary = {} # holds states indexed by name

# ----------------------------------------------------------------------------
# In the _ready function we initialize states by looping over all the children
# in the scene tree and check if the child is a state, then we add the state to
# the dictionary using its name. We connect the machine to each transitioned 
# signal, and finally we start the execution of the initial state
# ----------------------------------------------------------------------------

func _ready():
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.transition_to.connect(on_child_transition_to)
	current_state.enter()

# ----------------------------------------------------------------------------
# The state machine is also responsible to call Update and Physics_update for
# the current state
# ----------------------------------------------------------------------------

func _process(delta):
	current_state.update(delta)

func _physics_process(delta):
	current_state.physics_update(delta)

# ----------------------------------------------------------------------------
# The on_child_transition_to function gets the name of the next state and 
# executes the transition from the current state (calling Exit) to the new 
# state (calling Enter)
# ----------------------------------------------------------------------------

func on_child_transition_to(new_state_name: StringName) -> void:
	var new_state = states.get(new_state_name.to_lower())
	if new_state != null:
		if new_state != current_state:
			current_state.exit()
			new_state.enter()
			current_state = new_state
