extends Node

signal backpack_updated(current_count: int, max_capacity: int)
signal backpack_full
signal warehouse_updated
signal stats_updated
signal item_unlocked(branch: String, level: int, item_name: String)
signal quest_updated(level_num: int, title: String, is_completed: bool)
signal sector_completed_slides(slides: Array, completed_quest: Dictionary, new_level: int)

const Z_OFFSET: int = 2000
const MAX_LEVELS: int = 50

const ITEM_DATABASE: Dictionary = {
	"ups": {
		1: {"name": "Батарея AVT 9Ah", "short": "AVT 9Ah", "color": Color("#4da6ff"), "bonus_type": "max_energy", "bonus_val": 10.0},
		2: {"name": "ИБП AVT Line-Interactive", "short": "AVT LI", "color": Color("#2b8cff"), "bonus_type": "max_energy", "bonus_val": 25.0},
		3: {"name": "ИБП AVT с LCD-дисплеем", "short": "AVT LCD", "color": Color("#0066ff"), "bonus_type": "max_energy", "bonus_val": 50.0},
		4: {"name": "ИБП AVT Чистая Синусоида", "short": "AVT Sine", "color": Color("#0044cc"), "bonus_type": "shield", "bonus_val": 1.0},
		5: {"name": "Онлайн-ИБП AVT Double-Conv", "short": "AVT Online", "color": Color("#8c1aff"), "bonus_type": "shield", "bonus_val": 2.0},
		6: {"name": "Промышленный ИБП AVT Rack", "short": "AVT Rack", "color": Color("#ff9900"), "bonus_type": "shield", "bonus_val": 3.0}
	},
	"aio": {
		1: {"name": "Плата управления AVTECH", "short": "Плата AVT", "color": Color("#66cc99"), "bonus_type": "backpack_cap", "bonus_val": 2},
		2: {"name": "Офисный монитор AVTECH", "short": "Монитор", "color": Color("#33bb77"), "bonus_type": "backpack_cap", "bonus_val": 4},
		3: {"name": "Базовый моноблок AVTECH", "short": "Моноблок", "color": Color("#009955"), "bonus_type": "backpack_cap", "bonus_val": 6},
		4: {"name": "Моноблок AVTECH Pro", "short": "AIO Pro", "color": Color("#007744"), "bonus_type": "contract_mult", "bonus_val": 1.25},
		5: {"name": "Инженерная станция AVTECH", "short": "Станция", "color": Color("#8c1aff"), "bonus_type": "contract_mult", "bonus_val": 1.5},
		6: {"name": "Диспетчерский центр AVTECH", "short": "Центр AVT", "color": Color("#ff9900"), "bonus_type": "contract_mult", "bonus_val": 2.0}
	},
	"periphery": {
		1: {"name": "Комплект AVT KBM300", "short": "KBM300", "color": Color("#ff8080"), "bonus_type": "work_speed", "bonus_val": 1.15},
		2: {"name": "Беспроводной AVT CW602", "short": "CW602", "color": Color("#ff4d4d"), "bonus_type": "work_speed", "bonus_val": 1.30},
		3: {"name": "Комплект AVTECH PRO C305", "short": "PRO C305", "color": Color("#e60000"), "bonus_type": "move_speed", "bonus_val": 380.0},
		4: {"name": "Беспроводной AVTECH PRO CW604", "short": "PRO CW604", "color": Color("#b30000"), "bonus_type": "move_speed", "bonus_val": 420.0},
		5: {"name": "Клавиатура AVT GAMING KGW02", "short": "KGW02", "color": Color("#8c1aff"), "bonus_type": "work_speed", "bonus_val": 1.60},
		6: {"name": "Кибер-сет AVT GAMING PRO", "short": "GAMING PRO", "color": Color("#ff9900"), "bonus_type": "work_speed", "bonus_val": 2.0}
	}
}

const TASHKENT_ZONES: Array[Dictionary] = [
	{"street": "пр. Амира Темура", "district": "Юнусабад", "theme": "avenue", "road_h": "Ул. Абдуллы Кадыри", "road_n": "Ул. Шахрисабз"},
	{"street": "ул. Шота Руставели", "district": "Яккасарай", "theme": "residential", "road_h": "Ул. Бабура", "road_n": "Ул. Нукусская"},
	{"street": "ул. Алишера Навои", "district": "Шайхантахур", "theme": "avenue", "road_h": "Ул. Самарканд Дарвоза", "road_n": "пр. Шарафа Рашидова"},
	{"street": "массив Чиланзар", "district": "Чиланзар", "theme": "residential", "road_h": "ул. Бунёдкор", "road_n": "ул. Мукими"},
	{"street": "ул. Бабура", "district": "Южный узел", "theme": "industrial", "road_h": "ул. Шота Руставели", "road_n": "ул. Нукусская"},
	{"street": "Tashkent City", "district": "Деловой центр", "theme": "business", "road_h": "пр. Алишера Навои", "road_n": "ул. Фурката"},
	{"street": "ул. Мирзо Улугбека", "district": "Мирзо-Улугбек", "theme": "residential", "road_h": "ул. Паркентская", "road_n": "ул. Буюк Ипак Йули"},
	{"street": "ул. Фурката", "district": "Центр", "theme": "business", "road_h": "ул. Навои", "road_n": "ул. Бешагач"},
	{"street": "ул. Бунёдкор", "district": "Западная магистраль", "theme": "industrial", "road_h": "ул. Чиланзарская", "road_n": "ул. Катартал"},
	{"street": "Технопарк AVTECH", "district": "Главный хаб", "theme": "business", "road_h": "Главный проспект", "road_n": "Энерго-магистраль"}
]

const GRID_COLS: int = 5
const GRID_ROWS: int = 7
const GRID_SIZE: int = 35

var current_level: int = 1
var backpack_capacity: int = 12
var work_speed_multiplier: float = 1.0
var player_move_speed: float = 340.0
var energy_bonus: float = 0.0

var backpack: Array[Dictionary] = []
var grid_cells: Array = []
var unlocked_items: Dictionary = {}
var sync_queue: Array[Dictionary] = []
var _icon_cache: Dictionary = {}

const SAVE_PATH := "user://avtech_save.json"

func _ready() -> void:
	_init_empty_grid()
	load_game()
	recalculate_bonuses()

func _init_empty_grid() -> void:
	grid_cells.clear()
	for i in range(GRID_SIZE):
		grid_cells.append(null)

func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func reset_progress_new_game() -> void:
	current_level = 1
	backpack.clear()
	unlocked_items.clear()
	sync_queue.clear()
	_init_empty_grid()
	recalculate_bonuses()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	save_game()

func get_zone_for_level(lvl: int) -> Dictionary:
	var idx := (maxi(1, lvl) - 1) % TASHKENT_ZONES.size()
	return TASHKENT_ZONES[idx]

func get_chapter_for_level(lvl: int) -> int:
	return clampi((maxi(1, lvl) - 1) / 10 + 1, 1, 5)

func get_current_quest() -> Dictionary:
	var lvl := clampi(current_level, 1, MAX_LEVELS)
	var zone := get_zone_for_level(lvl)
	var chapter := get_chapter_for_level(lvl)
	var branches := ["ups", "aio", "periphery"]
	var br: String = branches[(lvl - 1) % branches.size()]
	
	var req_lvl: int = 2
	if lvl > 40:
		req_lvl = 5
	elif lvl > 25:
		req_lvl = 4
	elif lvl > 10:
		req_lvl = 3
	else:
		req_lvl = 2 if (lvl % 2 == 1) else 3
	
	var req_cnt: int = 1
	var empty_cnt: int = clampi(2 + chapter + (lvl % 3), 2, 8)
	var pit_cnt: int = clampi(2 + chapter, 2, 6)
	var zombie_cnt: int = clampi(3 + chapter + (lvl % 3), 3, 9)
	
	var reward_branch: String = branches[lvl % branches.size()]
	var reward_level: int = clampi(req_lvl - 1, 1, 4)
	
	return {
		"level": lvl,
		"chapter": chapter,
		"title": "Ур.%d • %s" % [lvl, zone["street"]],
		"street": zone["street"],
		"district": zone["district"],
		"theme": zone["theme"],
		"road_h": zone["road_h"],
		"road_n": zone["road_n"],
		"req_branch": br,
		"req_level": req_lvl,
		"req_count": req_cnt,
		"empty_debris_count": empty_cnt,
		"pit_count": pit_cnt,
		"zombie_count": zombie_cnt,
		"reward_branch": reward_branch,
		"reward_level": reward_level,
		"reward_count": 1
	}

func calculate_exact_lvl1_needed_for_quest() -> int:
	var q := get_current_quest()
	var br: String = q["req_branch"]
	var req_lvl: int = int(q["req_level"])
	var req_cnt: int = int(q["req_count"])
	
	var total_needed_eq: int = req_cnt * int(pow(2, req_lvl - 1))
	
	var already_have_eq: int = 0
	for cell in grid_cells:
		if cell != null and cell["branch"] == br:
			var c_lvl := int(cell["level"])
			already_have_eq += int(pow(2, c_lvl - 1))
	for item in backpack:
		if item["branch"] == br:
			var i_lvl := int(item["level"])
			already_have_eq += int(pow(2, i_lvl - 1))
	
	var missing: int = maxi(0, total_needed_eq - already_have_eq)
	if missing == 0 and not is_current_quest_completed():
		missing = 2
	return missing

func count_matching_on_board(branch: String, min_level: int) -> int:
	var total := 0
	for cell in grid_cells:
		if cell != null and cell["branch"] == branch and int(cell["level"]) >= min_level:
			total += 1
	return total

func is_current_quest_completed() -> bool:
	var q := get_current_quest()
	var have := count_matching_on_board(q["req_branch"], int(q["req_level"]))
	return have >= int(q["req_count"])

func get_quest_status_text() -> String:
	var q := get_current_quest()
	var info := get_item_info(q["req_branch"], int(q["req_level"]))
	var have := count_matching_on_board(q["req_branch"], int(q["req_level"]))
	var need := int(q["req_count"])
	return "%s | Цель: %s (Ур.%d) [%d/%d]" % [q["title"], info.get("short", ""), q["req_level"], mini(have, need), need]

func build_transition_slides(completed_q: Dictionary, next_q: Dictionary) -> Array:
	var rew_info := get_item_info(completed_q["reward_branch"], int(completed_q["reward_level"]))
	var next_info := get_item_info(next_q["req_branch"], int(next_q["req_level"]))
	var c_lvl := int(completed_q["level"])
	
	var art_main := "res://assets/sprites/cutscene_power.svg"
	if completed_q["req_branch"] == "aio":
		art_main = "res://assets/sprites/cutscene_office.svg"
	elif c_lvl % 10 == 0 or c_lvl >= 40:
		art_main = "res://assets/sprites/cutscene_hub.svg"
	
	var slides: Array = [
		{
			"badge": "УРОВЕНЬ %d ЗАВЕРШЁН • %s" % [c_lvl, completed_q["street"].to_upper()],
			"art": art_main,
			"caption": "Оборудование AVT / AVTECH подключено к узлу на %s. Наградой на склад отправлен: %s (Ур.%d)." % [
				completed_q["street"],
				rew_info.get("short", "Модуль"),
				int(completed_q["reward_level"])
			],
			"pan_dir": Vector2(-18, -10),
			"zoom_to": 1.07
		},
		{
			"badge": "ЭКСПЕДИЦИЯ DAMAS AVTECH • ГЛАВА %d" % int(next_q["chapter"]),
			"art": "res://assets/sprites/cutscene_hub.svg",
			"caption": "Сквозь заражённые улицы и ходячих мертвецов Damas AVTECH мчит в квартал — %s (%s). Цель: собрать %s (Ур.%d)." % [
				next_q["street"],
				next_q["district"],
				next_info.get("short", "Технику"),
				int(next_q["req_level"])
			],
			"pan_dir": Vector2(18, -12),
			"zoom_to": 1.08
		}
	]
	return slides

func complete_current_level_and_advance() -> bool:
	if not is_current_quest_completed():
		return false
	var completed_q := get_current_quest()
	for i in range(int(completed_q["reward_count"])):
		var empty := find_first_empty_cell()
		if empty != -1:
			grid_cells[empty] = {"branch": completed_q["reward_branch"], "level": int(completed_q["reward_level"])}
			_register_unlock(completed_q["reward_branch"], int(completed_q["reward_level"]))
	
	if current_level < MAX_LEVELS:
		current_level += 1
	else:
		current_level = 1
	
	var next_q := get_current_quest()
	var slides := build_transition_slides(completed_q, next_q)
	
	recalculate_bonuses()
	warehouse_updated.emit()
	save_game()
	_emit_quest_state()
	sector_completed_slides.emit(slides, completed_q, current_level)
	return true

func _emit_quest_state() -> void:
	quest_updated.emit(current_level, get_quest_status_text(), is_current_quest_completed())

func get_item_info(branch: String, level: int) -> Dictionary:
	if ITEM_DATABASE.has(branch) and ITEM_DATABASE[branch].has(level):
		return ITEM_DATABASE[branch][level]
	return {"name": "Неизвестный модуль", "short": "???", "color": Color.WHITE}

func get_item_texture(branch: String, level: int) -> Texture2D:
	var key := "%s_%d" % [branch, clampi(level, 1, 6)]
	if _icon_cache.has(key):
		return _icon_cache[key]
	var path := "res://assets/items/%s.svg" % key
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		_icon_cache[key] = tex
		return tex
	return null

func add_to_backpack(branch: String, level: int = 1) -> bool:
	if backpack.size() >= backpack_capacity:
		backpack_full.emit()
		return false
	backpack.append({"branch": branch, "level": level})
	backpack_updated.emit(backpack.size(), backpack_capacity)
	return true

func unload_backpack_to_grid() -> Dictionary:
	var moved := 0
	var leftover: Array[Dictionary] = []
	for item in backpack:
		var empty_idx := find_first_empty_cell()
		if empty_idx != -1:
			grid_cells[empty_idx] = item
			_register_unlock(item["branch"], item["level"])
			moved += 1
		else:
			leftover.append(item)
	backpack = leftover
	backpack_updated.emit(backpack.size(), backpack_capacity)
	recalculate_bonuses()
	warehouse_updated.emit()
	_emit_quest_state()
	save_game()
	return {"moved": moved, "left": backpack.size()}

func find_first_empty_cell() -> int:
	for i in range(GRID_SIZE):
		if grid_cells[i] == null:
			return i
	return -1

func try_move_or_merge(from_idx: int, to_idx: int) -> bool:
	if from_idx == to_idx or from_idx < 0 or to_idx < 0 or from_idx >= GRID_SIZE or to_idx >= GRID_SIZE:
		return false
	var src = grid_cells[from_idx]
	if src == null:
		return false
	var dst = grid_cells[to_idx]
	if dst == null:
		grid_cells[to_idx] = src
		grid_cells[from_idx] = null
		warehouse_updated.emit()
		save_game()
		return true
	if dst["branch"] == src["branch"] and dst["level"] == src["level"] and src["level"] < 6:
		var new_level: int = src["level"] + 1
		grid_cells[to_idx] = {"branch": src["branch"], "level": new_level}
		grid_cells[from_idx] = null
		_register_unlock(src["branch"], new_level)
		recalculate_bonuses()
		warehouse_updated.emit()
		_emit_quest_state()
		save_game()
		return true
	grid_cells[to_idx] = src
	grid_cells[from_idx] = dst
	warehouse_updated.emit()
	save_game()
	return true

func auto_merge_all() -> int:
	var merges_count: int = 0
	var keep_merging: bool = true
	
	while keep_merging:
		keep_merging = false
		var seen: Dictionary = {}
		for i in range(GRID_SIZE):
			var cell = grid_cells[i]
			if cell == null:
				continue
			var lvl: int = int(cell["level"])
			if lvl >= 6:
				continue
			var key := "%s_%d" % [cell["branch"], lvl]
			if seen.has(key):
				var first_idx: int = seen[key]
				var new_level: int = lvl + 1
				grid_cells[first_idx] = {"branch": cell["branch"], "level": new_level}
				grid_cells[i] = null
				_register_unlock(cell["branch"], new_level)
				merges_count += 1
				keep_merging = true
				break
			else:
				seen[key] = i
	
	if merges_count > 0:
		recalculate_bonuses()
		warehouse_updated.emit()
		_emit_quest_state()
		save_game()
	
	return merges_count

func _register_unlock(branch: String, level: int) -> void:
	var key := "%s_%d" % [branch, level]
	if not unlocked_items.has(key):
		unlocked_items[key] = true
		var info := get_item_info(branch, level)
		item_unlocked.emit(branch, level, info.get("name", ""))

func recalculate_bonuses() -> void:
	var cap := 12
	var work_spd := 1.0
	var move_spd := 340.0
	var e_bonus := 0.0

	for cell in grid_cells:
		if cell == null:
			continue
		var info := get_item_info(cell["branch"], cell["level"])
		var b_type: String = info.get("bonus_type", "")
		var b_val: float = float(info.get("bonus_val", 0.0))
		match b_type:
			"backpack_cap":
				cap += int(b_val)
			"work_speed":
				work_spd = maxf(work_spd, b_val)
			"move_speed":
				move_spd = maxf(move_spd, b_val)
			"max_energy":
				e_bonus += b_val

	backpack_capacity = cap
	work_speed_multiplier = work_spd
	player_move_speed = move_spd
	energy_bonus = e_bonus
	stats_updated.emit()
	backpack_updated.emit(backpack.size(), backpack_capacity)

func save_game() -> void:
	var data := {
		"current_level": current_level,
		"grid_cells": grid_cells,
		"unlocked_items": unlocked_items,
		"sync_queue": sync_queue
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			current_level = clampi(int(parsed.get("current_level", 1)), 1, MAX_LEVELS)
			unlocked_items = parsed.get("unlocked_items", {})
			sync_queue.assign(parsed.get("sync_queue", []))
			var loaded_cells = parsed.get("grid_cells", [])
			if loaded_cells is Array and loaded_cells.size() == GRID_SIZE:
				grid_cells = loaded_cells
