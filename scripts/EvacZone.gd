class_name EvacZone
extends Area2D

signal unloaded_to_base(moved_count: int, left_count: int)

func _ready() -> void:
	z_index = GameData.Z_OFFSET + int(global_position.y)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and GameData.backpack.size() > 0:
		var res := GameData.unload_backpack_to_grid()
		unloaded_to_base.emit(res["moved"], res["left"])
