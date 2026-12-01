extends Node2D

var map_theme: String = "avenue"

func _ready() -> void:
	z_index = 0

func set_theme(new_theme: String) -> void:
	map_theme = new_theme
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-1600, -1600, 4200, 4600), Color("#050811"))
	
	var block_color := Color("#141b29")
	var tile_a := Color("#182133")
	var road_color := Color("#0d121c")
	var stripe_color := Color("#facc15", 0.65)
	
	match map_theme:
		"residential":
			block_color = Color("#1c2421")
			tile_a = Color("#222d28")
			road_color = Color("#101518")
			stripe_color = Color("#fde047", 0.55)
		"business":
			block_color = Color("#111b2e")
			tile_a = Color("#17243d")
			road_color = Color("#090e1a")
			stripe_color = Color("#38bdf8", 0.65)
		"industrial":
			block_color = Color("#211b17")
			tile_a = Color("#29211c")
			road_color = Color("#12100e")
			stripe_color = Color("#fb923c", 0.7)
	
	var district := Rect2(-620, -460, 1960, 2380)
	draw_rect(district, block_color)
	
	var tile := 120
	for ix in range(-5, 11):
		for iy in range(-3, 16):
			var rx := ix * tile
			var ry := iy * tile
			if (ix + iy) % 2 == 0:
				draw_rect(Rect2(rx, ry, tile, tile), tile_a)
			draw_rect(Rect2(rx, ry, tile, tile), Color("#1f2b42", 0.45), false, 1.0)
	
	draw_rect(Rect2(220, -450, 280, 2360), road_color)
	draw_rect(Rect2(214, -450, 6, 2360), Color("#475569"))
	draw_rect(Rect2(500, -450, 6, 2360), Color("#475569"))
	for y in range(-420, 1860, 80):
		draw_rect(Rect2(355, y, 4, 44), stripe_color)
		draw_rect(Rect2(363, y, 4, 44), stripe_color)
	
	draw_rect(Rect2(-610, 540, 1940, 220), road_color)
	draw_rect(Rect2(-610, 534, 1940, 6), Color("#475569"))
	draw_rect(Rect2(-610, 760, 1940, 6), Color("#475569"))
	
	draw_rect(Rect2(-610, -80, 1940, 200), road_color)
	draw_rect(Rect2(-610, -86, 1940, 6), Color("#475569"))
	draw_rect(Rect2(-610, 120, 1940, 6), Color("#475569"))
	
	for zx in range(236, 488, 28):
		draw_rect(Rect2(zx, 505, 16, 28), Color("#cbd5e1", 0.45))
		draw_rect(Rect2(zx, 768, 16, 28), Color("#cbd5e1", 0.45))
	
	draw_rect(district, Color("#38bdf8", 0.45), false, 6.0)
	
	var bay := Rect2(180, 1645, 360, 180)
	draw_rect(bay, Color("#064e3b", 0.5))
	draw_rect(bay, Color("#10b981", 0.9), false, 4.0)
