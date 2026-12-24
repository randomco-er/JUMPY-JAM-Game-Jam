extends HBoxContainer

@onready var icon_rect: TextureRect = $Icon
@onready var name_label: Label = $Name
@onready var amount_label: Label = $Amount

func setup(item_data: ItemData, amount: int) -> void:
	icon_rect.texture = item_data.icon
	name_label.text = item_data.display_name
	amount_label.text = str(amount)
