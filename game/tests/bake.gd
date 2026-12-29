extends Node
## One-off: turns the downloaded firs, grass and sky into the light versions the game uses (act_one/assets/baked).
## Run: godot --path . res://tests/bake.tscn
const OUT := "res://act_one/assets/baked/"
const FIR := "res://act_one/assets/fir_sapling_medium/fir_sapling_medium.gltf"

func part(scene: Node, name: String) -> ArrayMesh:
	return scene.find_child(name, true, false).mesh

## Turns a black background into real transparency, and spreads the leaf colour under the edges.
func cutout(src: String, name: String) -> Texture2D:
	var im := Image.load_from_file("res://act_one/assets/" + src)
	im.convert(Image.FORMAT_RGBA8)
	var d := im.get_data()
	for k in range(0, d.size(), 4): d[k + 3] = clampi((maxi(d[k], maxi(d[k + 1], d[k + 2])) - 14) * 12, 0, 255)
	im = Image.create_from_data(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8, d)
	for k in 4: im.fix_alpha_edges()
	im.save_png(OUT + name + ".png")
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

func _ready() -> void:
	var leaf := ShaderMaterial.new()
	leaf.shader = load("res://act_one/land/leaf.gdshader")
	leaf.set_shader_parameter("tex", cutout("fir_sapling_medium/textures/fir_sapling_medium_twigs_diff_1k.jpg", "twigs"))
	cutout("grass_medium_01/textures/grass_medium_01_diff_1k.jpg", "grass1")
	cutout("grass_medium_02/textures/grass_medium_02_diff_2k.jpg", "grass2")
	leaf.set_shader_parameter("flat_only", 1.0)
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = load("res://act_one/assets/fir_sapling_medium/textures/fir_sapling_medium_branches_diff_1k.jpg")
	bark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var src: Node = load(FIR).instantiate()
	var near := {}
	for v in ["a", "b", "c"]:
		var f := FileAccess.get_file_as_bytes(OUT + "fir_%s.bin" % v).to_float32_array()
		var m := part(src, "fir_sapling_medium_%s_LOD0" % v)
		for lod in ["near", "mid"]:
			var P := PackedVector3Array()
			var N := PackedVector3Array()
			var U := PackedVector2Array()
			var step := 1 if lod == "near" else 5
			for t in range(0, f.size() / 48, step):
				var c := Vector3.ZERO
				for k in 6: c += Vector3(f[t * 48 + k * 8], f[t * 48 + k * 8 + 1], f[t * 48 + k * 8 + 2]) / 6.0
				for k in 6:
					var o := t * 48 + k * 8
					var p := Vector3(f[o], f[o + 1], f[o + 2])
					P.append(p if step == 1 else c + (p - c) * 2.0)
					# soft normals: mostly outwards from the trunk, so the tree is lit as one shape
					N.append((Vector3(c.x, 0.9, c.z).normalized() + Vector3(f[o + 3], f[o + 4], f[o + 5]) * 0.25).normalized())
					U.append(Vector2(f[o + 6], f[o + 7]))
			var a := []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = P; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TEX_UV] = U
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
			ResourceSaver.save(am, OUT + "fir_%s_%s.res" % [v, lod], ResourceSaver.FLAG_COMPRESS)
			if lod == "near": near[v] = am
			print(v, " ", lod, " triangles ", P.size() / 3)
	# three side views of each fir on one sheet
	var vp := SubViewport.new()
	vp.size = Vector2i(512, 1024); vp.transparent_bg = true; vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_8X
	add_child(vp)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 10.8; cam.position = Vector3(0, 4.4, 20)
	vp.add_child(cam)
	var mi := MeshInstance3D.new()
	vp.add_child(mi)
	var sheet := Image.create(1536, 3072, false, Image.FORMAT_RGBA8)
	for j in 3:
		mi.mesh = near[["a", "b", "c"][j]]
		mi.set_surface_override_material(0, leaf); mi.set_surface_override_material(1, bark)
		for i in 3:
			mi.rotation.y = -i * PI / 3.0
			for q in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(im, Rect2i(0, 0, 512, 1024), Vector2i(i * 512, j * 1024))
	# edge pixels were mixed with the black behind them: undo that, so there is no dark outline
	var sd := sheet.get_data()
	for k in range(0, sd.size(), 4):
		var al := sd[k + 3]
		if al > 20 and al < 255:
			for c in 3: sd[k + c] = mini(255, sd[k + c] * 255 / al)
		elif al <= 20: sd[k + 3] = 0
	sheet = Image.create_from_data(1536, 3072, false, Image.FORMAT_RGBA8, sd)
	for k in 6: sheet.fix_alpha_edges()
	sheet.save_png(OUT + "fir_cards.png")
	# grass: a rich clump for close by, a cheap one for the rest of the meadow
	var g1: Node = load("res://act_one/assets/grass_medium_01/grass_medium_01.gltf").instantiate()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for q in [["grass_near", ["tall_a", "tall_b", "tall_c", "tall_a", "tiny_a", "tiny_e", "tall_b"], 0.3, 1.0], ["grass_far", ["tiny_a", "tiny_b", "tiny_c", "tiny_d", "tiny_e", "tiny_f", "tiny_a", "tiny_e", "tiny_b", "tiny_f"], 0.62, 3.2]]:
		var st := SurfaceTool.new()
		for k in q[1].size():
			var a: float = k * 2.4
			var p: Vector3 = Vector3(cos(a), 0, sin(a)) * q[2] * sqrt(float(k) / q[1].size())
			st.append_from(part(g1, "grass_medium_01_%s_LOD0" % q[1][k]), 0, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * q[3] * rng.randf_range(0.85, 1.25)), p))
		var am := st.commit()
		ResourceSaver.save(am, OUT + q[0] + ".res", ResourceSaver.FLAG_COMPRESS)
		print(q[0], " ", am.get_faces().size() / 3, " ", am.get_aabb())
	# the sky, with the sun's glare taken down (the game has its own sun)
	var sky := Image.load_from_file("res://act_one/assets/kloofendal_48d_partly_cloudy_puresky/sky.hdr")
	sky.convert(Image.FORMAT_RGBF)
	var d := sky.get_data().to_float32_array()
	for k in d.size(): if d[k] > 6.0: d[k] = 6.0
	sky = Image.create_from_data(sky.get_width(), sky.get_height(), false, Image.FORMAT_RGBF, d.to_byte_array())
	sky.convert(Image.FORMAT_RGBE9995)
	ResourceSaver.save(ImageTexture.create_from_image(sky), OUT + "sky.res", ResourceSaver.FLAG_COMPRESS)
	print("baked")
	get_tree().quit()
