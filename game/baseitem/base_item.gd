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
var hovering: bool = false

var item_name: StringName
var item_icon: Texture2D
var outline_material: ShaderMaterial

# godot built-ins
func _ready() -> void:
	item_icon = item_data.icon
	item_name = item_data.name
	icon.texture = item_icon
	var size = icon.texture.get_size()
	icon.scale = Vector2(64.0 / size.x, 64.0 / size.y)
	
	# outline shader
	outline_material = ShaderMaterial.new()
	outline_material.shader = load("res://shaders/item_highlights.gdshader")
	outline_material.set_shader_parameter("outline_width", 15.0)
	outline_material.set_shader_parameter("outline_color", Color.WHITE)

func _input(event: InputEvent) -> void:
	var player = get_node("/root/Main/Player")
	
	# outline shader
	if within_range(player.global_position, global_position):
		print("within range")
		material = outline_material
	else:
		print("not in range")
		material = null
	
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		if not within_range(player.global_position, global_position):
			return

		var result = BackpackState.add_item(item_data)
		if result <= 0:
			queue_free()

func within_range(point_a: Vector2, point_b: Vector2):
	return hovering and (point_a.distance_to(point_b) <= INTERACTION_RADIUS)


func _on_selection_range_mouse_entered() -> void:
	hovering = true


func _on_selection_range_mouse_exited() -> void:
	hovering = false
