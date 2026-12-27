extends Sprite2D

const INTERACTION_DISTANCE = 300.0

var outline_material

func _ready() -> void:
	outline_material = ShaderMaterial.new()
	outline_material.shader = load("res://shaders/item_highlights.gdshader")
	outline_material.set_shader_parameter("outline_width", 15.0)
	outline_material.set_shader_parameter("outline_color", Color.WHITE)

func _input(event: InputEvent) -> void:
	var player = get_node("/root/Main/Player")
	
	if event is InputEventMouseMotion:
		if is_pixel_opaque(get_local_mouse_position()) and has_direct_line_of_sight(player):
			material = outline_material
		else:
			material = null
	
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		if not is_pixel_opaque(get_local_mouse_position()):
			return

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
