extends Node2D

@export var contains: Array[ItemData] = []

@onready var before_item_spew: Timer = $BeforeItemSpew
@onready var item_delay: Timer = $ItemDelay
const BASE_ITEM = preload("res://game/baseitem/BaseItem.tscn")

var opened = false
var sprite: AnimatedSprite2D
var within_range = false

var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite = $Sprite


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		within_range = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		within_range = false


func _unhandled_input(event: InputEvent) -> void:
	if not within_range and not opened:
		return
		
	if event.is_action_pressed("interact"):
		sprite.play("open")
		
func _on_sprite_animation_finished() -> void:
	before_item_spew.start()
	await before_item_spew.timeout
	
	item_delay.start()
	for item in contains:
		await item_delay.timeout
		
		var instance = BASE_ITEM.instantiate()
		instance.item_data = item
		
		instance.position = position + Vector2(0, 40)
		instance.linear_velocity = Vector2(randf_range(-250, 250), -500)
		instance.angular_velocity = randi_range(-15, 15)

		get_parent().add_child(instance)
		contains.erase(item)
		item_delay.start()
		
	before_item_spew.start()
	await before_item_spew.timeout
		
	opened = true
		
	if randi_range(0, 100) == 69:
		tween = create_tween()
		tween.set_trans(Tween.TRANS_ELASTIC) # set movement function
		tween.set_ease(Tween.EASE_IN) # set easing biases

		# tween into open position and assign visibility
		tween.tween_property(self, "position", position + Vector2(0, 500), 0.50)
		tween.tween_callback(func(): queue_free())
