
extends Node2D


func _ready() -> void:
	Transition.play_wipe_out()


func _on_back_button_pressed() -> void:
	Transition.wipe_in_finished.connect(
		func():
			get_tree().change_scene_to_file("res://scenes/States/start_screen.tscn"),
		CONNECT_ONE_SHOT,
	)
	Transition.play_wipe_in()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_on_back_button_pressed()
