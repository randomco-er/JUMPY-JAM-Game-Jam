extends Sprite2D

const INTERACTION_DISTANCE = 200.0

var outline_material

func _ready() -> void:
	outline_material = ShaderMaterial.new()
	outline_material.shader = load("res://shaders/item_highlights.gdshader")
	outline_material.set_shader_parameter("outline_width", 15.0)
	outline_material.set_shader_parameter("outline_color", Color.WHITE)

func _input(event: InputEvent) -> void:
	var player = get_node("/root/Main/Player")
	
	if event is InputEventMouseMotion:
		if is_pixel_opaque(get_local_mouse_position()) and within_range(player.global_position, global_position):
			material = outline_material
		else:
			material = null
	
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		if not is_pixel_opaque(get_local_mouse_position()):
			return

		if not within_range(player.global_position, global_position):
			return


		var base_item = get_parent()
		var result = BackpackState.add_item(base_item.item_data)
		if result <= 0:
			base_item.queue_free()

func within_range(point_a: Vector2, point_b: Vector2):
	return point_a.distance_to(point_b) <= INTERACTION_DISTANCE
