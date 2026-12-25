extends PanelContainer
class_name InventoryItem

const SCENE: PackedScene = preload("res://scenes/InventoryItem.tscn")

static func setup(parent: Node, item_data: ItemData):
	var instance := SCENE.instantiate()
	if instance == null:
		return

	var icon_rect := instance.get_node("MarginContainer/HBoxContainer/Icon") as TextureRect
	var name_label := instance.get_node("MarginContainer/HBoxContainer/Name") as Label

	icon_rect.texture = item_data.icon
	name_label.text = item_data.name

	parent.add_child(instance)
	return instance
