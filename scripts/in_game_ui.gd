extends Control

@onready var feedbar = %FeedBar
@onready var healbar = %HealBar
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	feedbar.value = PlayerState.hunger
	healbar.value = PlayerState.health

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_scavenge_pressed() -> void:
	print('scavenge button pressed')
	GameState.scavenge.emit(true)
	queue_free()




func _on_feed_pressed() -> void:
	if PlayerState.hunger < 100:
		PlayerState.hunger_change(25.0)
		print(PlayerState.hunger, " player HUNGER")
		feedbar.value += 25 #CHANGE TO FOOD VALUE, 25 IS TEMP
		
	


func _on_heal_pressed() -> void:
		if PlayerState.health < 100:
			PlayerState.health_change(25.0)
			print(PlayerState.health, " player HP")
			healbar.value += 25 #CHANGE TO HEALTH VALUE, 25 IS TEMP


func _on_hunger_timer_timeout() -> void:
	PlayerState.hunger_change(-25)
	feedbar.value-= 25


func _on_health_timer_timeout() -> void:
	PlayerState.health_change(-25)
	healbar.value-= 25


func _on_trek_toggled(toggled_on: bool) -> void:
	if toggled_on:
		if $HungerTimer.is_stopped() and $HealthTimer.is_stopped():
			$HungerTimer.start()
			$HealthTimer.start()
		else:
			$HungerTimer.paused = false	
			$HealthTimer.paused = false
	else:
		$HungerTimer.paused = true
		$HealthTimer.paused = true
