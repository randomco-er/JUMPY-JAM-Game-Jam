extends Node2D


@onready var melee_weapon_cooldown: Timer = $MeleeWeaponCooldown
@onready var hurtbox = $Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func melee_attack(current_selected_item: ItemData, facing: float):
	melee_weapon_cooldown.wait_time = current_selected_item.attack_speed
	var damage: float = current_selected_item.damage
	print(melee_weapon_cooldown.wait_time," ",  damage, " hurtbox monitoring true")
	#hurtbox.monitoring = false
	#print("hurtbox monitoring false")
	melee_weapon_cooldown.start()




func _on_area_2d_body_entered(body: Node2D) -> void:
	if melee_weapon_cooldown.is_stopped():
		if body.is_in_group("Player"):
			print("player detected")
			return
		elif "health" in body:
			body.health -= 10
			print('damage taken')
			if "alerted" in body:
				print("alerted enemies")
				body.alerted = true
		print("hi")
		queue_free()
