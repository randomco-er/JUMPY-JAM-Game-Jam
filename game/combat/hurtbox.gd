extends Area2D


func _ready() -> void:
	$DecayTimer.start()
	



func _on_decay_timer_timeout() -> void:
	queue_free()
