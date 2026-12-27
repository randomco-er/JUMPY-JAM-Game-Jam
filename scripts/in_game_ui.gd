extends Control

@onready var feedbar = %FeedBar
@onready var healbar = %HealBar
@onready var feednum = %FeedNum
@onready var healnum = %HealNum
@onready var inventory = BackpackState.inventory

var feed_items = 0
var heal_items = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	feedbar.value = PlayerState.hunger
	healbar.value = PlayerState.health
	BackpackState.add_item(preload("res://items/snow_ball.tres"), 2)
	BackpackState.add_item(preload("res://items/stick.tres"), 1)
	BackpackState.add_item(preload("res://items/feed/steak.tres"), 1)
	BackpackState.add_item(preload("res://items/heal/bandage.tres"), 1)
	load_inventory()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func load_inventory():
	for item in inventory.values():
		if item is ItemFeed:
			feed_items +=1
		if item is ItemHeal:
			heal_items +=1
	feednum.text = str(feed_items)
	healnum.text = str(heal_items)
	
func _on_scavenge_pressed() -> void:
	print('scavenge button pressed')
	GameState.scavenge.emit(true)
	queue_free()




func _on_feed_pressed() -> void:
	if feed_items != 0:
		if PlayerState.hunger < 100:
			PlayerState.hunger_change(25.0)
			print(PlayerState.hunger, " player HUNGER")
			feedbar.value += 25 #CHANGE TO FOOD VALUE, 25 IS TEMP
			feed_items-=1
			feednum.text = str(feed_items)
	else:
		pass


func _on_heal_pressed() -> void:
	if heal_items != 0:
		if PlayerState.health < 100:
			PlayerState.health_change(25.0)
			print(PlayerState.health, " player HP")
			healbar.value += 25 #CHANGE TO HEALTH VALUE, 25 IS TEMP
			heal_items -=1
			healnum.text = str(heal_items)
	else:
		pass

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
