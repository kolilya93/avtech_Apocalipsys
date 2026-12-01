class_name TouchJoystick
extends Control

@export var max_radius: float = 80.0
@export var deadzone: float = 10.0

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _base_pos: Vector2 = Vector2.ZERO
var _knob_pos: Vector2 = Vector2.ZERO
var _is_active: bool = false

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_base_pos = event.position
			_knob_pos = event.position
			_is_active = true
			output = Vector2.ZERO
			queue_redraw()
		elif not event.pressed and event.index == _touch_index:
			_reset_joystick()

	elif event is InputEventScreenDrag and event.index == _touch_index:
		var drag_vector: Vector2 = event.position - _base_pos
		var distance: float = drag_vector.length()

		if distance < deadzone:
			output = Vector2.ZERO
			_knob_pos = _base_pos
		else:
			var clamped_vector: Vector2 = drag_vector.limit_length(max_radius)
			_knob_pos = _base_pos + clamped_vector
			output = clamped_vector / max_radius
		queue_redraw()

func _reset_joystick() -> void:
	_touch_index = -1
	_is_active = false
	output = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	if not _is_active:
		return
	draw_circle(_base_pos, max_radius, Color(0.8, 0.85, 0.95, 0.22))
	draw_arc(_base_pos, max_radius, 0, TAU, 36, Color(0.2, 0.6, 1.0, 0.65), 3.0)
	draw_circle(_knob_pos, 30.0, Color(0.15, 0.55, 1.0, 0.85))
