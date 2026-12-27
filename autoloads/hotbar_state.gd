extends Node

@export var hotbar: Dictionary = {
	"ranged_weapon": null,
	"melee_weapon": null,
	"throwable_weapon": null
}

func set_ranged_slot(item: RangedWeapon):
	hotbar["ranged_weapon"] = item

func set_melee_slot(item: MeleeWeapon):
	hotbar["melee_weapon"] = item
	
func set_throwable_slot(item: Throwable):
	hotbar["throwable_weapon"] = item
