extends Node
## Paints the picture in the East House and a page of handwriting, and saves both. Run paint.tscn when either changes.
class Pic extends Control:
	var page := false
	func _draw() -> void:
		if page: _page(); return
		var ink := Color(0.33, 0.13, 0.08)
		var dark := Color(0.12, 0.1, 0.09)
		var gold := Color(0.97, 0.72, 0.25)
		draw_rect(Rect2(0, 0, 1920, 1080), Color(0.76, 0.68, 0.52))
		for k in 40: draw_rect(Rect2(0, k * 14, 1920, 15), Color(0.5, 0.6, 0.62).lerp(Color(0.8, 0.7, 0.52), k / 40.0))
		var hills := PackedVector2Array([Vector2(0, 620)])
		for k in 49: hills.append(Vector2(k * 40, 520 - 70 * absf(sin(k * 0.45)) - 45 * absf(sin(k * 1.13))))
		hills.append(Vector2(1920, 620))
		draw_colored_polygon(hills, Color(0.6, 0.57, 0.5))
		draw_rect(Rect2(0, 940, 1920, 140), Color(0.4, 0.4, 0.25))
		var step := 135.0
		var base := 860.0
		# the levels, ruled right across, so each step can be counted
		for k in 4: draw_dashed_line(Vector2(60, base - k * step), Vector2(1860, base - k * step), Color(dark, 0.45), 4, 18)
		# the tower and its lit door
		draw_colored_polygon(PackedVector2Array([Vector2(110, 1000), Vector2(125, 150), Vector2(355, 150), Vector2(370, 1000)]), dark)
		draw_rect(Rect2(95, 110, 290, 50), dark); draw_rect(Rect2(150, 70, 180, 45), dark)
		var top := base - 3 * step
		for g in 5: draw_circle(Vector2(330, top - 62), 130 - g * 22, Color(gold, 0.10))
		draw_rect(Rect2(292, top - 122, 66, 122), gold)
		draw_line(Vector2(355, top), Vector2(470, top), dark, 16)
		var last := Vector2.ZERO
		for i in 4:
			var x := 620.0 + i * 345
			var y := base - (3 - i) * step
			var p := PackedVector2Array([Vector2(x - 150, 1010)])
			for k in 21:
				var a := PI - k * PI / 20
				p.append(Vector2(x + 150 * signf(cos(a)) * pow(absf(cos(a)), 0.35), y + 60 - 60 * pow(sin(a), 0.5)))
			p.append(Vector2(x + 150, 1010))
			draw_colored_polygon(p, ink)
			draw_polyline(p.slice(1, 22), Color(0.36, 0.4, 0.2), 22)
			for k in 7: draw_line(Vector2(x - 120 + k * 40, y + 80 + 20 * (k % 3)), Vector2(x - 125 + k * 41, 960), Color(dark, 0.35), 5)
			if i > 0: draw_line(Vector2(x - 215, y - step + 6), Vector2(x - 140, y - 4), dark, 14)
			# what stands on it
			var o := Vector2(x + 62, y + 4)
			match i:
				0:
					draw_colored_polygon(PackedVector2Array([o + Vector2(-38, 0), o + Vector2(-30, -150), o + Vector2(-14, -128), o + Vector2(-4, -168), o + Vector2(12, -122), o + Vector2(28, -140), o + Vector2(38, 0)]), dark)
				1:
					for s in [-1, 1]: draw_line(o + Vector2(44 * s, 0), o + Vector2(38 * s, -130), dark, 22)
					draw_line(o + Vector2(-66, -138), o + Vector2(66, -138), dark, 24)
				2:
					draw_line(o, o + Vector2(0, -190), dark, 12)
					for k in 5: draw_colored_polygon(PackedVector2Array([o + Vector2(-62 + k * 10, -40 - k * 30), o + Vector2(0, -110 - k * 27), o + Vector2(62 - k * 10, -40 - k * 30)]), Color(0.16, 0.22, 0.12))
				3:
					draw_line(o + Vector2(-30, 0), o + Vector2(-20, -150), dark, 26); draw_line(o + Vector2(32, 0), o + Vector2(20, -172), dark, 26)
			# someone on the way up, and the way itself
			var f := Vector2(x - 62, y)
			draw_line(f, f + Vector2(0, -56), gold, 22); draw_circle(f + Vector2(0, -74), 15, gold)
			if i > 0: draw_dashed_line(f + Vector2(0, -100), last + Vector2(20, -20), gold, 7, 20)
			else:
				draw_dashed_line(f + Vector2(-20, -40), Vector2(372, top - 50), gold, 7, 20)
				draw_colored_polygon(PackedVector2Array([Vector2(366, top - 50), Vector2(402, top - 70), Vector2(402, top - 28)]), gold)
			last = f
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(60, 1055), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 80, dark); draw_string(font, Vector2(1800, 1055), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 80, dark)
		draw_rect(Rect2(16, 16, 1888, 1048), dark, false, 14)
	func _page() -> void:
		draw_rect(Rect2(0, 0, 512, 660), Color(0.79, 0.72, 0.56))
		var r := RandomNumberGenerator.new()
		r.seed = 4
		for j in 13:
			var x := 52.0
			var y := 80.0 + j * 42
			if j in [1, 6]: continue
			var end := r.randf_range(330, 460) if j in [5, 12] else r.randf_range(430, 465)
			while x < end:
				var word := r.randi_range(2, 7)
				var pts := PackedVector2Array()
				for k in word * 6:
					var tall := 1.0 + (1.3 if r.randf() < 0.1 else 0.0)
					pts.append(Vector2(x + k * 1.9 + 2.5 * sin(k * 2.1), y - 5 - 6 * sin(k * 1.25) * tall))
				draw_polyline(pts, Color(0.16, 0.12, 0.1, 0.85), 2.0, true)
				x += word * 11.4 + 12

func _ready() -> void:
	for q in [["painting", Vector2i(1920, 1080), false], ["page", Vector2i(512, 660), true]]:
		var vp := SubViewport.new()
		vp.size = q[1]; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_2d = Viewport.MSAA_4X
		var c := Pic.new()
		c.page = q[2]; c.size = q[1]
		vp.add_child(c); add_child(vp)
		for k in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image()
		var out: Image = im.duplicate()
		var n := FastNoiseLite.new()
		n.frequency = 0.012; n.fractal_octaves = 4
		var w: int = im.get_width()
		var h: int = im.get_height()
		for y in h:
			for x in w:
				var a := n.get_noise_2d(x, y)
				var c2: Color
				if q[2]:
					c2 = im.get_pixel(x, y)
					var e := minf(minf(x, w - x), minf(y, h - y)) / 60.0
					c2 = c2 * (0.9 + 0.35 * a) * lerpf(0.72, 1.0, clampf(e + a, 0, 1))
				else:        # brush-worn edges, thin paint, plaster showing through
					var b := n.get_noise_2d(x * 3.0 + 900, y * 3.0)
					c2 = im.get_pixel(clampi(int(x + 9 * a + 3 * b), 0, w - 1), clampi(int(y + 9 * n.get_noise_2d(y + 500, x) + 3 * b), 0, h - 1))
					var plaster := Color(0.72, 0.66, 0.54) * (0.95 + 0.3 * b)
					var worn := smoothstep(0.40, 0.56, n.get_noise_2d(x * 0.7 - 300, y * 0.7 + 70) + 0.22 * b)
					c2 = (c2 * (0.95 + 0.28 * b)).lerp(plaster, 0.10 + 0.75 * worn)
					var crack := absf(n.get_noise_2d(x * 0.8 + 50, y * 0.8 - 800))
					if crack < 0.0035: c2 = c2 * 0.55
				c2.a = 1.0
				out.set_pixel(x, y, c2)
		out.save_png(("res://shared/%s.png" if q[0] == "page" else "res://act_one/assets/baked/%s.png") % q[0])
	print("painted")
	get_tree().quit()
