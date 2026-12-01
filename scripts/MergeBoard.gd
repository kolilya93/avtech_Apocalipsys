class_name MergeBoard
extends PanelContainer

signal close_requested

@onready var grid_container: GridContainer = $Margin/VBox/GridContainer
@onready var status_label: Label = $Margin/VBox/StatusLabel
@onready var quest_bar_label: Label = $Margin/VBox/QuestPanel/HBox/QuestLabel
@onready var complete_level_btn: Button = $Margin/VBox/QuestPanel/HBox/CompleteLevelBtn
@onready var merge_all_btn: Button = $Margin/VBox/Header/MergeAllBtn
@onready var close_btn: Button = $Margin/VBox/Header/CloseBtn

var _selected_idx: int = -1
var _slot_buttons: Array[Button] = []

func _ready() -> void:
	close_btn.pressed.connect(func(): close_requested.emit())
	merge_all_btn.pressed.connect(_on_merge_all_pressed)
	complete_level_btn.pressed.connect(_on_complete_level_pressed)
	GameData.warehouse_updated.connect(refresh_board)
	GameData.quest_updated.connect(_on_quest_updated)
	_build_slots()
	refresh_board()

func _build_slots() -> void:
	for child in grid_container.get_children():
		child.queue_free()
	_slot_buttons.clear()
	
	for i in range(GameData.GRID_SIZE):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(118, 102)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.expand_icon = true
		btn.clip_text = true
		btn.add_theme_font_size_override("font_size", 13)
		var idx := i
		btn.pressed.connect(func(): _on_slot_pressed(idx))
		grid_container.add_child(btn)
		_slot_buttons.append(btn)

func refresh_board() -> void:
	for i in range(GameData.GRID_SIZE):
		var btn := _slot_buttons[i]
		var cell = GameData.grid_cells[i]
		if cell == null:
			btn.icon = null
			btn.text = ""
			btn.modulate = Color(0.85, 0.9, 1.0, 0.45)
		else:
			var info := GameData.get_item_info(cell["branch"], cell["level"])
			btn.icon = GameData.get_item_texture(cell["branch"], cell["level"])
			btn.text = "Ур.%d • %s" % [cell["level"], info.get("short", "")]
			btn.modulate = Color.WHITE
		
		if i == _selected_idx:
			btn.modulate = Color(1.25, 1.25, 0.85, 1.0)
			btn.text = "► " + btn.text
	
	_update_quest_ui()

func _update_quest_ui() -> void:
	quest_bar_label.text = GameData.get_quest_status_text()
	var done := GameData.is_current_quest_completed()
	complete_level_btn.disabled = not done
	if done:
		complete_level_btn.text = "ЗАВЕРШИТЬ УРОВЕНЬ!"
		complete_level_btn.modulate = Color(0.4, 1.0, 0.5, 1.0)
	else:
		complete_level_btn.text = "В ПРОЦЕССЕ"
		complete_level_btn.modulate = Color(0.7, 0.7, 0.7, 0.8)

func _on_quest_updated(_lvl: int, _title: String, _done: bool) -> void:
	_update_quest_ui()

func _on_complete_level_pressed() -> void:
	if GameData.complete_current_level_and_advance():
		visible = false

func _on_merge_all_pressed() -> void:
	_selected_idx = -1
	var count := GameData.auto_merge_all()
	if count > 0:
		status_label.text = "Выполнено авто-слияний: %d! Все бонусы обновлены." % count
	else:
		status_label.text = "Нет одинаковых пар для объединения — собери ещё лут!"
	refresh_board()

func _on_slot_pressed(idx: int) -> void:
	if _selected_idx == -1:
		if GameData.grid_cells[idx] != null:
			_selected_idx = idx
			var cell = GameData.grid_cells[idx]
			var info := GameData.get_item_info(cell["branch"], cell["level"])
			status_label.text = "Выбрано: %s (Ур.%d) — нажми на такой же для слияния" % [info.get("name", ""), cell["level"]]
			refresh_board()
	else:
		if _selected_idx == idx:
			_selected_idx = -1
			status_label.text = "Нажми на модуль или жми «ОБЪЕДИНИТЬ ВСЁ»"
			refresh_board()
		else:
			var merged := GameData.try_move_or_merge(_selected_idx, idx)
			_selected_idx = -1
			if merged:
				status_label.text = "Отлично! Характеристики инженера обновлены."
			refresh_board()
