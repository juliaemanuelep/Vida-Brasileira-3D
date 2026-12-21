extends Control

signal vector_changed(value: Vector2)

var active_touch := -1
var mouse_active := false
var knob := Vector2.ZERO
const RADIUS := 58.0
const KNOB_RADIUS := 25.0
const DEAD_ZONE := 0.12

func _ready() -> void:
	custom_minimum_size = Vector2(150, 150)
	mouse_filter = Control.MOUSE_FILTER_STOP
	knob = size * 0.5
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		if active_touch == -1 and not mouse_active:
			knob = size * 0.5
		queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_touch == -1 and Rect2(Vector2.ZERO, size).has_point(event.position):
			active_touch = event.index
			_update_knob(event.position)
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			_reset_knob()
		accept_event()
	elif event is InputEventScreenDrag and event.index == active_touch:
		_update_knob(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and Rect2(Vector2.ZERO, size).has_point(event.position):
			mouse_active = true
			_update_knob(event.position)
		else:
			mouse_active = false
			_reset_knob()
		accept_event()
	elif event is InputEventMouseMotion and mouse_active:
		_update_knob(event.position)
		accept_event()

func _update_knob(point: Vector2) -> void:
	var center := size * 0.5
	var offset := point - center
	if offset.length() > RADIUS:
		offset = offset.normalized() * RADIUS
	knob = center + offset
	var output := Vector2(offset.x / RADIUS, -offset.y / RADIUS)
	if output.length() < DEAD_ZONE:
		output = Vector2.ZERO
	else:
		output = output.normalized() * ((output.length() - DEAD_ZONE) / (1.0 - DEAD_ZONE))
	vector_changed.emit(output)
	queue_redraw()

func _reset_knob() -> void:
	knob = size * 0.5
	vector_changed.emit(Vector2.ZERO)
	queue_redraw()

func _exit_tree() -> void:
	_reset_knob()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS + 8.0, Color(0.02, 0.04, 0.07, 0.30))
	draw_circle(center, RADIUS, Color(0.12, 0.18, 0.24, 0.72))
	draw_arc(center, RADIUS, 0.0, TAU, 48, Color(0.45, 0.62, 0.76, 0.85), 2.0, true)
	draw_circle(knob, KNOB_RADIUS, Color(0.20, 0.52, 0.78, 0.95))
	draw_arc(knob, KNOB_RADIUS, 0.0, TAU, 32, Color(0.78, 0.90, 1.0, 0.95), 2.0, true)
