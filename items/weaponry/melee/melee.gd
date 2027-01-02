extends Node2D


@onready var melee_weapon_cooldown: Timer = $MeleeWeaponCooldown
@onready var hurtbox = $Area2D

var damage: float = 0.0
var attack: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	melee_weapon_cooldown.start()
	melee_weapon_cooldown.paused = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func melee_attack(current_selected_item: ItemData):
	melee_weapon_cooldown.paused = false
	melee_weapon_cooldown.wait_time = current_selected_item.attack_speed
	damage = current_selected_item.damage
	



func _on_area_2d_body_entered(body: Node2D) -> void:
	print(attack, " detected")
	if attack:
		attack = false
		print(attack, " reset to false")
		if body.is_in_group("Player"):
			return
		elif "health" in body:
			body.health -= damage
			if "alerted" in body:
				body.alerted = true
		melee_weapon_cooldown.start()
		print('started timer')
	else:
		print('melee cooldown')

func _on_melee_weapon_cooldown_timeout() -> void:
	attack = true
