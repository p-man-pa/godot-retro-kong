class_name Rivit extends Area2D

@onready var get_item = $GetItem

var rivit_cleared : bool = false

# when the sound finishes, clear the rivit from the screen
func _on_get_item_finished():
	queue_free()

# detect when the player steps/jumps over the rivit
@warning_ignore("unused_parameter")
func _on_body_exited(body):
	if rivit_cleared == false: 
		clear_rivit()

func clear_rivit():
	rivit_cleared = true        # make sure we don't run this more than once
	Global.rivits_deployed -= 1
	$Sprite.visible = false
	$Ground.set_collision_mask_value(1, false)
	$Score.visible = true
	if not $GetItem.playing and Global.rivits_deployed > 0:
		$GetItem.play()
		await get_item.finished
	queue_free()
