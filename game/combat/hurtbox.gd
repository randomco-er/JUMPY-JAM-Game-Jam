extends Area2D


func _ready() -> void:
	$DecayTimer.start()
	await $DecayTimer.timeout
	queue_free()
