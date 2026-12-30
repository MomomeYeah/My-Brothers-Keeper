extends SceneTree
## Joins the six pictures from act_one:views_menu into the one the start menu looks out at (see docs/testing.md).
## godot --headless --path . -s tests/bake_menu.gd -- <folder with the pictures>
func _init() -> void:
	var out: Image
	var k := 0
	for f in ["e", "w", "u", "d", "n", "s"]:      # the order Godot reads a cubemap in; menu_view.gdshader matches it
		var im := Image.load_from_file("%s/act_one_view_lake_high_%s.png" % [OS.get_cmdline_user_args()[0], f])
		im.convert(Image.FORMAT_RGB8)
		var n := im.get_width()
		if out == null: out = Image.create(n * 2, n * 3, false, Image.FORMAT_RGB8)
		out.blit_rect(im, Rect2i(0, 0, n, n), Vector2i(k % 2, k / 2) * n)
		k += 1
	out.save_jpg("res://act_one/assets/baked/menu.jpg", 0.92)
	print("menu picture: ", out.get_size())
	quit()
