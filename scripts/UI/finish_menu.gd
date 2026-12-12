extends "res://scripts/UI/overlay_menu.gd"
class_name FinishMenu

signal next_level_pressed
signal restart_pressed
signal level_select_pressed
signal main_menu_pressed

var next_button: Button
var restart_button: Button
var level_select_button: Button
var main_menu_button: Button


func _get_title() -> String:
	return "FINISH"


func _setup_buttons() -> void:
	next_button = _add_menu_button("NEXT LEVEL", _make_play_icon(), next_level_pressed)
	restart_button = _add_menu_button("RESTART", _make_restart_icon(), restart_pressed)
	level_select_button = _add_menu_button(
		"LEVEL SELECT",
		_make_levels_icon(),
		level_select_pressed,
	)
	main_menu_button = _add_menu_button("MAIN MENU", _make_home_icon(), main_menu_pressed)


func configure_for_level(level_id: int) -> void:
	if level_id == 0:
		next_button.text = "CONTINUE"
	elif level_id >= 30:
		next_button.text = "ENDING"
	else:
		next_button.text = "NEXT LEVEL"
