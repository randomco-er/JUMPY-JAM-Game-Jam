extends RigidBody2D

# export vars
@export var item_data: ItemData
@export var quantity: int = 1

# variables
var item_name: StringName
var item_icon: Texture2D
var within_range = false
var player_body: CharacterBody2D

# godot built-ins
func _ready() -> void:
	# initialize icon, name, and texture
	item_icon = item_data.icon
	item_name = item_data.name
	$Icon.texture = item_icon
	var size = $Icon.texture.get_size()
	$Icon.scale = Vector2(64.0 / size.x, 64.0 / size.y)

func _on_detection_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		within_range = true
		print("in range")

func _on_detection_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		within_range = false
		print("not in range")
