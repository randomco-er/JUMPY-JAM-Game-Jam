extends CharacterBody2D

# constants
const MAX_STAMINA: float = 100.0
const STAMINA_DRAIN: float = 10.0
const BASE_ITEM = preload("uid://b1rogiwbn7btr")
const HURTBOX = preload("uid://dpmxgl71g1bhn")
@onready var melee_weapon_cooldown: Timer = $MeleeWeaponCooldown
@onready var ranged_weapon_cooldown: Timer = $RangedWeaponCooldown
@onready var render_image = $item

# export vars
@export var walk_speed: float = 250.0
@export var sprint_speed: float = 450
@export var jump_velocity: float = -400.0
@export var stamina: float = 100.0
@export var facing = 0

# variables
var current_speed: float = 400.0
var display_stamina: float = 100.0
	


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
			
		if Input.is_action_pressed("right"):
			direction += 1.0
			facing = 1.0
			$Sprite.flip_h = false
			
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
	
