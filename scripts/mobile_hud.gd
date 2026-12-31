extends Control

signal interact_pressed

var direction := Vector2.ZERO
var player_ref: CharacterBody3D

func _ready() -> void:
	player_ref = get_parent().get_parent().get_node_or_null("Player")
	_build_ui()

func _build_ui() -> void:
	var title := Label.new()
	title.name = "MissionLabel"
	title.text = "MISSION 01"
	title.position = Vector2(18, 16)
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color.WHITE)
	add_child(title)

	var hint := Label.new()
	hint.text = "BURUNDI • PROTOTYPE"
	hint.position = Vector2(18, 45)
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.9, 0.9, 0.8))
	add_child(hint)

	_make_move_button("↑", Vector2(105, -150), Vector2.UP)
	_make_move_button("↓", Vector2(105, -58), Vector2.DOWN)
	_make_move_button("←", Vector2(58, -104), Vector2.LEFT)
	_make_move_button("→", Vector2(152, -104), Vector2.RIGHT)

	var interact := Button.new()
	interact.text = "AIDER"
	interact.custom_minimum_size = Vector2(100, 54)
	interact.anchor_left = 1.0
	interact.anchor_right = 1.0
	interact.anchor_top = 1.0
	interact.anchor_bottom = 1.0
	interact.position = Vector2(-125, -105)
	interact.pressed.connect(func(): interact_pressed.emit())
	add_child(interact)

func _make_move_button(caption: String, offset: Vector2, dir: Vector2) -> void:
	var button := TouchScreenButton.new()
	var shape := CircleShape2D.new()
	shape.radius = 27
	button.shape = shape
	button.position = Vector2(112, get_viewport_rect().size.y - 112) + offset
	button.action = ""
	button.pressed.connect(func(): _set_direction(dir))
	button.released.connect(func(): _clear_direction(dir))
	add_child(button)

	var label := Label.new()
	label.text = caption
	label.position = button.position - Vector2(12, 15)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color.WHITE)
	add_child(label)

func _set_direction(dir: Vector2) -> void:
	direction = dir
	if is_instance_valid(player_ref):
		player_ref.mobile_direction = direction

func _clear_direction(dir: Vector2) -> void:
	if direction == dir:
		direction = Vector2.ZERO
		if is_instance_valid(player_ref):
			player_ref.mobile_direction = Vector2.ZERO
