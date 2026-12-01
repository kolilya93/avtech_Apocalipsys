class_name PlayerEngineer
extends CharacterBody2D

signal fell_in_pit
signal bitten_by_zombie

@export var joystick: TouchJoystick

@onready var sprite: Sprite2D = $Sprite2D
@onready var work_radius: Area2D = $WorkRadius

var nearby_targets: Array[Node2D] = []
var active_target: Node2D = null
var _walk_time: float = 0.0
var _pit_trap_timer: float = 0.0
var _pit_immunity_timer: float = 0.0
var _hit_stun_timer: float = 0.0
var _radar_dir: Vector2 = Vector2.ZERO
var _radar_is_evac: bool = false
var _radar_visible: bool = false

func _ready() -> void:
	add_to_group("player")
	work_radius.area_entered.connect(_on_work_area_entered)
	work_radius.area_exited.connect(_on_work_area_exited)

func is_trapped_in_pit() -> bool:
	return _pit_trap_timer > 0.0

func fall_into_pit(pit_center: Vector2, duration: float = 4.0) -> void:
	if _pit_trap_timer > 0.0 or _pit_immunity_timer > 0.0:
		return
	_pit_trap_timer = duration
	global_position = pit_center
	velocity = Vector2.ZERO
	sprite.position.y = -12.0
	sprite.scale = Vector2(0.62, 0.62)
	modulate = Color(0.75, 0.8, 0.9, 1.0)
	fell_in_pit.emit()
	queue_redraw()

func apply_zombie_hit(push_dir: Vector2) -> void:
	if _pit_trap_timer > 0.0 or _hit_stun_timer > 0.0:
		return
	_hit_stun_timer = 0.65
	velocity = push_dir * 320.0
	modulate = Color("#fca5a5")
	bitten_by_zombie.emit()

func set_radar_target(target_pos: Vector2, is_evac: bool, show_radar: bool) -> void:
	_radar_visible = show_radar
	_radar_is_evac = is_evac
	if show_radar:
		var diff := target_pos - global_position
		if diff.length() > 95.0:
			_radar_dir = diff.normalized()
		else:
			_radar_visible = false
	queue_redraw()

func _draw() -> void:
	if _pit_trap_timer > 0.0:
		var ratio := clampf(_pit_trap_timer / 4.0, 0.0, 1.0)
		draw_arc(Vector2(0, -68), 18.0, -PI / 2.0, -PI / 2.0 + TAU * ratio, 24, Color("#f97316"), 4.0)
		return

	if not _radar_visible or _radar_dir == Vector2.ZERO:
		return
	var col := Color("#10b981") if _radar_is_evac else Color("#38bdf8")
	var tip := _radar_dir * 72.0
	var perp := Vector2(-_radar_dir.y, _radar_dir.x)
	var base_l := _radar_dir * 52.0 + perp * 12.0
	var base_r := _radar_dir * 52.0 - perp * 12.0
	draw_colored_polygon(PackedVector2Array([tip, base_l, base_r]), col)
	draw_arc(Vector2.ZERO, 44.0, 0, TAU, 32, Color(col.r, col.g, col.b, 0.35), 2.0)

func _physics_process(delta: float) -> void:
	if _pit_immunity_timer > 0.0:
		_pit_immunity_timer -= delta

	if _pit_trap_timer > 0.0:
		_pit_trap_timer -= delta
		velocity = Vector2.ZERO
		sprite.rotation = sin(_pit_trap_timer * 16.0) * 0.06
		queue_redraw()
		if _pit_trap_timer <= 0.0:
			_pit_trap_timer = 0.0
			_pit_immunity_timer = 2.2
			sprite.position.y = -28.0
			sprite.scale = Vector2(0.72, 0.72)
			sprite.rotation = 0.0
			modulate = Color.WHITE
			queue_redraw()
		return

	if _hit_stun_timer > 0.0:
		_hit_stun_timer -= delta
		move_and_slide()
		if _hit_stun_timer <= 0.0:
			modulate = Color.WHITE
		z_index = GameData.Z_OFFSET + int(global_position.y)
		return

	var direction: Vector2 = _get_input_direction()
	velocity = direction * GameData.player_move_speed
	move_and_slide()
	
	global_position.x = clampf(global_position.x, -580.0, 1300.0)
	global_position.y = clampf(global_position.y, -420.0, 1880.0)
	z_index = GameData.Z_OFFSET + int(global_position.y)

	if direction.x != 0:
		sprite.scale.x = -0.72 if direction.x < 0 else 0.72

	if direction.length() > 0.1:
		_walk_time += delta * 14.0
		sprite.position.y = -28.0 + abs(sin(_walk_time)) * -6.0
		sprite.rotation = sin(_walk_time) * 0.08
	else:
		_walk_time = 0.0
		sprite.position.y = lerpf(sprite.position.y, -28.0, 12.0 * delta)
		sprite.rotation = lerpf(sprite.rotation, 0.0, 12.0 * delta)

	_update_active_target()

func _get_input_direction() -> Vector2:
	if joystick and joystick.output != Vector2.ZERO:
		return joystick.output
	return Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

func _update_active_target() -> void:
	var closest: Node2D = null
	var min_dist: float = INF

	for target in nearby_targets:
		if is_instance_valid(target) and target.has_method("interact"):
			var dist := global_position.distance_to(target.global_position)
			if dist < min_dist:
				min_dist = dist
				closest = target

	if active_target != closest:
		if is_instance_valid(active_target) and active_target.has_method("stop_interact"):
			active_target.stop_interact()
		active_target = closest

	if is_instance_valid(active_target):
		active_target.interact(get_physics_process_delta_time())

func _on_work_area_entered(area: Area2D) -> void:
	if area.is_in_group("interactable"):
		nearby_targets.append(area)

func _on_work_area_exited(area: Area2D) -> void:
	if area == active_target and area.has_method("stop_interact"):
		area.stop_interact()
		active_target = null
	nearby_targets.erase(area)
