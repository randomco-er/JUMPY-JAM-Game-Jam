extends Control

@onready var credits = %Credits
@onready var controls: Control = %Controls
@onready var background: AnimatedSprite2D = $Background

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	background.play("start")
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_credits_button_pressed() -> void:
	credits.show()


func _on_x_pressed() -> void:
	credits.hide()
	controls.hide()


func _on_start_button_pressed() -> void:
	GameState.start_ui.emit()


func _on_controls_button_pressed() -> void:
	controls.show()
