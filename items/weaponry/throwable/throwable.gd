extends Node2D

const BASE_ITEM = preload("uid://b1rogiwbn7btr")
const HURTBOX = preload("uid://dpmxgl71g1bhn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func ranged_attack(current_selected_item: ItemData, facing):
	
	HotbarState.set_throwable_slot(null)
	PlayerState.dequip()
	var instance: RigidBody2D = BASE_ITEM.instantiate()
	instance.item_data = current_selected_item
	instance.position = position + Vector2(50 * facing, 0)
	instance.linear_velocity = Vector2(500 * facing, -500)
	instance.angular_velocity = randi_range(-15, 15)
	instance.get_node("Area2D").body_entered.connect(_on_throwable_body_entered.bind(instance, current_selected_item))
	get_parent().add_child(instance)

func _on_throwable_body_entered(body: Node, self_instance: RigidBody2D, item_data: Throwable) -> void:
	if body.is_in_group("Player"):
		return
	
	var hurtbox_instance = HURTBOX.instantiate()
	hurtbox_instance.position = self_instance.position
	
	var hurtbox_collider = hurtbox_instance.get_node("Collider")
	var rectangle = hurtbox_collider.shape.duplicate() as RectangleShape2D
	rectangle.size = Vector2.ONE * item_data.blast_radius * 2.0
	hurtbox_collider.shape = rectangle
	
	hurtbox_instance.body_entered.connect(_on_throwable_hurt_detected.bind(self_instance, item_data, hurtbox_instance))
	get_parent().call_deferred("add_child", hurtbox_instance)

func _on_throwable_hurt_detected(body: Node, self_instance: RigidBody2D, item_data: Throwable, hurtbox_instance: Area2D):
	print(body.name)
	if body.is_in_group("Player"):
		PlayerState.health_change(-item_data.damage)
	elif "Enemy" in body.name:
		body.health -= item_data.damage
		print(body.health)
		body.alerted = true
	if not item_data.retrievable:
		self_instance.queue_free()
	hurtbox_instance.queue_free()
	await get_tree().create_timer(2).timeout
	if "Enemy" in body.name:
		body.alerted = false 
