extends Panel
class_name ItemSlot

@export var index: int
@export var inv_container: StringName
@onready var icon: TextureRect = $Icon
@onready var location = {&"container": inv_container, &"index": index}
@onready var label := $Label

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
	tooltip_text = item_data.name

func _get_drag_data(_at_position: Vector2) -> Variant:
	var data = BackpackState.containers[inv_container][index]
	if not data:
		return null
		
	if label:
		label.hide()
		
	var preview = duplicate()
	
	if label:
		label.show()
		
	var c = Control.new()
	c.z_index = 2
	c.add_child(preview)
	preview.position -= icon.size / 2
	preview.self_modulate = Color.TRANSPARENT
	c.modulate = Color(c.modulate, 0.5)
	set_drag_preview(c)
		
	return {"from": location}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("from")

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	BackpackState.move_slot(data.from, location)
