extends RigidBody2D

# constants
const INTERACTION_RADIUS = 200.0

# export vars
@export var item_data: ItemData
@export var quantity: int = 1
@export var can_be_picked_up: bool

# variables
@onready var icon: Sprite2D = $Icon
@onready var selection_range: Area2D = $SelectionRange
@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player")
var hovering: bool = false

var item_name: StringName
var item_icon: Texture2D
var outline_material: ShaderMaterial

# godot built-ins
func _ready() -> void:
	item_icon = item_data.icon
	item_name = item_data.name
	icon.texture = add_transparent_padding(item_icon, 2)
	var size = icon.texture.get_size()
	print(item_data)
	if item_data is RangedWeapon:
		icon.scale = Vector2(128.0 / size.x, 64.0 / size.y)
	else:
		icon.scale = Vector2(64.0 / size.x, 64.0 / size.y)
	
	# outline shader
	outline_material = ShaderMaterial.new()
	outline_material.shader = preload("uid://bpixhfm1ae31e")
	
	# if pixel is greater than 0.5 opacity, it's solid, used by shader
	outline_material.set_shader_parameter("alpha_threshold", 0.5)
	outline_material.set_shader_parameter("border_width", 2)

func _process(_delta: float) -> void:
	# outline shader
	if within_range(player.global_position, global_position):
		icon.material = outline_material
	else:
		icon.material = null

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		if not within_range(player.global_position, global_position):
			return

		var result = BackpackState.add_item(item_data)
		if result <= 0:
			queue_free()

func within_range(point_a: Vector2, point_b: Vector2):
	return hovering and is_on_top() and (point_a.distance_to(point_b) <= INTERACTION_RADIUS)

func _on_selection_range_mouse_entered() -> void:
	hovering = true

func _on_selection_range_mouse_exited() -> void:
	hovering = false

func is_on_top() -> bool:
	var siblings = get_parent().get_children()
	var order_index = get_index()
	
	for i in range(order_index + 1, siblings.size()):
		var sibling = siblings[i]
		if sibling is RigidBody2D and sibling.hovering:
			return false
			
	return true

# add transparent pixels around the edges of image to support clean borders from shader
func add_transparent_padding(source: Texture2D, padding: int = 2) -> ImageTexture:
	var original: Image = source.get_image()
	var padded_image = Image.create_empty(
		original.get_width() + padding * 2,
		original.get_height() + padding * 2,
		false,
		original.get_format()
	)

	padded_image.fill(Color(0, 0, 0, 0))
	padded_image.blit_rect(
		original,
		Rect2(Vector2.ZERO, original.get_size()),
		Vector2(padding, padding)
	)

	return ImageTexture.create_from_image(padded_image)
