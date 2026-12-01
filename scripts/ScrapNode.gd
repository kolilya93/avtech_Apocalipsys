class_name ScrapNode
extends Area2D

signal cleared(was_empty: bool)

@export_enum("ups", "aio", "periphery") var drop_branch: String = "ups"
@export var drop_level: int = 1
@export var is_empty_debris: bool = false
@export var base_work_time: float = 1.05
@export var loot_scene: PackedScene

@onready var sprite: Sprite2D = $Sprite2D
@onready var title_label: Label = $TitleLabel
@onready var progress_bar: ProgressBar = $ProgressBar

var _current_progress: float = 0.0
var _is_completed: bool = false

const UNIFIED_TEX := preload("res://assets/sprites/scrap_unified.svg")

func _ready() -> void:
	add_to_group("interactable")
	z_index = GameData.Z_OFFSET + int(global_position.y)
	progress_bar.max_value = base_work_time
	progress_bar.value = 0.0
	progress_bar.visible = false
	
	sprite.texture = UNIFIED_TEX
	title_label.text = "Завал"

func interact(delta: float) -> void:
	if _is_completed:
		return
	
	progress_bar.visible = true
	_current_progress += delta * GameData.work_speed_multiplier
	progress_bar.value = _current_progress
	sprite.position = Vector2(0, -18) + Vector2(randf_range(-2.5, 2.5), randf_range(-2.5, 2.5))
	
	if _current_progress >= base_work_time:
		_complete_scrap()

func stop_interact() -> void:
	if not _is_completed:
		sprite.position = Vector2(0, -18)

func _complete_scrap() -> void:
	_is_completed = true
	progress_bar.visible = false
	cleared.emit(is_empty_debris)
	
	if not is_empty_debris and loot_scene:
		var player := get_tree().get_first_node_in_group("player") as Node2D
		if not player:
			player = get_parent().get_node_or_null("Player")
		var loot := loot_scene.instantiate() as LootItem
		get_parent().add_child(loot)
		loot.global_position = global_position
		loot.setup(drop_branch, drop_level, player)
	
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)
