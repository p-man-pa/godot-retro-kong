class_name State 
extends Node

# ----------------------------------------------------------------------------
# 
# ----------------------------------------------------------------------------
#var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# ----------------------------------------------------------------------------
# Each State has a signal that triggers a state change. This signal accepts 
# the name of the next state as parameter. The state machine will react to the
# signal to update the current state.
# ----------------------------------------------------------------------------
signal transition_to(new_state_name: StringName)

# ----------------------------------------------------------------------------
# Execute some logic when the machine enters the state 
# (initialize variables, trigger one-time actions, update current animation)
# ----------------------------------------------------------------------------
func enter():
	pass
	
# ----------------------------------------------------------------------------
# Execute some logic when the machine exists the state 
# (clean up resources, reset variables, remove nodes)
# ----------------------------------------------------------------------------
func exit():
	pass
	
# ----------------------------------------------------------------------------
# Execute some logic at every frame (equivalent to _process)
# ----------------------------------------------------------------------------
func update(_delta: float):
	pass

# ----------------------------------------------------------------------------
# Execute some logic at fixed intervals (equivalent to _physics_process)
# ----------------------------------------------------------------------------
func physics_update(_delta: float):
	pass

	

