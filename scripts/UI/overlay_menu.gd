extends CanvasLayer

const PIXEL_FONT := preload("res://assets/Menu/Text/Text (White) (8x10).png")

const COLOR_CARD := Color("#32394D")
const COLOR_CARD_HOVER := Color("#404963")
const COLOR_CARD_PRESSED := Color("#262C3C")
const COLOR_BORDER_DARK := Color("#1E2331")
const COLOR_BORDER_LIGHT := Color("#5A6582")

var _title_label: Label
var _buttons_box: VBoxContainer
var _buttons: Array[Button] = []
var _action_taken := false


func _ready() -> void:
	layer = 4
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_setup_buttons()
	_wire_focus_neighbors()
	hide()


func _get_title() -> String:
	return "MENU"


func _setup_buttons() -> void:
	pass


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.08, 0.1, 0.16, 0.42)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 26)
	center.add_child(layout)

	var title_panel := PanelContainer.new()
	title_panel.custom_minimum_size = Vector2(264, 62)
	title_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_panel.add_theme_stylebox_override(
		"panel",
		_make_pill_style(COLOR_CARD, COLOR_BORDER_DARK, 5),
	)
	layout.add_child(title_panel)

	_title_label = Label.new()
	_title_label.text = _get_title()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_override("font", PIXEL_FONT)
	_title_label.add_theme_font_size_override("font_size", 32)
	_title_label.add_theme_color_override("font_color", Color.WHITE)
	title_panel.add_child(_title_label)

	_buttons_box = VBoxContainer.new()
	_buttons_box.add_theme_constant_override("separation", 14)
	_buttons_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(_buttons_box)


func _add_menu_button(label_text: String, icon_tex: Texture2D, sig: Signal) -> Button:
	var btn := _create_menu_button(label_text, icon_tex)
	btn.pressed.connect(func(): _trigger_action(sig))
	_buttons_box.add_child(btn)
	_buttons.append(btn)
	return btn


func _wire_focus_neighbors() -> void:
	if _buttons.is_empty():
		return
	for i in _buttons.size():
		var prev_btn: Button = _buttons[(i - 1 + _buttons.size()) % _buttons.size()]
		var next_btn: Button = _buttons[(i + 1) % _buttons.size()]
		_buttons[i].focus_neighbor_top = prev_btn.get_path()
		_buttons[i].focus_neighbor_bottom = next_btn.get_path()


func show_menu() -> void:
	_action_taken = false
	_set_buttons_disabled(false)
	show()
	if not _buttons.is_empty():
		_buttons[0].grab_focus()


func hide_menu() -> void:
	hide()


func _trigger_action(sig: Signal) -> void:
	if _action_taken:
		return
	_action_taken = true
	_set_buttons_disabled(true)
	sig.emit()


func _set_buttons_disabled(disabled: bool) -> void:
	for btn in _buttons:
		btn.disabled = disabled


func _create_menu_button(label_text: String, icon_tex: Texture2D) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.icon = icon_tex
	btn.custom_minimum_size = Vector2(360, 56)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	btn.add_theme_font_override("font", PIXEL_FONT)
	btn.add_theme_font_size_override("font_size", 24)
	btn.add_theme_constant_override("h_separation", 18)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color("#DCE4F5"))
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.7))

	var normal_style := _make_pill_style(COLOR_CARD, COLOR_BORDER_DARK, 5)
	var hover_style := _make_pill_style(COLOR_CARD_HOVER, COLOR_BORDER_LIGHT, 4)
	var pressed_style := _make_pill_style(COLOR_CARD_PRESSED, COLOR_BORDER_DARK, 2)

	btn.add_theme_stylebox_override("normal", normal_style)
	btn.add_theme_stylebox_override("hover", hover_style)
	btn.add_theme_stylebox_override("focus", hover_style)
	btn.add_theme_stylebox_override("pressed", pressed_style)
	btn.add_theme_stylebox_override("disabled", normal_style)

	return btn


func _make_pill_style(bg: Color, border: Color, bottom_border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = bottom_border
	style.set_corner_radius_all(12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.shadow_color = Color(0, 0, 0, 0.32)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	return style


func _icon_from_pattern(rows: Array[String]) -> Texture2D:
	var h := rows.size()
	var w := rows[0].length()
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in h:
		for x in w:
			if rows[y][x] == "#":
				img.set_pixel(x, y, Color.WHITE)
	img.resize(w * 2, h * 2, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


func _make_play_icon() -> Texture2D:
	return _icon_from_pattern([
		"............",
		"..##........",
		"..####......",
		"..######....",
		"..########..",
		"..##########",
		"..##########",
		"..########..",
		"..######....",
		"..####......",
		"..##........",
		"............",
	])


func _make_restart_icon() -> Texture2D:
	return _icon_from_pattern([
		"............",
		"....#####...",
		"..##.....##.",
		".##.......##",
		"####......##",
		".##.........",
		"............",
		".##.........",
		".##.......##",
		"..##.....##.",
		"....#####...",
		"............",
	])


func _make_levels_icon() -> Texture2D:
	return _icon_from_pattern([
		".....##.....",
		".....##.....",
		".....##...##",
		".##..##...##",
		".##..##...##",
		".##..##...##",
		".##..##...##",
		".##..##...##",
		".##..##...##",
		".###########",
		"............",
		"............",
	])


func _make_home_icon() -> Texture2D:
	return _icon_from_pattern([
		".....##.....",
		"....####....",
		"...##..##...",
		"..##....##..",
		".##......##.",
		"##........##",
		".##......##.",
		".##..##..##.",
		".##.#..#.##.",
		".##.#..#.##.",
		".##########.",
		"............",
	])
