extends Node2D


@onready var melee_weapon_cooldown: Timer = $MeleeWeaponCooldown
@onready var hurtbox = $Area2D

var damage: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func melee_attack(current_selected_item: ItemData):
	damage = current_selected_item.damage
	



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		return
	elif "health" in body:
		body.health -= damage
		if "alerted" in body:
			body.alerted = true
	melee_weapon_cooldown.start()
	print('started timer')
