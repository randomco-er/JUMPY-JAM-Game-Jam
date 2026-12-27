extends Control

# onready vars
@onready var inventory_home: Vector2 = position

var data_bk

# variables
var inventory_open: bool = true
var inventory_tween: Tween
		
func _ready() -> void:
	_on_inventory_change(BackpackState.inventory)
	#print('inventory created')
	#print(BackpackState.inventory)
	toggle_inventory()
	BackpackState.invChange.connect(_on_inventory_change)
		
func _on_inventory_change(inventory: Dictionary) -> void:
	var slots: Array = $Backpack/MarginContainer/GridContainer.get_children()

	for i in range(slots.size()):
		var inventory_slot = i
		slots[i].item = inventory.get(inventory_slot, null)
		print(slots[i].item)
		print('debug')
		slots[i].update_ui()

func toggle_inventory() -> void:
	inventory_open = not inventory_open # toggle inventory_open setting
	
	# kill tween (animation) if toggled during movement to feel more responsive
	if inventory_tween and inventory_tween.is_running():
		inventory_tween.kill()
		
	# create animation
	inventory_tween = create_tween()
	inventory_tween.set_trans(Tween.TRANS_QUAD) # set movement function
	inventory_tween.set_ease(Tween.EASE_IN_OUT) # set easing biases

	if inventory_open:
		visible = true
		
		# tween into open position and assign visibility
		inventory_tween.tween_property(self, "position", inventory_home, 0.25)
	else:
		# tween into closed position (offscreen) and assign visibility
		var offscreen: Vector2 = inventory_home + Vector2(position.x, size.y)
		inventory_tween.tween_property(self, "position", offscreen, 0.25)
		inventory_tween.tween_callback(func(): visible = false)
		
func _notification(what: int) -> void:
	if what == Node.NOTIFICATION_DRAG_BEGIN:
		data_bk = get_viewport().gui_get_drag_data()
	if what == Node.NOTIFICATION_DRAG_END:
		if not is_drag_successful():
			if data_bk:
				data_bk.icon.show()
				data_bk = null
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory_toggle"):
		toggle_inventory()
