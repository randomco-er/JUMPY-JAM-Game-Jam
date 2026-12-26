extends Sprite2D

const INTERACTION_DISTANCE = 300.0

var hovering_opaque := false


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var over_opaque := is_pixel_opaque(get_local_mouse_position())
		hovering_opaque = over_opaque
	
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		if not is_pixel_opaque(get_local_mouse_position()):
			return

		var player = get_node("/root/Main/Player")
		if not has_direct_line_of_sight(player):
			return

		var base_item = get_parent()
		var result = BackpackState.add_item(base_item.item_data)
		if result <= 0:
			base_item.queue_free()

func has_direct_line_of_sight(player: Node2D) -> bool:
	var from = player.global_position
	var direction = (global_position - from).normalized()
	var to = from + direction * INTERACTION_DISTANCE

	var query = PhysicsRayQueryParameters2D.create(from, to)
	query.exclude = [player.get_rid()]

	var hit = get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == get_parent()
