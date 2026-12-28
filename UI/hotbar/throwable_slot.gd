extends Panel

@onready var icon: TextureRect = $Icon
@export var item: ItemData
@export var index: int

func _ready() -> void:
	update_ui()
	HotbarState.hotbar_changed.connect(_on_hotbar_changed)
	PlayerState.equipped.connect(_on_player_equipped)
	
func _on_player_equipped(equipped_item: ItemData):
	if equipped_item == null or equipped_item != item:
		remove_theme_stylebox_override("panel")
	elif equipped_item == item:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#0d0d0d")
		add_theme_stylebox_override("panel", style)
		
func _on_hotbar_changed():
	update_ui()
	
func update_ui() -> void:
	if HotbarState.hotbar["throwable_weapon"] == null:
		icon.texture = null
		tooltip_text = ""
		item = null
		return
	item = HotbarState.hotbar["throwable_weapon"]
	icon.texture = item.icon
	icon.show()
	tooltip_text = item.name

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
	return data.item is Throwable

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var tmp = item
	item = data.item
	data.item = tmp
	
	if data.item == null:
		BackpackState.remove_item(data.index)

	HotbarState.set_throwable_slot(item)

	update_ui()
	data.update_ui()
