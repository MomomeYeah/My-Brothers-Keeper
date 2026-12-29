extends SceneTree
# contact sheet of raw textures, and facts about the imported models
func _init() -> void:
	var a := ["fir_sapling_medium/textures/fir_sapling_medium_twigs_diff_1k.jpg", "grass_medium_01/textures/grass_medium_01_diff_1k.jpg", "grass_medium_02/textures/grass_medium_02_diff_2k.jpg", "fern_02/textures/fern_02_diff_1k.jpg",
		"aerial_grass_rock/diffuse.jpg", "forest_ground_04/diffuse.jpg", "rock_face_03/diffuse.jpg", "brown_mud_03/diffuse.jpg", "castle_wall_slates/diffuse.jpg", "stone_tiles_02/diffuse.jpg", "weathered_brown_planks/diffuse.jpg", "kloofendal_48d_partly_cloudy_puresky/sky.hdr"]
	var out := Image.create(1600, 1200, false, Image.FORMAT_RGB8)
	for k in a.size():
		var im := Image.load_from_file("res://act_one/assets/" + a[k])
		if k == 11:
			var best := -1.0
			var at := Vector2i()
			for y in range(0, im.get_height(), 1):
				for x in range(0, im.get_width(), 1):
					var l := im.get_pixel(x, y).get_luminance()
					if l > best: best = l; at = Vector2i(x, y)
			print("sun ", at, " of ", im.get_size(), " peak ", best)
		im.convert(Image.FORMAT_RGB8); im.resize(400, 400)
		out.blit_rect(im, Rect2i(0, 0, 400, 400), Vector2i(k % 4 * 400, k / 4 * 400))
	out.save_png(OS.get_cmdline_user_args()[0])
	for n in ["fir_sapling_medium", "grass_medium_01", "rock_moss_set_01", "boulder_01"]:
		var s: Node = load("res://act_one/assets/%s/%s.gltf" % [n, n]).instantiate()
		for m in s.find_children("*", "MeshInstance3D", true, false):
			for q in m.mesh.get_surface_count():
				var d := RenderingServer.mesh_get_surface(m.mesh.get_rid(), q)
				print(m.name, " ", q, " idx ", d.index_count, " lods ", d.get("lods", []).map(func(l): return [snappedf(l.edge_length, 0.0001), l.index_data.size() / 4]))
	quit()
