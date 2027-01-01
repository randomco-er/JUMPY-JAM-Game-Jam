extends Panel

@export var index: int
@export var inv_container: StringName
@onready var icon: TextureRect = $Icon
@onready var location = {&"container": inv_container, &"index": index}

func _ready() -> void:
	BackpackState.changed.connect(update_ui)
	update_ui("inventory", index)
	
func update_ui(container: StringName, id: int) -> void:
	if container != location[&"container"] or id != location[&"index"]:
		return
		
	var item_data = BackpackState.containers[container][id]
	if item_data == null:
		icon.texture = null
		tooltip_text = ""
		return

	icon.texture = item_data.icon
	icon.show()
	tooltip_text = item_data.name

func _get_drag_data(_at_position: Vector2) -> Variant:
	var data = BackpackState.containers[&"inventory"][index]
	if not data:
		return null
	return {"from": location}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("from")

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	BackpackState.move_slot(data.from, location)
