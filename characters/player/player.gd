extends CharacterBody2D

# constants
const MAX_STAMINA: float = 100.0
const STAMINA_DRAIN: float = 10.0
const RANGED: PackedScene = preload("uid://c6vi1qd44hv8v")
const THROWABLE : PackedScene = preload("uid://dawwmj1ocxd5i")
const MELEE: PackedScene = preload("uid://pbv807eay2hx")
# export vars
@export var walk_speed: float = 250.0
@export var sprint_speed: float = 450
@export var jump_velocity: float = -400.0
@export var stamina: float = 100.0
@export var facing: float = 0

# variables
var current_speed: float = 400.0
var display_stamina: float = 100.0
	

@onready var item_slot: Node2D = %ItemSlot
@onready var weapon_timer: Timer = %WeaponTimer


func _ready():
	var level = GameState.level_scene.instantiate()
	var spawn = level.get_node('Spawn')
	position = spawn.position
	level.queue_free()
	
func _physics_process(delta: float) -> void:
		# local var declaraion
		# -1 for left, 1 for right
		var direction: float = 0.0
		
		# left and right input mapping, default is arrow keys
		if Input.is_action_pressed("left"):
			direction -= 1.0
			facing = -1.0
			$Sprite.flip_h = true
			$ItemSlot.scale.x = -1	
			
		if Input.is_action_pressed("right"):
			direction += 1.0
			facing = 1.0
			$Sprite.flip_h = false
			$ItemSlot.scale.x = 1			
			
		if velocity.x == 0:
			#if PlayerState.equipped_item != null:
			#	if PlayerState.equipped_item.resource_path.get_file() == "gun.tres":
			#		$Sprite.play("idlegun")
			#else:
				$Sprite.play("idle")
		else:
				$Sprite.play("huss")
			
			
		# validates if moving, holding sprint, and still have stamina left
		if Input.is_action_pressed("sprint") and direction != 0.0 and stamina > 0.0:
			# changing current speed; don't use walk_speed player attribute because we don't want that to change
			current_speed = sprint_speed # sprint speed; not constant because alias for player attribute
			
			# method of preventing stamina from going below 0
			stamina = max(0.0, stamina - STAMINA_DRAIN * delta)
			display_stamina = stamina
			PlayerState.stamina_changed.emit(display_stamina) # emit after stamina change
			$Sprite.play("huss", 2.0)
		else:
			if is_on_floor():
				current_speed = walk_speed # same as sprint_speed, just walk speed attribute
				
				# stamina regain
				if not Input.is_action_pressed("sprint") and stamina < MAX_STAMINA:
					# clamping to max stamina if it goes over
					stamina = min(MAX_STAMINA, stamina + STAMINA_DRAIN * delta)
					
			display_stamina = min(MAX_STAMINA, stamina + STAMINA_DRAIN * delta)
			PlayerState.stamina_changed.emit(display_stamina) # emit after stamina change
		
		# apply gravity if in air, otherwise gravity would build up
		if not is_on_floor():
			velocity += get_gravity() * delta
			$Sprite.play('jump')
			
		# tracking if recently left floor
		var was_on_floor = is_on_floor()
		# using is_action_pressed() instead of is_action_just_pressed() so you can hold space
		if Input.is_action_pressed("space") and can_jump():
			velocity.y = jump_velocity
			
		# if releasing prematurely, cut vertical velocity to allow for falling quicker
		if Input.is_action_just_released("space") and velocity.y < 0.0:
			velocity.y = 0.0
		
		if Input.is_action_pressed("god_mode(TESTING ONLY)"):
			current_speed = 800.0
			jump_velocity = -800.0
			stamina = 10000.0
			PlayerState.health = 100000.0
			
		# horizontal movement
		velocity.x = current_speed * direction
		move_and_slide()	 
			
		if was_on_floor and not is_on_floor():
			$CoyoteTimer.start()
			
func can_jump():
	if is_on_floor() or not $"CoyoteTimer".is_stopped():
		return true
	return false
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var current_selected_item : int = PlayerState.equipped_item['index']
		if current_selected_item == 4:
			return
		var hotbar : Dictionary = BackpackState.containers["hotbar"]
		var item_data : ItemData = hotbar[current_selected_item]
		weapon_timer.wait_time = item_data.attack_speed
		
		#RANGED WEAPONS
		if current_selected_item == 0 and hotbar[current_selected_item] != null :
			if %ItemSlot.get_children() != []:
				clear_itemslot()
			var ranged_node = RANGED.instantiate()
			$ItemSlot.add_child(ranged_node)
			ranged_node.ranged_attack(item_data, facing)
			
		#MELEE WEAPONS
		if current_selected_item == 1 and hotbar[current_selected_item] != null and weapon_timer.is_stopped():
			if %ItemSlot.get_children() != []:
				clear_itemslot()
			weapon_timer.start()
			var melee_node = MELEE.instantiate()
			$ItemSlot.add_child(melee_node)
			melee_node.melee_attack(item_data)
		
		#THROWABLE WEAPONS
		if current_selected_item == 2:
			print('tried to throw')
			#if %ItemSlot.get_children() != []:
			#	clear_itemslot()
			#var throw_node = THROWABLE.instantiate()
			#$ItemSlot.add_child(throw_node)
			#throw_node.melee_attack(BackpackState.containers["hotbar"][current_selected_item])
			#
			
func clear_itemslot():
	for weapon in item_slot.get_children():
		weapon.queue_free()
	
