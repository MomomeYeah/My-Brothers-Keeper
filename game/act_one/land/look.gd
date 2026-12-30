class_name ActOneLook extends Node3D
## The new look, built from scanned materials (see assets/). F2 switches between it and the original at any time,
## and --look=new starts with it. Both show the same valley: only surfaces, plants, sky and light differ.
const TEX := {
	"slates": ["castle_wall_slates", 3.4, 0.35, 1.0], "tiles": ["stone_tiles_02", 2.6, 0.3, 1.0], "planks": ["weathered_brown_planks", 1.6, 0.0, 0.9],
	"rock": ["rock_face_03", 3.6, 0.65, 1.3], "hewn": ["rock_face_03", 2.6, 0.78, 1.12], "slab": ["stone_tiles_02", 9.0, 0.5, 0.16], "mountain": ["rock_face_03", 420.0, 0.8, 0.9]}
const TREE_NEAR := 28.0
const TREE_FAR := 95.0
const TURF := Vector2(30, 170)       # grass on the ridges starts thinning at the first distance and is gone at the second

var g
var on := false
var built := false
var stones: Array = []              # [material, old shader]
var irons: Array = []
var airy: Array = []                # things far enough away to be tinted by the air
var sea: ShaderMaterial
var extra: Node3D                   # everything that exists only in the new look
var hidden: Array = []              # and only in the old one
var added: Array = []               # new things living inside the valley's moving parts
var eyes: Array = []                # materials that need to know where the player is
var lawns: Array = []               # squares of grass that follow the player
var turf: Array = []                # grass rooted on the ridges
var _mown := Vector3.INF
var old_sky
var new_sky: PanoramaSkyMaterial
var oak_new: ArrayMesh

static func add(game: Node3D) -> ActOneLook:
	var l := ActOneLook.new()
	l.g = game
	game.add_child(l)
	Valley.land.shader = load("res://act_one/land/land.gdshader")
	Valley.earth.shader = load("res://act_one/land/land.gdshader")
	for m in [Valley.masonry, Valley.pale]: m.shader = load("res://shared/stone.gdshader")
	l.use(Graphics.high())
	return l

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F2 and not g.revealed:
		if not built: Save.mark()          # building the realistic look here is as heavy as loading it
		use(not on)
		Graphics.choose("high" if on else "low")

static func _t(n: String, k: String) -> Texture2D: return load("res://act_one/assets/%s/%s.jpg" % [n, k])

# ------------------------------------------------------------ building it, the first time it is switched on

func _build() -> void:
	built = true
	extra = Node3D.new()
	add_child(extra)
	for m in [Valley.land, Valley.earth]:
		for q in [["grass", "aerial_grass_rock"], ["soil", "forest_ground_04"], ["rock", "rock_face_03"], ["mud", "brown_mud_03"]]:
			m.set_shader_parameter(q[0] + "_c", _t(q[1], "diffuse"))
			m.set_shader_parameter(q[0] + "_n", _t(q[1], "nor_gl"))
		m.set_shader_parameter("rock_a", _t("rock_face_03", "arm"))
	_stones()
	_sky()
	_trees()
	_meadow()
	_litter()
	_settle()

## Gives every stone and timber surface its scanned twin, judged by the colour it was painted.
func _stones() -> void:
	var seen := {}
	for n: GeometryInstance3D in g.find_children("*", "GeometryInstance3D", true, false):
		var ms := [n.material_override]
		if n is MeshInstance3D and n.mesh:
			for q in n.mesh.get_surface_count(): ms.append(n.mesh.surface_get_material(q))
			if n.mesh is BoxMesh:
				var s: Vector3 = n.mesh.size
				if s.y > maxf(s.x, s.z) or s.z > s.x and s.y < s.z * 0.5: n.set_instance_shader_parameter("turn", 1.0)
		for m in ms:
			if not m is ShaderMaterial or seen.has(m) or m.shader.resource_path != "res://shared/stone.gdshader": continue
			seen[m] = true
			if float(m.get_shader_parameter("metal")) > 0.1:
				irons.append(m); continue
			var c: Color = m.get_shader_parameter("color")
			var kind := "slates"
			if float(m.get_shader_parameter("tile")) < 0.01: kind = "mountain"
			elif c.get_luminance() < 0.17 and c.r <= c.b: kind = "slab"
			elif m == Valley.pale: kind = "rock"
			elif Valley.hewn.has(m): kind = "hewn"
			elif c.r > c.b * 1.7: kind = "planks"
			elif c.is_equal_approx(Color(0.4, 0.36, 0.31)): kind = "tiles"
			var t: Array = TEX[kind]
			m.set_shader_parameter("tex_c", _t(t[0], "diffuse")); m.set_shader_parameter("tex_n", _t(t[0], "nor_gl")); m.set_shader_parameter("tex_a", _t(t[0], "arm"))
			m.set_shader_parameter("size", t[1]); m.set_shader_parameter("grey", t[2]); m.set_shader_parameter("level", t[3] * ([1.0, 0.76, 1.24][Valley.hewn.find(m)] if kind == "hewn" else 1.0))
			m.set_shader_parameter("paved", 1.0 if kind == "slates" else 0.0)
			m.set_shader_parameter("flat_c", _t("stone_tiles_02", "diffuse")); m.set_shader_parameter("flat_n", _t("stone_tiles_02", "nor_gl"))
			m.set_shader_parameter("snow", 1.0 if kind == "mountain" else 0.0)
			if kind == "mountain": airy.append(m)
			stones.append(m)

func _sky() -> void:
	old_sky = g.sky
	new_sky = PanoramaSkyMaterial.new()
	new_sky.panorama = load("res://act_one/assets/baked/sky.res")
	# the sea of cloud, with real depth to it
	sea = ShaderMaterial.new()
	sea.shader = load("res://act_one/land/sea.gdshader")
	sea.set_shader_parameter("noise", Valley._tex)
	var pm := PlaneMesh.new()
	pm.size = Vector2(9000, 9000)
	var mi := Kit.shape(extra, pm, Vector3(0, -10, 0), sea) as MeshInstance3D
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	g.out.clouds.append(mi)
	airy.append(sea)
	hidden.append(g.out.clouds[0]); hidden.append(g.out.clouds[1])

static func _card_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3:
		var a := i * PI / 3.0
		var d := Vector3(cos(a), 0, sin(a)) * 2.7
		var q := [[-d + Vector3(0, -1.0, 0), Vector2(0, 1)], [d + Vector3(0, -1.0, 0), Vector2(1, 1)], [d + Vector3(0, 9.8, 0), Vector2(1, 0)], [-d + Vector3(0, 9.8, 0), Vector2(0, 0)]]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.UP); st.set_uv(Vector2((i + q[k][1].x) / 3.0, q[k][1].y)); st.add_vertex(q[k][0])
	return st.commit()

func _leaf(path: String, tint := Vector3.ONE) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://act_one/land/leaf.gdshader")
	m.set_shader_parameter("tex", load(path)); m.set_shader_parameter("tint", tint)
	return m

func _trees() -> void:
	var fir := "res://act_one/assets/fir_sapling_medium/textures/fir_sapling_medium_"
	var leaf := _leaf("res://act_one/assets/baked/twigs.png", Vector3(1.05, 1.22, 0.95))
	var bark := ShaderMaterial.new()
	bark.shader = load("res://act_one/land/bark.gdshader")
	bark.set_shader_parameter("tex", load(fir + "branches_diff_1k.jpg")); bark.set_shader_parameter("nor", load(fir + "branches_nor_gl_1k.jpg"))
	var spans := [Vector2(0, TREE_NEAR), Vector2(TREE_NEAR, TREE_FAR)]
	var parts := []
	for k in 2:
		var pair := [leaf.duplicate(), bark.duplicate()]
		for m: ShaderMaterial in pair:
			m.set_shader_parameter("lod", spans[k]); eyes.append(m)
		parts.append(pair)
	var full := []
	for v in ["a", "b", "c"]:
		for l in ["near", "mid"]:
			var m: ArrayMesh = load("res://act_one/assets/baked/fir_%s_%s.res" % [v, l])
			for k in 2: m.surface_set_material(k, parts[0 if l == "near" else 1][k])
			full.append(m)
	var cards := _card_mesh()
	var here := ShaderMaterial.new()           # trees you can walk up to
	here.shader = load("res://act_one/land/card.gdshader")
	here.set_shader_parameter("tex", load("res://act_one/assets/baked/fir_cards.png")); here.set_shader_parameter("tint", Vector3(1.25, 1.4, 1.05))
	var away: ShaderMaterial = here.duplicate()     # trees on the table and the far hill
	here.set_shader_parameter("lod", Vector2(TREE_FAR, 1e7))
	eyes.append(here)
	for q in Valley.groves:
		if not is_instance_valid(q[0]): continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = cards
		mm.instance_count = q[1].size()
		var real: bool = q[2] == "real"
		for i in q[1].size():
			var s: float = float(q[1][i][1]) * 0.95
			var v: int = i * 7 % 3
			var xf: Transform3D = Transform3D(Basis(Vector3.UP, i * 2.1).scaled(Vector3(s, s * 1.1, s)), q[1][i][0])
			mm.set_instance_transform(i, xf)
			mm.set_instance_custom_data(i, Color((v + 0.5) / 3.0, 0, 0))
			if not real: continue
			for l in 2:
				var t := MeshInstance3D.new()
				t.mesh = full[v * 2 + l]
				t.transform = xf
				t.visibility_range_begin = 0.0 if l == 0 else maxf(0.0, TREE_NEAR * 0.8 - 24.0)
				t.visibility_range_end = (TREE_NEAR if l == 0 else TREE_FAR) + 24.0      # the shader decides; this only saves work
				t.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				q[0].get_parent().add_child(t)
				added.append(t)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = here if real else away
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		q[0].get_parent().add_child(mi)
		added.append(mi); hidden.append(q[0])
	# the great tree: the same fir, grown enormous
	var st := SurfaceTool.new()
	var big := ArrayMesh.new()
	for k in 2:
		st.clear()
		st.append_from(full[1], k, Transform3D(Basis().scaled(Vector3(3.0, 3.1, 3.0)), Vector3(0, -1, -17)))
		st.commit(big)
		big.surface_set_material(k, leaf if k == 0 else bark)
	oak_new = big

# ------------------------------------------------------------ grass, ferns and stones

func _meadow() -> void:
	# a map of the ground on the same grid as the land itself
	var w := 113
	var h := 153
	var im := Image.create(w, h, false, Image.FORMAT_RGF)
	for j in h:
		for i in w:
			var x := -140 + i * 2.5
			var z := -132.5 + j * 2.5
			var y: float = Valley.height(x, z)
			var k := smoothstep(6.0, 7.2, y) * smoothstep(0.0, -3.0, Valley.edge(x, z))
			var slope := absf(Valley.height(x + 1, z) - y) + absf(Valley.height(x, z + 1) - y)
			k *= 1.0 - smoothstep(0.7, 1.1, slope)
			k *= 0.7 + 0.5 * smoothstep(0.3, -0.25, Valley._n.get_noise_2d(x * 1.7, z * 1.7))
			for q in [[Vector2(-80, 34), 7.0], [Vector2(80, -32), 8.0]]: k *= smoothstep(q[1] - 1.5, q[1] + 1.0, Vector2(x, z).distance_to(q[0]))
			if absf(x) < 11.0 and z > 69.0 and z < 93.0 or absf(x + 17.0) < 8.0 and absf(z - 74.9) < 3.0 or absf(x + 14.0) < 3.4 and z > 40.0 and z < 72.0: k = 0.0
			var path := Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(-25, 74.9), Vector2(-73, 39))
			k *= smoothstep(1.2, 4.0, Vector2(x, z).distance_to(path))       # a worn path to the winding house
			im.set_pixel(i, j, Color(y, clampf(k, 0, 1), 0))
	var map := ImageTexture.create_from_image(im)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	# Grass comes in squares laid round the player. In each, the clumps are sorted by how far off they can still be seen,
	# so a distant square simply draws fewer: the meadow thins out over a long way and nothing appears at an edge.
	for q in [["grass_near", 8.0, 0.34, Vector2(9, 30), Vector2.ZERO, 1.7, Vector2(0, 0)], ["grass_far", 20.0, 0.85, Vector2(45, 170), Vector2(9, 24), 1.5, Vector2(0.9, 0)]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://act_one/land/meadow.gdshader")
		m.set_shader_parameter("tex", load("res://act_one/assets/baked/grass1.png"))
		m.set_shader_parameter("ground", map)
		m.set_shader_parameter("area", Vector4(-141.25, -133.75, w * 2.5, h * 2.5))
		m.set_shader_parameter("reach", q[3]); m.set_shader_parameter("inner", q[4]); m.set_shader_parameter("spread", q[6].x)
		eyes.append(m)
		var side: float = q[1]
		var n: int = int(side / q[2])
		var count: int = int(ceil(q[3].y * 2.0 / side)) + 1
		var kinds := []
		for v in 4:
			var order := range(n * n)
			for k in range(order.size() - 1, 0, -1):
				var o := rng.randi() % (k + 1)
				var was: int = order[k]
				order[k] = order[o]; order[o] = was
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = load("res://act_one/assets/baked/%s.res" % q[0])
			mm.instance_count = n * n
			for k in n * n:
				var at: int = order[k]
				mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * q[5] * rng.randf_range(0.7, 1.3)), Vector3((at % n + rng.randf()) * side / n, 0, (at / n + rng.randf()) * side / n)))
				mm.set_instance_custom_data(k, Color(rng.randf(), rng.randf(), float(k) / (n * n), 0))
			kinds.append(mm)
		var set := {"side": side, "count": count, "reach": q[3], "n": n * n, "tiles": []}
		for j in count:
			for i in count:
				var mi := MultiMeshInstance3D.new()
				mi.multimesh = kinds[(i * 3 + j * 5 + i * j) % 4].duplicate()
				mi.material_override = m
				mi.custom_aabb = AABB(Vector3(-2, -10, -2), Vector3(side + 4, 40, side + 4))
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				extra.add_child(mi)
				set.tiles.append([mi, i, j])
		lawns.append(set)
	# the ridges move, so their grass is fixed to them
	var rm := ShaderMaterial.new()
	rm.shader = load("res://act_one/land/meadow.gdshader")
	rm.set_shader_parameter("tex", load("res://act_one/assets/baked/grass1.png")); rm.set_shader_parameter("rooted", true)
	rm.set_shader_parameter("reach", TURF); rm.set_shader_parameter("spread", 0.9); eyes.append(rm)
	for q in Valley.swards:
		if not is_instance_valid(q): continue
		hidden.append(q)
		if q.get_parent() == g.real: continue
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = q.multimesh.duplicate()
		mi.multimesh.mesh = load("res://act_one/assets/baked/grass_far.res")
		var n: int = mi.multimesh.instance_count
		for k in n: mi.multimesh.set_instance_custom_data(k, Color(0, rng.randf(), float(k) / n, 0))
		mi.material_override = rm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		q.get_parent().add_child(mi)
		added.append(mi); turf.append(mi)

## The share of clumps still standing d metres away. The shader uses the same rule.
static func _left(d: float, reach: Vector2) -> float: return 1.0 - pow(clampf((d - reach.x) / (reach.y - reach.x), 0.0, 1.0), 0.6)

## Lays the squares of grass round the player, and draws only as much of each as can be seen.
func _mow(p: Vector3) -> void:
	for q in lawns:
		var span: float = q.side * q.count
		for t in q.tiles:
			var x: float = t[1] * q.side + span * roundf((p.x - (t[1] + 0.5) * q.side) / span)
			var z: float = t[2] * q.side + span * roundf((p.z - (t[2] + 0.5) * q.side) / span)
			var d := Vector2(maxf(maxf(x - p.x, p.x - x - q.side), 0.0), maxf(maxf(z - p.z, p.z - z - q.side), 0.0)).length()
			var k := int(ceil(q.n * _left(d, q.reach)))
			t[0].position = Vector3(x, 0, z)
			t[0].visible = k > 0 and x > -141.0 - q.side and x < 141.0 and z > -134.0 - q.side and z < 249.0
			t[0].multimesh.visible_instance_count = k
	for mi: MultiMeshInstance3D in turf:
		if not is_instance_valid(mi): continue
		var box := mi.get_aabb()
		var l := mi.global_transform.affine_inverse() * p
		var d := l.distance_to(l.clamp(box.position, box.end))
		var k := int(ceil(mi.multimesh.instance_count * _left(d, TURF)))
		mi.visible = on and k > 0
		mi.multimesh.visible_instance_count = maxi(k, 1)

func _scatter(mesh: Mesh, m: Material, xfs: Array, far: float) -> void:
	if xfs.is_empty(): return
	# thinned out with distance, never switched off all at once
	var mat: Material = (m if m else mesh.surface_get_material(0)).duplicate()
	if mat is BaseMaterial3D:
		mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		mat.distance_fade_min_distance = far; mat.distance_fade_max_distance = far * 0.7
	else:
		mat.set_shader_parameter("lod", Vector2(0, far)); eyes.append(mat)
	# in squares, so only the near ones are drawn
	var sq := {}
	for t: Transform3D in xfs:
		var k := Vector2i(int(floor(t.origin.x / 40.0)), int(floor(t.origin.z / 40.0)))
		if not sq.has(k): sq[k] = []
		sq[k].append(t)
	for k in sq:
		var c := Vector3((k.x + 0.5) * 40.0, 8, (k.y + 0.5) * 40.0)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = sq[k].size()
		for i in sq[k].size(): mm.set_instance_transform(i, Transform3D(sq[k][i].basis, sq[k][i].origin - c))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.position = c
		mi.material_override = mat
		mi.visibility_range_end = far + 32.0
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		extra.add_child(mi)

func _litter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var rocks: Node = load("res://act_one/assets/rock_moss_set_01/rock_moss_set_01.gltf").instantiate()
	var ferns: Node = load("res://act_one/assets/fern_02/fern_02.gltf").instantiate()
	var tall: Node = load("res://act_one/assets/grass_medium_02/grass_medium_02.gltf").instantiate()
	var boulder: Mesh = load("res://act_one/assets/boulder_01/boulder_01.gltf").instantiate().find_children("*", "MeshInstance3D", true, false)[0].mesh
	var blade := _leaf("res://act_one/assets/baked/grass2.png", Vector3(0.9, 1.0, 0.7))
	var trees := []
	for q in Valley.groves:
		if is_instance_valid(q[0]) and q[0].get_parent() == g.real: trees = q[1]
	var spot := func(x: float, z: float, s: float, sink: float):
		var y: float = Valley.height(x, z)
		if y < 6.6 or Valley.edge(x, z) > -1.5: return null
		if absf(x) < 11 and z > 69 and z < 93 or absf(x + 17) < 9 and absf(z - 74.9) < 4 or absf(x + 14) < 4 and z < 73 and z > 40: return null
		if Vector2(x, z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(-25, 74.9), Vector2(-73, 39))) < 2.6: return null
		if Vector2(x + 80, z - 34).length() < 8.0 or Vector2(x - 80, z + 32).length() < 9.0: return null
		return Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, y - sink * s, z))
	# ferns and mossy stones gather under the firs
	for k in 4:
		var a := []
		for t in trees:
			for u in 2:
				var d := rng.randf_range(0.8, 5.0)
				var f := rng.randf() * TAU
				var q = spot.call(t[0].x + cos(f) * d, t[0].z + sin(f) * d, rng.randf_range(1.1, 2.2), 0.02)
				if q != null: a.append(q)
		_scatter(ferns.find_child("fern_02_" + "abcd"[k], true, false).mesh, null, a, 90.0)
	for k in 6:
		var a := []
		for u in 34:
			var t: Array = trees[rng.randi() % trees.size()]
			var q = spot.call(t[0].x + rng.randf_range(-7, 7), t[0].z + rng.randf_range(-7, 7), rng.randf_range(0.25, 0.6), 0.1)
			if q != null: a.append(q)
		_scatter(rocks.find_child("rock_moss_set_01_rock0%d" % (k + 1), true, false).mesh, null, a, 260.0)
	for k in 5:
		var a := []
		for u in 520:
			var q = spot.call(rng.randf_range(-90, 90), rng.randf_range(-60, 112), rng.randf_range(1.2, 2.4), 0.02)
			if q != null: a.append(q)
		_scatter(tall.find_child("grass_medium_02_" + "abcde"[k], true, false).mesh, blade, a, 120.0)
	# the rockfall: boulders exactly where the blocks were
	var a := []
	for q in Valley.rubble:
		var s: float = (q[0].x + q[0].y + q[0].z) / 3.0 * 0.78
		a.append(Transform3D(Basis.from_euler(Vector3(q[2].x * 0.15, q[2].y, q[2].z * 0.15)).scaled(Vector3.ONE * s), q[1] - Vector3(0, s * 0.45, 0)))
	_scatter(boulder, null, a, 900.0)
	# and on the lake bed
	a = []
	for q in Valley.cobbles: a.append(Transform3D(Basis.from_euler(Vector3(q[2].x * 0.2, q[2].y, 0)) * Basis.from_scale(q[0] * 0.78), q[1] - Vector3(0, q[0].y * 0.45, 0)))
	_scatter(boulder, null, a, 300.0)
	for q in Valley.crags:
		if not is_instance_valid(q[0]) or q[1].is_empty(): continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = boulder; mm.instance_count = q[1].size()
		for i in q[1].size(): mm.set_instance_transform(i, q[1][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		q[0].add_child(mi)
		added.append(mi)
	for v: Valley in [g.real, g.shop.mini]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		# these are slimmer than the plain ones, so one more stands right where the water stops (within the solid shape of the first)
		var jam: Array = Valley.jam + [[Vector3(3.8, 3.4, 3.6), Vector3(-93.9, 4.7, -27.1), Vector3(0.1, 2.2, -0.12)]]
		mm.mesh = boulder; mm.instance_count = jam.size()
		for i in jam.size():
			var q: Array = jam[i]
			v.jam_from.append(Transform3D(Basis.from_euler(q[2]) * Basis.from_scale(q[0]), q[1] - Vector3(0, q[0].y * 0.5, 0)))
		mm.custom_aabb = AABB(Vector3(-125, -120, -50), Vector3(45, 140, 40))
		v.jam_real = mm; v._slid = Vector2(-1, -1); v._tumble()
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		v.add_child(mi)
		added.append(mi); hidden.append_array(v.jammed.find_children("*", "MeshInstance3D", true, false))
	hidden.append(g.real.get_node("Cobbles"))
	for n in [rocks, ferns, tall]: n.free()
	hidden.append(g.out.rockfall)

# ------------------------------------------------------------ switching

## The great tree also appears on the table and in the hand, so it is looked up each time.
func refresh() -> void:
	for n: MeshInstance3D in get_tree().get_nodes_in_group("oak"): n.mesh = oak_new if on else Valley._cache["oak"]

func use(v: bool) -> void:
	on = v
	Graphics.apply(on, g.env, get_window()); Graphics.shade(on, g.sun)
	if on and not built: _build()
	if not built: return
	extra.visible = on
	for n in added: if is_instance_valid(n): n.visible = on
	for n in hidden: if is_instance_valid(n): n.layers = 0 if on else 1
	var ls: Shader = load("res://act_one/land/land_real.gdshader" if on else "res://act_one/land/land.gdshader")
	Valley.land.shader = ls; Valley.earth.shader = ls
	Valley.land.set_shader_parameter("mach", 0.0); Valley.earth.set_shader_parameter("mach", 0.0)
	for m in stones: m.shader = load(("res://act_one/land/mountain.gdshader" if airy.has(m) else "res://act_one/land/stone_real.gdshader") if on else "res://shared/stone.gdshader")
	for m in irons: m.shader = load("res://act_one/land/iron_real.gdshader" if on else "res://shared/stone.gdshader")
	_mown = Vector3.INF
	refresh()
	_light()

func _light() -> void:
	var e: Environment = g.env
	var sun: DirectionalLight3D = g.sun
	g.sky = new_sky if on else old_sky
	e.sky.sky_material = g.sky
	e.sky_rotation = Vector3(0, 1.04, 0) if on else Vector3.ZERO
	g.sky.energy_multiplier = 0.8 if on else 1.0
	g.sky_ambient = on
	g.deep_amb = 0.42 if on else 0.16
	g.amb = 0.8 if on else 0.55
	g.fogc = Color(0.78, 0.74, 0.69) if on else Color(0.74, 0.72, 0.68)
	g.haze = 0.0005 if on else 0.0011
	e.fog_density = g.haze
	e.fog_aerial_perspective = 0.45 if on else 0.0
	e.fog_sky_affect = 0.5 if on else 0.25
	e.fog_height = 4.0; e.fog_height_density = 0.006 if on else 0.0
	e.fog_sun_scatter = 0.04 if on else 0.15
	e.tonemap_mode = Environment.TONE_MAPPER_AGX if on else Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.35 if on else 1.0
	e.adjustment_enabled = on
	e.adjustment_contrast = 1.07; e.adjustment_saturation = 1.1
	get_viewport().use_taa = on            # settles fine detail that would shimmer from one frame to the next
	RenderingServer.gi_set_use_half_resolution(on)
	e.ssil_enabled = on
	e.ssil_radius = 6.0; e.ssil_intensity = 1.0
	e.ssao_radius = 2.5 if on else 1.5
	e.ssao_intensity = 2.5 if on else 2.0
	e.ssr_enabled = on
	RenderingServer.environment_set_sdfgi_frames_to_converge(RenderingServer.ENV_SDFGI_CONVERGE_IN_10_FRAMES)      # settle quickly on ground just come into range
	e.sdfgi_enabled = on
	e.sdfgi_cascades = 6; e.sdfgi_min_cell_size = 0.25; e.sdfgi_use_occlusion = true
	e.sdfgi_energy = 1.0
	sun.light_angular_distance = 0.0         # a wide sun blurs by guesswork: its shadows slid along the walls as you walked
	sun.shadow_blur = 1.0
	sun.directional_shadow_blend_splits = on
	sun.light_color = Color(1.0, 0.86, 0.68) if on else Color(1.0, 0.88, 0.7)
	sun.light_energy = 3.8 if on else 2.0

var _age := 0
func _process(_dt: float) -> void:
	if not on or not is_instance_valid(g.player): return
	_age += 1
	if _age == 30 or _age == 31: g.env.sdfgi_enabled = _age == 31       # start the bounced light afresh now that all is in place, behind the opening fade
	var p: Vector3 = g.player.cam.global_position
	for m in eyes: m.set_shader_parameter("eye", p)
	if p.distance_to(_mown) > 0.4 or g.moving() or g.revealed:
		_mown = p
		_mow(p)
	var lit: float = g.env.fog_light_energy
	for m in airy:
		m.set_shader_parameter("air", Color(0.62, 0.68, 0.77) * lit)
		m.set_shader_parameter("sun", clampf(g.sun.light_energy / 3.8, 0.0, 1.0)); m.set_shader_parameter("to_sun", g.sun_home.z)

## Bounced light is worked out once, as ground comes into range, and never again. Land that moves would leave its
## old light and shade behind, to vanish much later as you walked. So whatever moves takes light but gives none.
func _settle() -> void:
	var movers := [g.real.thumb]
	for r in g.real.ridges: movers.append(r[0])
	for m in movers:
		for n in m.find_children("*", "GeometryInstance3D", true, false): n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
