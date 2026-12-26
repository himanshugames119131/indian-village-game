extends CanvasLayer

signal action
signal look(relative: Vector2)

var move := Vector2.ZERO
var stats := Label.new()
var message := Label.new()
var button := Button.new()
var move_finger := -1
var look_finger := -1
var origin := Vector2.ZERO

func _ready() -> void:
	_setup_label(stats, Vector2(30, 20))
	_setup_label(message, Vector2(30, 70))
	button.text = "ACTION"
	button.size = Vector2(180, 180)
	button.add_theme_font_size_override("font_size", 32)
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.focus_mode = Control.FOCUS_NONE
	add_child(button)
	get_viewport().size_changed.connect(_place_button)
	_place_button()

func _setup_label(label: Label, pos: Vector2) -> void:
	label.position = pos
	label.add_theme_font_size_override("font_size", 30)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(label)

func _place_button() -> void:
	button.position = get_viewport().get_visible_rect().size - Vector2(260, 240)

func say(text: String) -> void:
	message.text = text

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if button.get_global_rect().has_point(event.position):
				action.emit()
			elif event.position.x < get_viewport().get_visible_rect().size.x / 2 and move_finger == -1:
				move_finger = event.index
				origin = event.position
			elif look_finger == -1:
				look_finger = event.index
		elif event.index == move_finger:
			move_finger = -1
			move = Vector2.ZERO
		elif event.index == look_finger:
			look_finger = -1
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			move = ((event.position - origin) / 100.0).limit_length(1.0)
		elif event.index == look_finger:
			look.emit(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E:
			action.emit()
