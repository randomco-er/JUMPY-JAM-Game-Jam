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
			if PlayerState.equipped_item != null:
				if PlayerState.equipped_item.resource_path.get_file() == "gun.tres":
					$Sprite.play("idlegun")
			else:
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
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var current_selected_item: ItemData = PlayerState.equipped_item
		if current_selected_item == null:
			return
		
		if current_selected_item is Throwable:
			#HotbarState.set_throwable_slot(null)
			PlayerState.dequip()
			var instance: RigidBody2D = BASE_ITEM.instantiate()
			instance.item_data = current_selected_item
			instance.position = position + Vector2(50 * facing, 0)
			instance.linear_velocity = Vector2(500 * facing, -500)
			instance.angular_velocity = randi_range(-15, 15)
			instance.get_node("Area2D").body_entered.connect(_on_throwable_body_entered.bind(instance, current_selected_item))
			get_parent().add_child(instance)
			
		if current_selected_item is MeleeWeapon:
			if not melee_weapon_cooldown.is_stopped():
				return
				
			melee_weapon_cooldown.wait_time = (1 / current_selected_item.attack_speed)
			melee_weapon_cooldown.start()
			
			var hurtbox_instance = HURTBOX.instantiate()
			hurtbox_instance.position = position + Vector2(current_selected_item.attack_range, 0)
			
			var hurtbox_collider = hurtbox_instance.get_node("Collider")
			var rectangle = hurtbox_collider.shape.duplicate() as RectangleShape2D
			rectangle.size = Vector2.ONE * current_selected_item.attack_range
			hurtbox_collider.shape = rectangle
			
			hurtbox_instance.body_entered.connect(_on_hurt_detected.bind(current_selected_item, hurtbox_instance))
			get_parent().add_child(hurtbox_instance)
			
		if current_selected_item is RangedWeapon:
			if not ranged_weapon_cooldown.is_stopped():
				return

			ranged_weapon_cooldown.wait_time = 1.0 / current_selected_item.attack_speed
			ranged_weapon_cooldown.start()

			await get_tree().physics_frame

			var player_shape: CollisionShape2D = $Collider
			var player_rect = player_shape.shape
			if player_rect == null:
				return

			var half_height = player_rect.size.y * player_shape.global_scale.y * 0.5
			var top = floori(player_shape.global_position.y - half_height)
			var bottom = ceili(player_shape.global_position.y + half_height)

			var space_state = get_world_2d().direct_space_state
			var best_hit: Dictionary = {}
			var best_distance = INF
			for y in range(top, bottom + 1, 10):
				var ray_start = Vector2(global_position.x, y)
				var ray_end = ray_start + Vector2(facing, 0) * 100000.0

				var query = PhysicsRayQueryParameters2D.create(ray_start, ray_end)
				query.exclude = [get_rid()]

				var hit = space_state.intersect_ray(query)
				while not hit.is_empty() and hit.collider.is_in_group("Object"):
					query.exclude.append(hit.rid)
					hit = space_state.intersect_ray(query)

				if not hit.is_empty():
					var distance = ray_start.distance_squared_to(hit.position)
					if distance < best_distance:
						best_distance = distance
						best_hit = hit

			if best_hit.is_empty():
				return

			var hurtbox_instance = HURTBOX.instantiate()
			hurtbox_instance.global_position = best_hit.position

			var collider: CollisionShape2D = hurtbox_instance.get_node("Collider")
			var rectangle = collider.shape.duplicate()
			rectangle.size = Vector2.ONE * current_selected_item.attack_range
			collider.shape = rectangle

			hurtbox_instance.body_entered.connect(
				_on_hurt_detected.bind(current_selected_item, hurtbox_instance)
			)
			get_parent().add_child(hurtbox_instance)


func _on_hurt_detected(body: Node, item_data: ItemData, hurtbox_instance: Area2D):
	if body.is_in_group("Player"):
		return
	elif "health" in body:
		body.health -= item_data.damage
		if "alerted" in body:
			body.alerted = true

func _on_throwable_body_entered(body: Node, self_instance: RigidBody2D, item_data: Throwable) -> void:
	if body.is_in_group("Player"):
		return
	
	var hurtbox_instance = HURTBOX.instantiate()
	hurtbox_instance.position = self_instance.position
	
	var hurtbox_collider = hurtbox_instance.get_node("Collider")
	var rectangle = hurtbox_collider.shape.duplicate() as RectangleShape2D
	rectangle.size = Vector2.ONE * item_data.blast_radius * 2.0
	hurtbox_collider.shape = rectangle
	
	hurtbox_instance.body_entered.connect(_on_throwable_hurt_detected.bind(self_instance, item_data, hurtbox_instance))
	get_parent().call_deferred("add_child", hurtbox_instance)

func _on_throwable_hurt_detected(body: Node, self_instance: RigidBody2D, item_data: Throwable, hurtbox_instance: Area2D):
	print(body.name)
	if body.is_in_group("Player"):
		PlayerState.health_change(-item_data.damage)
	elif "Enemy" in body.name:
		body.health -= item_data.damage
		print(body.health)
		body.alerted = true
	if not item_data.retrievable:
		self_instance.queue_free()
	hurtbox_instance.queue_free()
	await get_tree().create_timer(2).timeout
	if "Enemy" in body.name:
		body.alerted = false 
