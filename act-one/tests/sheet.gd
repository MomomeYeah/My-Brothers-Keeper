extends SceneTree
## Contact sheet: godot --headless --path . -s sheet.gd -- <dir> <out> <a,b,c...>
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var n := a[2].split(",")
	var out := Image.create(1600, int(ceil(n.size() / 2.0)) * 450, false, Image.FORMAT_RGB8)
	for i in n.size():
		var im := Image.load_from_file("%s/game_%s.png" % [a[0], n[i]])
		if im == null: continue
		im.convert(Image.FORMAT_RGB8); im.resize(800, 450, Image.INTERPOLATE_LANCZOS)
		out.blit_rect(im, Rect2i(0, 0, 800, 450), Vector2i((i % 2) * 800, (i / 2) * 450))
	out.save_png("%s/%s.png" % [a[0], a[1]])
	quit()
