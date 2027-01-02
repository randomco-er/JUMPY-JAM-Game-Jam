extends Node2D


@onready var melee_weapon_cooldown: Timer = $MeleeWeaponCooldown
@onready var hurtbox = $Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hurtbox.monitoring = false
	pass
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func melee_attack(current_selected_item: ItemData, facing: float):
	hurtbox.monitoring = true
	melee_weapon_cooldown.wait_time = current_selected_item.attack_speed
	var damage: float = current_selected_item.damage
	print(melee_weapon_cooldown.wait_time," ",  damage, " hurtbox monitoring true")
	#hurtbox.monitoring = false
	#print("hurtbox monitoring false")
	
func _on_hurt_detected(body: Node, item_data: ItemData, hurtbox: Area2D):
	if body.is_in_group("Player"):
		print("player detected")
		return
	elif "health" in body:
		body.health -= item_data.damage
		print('damage taken')
		if "alerted" in body:
			print("alerted enemies")
			body.alerted = true
	print("hi")




func _on_area_2d_body_entered(body: Node2D) -> void:
	print('test')
