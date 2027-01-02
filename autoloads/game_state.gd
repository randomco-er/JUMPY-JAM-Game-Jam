extends Node

signal scavenge()
signal start_game()
signal start_ui()
signal main_menu()

var just_scavenged = false as bool

var level_scene: PackedScene = null
var progress:float = 0.0 
var parallax_layers: Array[Vector2] = [
	Vector2(0.0,0.0),
	Vector2(0.0,0.0),
	Vector2(0.0,0.0),
	Vector2(0.0,0.0)
]
