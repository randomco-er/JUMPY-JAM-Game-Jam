extends Node

@export var hotbar: Dictionary = {
	"ranged_weapon": null,
	"melee_weapon": null,
	"throwable_weapon": null
}

func get_ranged_slot():
	return hotbar["ranged_weapon"]

func get_melee_slot():
	return hotbar["melee_weapon"]
	
func get_throwable_slot():
	return hotbar["throwable_weapon"]

func set_ranged_slot(item: RangedWeapon):
	hotbar["ranged_weapon"] = item

func set_melee_slot(item: MeleeWeapon):
	hotbar["melee_weapon"] = item
	
func set_throwable_slot(item: Throwable):
	hotbar["throwable_weapon"] = item
