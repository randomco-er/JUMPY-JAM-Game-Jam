extends PanelContainer

# onready vars
@onready var icon_rect: TextureRect = $MarginContainer/HBoxContainer/Icon
@onready var name_label: Label = $MarginContainer/HBoxContainer/Name
@onready var amount_label: Label = $MarginContainer/HBoxContainer/Amount

# custom class setup func
func setup(item_data: ItemData, amount: int) -> void:
	icon_rect.texture = item_data.icon
	name_label.text = item_data.display_name
	amount_label.text = str(amount)
