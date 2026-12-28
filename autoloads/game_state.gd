extends Node

signal scavenge(toggled: bool)
signal start_game(toggled: bool)
signal start_ui(toggled:bool)
signal main_menu(toggled:bool)


var progress:float = 0.0 
var parallax_layers: Array[Vector2] = [
	Vector2(0.0,0.0),
	Vector2(0.0,0.0),
	Vector2(0.0,0.0),
	Vector2(0.0,0.0)
]
