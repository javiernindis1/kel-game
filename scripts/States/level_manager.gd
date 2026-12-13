extends Node

@export var level_id: int

@onready var tilemap: TileMapLayer = %TileMap
@onready var collectables: Node2D = %Collectables
@onready var enemies: Node2D = %Enemies
@onready var player: Player = %Player

const FINISH_MENU_SCENE := preload("res://scenes/UI/finish_menu.tscn")
const PAUSE_MENU_SCENE := preload("res://scenes/UI/pause_menu.tscn")

var _remaining_collectables
var _is_completed := false
var _finish_menu: CanvasLayer
var _pause_menu: CanvasLayer


func get_level_dimensions() -> Dictionary[String, Vector2]:
	var used_rect = tilemap.get_used_rect()
	var cell_size = Vector2(tilemap.tile_set.tile_size)
	var topleft = Vector2(used_rect.position) * cell_size
	var level_size: Vector2 = Vector2(used_rect.size) * cell_size
	return { "topleft": topleft, "level_size": level_size }


func _ready() -> void:
	get_tree().paused = false
	Transition.play_wipe_out()
	%PauseButton.pressed.connect(_on_pause_button_pressed)
	
	
	_finish_menu = FINISH_MENU_SCENE.instantiate()
	add_child(_finish_menu)
	_finish_menu.configure_for_level(level_id)
	_finish_menu.next_level_pressed.connect(_on_finish_next_level)
	_finish_menu.restart_pressed.connect(_restart_level)
	_finish_menu.level_select_pressed.connect(_on_levels_button_pressed)
	_finish_menu.main_menu_pressed.connect(_on_main_menu_pressed)

	_pause_menu = PAUSE_MENU_SCENE.instantiate()
	add_child(_pause_menu)
	_pause_menu.resume_pressed.connect(_resume_game)
	_pause_menu.restart_pressed.connect(_restart_level)
	_pause_menu.level_select_pressed.connect(_on_levels_button_pressed)
	_pause_menu.main_menu_pressed.connect(_on_main_menu_pressed)

	_remaining_collectables = collectables.get_child_count()
	for item in collectables.get_children():
		item.collected.connect(_on_item_collected)

	for enemy in enemies.get_children():
		enemy.died.connect(_on_enemy_death)


func _exit_tree() -> void:
	if is_inside_tree():
		get_tree().paused = false


func _on_item_collected(item_name) -> void:
	_remaining_collectables -= 1
	player.inventory.append(Collectable.Fruit.keys()[item_name])
	if _remaining_collectables == 0:
		_complete_level()


func _on_enemy_death(enemy_type) -> void:
	var enemies_defeated: Dictionary = SaveManager.data["enemies_defeated"]
	enemies_defeated[enemy_type] = enemies_defeated.get(enemy_type, 0) + 1
	SaveManager.data["enemies_defeated"] = enemies_defeated
	SaveManager.save_game()


func _complete_level() -> void:
	if _is_completed:
		return
	_is_completed = true

	var unique_collectables := { }
	var total_collectables := { }
	for item in player.inventory:
		unique_collectables[item] = true
		total_collectables[item] = player.inventory.count(item)
	if unique_collectables.size() == 8:
		AchievementManager.try_unlock("fruit_salad")
	SaveManager.update_counts(total_collectables)
	SaveManager.complete_level(level_id)

	await player.disappear()
	_pause_menu.hide_menu()
	get_tree().paused = false
	_finish_menu.show_menu()


func _unhandled_input(event: InputEvent) -> void:
	if _is_completed or _pause_menu.visible:
		return
	if _pause_menu.is_pause_input(event):
		_pause_game()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"retry"):
		_restart_level()


func _pause_game() -> void:
	get_tree().paused = true
	_pause_menu.show_menu()

func _on_pause_button_pressed() -> void:
	if _is_completed or _pause_menu.visible:
		return
	_pause_game()

func _resume_game() -> void:
	_pause_menu.hide_menu()
	get_tree().paused = false


func _on_restart_button_pressed() -> void:
	if _is_completed or _pause_menu.visible:
		return
	_restart_level()


func _restart_level() -> void:
	get_tree().paused = false
	PlayerManager.is_respawning = true
	get_tree().reload_current_scene()


func _on_finish_next_level() -> void:
	if level_id == 0:
		_transition_to_scene("res://scenes/States/level_select.tscn")
	elif level_id == 30:
		_transition_to_scene("res://scenes/States/end_screen.tscn")
	else:
		_transition_to_scene("res://scenes/Levels/level_%02d.tscn" % (level_id + 1))


func _on_levels_button_pressed() -> void:
	_transition_to_scene("res://scenes/States/level_select.tscn")


func _on_main_menu_pressed() -> void:
	_transition_to_scene("res://scenes/States/start_screen.tscn")


func _transition_to_scene(scene_path: String) -> void:
	get_tree().paused = false
	Transition.wipe_in_finished.connect(
		func():
			get_tree().change_scene_to_file(scene_path),
		CONNECT_ONE_SHOT,
	)
	Transition.play_wipe_in()
