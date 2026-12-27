class_name Score extends Node2D

var points: int:
	get:
		return points
	set(value):
		points = value
		show_score()

func show_score():
	$Points.text = str(points)
	$SoundPickup.play()
		
func _on_sound_pickup_finished():
	await get_tree().create_timer(1.0).timeout
	queue_free()
