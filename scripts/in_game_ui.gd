extends Control

@onready var feedbar = %FeedBar
@onready var healbar = %HealBar
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	feedbar.value = PlayerState.hunger
	healbar.value = PlayerState.health

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	PlayerState.hunger_change(-0.5)
	feedbar.value -= 0.5
	PlayerState.health_change(-0.5)
	healbar.value -= 0.5
		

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
