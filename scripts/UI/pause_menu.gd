extends "res://scripts/UI/overlay_menu.gd"
class_name PauseMenu

signal resume_pressed
signal restart_pressed
signal level_select_pressed
signal main_menu_pressed

var resume_button: Button
var restart_button: Button
var level_select_button: Button
var main_menu_button: Button


func _get_title() -> String:
	return "PAUSE"


func _setup_buttons() -> void:
	resume_button = _add_menu_button("RESUME", _make_play_icon(), resume_pressed)
	restart_button = _add_menu_button("RESTART", _make_restart_icon(), restart_pressed)
	level_select_button = _add_menu_button(
		"LEVEL SELECT",
		_make_levels_icon(),
		level_select_pressed,
	)
	main_menu_button = _add_menu_button("MAIN MENU", _make_home_icon(), main_menu_pressed)


static func is_pause_input(event: InputEvent) -> bool:
	if event.is_action_pressed(&"ui_cancel"):
		return true
	if event is InputEventKey:
		return event.pressed and not event.echo and event.keycode == KEY_P
	return false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if is_pause_input(event):
		_trigger_action(resume_pressed)
		get_viewport().set_input_as_handled()
