class_name ZombieWalker
extends CharacterBody2D

signal hit_player

@export var patrol_speed: float = 65.0
@export var chase_speed: float = 135.0
@export var aggro_radius: float = 340.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hit_area: Area2D = $HitArea

var _home_pos: Vector2 = Vector2.ZERO
var _wander_target: Vector2 = Vector2.ZERO
var _wander_timer: float = 0.0
var _walk_anim: float = 0.0
var _attack_cooldown: float = 0.0
var _player: Node2D = null

func _ready() -> void:
	_home_pos = global_position
	_pick_new_wander_target()
	_player = get_tree().get_first_node_in_group("player") as Node2D
	if hit_area:
		hit_area.body_entered.connect(_on_hit_area_body_entered)

func _pick_new_wander_target() -> void:
	var ang := randf_range(0.0, TAU)
	var dist := randf_range(60.0, 190.0)
	_wander_target = _home_pos + Vector2(cos(ang), sin(ang)) * dist
	_wander_target.x = clampf(_wander_target.x, -540.0, 1260.0)
	_wander_target.y = clampf(_wander_target.y, -380.0, 1280.0)
	_wander_timer = randf_range(1.6, 3.4)

func _physics_process(delta: float) -> void:
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D

	var move_dir := Vector2.ZERO
	var spd := patrol_speed

	if is_instance_valid(_player):
		var to_player := _player.global_position - global_position
		var dist := to_player.length()
		if dist <= aggro_radius and _player.global_position.y < 1360.0 and global_position.y < 1350.0:
			move_dir = to_player.normalized()
			spd = chase_speed
		else:
			_wander_timer -= delta
			if _wander_timer <= 0.0 or global_position.distance_to(_wander_target) < 16.0:
				_pick_new_wander_target()
			var to_wand := _wander_target - global_position
			if to_wand.length() > 8.0:
				move_dir = to_wand.normalized()

	velocity = move_dir * spd
	move_and_slide()
	z_index = GameData.Z_OFFSET + int(global_position.y)

	if move_dir.x != 0 and sprite:
		sprite.scale.x = -0.68 if move_dir.x < 0 else 0.68

	if move_dir.length() > 0.05 and sprite:
		_walk_anim += delta * 10.0
		sprite.position.y = -24.0 + abs(sin(_walk_anim)) * -4.0
		sprite.rotation = sin(_walk_anim) * 0.12

	if _attack_cooldown <= 0.0 and is_instance_valid(_player):
		if global_position.distance_to(_player.global_position) < 42.0:
			_trigger_attack(_player)

func _on_hit_area_body_entered(body: Node2D) -> void:
	if _attack_cooldown <= 0.0 and body.is_in_group("player"):
		_trigger_attack(body)

func _trigger_attack(target_body: Node2D) -> void:
	_attack_cooldown = 1.4
	var push_dir := (target_body.global_position - global_position).normalized()
	if push_dir == Vector2.ZERO:
		push_dir = Vector2(0, 1)
	if target_body.has_method("apply_zombie_hit"):
		target_body.apply_zombie_hit(push_dir)
	hit_player.emit()
