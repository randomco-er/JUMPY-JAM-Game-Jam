extends Panel

@onready var icon: TextureRect = $Icon
@export var item: ItemData
@export var index: int

func _ready() -> void:
	update_ui()
	
func update_ui() -> void:
	if BackpackState.inventory[index] == null:
		icon.texture = null
		tooltip_text = ""
		return

	icon.texture = BackpackState.inventory[index].icon
	icon.show()
	tooltip_text = BackpackState.inventory[index].name

func _get_drag_data(_at_position: Vector2) -> Variant:
	if not item:
		return
		
	var preview = duplicate()
	var c = Control.new()
	c.add_child(preview)
	preview.position -= icon.size / 2
	preview.self_modulate = Color.TRANSPARENT
	c.modulate = Color(c.modulate, 0.5)
	set_drag_preview(c)
	icon.hide()
	return self

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if data.index == 8:
		return item == null or item.get_script() == data.item.get_script()
	return true


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data.index == 8:
		if item != null and data.item != null and item.get_script() == data.item.get_script():
			var tmp = item
			item = data.item
			data.item = tmp
			
			if data.item is Throwable:
				HotbarState.set_throwable_slot(tmp)
			elif data.item is MeleeWeapon:
				HotbarState.set_melee_slot(tmp)
			elif data.item is RangedWeapon:
				HotbarState.set_ranged_slot(tmp)
			
		else:
			BackpackState.add_item(data.item, 1, index)

			if data.item is Throwable:
				HotbarState.set_throwable_slot(null)
			elif data.item is MeleeWeapon:
				HotbarState.set_melee_slot(null)
			elif data.item is RangedWeapon:
				HotbarState.set_ranged_slot(null)

			data.item = null
	else:
		var tmp = item
		item = data.item
		data.item = tmp
		BackpackState.move_slot(data.index, index)
	
	update_ui()
	data.update_ui()
