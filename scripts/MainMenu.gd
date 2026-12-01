extends Control

@onready var continue_btn: Button = $CenterMargin/MainVBox/ButtonsBox/ContinueBtn
@onready var new_game_btn: Button = $CenterMargin/MainVBox/ButtonsBox/NewGameBtn
@onready var guide_btn: Button = $CenterMargin/MainVBox/ButtonsBox/GuideBtn
@onready var progress_label: Label = $CenterMargin/MainVBox/ProgressLabel
@onready var intro_modal: PanelContainer = $IntroModal
@onready var intro_start_btn: Button = $IntroModal/Margin/VBox/StartMissionBtn
@onready var guide_modal: PanelContainer = $GuideModal
@onready var guide_close_btn: Button = $GuideModal/Margin/VBox/CloseGuideBtn

func _ready() -> void:
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	guide_btn.pressed.connect(func(): guide_modal.visible = true)
	guide_close_btn.pressed.connect(func(): guide_modal.visible = false)
	intro_start_btn.pressed.connect(_go_to_game)
	_refresh_menu_state()

func _refresh_menu_state() -> void:
	var has_save := GameData.has_save_file() and (GameData.current_level > 1 or GameData.unlocked_items.size() > 0)
	continue_btn.visible = has_save
	if has_save:
		var q := GameData.get_current_quest()
		progress_label.text = "Уровень %d / %d (%s) • Модулей: %d / 18" % [
			GameData.current_level,
			GameData.MAX_LEVELS,
			q["street"],
			GameData.unlocked_items.size()
		]
	else:
		progress_label.text = "50 уровней по районам Ташкента • Готов к выезду"

func _on_continue_pressed() -> void:
	_go_to_game()

func _on_new_game_pressed() -> void:
	GameData.reset_progress_new_game()
	intro_modal.visible = true

func _go_to_game() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
