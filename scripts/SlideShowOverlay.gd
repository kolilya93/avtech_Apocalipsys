class_name SlideShowOverlay
extends PanelContainer

signal finished

@onready var badge_label: Label = $Margin/VBox/BadgeLabel
@onready var art_rect: TextureRect = $Margin/VBox/ArtViewport/ArtRect
@onready var caption_label: Label = $Margin/VBox/CaptionLabel
@onready var slide_counter_label: Label = $Margin/VBox/BottomBar/CounterLabel
@onready var skip_btn: Button = $Margin/VBox/BottomBar/SkipBtn
@onready var next_btn: Button = $Margin/VBox/BottomBar/NextBtn

var _slides: Array = []
var _index: int = 0
var _anim_tween: Tween

func _ready() -> void:
	next_btn.pressed.connect(_on_next_pressed)
	skip_btn.pressed.connect(_on_skip_pressed)

func play_slides(slides: Array) -> void:
	_slides = slides
	_index = 0
	if _slides.is_empty():
		finished.emit()
		return
	visible = true
	_show_slide(_index)

func _show_slide(idx: int) -> void:
	if idx >= _slides.size():
		_finish()
		return
	var s: Dictionary = _slides[idx]
	badge_label.text = s.get("badge", "")
	caption_label.text = s.get("caption", "")
	slide_counter_label.text = "Кадр %d / %d" % [idx + 1, _slides.size()]
	next_btn.text = "В НОВЫЙ УРОВЕНЬ ►" if (idx == _slides.size() - 1) else "ДАЛЕЕ ►"
	
	var art_path: String = s.get("art", "res://assets/sprites/cutscene_power.svg")
	if ResourceLoader.exists(art_path):
		art_rect.texture = load(art_path) as Texture2D
	
	art_rect.scale = Vector2(1.0, 1.0)
	art_rect.pivot_offset = art_rect.size * 0.5
	art_rect.position = Vector2.ZERO
	art_rect.modulate.a = 0.0
	
	var target_zoom: float = float(s.get("zoom_to", 1.07))
	var pan: Vector2 = s.get("pan_dir", Vector2(-12, -8))
	
	if _anim_tween:
		_anim_tween.kill()
	_anim_tween = create_tween().set_parallel(true)
	_anim_tween.tween_property(art_rect, "modulate:a", 1.0, 0.3)
	_anim_tween.tween_property(art_rect, "scale", Vector2(target_zoom, target_zoom), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_anim_tween.tween_property(art_rect, "position", pan, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_next_pressed() -> void:
	_index += 1
	_show_slide(_index)

func _on_skip_pressed() -> void:
	_finish()

func _finish() -> void:
	if _anim_tween:
		_anim_tween.kill()
	visible = false
	finished.emit()
