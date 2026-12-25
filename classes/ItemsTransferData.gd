extends Node
class_name ItemsTransferData

var items_owner: Object
var container: AspectRatioContainer
var selected: PackedInt32Array

func _init(p_items_owner: Object, p_container: AspectRatioContainer, p_selected: PackedInt32Array):
	items_owner = p_items_owner
	container = p_container
	selected = p_selected
