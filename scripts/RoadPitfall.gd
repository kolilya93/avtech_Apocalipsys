class_name RoadPitfall
extends Area2D

var _cycle: float = 0.0
var _is_open: bool = false
var _crack_poly: PackedVector2Array

func _ready() -> void:
	z_index = GameData.Z_OFFSET + int(global_position.y) - 12
	_cycle = randf_range(0.0, 5.0)
	_crack_poly = PackedVector2Array([
		Vector2(-36, -10),
		Vector2(-18, -22),
		Vector2(14, -20),
		Vector2(38, -8),
		Vector2(34, 14),
		Vector2(8, 24),
		Vector2(-24, 20),
		Vector2(-40, 6)
	])

func _process(delta: float) -> void:
	_cycle += delta
	var phase := fmod(_cycle, 5.5)
	_is_open = (phase >= 2.2)
	queue_redraw()
	
	if _is_open:
		for body in get_overlapping_bodies():
			if body.is_in_group("player") and body.has_method("fall_into_pit"):
				body.fall_into_pit(global_position, 4.0)

func _draw() -> void:
	if _is_open:
		draw_colored_polygon(_crack_poly, Color("#04060a"))
		var inner_pit := PackedVector2Array()
		for pt in _crack_poly:
			inner_pit.append(pt * 0.72 + Vector2(0, 4))
		draw_colored_polygon(inner_pit, Color("#000000"))
		draw_polyline(_crack_poly + PackedVector2Array([_crack_poly[0]]), Color("#64748b"), 2.5)
	else:
		draw_line(Vector2(-24, -8), Vector2(18, 10), Color("#334155"), 2.0)
		draw_line(Vector2(-10, 14), Vector2(22, -12), Color("#334155"), 2.0)
		draw_line(Vector2(-28, 6), Vector2(-6, -14), Color("#1e293b"), 1.5)
