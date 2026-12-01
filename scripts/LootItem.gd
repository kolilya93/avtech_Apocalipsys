class_name LootItem
extends Node2D

var branch: String = "ups"
var level: int = 1
var _target_player: Node2D = null
var _is_magnetized: bool = false
var _magnet_speed: float = 180.0
var _pulse_time: float = 0.0

@onready var icon_sprite: Sprite2D = $IconSprite

func setup(item_branch: String, item_level: int, player: Node2D) -> void:
	branch = item_branch
	level = item_level
	_target_player = player
	z_index = GameData.Z_OFFSET + int(global_position.y) + 10
	
	var tex := GameData.get_item_texture(branch, level)
	if tex:
		icon_sprite.texture = tex
	
	var jump_peak := global_position + Vector2(0, -48)
	var land_pos := global_position + Vector2(0, 12)
	
	var tween := create_tween()
	tween.tween_property(self, "global_position", jump_peak, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", land_pos, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(0.1)
	tween.tween_callback(func(): _is_magnetized = true)

func _process(delta: float) -> void:
	z_index = GameData.Z_OFFSET + int(global_position.y) + 10
	_pulse_time += delta * 6.0
	var s := 0.46 + sin(_pulse_time) * 0.03
	icon_sprite.scale = Vector2(s, s)
	
	if not _is_magnetized or not is_instance_valid(_target_player):
		return
	
	_magnet_speed += 1100.0 * delta
	global_position = global_position.move_toward(_target_player.global_position, _magnet_speed * delta)
	
	if global_position.distance_to(_target_player.global_position) < 26.0:
		if GameData.add_to_backpack(branch, level):
			queue_free()
		else:
			_is_magnetized = false
			_magnet_speed = 180.0
