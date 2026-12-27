extends Control

@onready var feedbar = %FeedBar
@onready var healbar = %HealBar
@onready var feednum = %FeedNum
@onready var healnum = %HealNum
@onready var trek = %Trek
@onready var scavenge = %Scavenge

var feed_items = 0
var heal_items = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	feedbar.value = PlayerState.hunger
	healbar.value = PlayerState.health
	BackpackState.add_item(preload("res://items/feed/mre.tres"), 2)
	BackpackState.add_item(preload("res://items/stick.tres"), 2)
	BackpackState.add_item(preload("res://items/weaponry/snow_ball.tres"), 2)
	BackpackState.add_item(preload("res://items/heal/bandage.tres"), 1)
	BackpackState.add_item(preload("res://items/heal/med_kit.tres"), 1)
	load_inventory()
	print('end of _ready')
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func load_inventory():
	feed_items = 0
	heal_items = 0
	for item in BackpackState.inventory.values():
		if item is ItemFeed:
			feed_items += 1
		elif item is ItemHeal:
			heal_items += 1
			
	feednum.text = str(feed_items)
	healnum.text = str(heal_items)
	
func _on_scavenge_pressed() -> void:
	print('scavenge button pressed')
	GameState.scavenge.emit(true)
	queue_free()



func _on_feed_pressed() -> void:
	if (feedbar.value != 0 or feednum.text != "0") and feedbar.value != 100 and feed_items != 0:
		$HealthTimer.paused = true
		if PlayerState.hunger < 100:
			PlayerState.hunger_change(25.0)
			print(PlayerState.hunger, " player HUNGER")
			feedbar.value += 20 #CHANGE TO FOOD VALUE, 25 IS TEMP
			
			for index in BackpackState.inventory:
				if BackpackState.inventory[index] is ItemFeed:
					BackpackState.remove_item(index) 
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
			
			for index in BackpackState.inventory:
				if BackpackState.inventory[index] is ItemHeal:
					BackpackState.remove_item(index) 
					break
					
			load_inventory()
	else:
		$HealthTimer.paused = false
		
func _on_hunger_timer_timeout() -> void:
	if feedbar.value == 0:
		pass
	PlayerState.hunger_change(-25)
	feedbar.value-= 20
	$HealthTimer.paused = false


func _on_health_timer_timeout() -> void:
	if feedbar.value == 0:
		PlayerState.health_change(-25)
		healbar.value-= 15


func _on_trek_toggled(toggled_on: bool) -> void:
	if toggled_on:
		trek.text = "stop?"
		scavenge.disabled = true
		
		if $HungerTimer.is_stopped():
			$HungerTimer.start()
			$HealthTimer.start()
			$HealthTimer.paused = true
		else:
			$HungerTimer.paused = false	
	else:
		trek.text = "trek?"
		scavenge.disabled = false
		$HungerTimer.paused = true
		$HealthTimer.paused = true
