extends Node

@export var player_name: StringName = "cheeto"
@export var health: float = 100.0
@export var hunger: float = 100.0
@export var player_speed: int = 1 #USE WHEN THE PLAYER HAS A VEHICLE TO MOVE THE BG FASTER
@export var equipped_item: Variant = {&"container": &"hotbar", &"index": 4}: # 4th index represents no equipped item
	set(value):
		# update incoming and target slot (includes index 4, has no output; could be optimized?)
		var tmp = equipped_item # remember the old value before updating it
		equipped_item = value
		BackpackState.changed.emit(&"hotbar", tmp.index)
		BackpackState.changed.emit(&"hotbar", value[&"index"])

signal stamina_changed(stamina: float)
signal health_changed(health: float)
signal render_image(item: ItemData)
	
func dequip():
	equipped_item = {&"container": &"hotbar", &"index": 4}
	
func is_alive():
	return health > 0
	
func get_health():
	return health
	
func get_hunger():
	return hunger
	
func health_change(amount: float):
	health += amount
	#if health > 100:
		#health = 100
	if health <0:
		health = 0
	print(health)
	PlayerState.health_changed.emit(health)
		

func hunger_change(amount: float):
	hunger += amount
	if hunger > 100:
		hunger = 100
	if hunger <0:
		hunger = 0
		
