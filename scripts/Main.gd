extends Node2D

@onready var floor_node: Node2D = $CityMapFloor
@onready var player: PlayerEngineer = $Player
@onready var scrap_container: Node2D = $ScrapContainer
@onready var props_container: Node2D = $PropsContainer
@onready var evac_zone: EvacZone = $EvacZone
@onready var backpack_label: Label = $UI/HUD/TopBar/VBox/TopRow/BackpackLabel
@onready var stats_label: Label = $UI/HUD/TopBar/VBox/TopRow/StatsLabel
@onready var quest_hud_label: Label = $UI/HUD/TopBar/VBox/QuestHudLabel
@onready var toast_label: Label = $UI/HUD/ToastLabel
@onready var base_btn: Button = $UI/HUD/TopBar/VBox/TopRow/BaseBtn
@onready var menu_btn: Button = $UI/HUD/MenuBtn
@onready var respawn_btn: Button = $UI/HUD/RespawnBtn
@onready var merge_board: MergeBoard = $UI/MergeBoard
@onready var slideshow_overlay: SlideShowOverlay = $UI/SlideShowOverlay

var scrap_scene: PackedScene = preload("res://scenes/ScrapNode.tscn")
var zombie_scene: PackedScene = preload("res://scenes/ZombieWalker.tscn")
var pitfall_script: Script = preload("res://scripts/RoadPitfall.gd")
var bld_office_tex: Texture2D = preload("res://assets/sprites/building_office.svg")
var bld_res_tex: Texture2D = preload("res://assets/sprites/building_residential.svg")
var bld_hq_tex: Texture2D = preload("res://assets/sprites/building_avtech_hq.svg")
var lamp_tex: Texture2D = preload("res://assets/sprites/street_lamp.svg")

var _toast_tween: Tween
var _remaining_useful_nodes: int = 0

func _ready() -> void:
	GameData.backpack_updated.connect(_on_backpack_updated)
	GameData.backpack_full.connect(_on_backpack_full)
	GameData.stats_updated.connect(_update_stats_text)
	GameData.item_unlocked.connect(_on_item_unlocked)
	GameData.quest_updated.connect(_on_quest_updated)
	GameData.sector_completed_slides.connect(_on_sector_completed_slides)
	evac_zone.unloaded_to_base.connect(_on_unloaded_to_base)
	player.fell_in_pit.connect(_on_player_fell_in_pit)
	player.bitten_by_zombie.connect(_on_player_bitten)
	
	base_btn.pressed.connect(_open_base)
	merge_board.close_requested.connect(_close_base)
	respawn_btn.pressed.connect(_build_sector_level)
	menu_btn.pressed.connect(_return_to_main_menu)
	slideshow_overlay.finished.connect(_on_slideshow_finished)
	
	_build_city_environment()
	_build_sector_level()
	_on_backpack_updated(GameData.backpack.size(), GameData.backpack_capacity)
	_update_stats_text()
	_update_quest_hud()

func _process(_delta: float) -> void:
	_update_player_radar()

func _update_player_radar() -> void:
	if not is_instance_valid(player):
		return
	if GameData.backpack.size() >= GameData.backpack_capacity or (_remaining_useful_nodes == 0 and GameData.backpack.size() > 0):
		player.set_radar_target(evac_zone.global_position, true, true)
		return
	
	var nearest_pos := Vector2.ZERO
	var min_d := INF
	var found := false
	for child in scrap_container.get_children():
		if child is ScrapNode and not child.is_empty_debris:
			var d := player.global_position.distance_to(child.global_position)
			if d < min_d:
				min_d = d
				nearest_pos = child.global_position
				found = true
	
	if found:
		player.set_radar_target(nearest_pos, false, true)
	elif GameData.backpack.size() > 0:
		player.set_radar_target(evac_zone.global_position, true, true)
	else:
		player.set_radar_target(Vector2.ZERO, false, false)

func _return_to_main_menu() -> void:
	GameData.save_game()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _build_city_environment() -> void:
	for child in props_container.get_children():
		child.queue_free()
	
	var q := GameData.get_current_quest()
	if floor_node.has_method("set_theme"):
		floor_node.set_theme(q.get("theme", "avenue"))
	
	var buildings := [
		{"pos": Vector2(-420, 1120), "tex": bld_res_tex,    "name": "Жилой дом №14"},
		{"pos": Vector2(-80,  1120), "tex": bld_office_tex, "name": "Офис-центр 1"},
		{"pos": Vector2(820,  1120), "tex": bld_res_tex,    "name": "Жилой дом №18"},
		{"pos": Vector2(1140, 1120), "tex": bld_office_tex, "name": "Офис-центр 2"},
		
		{"pos": Vector2(-420, 360),  "tex": bld_office_tex, "name": "Узел связи"},
		{"pos": Vector2(-80,  360),  "tex": bld_res_tex,    "name": "Жилой дом №22"},
		{"pos": Vector2(820,  360),  "tex": bld_office_tex, "name": "Сервис-центр"},
		{"pos": Vector2(1140, 360),  "tex": bld_res_tex,    "name": "Жилой дом №26"},
		
		{"pos": Vector2(-380, -260), "tex": bld_office_tex, "name": "Подстанция"},
		{"pos": Vector2(360,  -300), "tex": bld_hq_tex,     "name": "ХАБ AVTECH"},
		{"pos": Vector2(1060, -260), "tex": bld_res_tex,    "name": "Жилой корпус"}
	]
	for b in buildings:
		var pos: Vector2 = b["pos"]
		var body := StaticBody2D.new()
		body.position = pos
		var col := CollisionShape2D.new()
		var rect_shape := RectangleShape2D.new()
		rect_shape.size = Vector2(210, 95)
		col.shape = rect_shape
		body.add_child(col)
		props_container.add_child(body)
		
		var sp := Sprite2D.new()
		sp.texture = b["tex"]
		sp.position = pos + Vector2(0, -90)
		sp.z_index = GameData.Z_OFFSET + int(pos.y)
		props_container.add_child(sp)
		
		var lbl := Label.new()
		lbl.text = b["name"]
		lbl.position = pos + Vector2(-95, 14)
		lbl.custom_minimum_size = Vector2(190, 24)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
		lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.z_index = GameData.Z_OFFSET + int(pos.y) + 2
		props_container.add_child(lbl)
	
	var lamp_ys := [1420, 1020, 440, 220, -160]
	for ly in lamp_ys:
		for lx in [195, 525]:
			var lamp := Sprite2D.new()
			lamp.texture = lamp_tex
			lamp.position = Vector2(lx, ly - 64)
			lamp.z_index = GameData.Z_OFFSET + ly
			props_container.add_child(lamp)
	
	var street_signs := [
		{"pos": Vector2(360, 1460), "text": "▲ %s ▲" % q["street"].to_upper()},
		{"pos": Vector2(360, 860),  "text": q["street"].to_upper()},
		{"pos": Vector2(-240, 650), "text": "◄ %s" % q["road_h"].to_upper()},
		{"pos": Vector2(920, 650),  "text": "%s ►" % q["road_h"].to_upper()},
		{"pos": Vector2(-240, 20),  "text": "◄ %s" % q["road_n"].to_upper()},
		{"pos": Vector2(920, 20),   "text": "%s ►" % q["road_n"].to_upper()}
	]
	for sign_data in street_signs:
		var panel := PanelContainer.new()
		panel.position = sign_data["pos"] - Vector2(140, 18)
		panel.custom_minimum_size = Vector2(280, 36)
		panel.z_index = 5
		var slbl := Label.new()
		slbl.text = sign_data["text"]
		slbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slbl.add_theme_font_size_override("font_size", 13)
		slbl.add_theme_color_override("font_color", Color("#38bdf8"))
		panel.add_child(slbl)
		props_container.add_child(panel)

func _build_sector_level() -> void:
	for child in scrap_container.get_children():
		child.queue_free()
	
	var q := GameData.get_current_quest()
	var req_branch: String = q["req_branch"]
	var total_lvl1_needed: int = GameData.calculate_exact_lvl1_needed_for_quest()
	var empty_count: int = int(q.get("empty_debris_count", 4))
	var pit_count: int = int(q.get("pit_count", 3))
	var zombie_count: int = int(q.get("zombie_count", 4))
	
	var candidate_spots: Array[Vector2] = [
		Vector2(300, 1180), Vector2(420, 960),  Vector2(-240, 620), Vector2(-460, 680),
		Vector2(80, 640),   Vector2(360, 650),  Vector2(680, 620),  Vector2(1060, 680),
		Vector2(310, 420),  Vector2(410, 260),  Vector2(-440, 30),  Vector2(-160, 50),
		Vector2(100, 10),   Vector2(360, 20),   Vector2(660, 40),   Vector2(1040, 10),
		Vector2(290, -140), Vector2(430, -150), Vector2(40, 920),   Vector2(680, 920)
	]
	candidate_spots.shuffle()
	
	_remaining_useful_nodes = total_lvl1_needed
	var spot_idx := 0
	
	for i in range(total_lvl1_needed):
		if spot_idx >= candidate_spots.size():
			break
		var node := scrap_scene.instantiate() as ScrapNode
		node.is_empty_debris = false
		node.drop_branch = req_branch
		node.drop_level = 1
		node.position = candidate_spots[spot_idx]
		node.cleared.connect(_on_scrap_cleared)
		scrap_container.add_child(node)
		spot_idx += 1
	
	var spawned_empty := 0
	while spawned_empty < empty_count and spot_idx < candidate_spots.size():
		var empty_node := scrap_scene.instantiate() as ScrapNode
		empty_node.is_empty_debris = true
		empty_node.position = candidate_spots[spot_idx]
		empty_node.cleared.connect(_on_scrap_cleared)
		scrap_container.add_child(empty_node)
		spot_idx += 1
		spawned_empty += 1
	
	var pit_spots: Array[Vector2] = [
		Vector2(360, 1060), Vector2(270, 650), Vector2(450, 650),
		Vector2(360, 340),  Vector2(310, 20),  Vector2(420, 20)
	]
	pit_spots.shuffle()
	for p_i in range(mini(pit_count, pit_spots.size())):
		var pit := Area2D.new()
		pit.set_script(pitfall_script)
		pit.position = pit_spots[p_i]
		var shape_node := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 28.0
		shape_node.shape = circ
		pit.add_child(shape_node)
		scrap_container.add_child(pit)
	
	var zombie_spots: Array[Vector2] = [
		Vector2(340, 1120), Vector2(-180, 650), Vector2(620, 650),
		Vector2(380, 440),  Vector2(-260, 20),  Vector2(740, 20),
		Vector2(350, -160), Vector2(120, 880),  Vector2(880, 880)
	]
	zombie_spots.shuffle()
	if zombie_scene:
		for z_i in range(mini(zombie_count, zombie_spots.size())):
			var z := zombie_scene.instantiate()
			z.position = zombie_spots[z_i]
			scrap_container.add_child(z)
	
	_show_toast("%s: нужно деталей — %d | Осторожно, зомби и ямы!" % [q["title"], total_lvl1_needed])

func _on_player_fell_in_pit() -> void:
	_show_toast("Упал в яму на дороге! Выбираемся 4 секунды...")

func _on_player_bitten() -> void:
	_show_toast("Зомби задел! Уходи с дороги к грузовику AVTECH!")

func _on_scrap_cleared(was_empty: bool) -> void:
	if was_empty:
		_show_toast("Обломок пуст — деталей нет.")
	else:
		_remaining_useful_nodes = maxi(0, _remaining_useful_nodes - 1)
		if _remaining_useful_nodes == 0:
			_show_toast("Все нужные итемы найдены! Неси к Damas AVTECH.")

func _on_sector_completed_slides(slides: Array, _completed_q: Dictionary, _new_level: int) -> void:
	slideshow_overlay.play_slides(slides)

func _on_slideshow_finished() -> void:
	player.global_position = Vector2(360, 1520)
	_build_city_environment()
	_build_sector_level()
	_update_quest_hud()

func _on_backpack_updated(cur: int, max_cap: int) -> void:
	backpack_label.text = "Рюкзак: %d / %d" % [cur, max_cap]

func _on_backpack_full() -> void:
	_show_toast("Рюкзак полон! Отнеси детали к Damas AVTECH")

func _update_stats_text() -> void:
	stats_label.text = "Инстр.: x%.2f | Скор.: %d" % [GameData.work_speed_multiplier, int(GameData.player_move_speed)]

func _update_quest_hud() -> void:
	var done := GameData.is_current_quest_completed()
	if done:
		quest_hud_label.text = "★ ЦЕЛЬ ВЫПОЛНЕНА! Зайди в БАЗУ и нажми «ЗАВЕРШИТЬ УРОВЕНЬ» ★"
		quest_hud_label.modulate = Color(0.4, 1.0, 0.55, 1.0)
	else:
		quest_hud_label.text = GameData.get_quest_status_text()
		quest_hud_label.modulate = Color(0.75, 0.9, 1.0, 1.0)

func _on_quest_updated(_lvl: int, _title: String, _done: bool) -> void:
	_update_quest_hud()

func _on_unloaded_to_base(moved: int, left: int) -> void:
	if left == 0:
		_show_toast("Выгружено в Damas AVTECH: %d мод. Открой БАЗУ!" % moved)
	else:
		_show_toast("Выгружено %d мод. Склад полон, осталось: %d" % [moved, left])

func _on_item_unlocked(_branch: String, level: int, item_name: String) -> void:
	_show_toast("Открыто (Ур.%d): %s!" % [level, item_name])

func _open_base() -> void:
	merge_board.visible = true
	merge_board.refresh_board()

func _close_base() -> void:
	merge_board.visible = false
	_update_quest_hud()

func _show_toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.visible = true
	toast_label.modulate.a = 1.0
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.5)
	_toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.5)
	_toast_tween.tween_callback(func(): toast_label.visible = false)
