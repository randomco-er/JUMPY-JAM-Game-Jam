extends Control

@onready var credits = %Credits
@onready var controls: Control = %Controls
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	credits.hide()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_credits_button_pressed() -> void:
	credits.show()


func _on_x_pressed() -> void:
	credits.hide()
	controls.hide()


func _on_start_button_pressed() -> void:
	GameState.start_ui.emit(true)


func _on_controls_button_pressed() -> void:
	controls.show()
