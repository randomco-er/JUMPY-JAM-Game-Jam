extends Node2D
	
func _ready() -> void:
	BackpackState.add_item(preload("res://items/weaponry/snow_ball.tres"), 2)
	BackpackState.add_item(preload("res://items/weaponry/fire_ball.tres"), 2)
	BackpackState.add_item(preload("res://items/stick.tres"), 1)
	BackpackState.add_item(preload("res://items/consumable/steak.tres"), 1)
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	$"UserInterface/StaminaLabel".text = "Stamina: " + str(stamina)
