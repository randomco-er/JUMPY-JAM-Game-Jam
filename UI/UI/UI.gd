extends Control

@onready var feedbar = %FeedBar
@onready var healbar = %HealBar
@onready var feednum = %FeedNum
@onready var healnum = %HealNum
@onready var trek = %Trek
@onready var progress = %ProgressBar
@onready var scavenge = %Scavenge
@onready var player = %Player
@onready var overhang = %Overhang
@onready var farbuilding = %FarBuilding
@onready var closebuilding = %CloseBuilding
@onready var ground = %Ground


var feed_items = 0
var heal_items = 0
var player_speed = PlayerState.player_speed
var trek_distance = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	feedbar.value = PlayerState.hunger
	healbar.value = PlayerState.health
	progress.value = GameState.progress
	load_inventory()
	
	overhang.scroll_offset = GameState.parallax_layers[0]
	farbuilding.scroll_offset = GameState.parallax_layers[1]
	closebuilding.scroll_offset = GameState.parallax_layers[2]
	ground.scroll_offset = GameState.parallax_layers[3]
	
	player.play('idle') #change this to sit or sum idk
	if GameState.just_scavenged:
		scavenge.disabled = true
	
func load_inventory():
	feed_items = 0
	heal_items = 0
	for item in BackpackState.containers[&"inventory"].values():
		if item is ItemFeed:
			feed_items += 1
		elif item is ItemHeal:
			heal_items += 1
			
	feednum.text = str(feed_items)
	healnum.text = str(heal_items)
	
func _on_scavenge_pressed() -> void:
	print('scavenge button pressed')
	GameState.scavenge.emit(true)
	GameState.just_scavenged = true
	trek_distance = 0
	$JourneyTimer.stop()
	$HealthTimer.stop()
	$HungerTimer.stop()
	queue_free()



func _on_feed_pressed() -> void:
	if (feedbar.value != 0 or feednum.text != "0") and feedbar.value != 100 and feed_items != 0:
		$HealthTimer.paused = true
		if PlayerState.hunger < 100:
		
		
			PlayerState.hunger_change(25.0)
			feedbar.value += 25 #CHANGE TO FOOD VALUE, 25 IS TEMP
			
			var inventory_container = BackpackState.containers[&"inventory"]
			for index in inventory_container:
				if inventory_container[index] is ItemFeed:
					BackpackState.remove_item(&"inventory", index) 
					break
					
			load_inventory()
	else:
		$HealthTimer.paused = false
			


func _on_heal_pressed() -> void:
	if (healbar.value != 0 or healnum.text != "0") and  healbar.value != 100 and heal_items != 0:
		$HealthTimer.paused = false
		if PlayerState.health < 100:
			PlayerState.health_change(20.0)
			healbar.value += 20 #CHANGE TO HEALTH VALUE, 25 IS TEMP
			
			var inventory_container = BackpackState.containers[&"inventory"]
			for index in inventory_container:
				if inventory_container[index] is ItemHeal:
					BackpackState.remove_item(&"inventory", index) 
					break
					
			load_inventory()
	else:
		$HealthTimer.paused = false
		
func _on_hunger_timer_timeout() -> void:
	if feedbar.value == 0:
		pass
	PlayerState.hunger_change(-20)
	feedbar.value-= 20
	$HealthTimer.paused = false


func _on_health_timer_timeout() -> void:
	if feedbar.value == 0:
		PlayerState.health_change(-15)
		healbar.value-= 15

func _on_trek_pressed() -> void:
	GameState.just_scavenged = false
	overhang.autoscroll.x = -0.5 * player_speed
	farbuilding.autoscroll.x = -3 * player_speed
	closebuilding.autoscroll.x = -20 * player_speed
	ground.autoscroll.x = -50 * player_speed
	
	trek.text = "moving..."
	trek.disabled = true
	scavenge.disabled = true
	player.play('huss')
	if $JourneyTimer.is_stopped():
		$JourneyTimer.start()
	else:
		$JourneyTimer.paused = false
		
	if $HungerTimer.is_stopped():
		$HungerTimer.start()
		$HealthTimer.start()
		$HealthTimer.paused = true
	else:
		$HungerTimer.paused = false	

	var next_progress := GameState.progress + 5
	while GameState.progress != next_progress:
		await get_tree().process_frame

	GameState.parallax_layers = [
		overhang.scroll_offset,
		farbuilding.scroll_offset,
		closebuilding.scroll_offset,
		ground.scroll_offset
	]
	
	overhang.autoscroll.x = 0
	farbuilding.autoscroll.x = 0
	closebuilding.autoscroll.x = 0
	ground.autoscroll.x = 0
	
	trek.text = "trek?"
	trek.disabled = false
	if trek_distance >= 5:
		scavenge.disabled = false
		
	player.play('idle') #change this to sit or sum
	$JourneyTimer.paused = true
	$HungerTimer.paused = true
	$HealthTimer.paused = true

func _on_journey_timer_timeout() -> void:
	GameState.progress +=1
	trek_distance += 1
	progress.value +=1
