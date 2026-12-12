
extends TextureButton

var original_position: Vector2
var hover_tween: Tween


func _ready() -> void:
	original_position = position

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func _on_mouse_entered() -> void:
	_play_hover_animation(original_position.y - 3, Color.GRAY)


func _on_mouse_exited() -> void:
	_play_hover_animation(original_position.y, Color.WHITE)


func _play_hover_animation(target_y: float, target_color: Color) -> void:
	if hover_tween and hover_tween.is_running():
		hover_tween.kill()

	hover_tween = create_tween().set_parallel()

	hover_tween.tween_property(self, "position:y", target_y, 0.1)
	hover_tween.tween_property(self, "modulate", target_color, 0.1)
