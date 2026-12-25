extends RigidBody2D

# export vars
@export var item_data: ItemData
@export var quantity: int = 1

# variables
var item_name: StringName
var item_icon: Texture2D
var player_nearby = false
var player_body: CharacterBody2D

# godot built-ins
func _ready() -> void:
	# initialize icon, name, and texture
	item_icon = item_data.icon
	item_name = item_data.name
	$Icon.texture = item_icon

func _unhandled_input(event: InputEvent) -> void:
	if player_nearby and event.is_action_pressed("interact"):
		var inventory_data = player_body.get_node("InventoryData")
		var result = inventory_data.add_item(item_data, quantity)
		quantity = result
		if (typeof(result) == TYPE_BOOL and result == true) or quantity == 0:
			queue_free()

func _on_detection_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_nearby = true
		player_body = body


func _on_detection_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_nearby = false
