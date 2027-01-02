extends Node2D



@onready var ranged_weapon_cooldown: Timer = $RangedWeaponCooldown


const BASE_ITEM = preload("uid://b1rogiwbn7btr")
#const HURTBOX = preload("uid://dpmxgl71g1bhn")
const PLAYER = preload("uid://cv5vaev8wv44d")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func ranged_attack(current_selected_item : ItemData, facing: int):
	pass
	#if not ranged_weapon_cooldown.is_stopped():
	#				return
#
	#ranged_weapon_cooldown.wait_time = 1.0 / current_selected_item.attack_speed
	#ranged_weapon_cooldown.start()
#
	#await get_tree().physics_frame
#
	#var player_shape: CollisionShape2D = $Collider
	#var player_rect = player_shape.shape
	#if player_rect == null:
	#	return
#
	#var half_height = player_rect.size.y * player_shape.global_scale.y * 0.5
	#var top = floori(player_shape.global_position.y - half_height)
	#var bottom = ceili(player_shape.global_position.y + half_height)
#
	#var space_state = get_world_2d().direct_space_state
	#var best_hit: Dictionary = {}
	#var best_distance = INF
	#for y in range(top, bottom + 1, 10):
	#	var ray_start = Vector2(global_position.x, y)
	#	var ray_end = ray_start + Vector2(facing, 0) * 100000.0
#
	#	var query = PhysicsRayQueryParameters2D.create(ray_start, ray_end)
	#	var player = PLAYER.instantiate()
	#	query.exclude = [PLAYER.get_rid()]
	#	player.queue_free()
	#	
	#	var hit = space_state.intersect_ray(query)
	#	while not hit.is_empty() and hit.collider.is_in_group("Object"):
	#		query.exclude.append(hit.rid)
	#		hit = space_state.intersect_ray(query)
#
	#	if not hit.is_empty():
	#		var distance = ray_start.distance_squared_to(hit.position)
	#		if distance < best_distance:
	#			best_distance = distance
	#			best_hit = hit
#
	#if best_hit.is_empty():
	#	return
#
	#var hurtbox_instance = HURTBOX.instantiate()
	#hurtbox_instance.global_position = best_hit.position
#
	#var collider: CollisionShape2D = hurtbox_instance.get_node("Collider")
	#var rectangle = collider.shape.duplicate()
	#rectangle.size = Vector2.ONE * current_selected_item.attack_range
	#collider.shape = rectangle
#
	#hurtbox_instance.body_entered.connect(
	#	_on_hurt_detected.bind(current_selected_item, hurtbox_instance)
	#)
	#get_parent().add_child(hurtbox_instance)
	#		
	#		

func _on_hurt_detected(body: Node, item_data: ItemData, hurtbox_instance: Area2D):
	if body.is_in_group("Player"):
		return
	elif "health" in body:
		body.health -= item_data.damage
		if "alerted" in body:
			body.alerted = true
