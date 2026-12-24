extends Node3D
## THE SLEEPER: the hills are a hand. When it lifts, everything else moves down
## instead, so the player can keep standing on solid, unmoving ground.

const LIFT := 260.0
const FINGERS := [[-42.0, 100.0], [-14.0, 122.0], [14.0, 116.0], [42.0, 92.0]]
const ANSWER := [2, 0, 3]
const CLOUD_Y := 108.0

var player: Player
var env: Environment
var sky: ProceduralSkyMaterial
var world: Node3D
var head: Node3D
var lids: Array = []
var iris: Node3D
var iris_mat: StandardMaterial3D
var eye_light: OmniLight3D
var fingers: Array = []
var noise := FastNoiseLite.new()
var over: ShaderMaterial
var metal: Material
var stage := 0
var has_cell := false
var cell: Node3D
var cell_glow: StandardMaterial3D
var dials := [0, 1, 1]
var dial_nodes: Array = []
var levers := [false, false, false, false]
var lines: Array = []       # glow materials, one per cable
var heart_mat: StandardMaterial3D
var waking := false
var fog_target := 0.06
var fog_speed := 0.5
var beat := 0.0

func _ready() -> void:
	noise.frequency = 0.035
	noise.fractal_octaves = 4
	noise.seed = 11
	over = _over(1.0)
	metal = Kit.stone(Color(0.33, 0.33, 0.34), 0.3, 0.55, 0.5, false, Vector2(2, 1), 0.03, 0.8)
	_sky()
	world = Node3D.new()
	add_child(world)
	_ground()
	_fingers()
	_plants()
	_machines()
	_giant()
	Mist.add(world, -15, 6000, Color(0.72, 0.77, 0.79), 1.0, 0.1, 0.004)
	Mist.add(world, -9, 6000, Color(0.76, 0.8, 0.82), 0.7, 0.42, 0.006)
	Mist.add(world, CLOUD_Y, 9000, Color(0.84, 0.86, 0.88), 1.0, 0.12, 0.0012)
	Mist.add(world, CLOUD_Y + 9, 9000, Color(0.92, 0.92, 0.92), 0.8, 0.45, 0.0019)
	player = Player.spawn(self, Vector3(0, height(0, 214) + 0.2, 214))
	player.step_sound = "step_grass"
	player.kill_y = -24.0
	HUD.title("The Sleeper", "")
	Sfx.loop("wind", -13.0)
	Sfx.loop("drone_fog", -20.0, 6.0)
	await get_tree().create_timer(5.0, false).timeout
	HUD.now("There is an old cable in the grass. It must have gone somewhere.")

# ---------------------------------------------------------------- shape of the land

func _sm(a: float, b: float, k: float) -> float:
	var h := clampf(0.5 + 0.5 * (b - a) / k, 0, 1)
	return lerpf(b, a, h) - k * h * (1.0 - h)

func _cap(p: Vector2, a: Vector2, b: Vector2, r: float) -> float:
	var ba := b - a
	return (p - a - ba * clampf((p - a).dot(ba) / ba.dot(ba), 0, 1)).length() - r

func sd(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var q := p.abs() - Vector2(42, 44)
	var palm := q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - 15.0
	var d := _sm(palm, _cap(p, Vector2(48, 28), Vector2(112, -36), 14.0), 16.0)
	return _sm(d, _cap(p, Vector2(0, 55), Vector2(0, 330), 33.0), 22.0)

func height(x: float, z: float) -> float:
	var d := sd(x, z)
	var n := noise.get_noise_2d(x, z)
	if d > 0.0:
		return -70.0 * smoothstep(0.0, 26.0, d) + n * 1.2
	var up := 1.0 - exp(d / 12.0)
	return up * 5.0 - 5.0 * exp(-(x * x + z * z) / 1000.0) + n * (1.2 + 1.6 * up)

func ground(x: float, z: float, y := 0.0) -> Vector3:
	return Vector3(x, height(x, z) + y, z)

func _over(s: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://sleeper/over.gdshader")
	var t := NoiseTexture2D.new()
	t.width = 512; t.height = 512; t.seamless = true; t.generate_mipmaps = true
	var n := FastNoiseLite.new()
	n.frequency = 0.012; n.fractal_octaves = 5
	t.noise = n
	m.set_shader_parameter("noise", t)
	m.set_shader_parameter("scale", s)
	return m

func _grid(w: int, h: int, f: Callable, m: Material, parent: Node3D, solid := true) -> void:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for j in h:
		for i in w:
			v.append(f.call(i, j))
	for j in h - 1:
		for i in w - 1:
			var a := j * w + i
			idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	var nn := PackedVector3Array()
	nn.resize(v.size())
	for k in range(0, idx.size(), 3):
		var c := (v[idx[k + 2]] - v[idx[k]]).cross(v[idx[k + 1]] - v[idx[k]])
		for q in 3: nn[idx[k + q]] += c
	for k in nn.size(): nn[k] = nn[k].normalized()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	Kit.shape(parent, am, Vector3.ZERO, m, am.create_trimesh_shape() if solid else null)

func _ground() -> void:
	var x0 := -90.0
	var z0 := -90.0
	_grid(152, 252, func(i, j): return ground(x0 + i * 1.6, z0 + j * 1.6), over, self)

func _finger_r(t: float, l: float) -> float:
	# rounded tips, slight waist between joints
	var e := minf(t, l - t)
	return 12.5 * sqrt(clampf(1.0 - pow(1.0 - clampf(e / 11.0, 0, 1), 2.0), 0.0, 1.0)) * (1.0 - 0.07 * absf(sin(t / l * PI)))

func _finger_seg(parent: Node3D, l: float, sid: float) -> void:
	_grid(41, int(l / 2.0) + 1, func(i, j):
		var t: float = j * l / int(l / 2.0)
		var r := _finger_r(t, l)
		var a: float = PI * 1.5 - i * TAU / 40.0
		var n := noise.get_noise_3d(cos(a) * 14 + sid, sin(a) * 14, t) * 1.3 * minf(1.0, r / 6.0)
		return Vector3(cos(a) * (r + n), sin(a) * (r + n) * 0.8 - 5.5, -t), over, parent)
	_grass(parent, 5200, func(rng: RandomNumberGenerator):
		var t := rng.randf_range(7.0, l - 7.0)
		var u := rng.randf_range(-0.55, 0.55)
		var r := _finger_r(t, l)
		var a := PI / 2 - asin(u)
		var n := noise.get_noise_3d(cos(a) * 14 + sid, sin(a) * 14, t) * 1.3
		return Vector3(cos(a) * (r + n), sin(a) * (r + n) * 0.8 - 5.6, -t))
	for k in 5:
		var t2 := l * (0.15 + 0.17 * k)
		var tr := _tree(1.0 + 0.4 * fmod(k * 0.37 + sid, 1.0))
		tr.position = Vector3(sin(k * 2.3 + sid) * 5.0, 3.4, -t2)
		parent.add_child(tr)

func _fingers() -> void:
	for i in 4:
		var x: float = FINGERS[i][0]
		var l: float = FINGERS[i][1]
		var a := Node3D.new()
		a.position = Vector3(x, 0, -56)
		add_child(a)
		_finger_seg(a, l * 0.52, i * 31.0)
		var b := Node3D.new()
		b.position = Vector3(0, 0, -l * 0.5)
		a.add_child(b)
		_finger_seg(b, l * 0.5, i * 31.0 + 13.0)
		Kit.cyl(a, 8.5, 8.5, 25, Vector3(0, -6, 0), metal, false, Vector3(0, 0, PI / 2))
		Kit.cyl(b, 8.6, 8.6, 24, Vector3(0, -5.5, 0), metal, false, Vector3(0, 0, PI / 2))
		fingers.append([a, b])

# ---------------------------------------------------------------- plants

var _tree_mesh: ArrayMesh

func _tree(s: float) -> MeshInstance3D:
	if _tree_mesh == null:
		var b := Batch.new()
		var bark := Kit.mat(Color(0.2, 0.15, 0.11))
		var leaf := Kit.mat(Color(0.12, 0.2, 0.11))
		var leaf2 := Kit.mat(Color(0.16, 0.25, 0.12))
		b.cyl(0.12, 0.24, 3, Vector3(0, 1.5, 0), bark, Vector3.ZERO, 7)
		for i in 5:
			b.cyl(0.05, 1.75 - i * 0.3, 1.9, Vector3(0.05 * (i % 2), 2.3 + i * 1.05, 0), leaf if i % 2 else leaf2, Vector3(0.04, i * 0.7, 0), 9)
		_tree_mesh = b.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = _tree_mesh
	mi.scale = Vector3(s, s * 1.1, s)
	return mi

func _grass(parent: Node3D, count: int, pick: Callable) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4
		var o := Vector3(cos(a * 1.7), 0, sin(a * 1.7)) * 0.13
		var d := Vector3(cos(a), 0, sin(a)) * 0.028
		var top := o * 2.0 + Vector3(0, 0.34 + 0.07 * (k % 3), 0)
		for q in [[o - d, 0.0], [top, 1.0], [o + d, 0.0]]:
			st.set_uv(Vector2(0, q[1])); st.set_normal(Vector3.UP); st.add_vertex(q[0])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = st.commit()
	mm.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = count
	for i in count:
		var s := rng.randf_range(0.7, 1.7)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), pick.call(rng)))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://sleeper/blade.gdshader")
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

func _plants() -> void:
	_grass(self, 70000, func(rng: RandomNumberGenerator):
		for t in 12:
			var x := rng.randf_range(-60, 120)
			var z := rng.randf_range(-60, 250)
			if sd(x, z) < 0.5: return ground(x, z, -0.03)
		return ground(0, 100, -0.03))
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 5
	var n := 0
	while n < 95:
		var x := rng2.randf_range(-58, 118)
		var z := rng2.randf_range(-52, 250)
		var clear := sd(x, z) < -5.0 and absf(x) > 6.0 and Vector2(x, z).length() > 24.0 and not (x < 8.0 and z < 40.0)
		for q in [Vector2(12, 152), Vector2(48, 24), Vector2(24, 44), Vector2(18, 4), Vector2(70, 8), Vector2(-42, -42), Vector2(-14, -42), Vector2(14, -42), Vector2(42, -42)]:
			if Vector2(x, z).distance_to(q) < 7.5: clear = false
		if not clear: continue
		var s := rng2.randf_range(0.8, 1.9)
		var t := _tree(s)
		t.position = ground(x, z, -0.2)
		t.rotation.y = rng2.randf() * TAU
		add_child(t)
		Kit.blocker(self, Vector3(0.5, 4, 0.5), ground(x, z, 2))
		n += 1

# ---------------------------------------------------------------- machines

func _cable(pts: Array) -> StandardMaterial3D:
	var m := Kit.mat(Color(0.08, 0.08, 0.08), 0.6)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.62, 0.2)
	m.emission_energy_multiplier = 0.0
	var b := Batch.new()
	for k in pts.size() - 1:
		var a: Vector2 = pts[k]
		var c: Vector2 = pts[k + 1]
		var n := int(a.distance_to(c) / 1.5) + 1
		for i in n:
			var p := a.lerp(c, float(i) / n)
			var q := a.lerp(c, float(i + 1) / n)
			var u := ground(p.x, p.y, 0.16)
			var v := ground(q.x, q.y, 0.16)
			var y := (v - u).normalized()
			var x := y.cross(Vector3.UP).normalized()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.13; cm.bottom_radius = 0.13; cm.height = u.distance_to(v) + 0.1; cm.radial_segments = 8; cm.rings = 1
			b.add(cm, Transform3D(Basis(x, y, x.cross(y)), (u + v) / 2), m)
	Kit.shape(self, b.commit(), Vector3.ZERO, null)
	lines.append(m)
	return m

func _light_line(i: int) -> void:
	create_tween().tween_property(lines[i], "emission_energy_multiplier", 2.6, 2.5)

func _glyph(parent: Node3D, id: int, m: Material, s := 1.0) -> Node3D:
	var g := Node3D.new()
	parent.add_child(g)
	var bar := func(p: Vector2, l: float, a: float): Kit.box(g, Vector3(l, 0.055, 0.05) * s, Vector3(p.x, p.y, 0) * s, m, false, Vector3(0, 0, a))
	match id:
		0: # triangle
			for k in 3:
				var a := k * TAU / 3
				bar.call(Vector2(sin(a), -cos(a)) * 0.13, 0.46, a)
		1: # square
			for k in 4:
				var a := k * TAU / 4
				bar.call(Vector2(sin(a), -cos(a)) * 0.19, 0.42, a)
		2: # cross
			bar.call(Vector2.ZERO, 0.52, PI / 4)
			bar.call(Vector2.ZERO, 0.52, -PI / 4)
		3: # three waves, drawn as bars
			for k in 3:
				bar.call(Vector2(0, (k - 1) * 0.15), 0.44, 0.0)
	return g

func _machines() -> void:
	var amber := Kit.mat(Color(1.0, 0.65, 0.22), 1, 0, 2.6)
	cell_glow = Kit.mat(Color(1.0, 0.7, 0.3), 1, 0, 3.5)
	_cable([Vector2(-1.5, 222), Vector2(-3, 190), Vector2(-1.5, 170), Vector2(-1, 153)])
	# relay one: an empty socket, and a cell someone dropped
	var r1 := Node3D.new()
	r1.position = ground(0, 150)
	add_child(r1)
	Kit.cyl(r1, 1.0, 1.3, 1.6, Vector3(0, 0.5, 0), metal)
	Kit.cyl(r1, 0.5, 0.5, 0.3, Vector3(0, 1.4, 0), Kit.mat(Color(0.05, 0.05, 0.05)), false)
	Kit.box(r1, Vector3(0.5, 5.5, 0.5), Vector3(-1.4, 2.2, -0.6), metal)
	Kit.box(r1, Vector3(0.3, 4.2, 0.3), Vector3(1.3, 1.6, -0.7), metal, true, Vector3(0, 0, 0.12))
	Kit.use(r1, Vector3(3.0, 2.0, 3.0), Vector3(0, 1.0, 0),
		func(): return "" if stage > 0 else ("Fit the cell" if has_cell else "An empty socket. Something fits here"), _fit_cell)
	cell = Node3D.new()
	add_child(cell)
	cell.position = ground(12, 160, 0.35)
	cell.rotation.z = 1.3
	Kit.cyl(cell, 0.2, 0.2, 0.55, Vector3.ZERO, cell_glow, false)
	for s in [-0.3, 0.3]: Kit.cyl(cell, 0.25, 0.25, 0.1, Vector3(0, s, 0), metal, false)
	Kit.lamp(cell, Vector3(0, 0.6, 0), Color(1, 0.65, 0.25), 3.0, 9.0)
	Kit.use(self, Vector3(1.2, 1.4, 1.2), ground(12, 160, 0.5), func(): return "" if has_cell or stage > 0 else "Pick up the cell", func():
		if has_cell or stage > 0: return
		has_cell = true
		cell.reparent(player.hand, false)
		cell.position = Vector3(0, 0, 0.1)
		cell.rotation = Vector3(0.3, 0, 0.2)
		cell.scale = Vector3.ONE * 0.6
		Sfx.play("chime", -8.0))

	# relay two: three dials
	_cable([Vector2(0, 148), Vector2(4, 110), Vector2(6, 80), Vector2(26, 46), Vector2(45, 27)])
	var r2 := Node3D.new()
	r2.position = ground(48, 24)
	r2.rotation.y = deg_to_rad(-42)
	add_child(r2)
	Kit.box(r2, Vector3(3.4, 2.4, 0.7), Vector3(0, 1.0, -0.2), metal)
	Kit.box(r2, Vector3(0.4, 6, 0.4), Vector3(-1.9, 2.4, -0.4), metal)
	for i in 3:
		var d := Node3D.new()
		d.position = Vector3((i - 1) * 1.05, 1.45, 0.17)
		r2.add_child(d)
		Kit.cyl(d, 0.42, 0.42, 0.08, Vector3.ZERO, Kit.mat(Color(0.07, 0.07, 0.08)), false, Vector3(PI / 2, 0, 0))
		for k in i + 1:
			Kit.box(d, Vector3(0.05, 0.16, 0.05), Vector3((k - i * 0.5) * 0.12, -0.62, 0.0), amber, false)
		Kit.use(d, Vector3(0.95, 1.1, 0.5), Vector3.ZERO, func(): return "Turn the dial" if stage == 1 else ("No power" if stage == 0 else ""), _dial.bind(i))
		dial_nodes.append([d, _glyph(d, dials[i], amber), amber])
		dial_nodes[i][1].position.z = 0.07
	var spots := [Vector2(24, 44), Vector2(18, 4), Vector2(70, 8)]
	for i in 3:
		var s := Node3D.new()
		s.position = ground(spots[i].x, spots[i].y)
		var to: Vector2 = Vector2(48, 24) - spots[i]
		s.rotation.y = atan2(to.x, to.y)
		add_child(s)
		Kit.box(s, Vector3(1.5, 3.6, 0.6), Vector3(0, 1.4, 0), metal, true, Vector3(0.06, 0, 0.04 * (i - 1)))
		var gl := _glyph(s, ANSWER[i], amber, 1.7)
		gl.position = Vector3(0, 2.1, 0.46)
		_glyph(s, ANSWER[i], amber, 1.7).position = Vector3(0, 2.1, -0.46)
		for k in i + 1:
			Kit.box(s, Vector3(0.08, 0.3, 0.06), Vector3((k - i * 0.5) * 0.22, 1.05, 0.4), amber, false)
			Kit.box(s, Vector3(0.08, 0.3, 0.06), Vector3((k - i * 0.5) * 0.22, 1.05, -0.4), amber, false)
		Kit.lamp(s, Vector3(0, 2, 1.4), Color(1, 0.65, 0.25), 1.2, 5.0)

	# four levers at the roots of the ridges, all running to the middle
	for i in 4:
		var x: float = FINGERS[i][0]
		_cable([Vector2(x, -42), Vector2(x * 0.35, -20), Vector2(x * 0.05, -3)])
		var lv := Node3D.new()
		lv.position = ground(x, -43)
		add_child(lv)
		Kit.box(lv, Vector3(1.2, 1.2, 0.8), Vector3(0, 0.4, 0), metal)
		var arm := Node3D.new()
		arm.position = Vector3(0, 0.95, 0)
		arm.rotation.x = -0.7
		lv.add_child(arm)
		Kit.box(arm, Vector3(0.1, 1.1, 0.1), Vector3(0, 0.55, 0), metal, false)
		var knob := Kit.mat(Color(1.0, 0.55, 0.15), 0.5, 0, 1.2)
		Kit.ball(arm, 0.15, Vector3(0, 1.1, 0), knob)
		Kit.lamp(lv, Vector3(0, 2.2, 0.6), Color(1, 0.6, 0.2), 1.0, 5.0)
		Kit.use(lv, Vector3(1.6, 2.2, 1.6), Vector3(0, 1.1, 0),
			func(): return "" if levers[i] or stage > 2 else ("Pull the lever" if stage == 2 else "It won't move. No power"), _lever.bind(i, arm))
	# the middle
	var h := Node3D.new()
	h.position = ground(0, 0)
	add_child(h)
	heart_mat = Kit.mat(Color(1.0, 0.5, 0.15), 0.3, 0, 0.1)
	Kit.cyl(h, 3.2, 3.8, 1.0, Vector3(0, 0.0, 0), metal)
	Kit.cyl(h, 1.5, 1.5, 0.3, Vector3(0, 0.55, 0), heart_mat, false)
	Kit.use(h, Vector3(7.8, 1.6, 7.8), Vector3(0, 0.5, 0), func(): return "" if stage != 3 or waking else "Press your hand to it", _wake)

	Kit.note(self, ground(3.4, 196, 1.2), PI * 0.12, "FIELD BOOK, PAGE 9", "Fog again. I have paced out this ridge and it is the same width for two hundred metres.\n\nRidges aren't.")
	Kit.note(self, ground(-3.5, 92, 1.2), PI * 0.1, "FIELD BOOK, PAGE 14", "The ground is warm. I lay down to listen and heard one low knock, then nothing.\n\nEleven seconds later, another.")
	Kit.note(self, ground(-9, 14, 1.2), PI * 0.2, "FIELD BOOK, PAGE 22", "Four long hills to the north, side by side. One short one to the east, set apart.\n\nI have drawn the map three times now. I don't want to say what it looks like.")
	for q in [Vector2(3.4, 196), Vector2(-3.5, 92), Vector2(-9, 14)]:
		Kit.box(self, Vector3(0.08, 1.4, 0.08), ground(q.x, q.y, 0.5) - Vector3(0, 0, 0.08), Kit.mat(Color(0.25, 0.2, 0.15)), false)

func _pulse() -> void:
	Sfx.play("thump", 2.0)
	player.shake(0.4)

func _fit_cell() -> void:
	if not has_cell or stage > 0: return
	has_cell = false
	stage = 1
	cell.reparent(self, false)
	cell.scale = Vector3.ONE * 1.2
	cell.rotation = Vector3.ZERO
	cell.position = ground(0, 150, 1.7)
	Sfx.play("unlock", -3.0)
	_pulse()
	_light_line(0); _light_line(1)
	fog_target = 0.026
	player.respawn = ground(0, 140, 0.3)
	await get_tree().create_timer(2.5, false).timeout
	HUD.now("The fog is thinner. The cable goes on.")

func _dial(i: int) -> void:
	if stage != 1: return
	dials[i] = (dials[i] + 1) % 4
	var d: Array = dial_nodes[i]
	d[1].queue_free()
	d[1] = _glyph(d[0], dials[i], d[2])
	d[1].position.z = 0.07
	Sfx.play("click", -4.0, 0.9 + 0.1 * i)
	if dials == ANSWER:
		stage = 2
		Sfx.play("unlock", -3.0)
		fog_target = 0.0105
		player.respawn = ground(20, 20, 0.3)
		for k in 3:
			_pulse()
			await get_tree().create_timer(1.1, false).timeout
		HUD.now("Four ridges to the north. All the same.")

func _lever(i: int, arm: Node3D) -> void:
	if stage != 2 or levers[i]: return
	levers[i] = true
	create_tween().tween_property(arm, "rotation:x", 0.7, 0.4).set_trans(Tween.TRANS_BACK)
	Sfx.play("clang", -10.0, 1.3)
	_light_line(2 + i)
	await get_tree().create_timer(0.7, false).timeout
	# the ridge answers
	Sfx.play("groan", -3.0, 0.9 + 0.08 * i)
	Sfx.play("rumble", -3.0)
	player.shake(0.7)
	var f: Array = fingers[i]
	var tw := create_tween()
	tw.tween_property(f[0], "rotation:x", 0.09, 1.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(f[1], "rotation:x", 0.2, 1.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(f[1], "rotation:x", 0.05, 2.2).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(f[0], "rotation:x", 0.02, 2.2).set_trans(Tween.TRANS_SINE)
	var n := levers.count(true)
	if n == 1 and stage == 2: HUD.now("...The hill moved.")
	if n == 4:
		stage = 3
		create_tween().tween_property(heart_mat, "emission_energy_multiplier", 3.0, 3.0)
		await get_tree().create_timer(3.0, false).timeout
		HUD.now("Everything runs to the middle.")

# ---------------------------------------------------------------- the giant

func _giant() -> void:
	head = Node3D.new()
	head.position = Vector3(-335, LIFT + 122, -70)
	head.scale = Vector3.ONE * 1.3
	world.add_child(head)
	var to := Vector3(335, 0, 70)
	head.rotation.y = atan2(to.x, to.z)
	var skin := _over(9.0)
	skin.set_shader_parameter("line", 0.6)
	var plate := Kit.stone(Color(0.36, 0.36, 0.36), 0.012, 0.6, 0.4, false, Vector2(26, 16), 0.7, 0.9)
	var dark := Kit.mat(Color(0.03, 0.03, 0.035), 0.9)
	var b := Batch.new()
	var ball := func(r: Vector3, p: Vector3, m: Material):
		var s := SphereMesh.new()
		s.radius = 1; s.height = 2; s.radial_segments = 64; s.rings = 32
		b.add(s, Transform3D(Basis.from_scale(r), p), m)
	ball.call(Vector3(128, 142, 106), Vector3(0, 22, -46), skin)      # cranium
	ball.call(Vector3(100, 112, 78), Vector3(0, -44, -20), plate)       # lower face
	for k in 9: # brow, built from overlapping plates that follow the skull
		var ba := (k - 4) * 0.2
		b.box(Vector3(30, 20 + 5 * (k % 2), 40), Vector3(sin(ba) * 104, 76 - absf(ba) * 18, cos(ba) * 104 - 18), skin if k % 3 == 1 else plate, Vector3(-0.3, ba, 0))
	for sx in [-1.0, 1.0]:
		b.box(Vector3(30, 116, 50), Vector3(76 * sx, -34, 54), plate, Vector3(0, 0.42 * sx, 0.08 * sx))
		b.cyl(40, 46, 34, Vector3(132 * sx, 6, -30), plate, Vector3(0, 0, PI / 2), 32)
		b.cyl(17, 17, 60, Vector3(132 * sx, 6, -30), dark, Vector3(0, 0, PI / 2), 24)
		b.cyl(13, 15, 190, Vector3(52 * sx, -190, -20), plate, Vector3(0, 0, 0.12 * sx), 20)
	b.box(Vector3(104, 42, 74), Vector3(0, -112, 54), plate, Vector3(0.2, 0, 0))   # jaw
	for i in 7:
		b.box(Vector3(5, 26, 5), Vector3((i - 3) * 13, -106, 94), dark, Vector3(0.2, 0, 0))
	b.cyl(62, 62, 60, Vector3(0, 2, 62), plate, Vector3(PI / 2, 0, 0), 64)       # eye housing
	b.cyl(50, 50, 62, Vector3(0, 2, 62.5), dark, Vector3(PI / 2, 0, 0), 64)
	Kit.shape(head, b.commit(), Vector3.ZERO, null)
	# eye
	iris_mat = Kit.mat(Color(1.0, 0.68, 0.3), 1, 0, 0.1)
	iris = Node3D.new()
	iris.position = Vector3(0, 2, 95)
	head.add_child(iris)
	Kit.cyl(iris, 30, 30, 2, Vector3.ZERO, iris_mat, false, Vector3(PI / 2, 0, 0))
	Kit.cyl(iris, 11, 11, 2.6, Vector3.ZERO, dark, false, Vector3(PI / 2, 0, 0))
	for i in 24:
		var a := i * TAU / 24
		Kit.box(iris, Vector3(1.4, 17, 0.8), Vector3(cos(a) * 21, sin(a) * 21, 1.2), dark, false, Vector3(0, 0, a - PI / 2))
	for s in [1.0, -1.0]:
		# half-disc shutters that slide apart
		var lid := Node3D.new()
		lid.position = Vector3(0, 2 + s * 54, 98) # hinged at the rim, folds away as it opens
		head.add_child(lid)
		var lb := Batch.new()
		for k in 13:
			var y := (k + 0.5) * 4.0
			lb.box(Vector3(2.0 * sqrt(maxf(0.0, 52.0 * 52.0 - y * y)), 4.1, 4 + (k % 2)), Vector3(0, (y - 54) * s, 0), plate)
		Kit.shape(lid, lb.commit(), Vector3.ZERO, null)
		lids.append([lid, s])
	eye_light = Kit.lamp(head, Vector3(0, 0, 170), Color(1, 0.72, 0.4), 0.0, 420.0)
	# growth on the head
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 130:
		var u := rng.randf_range(0.0, 0.62)
		var a := rng.randf() * TAU
		var d := Vector3(cos(a) * u, sqrt(1.0 - u * u), sin(a) * u)
		var t := _tree(rng.randf_range(1.6, 3.2))
		t.position = Vector3(d.x * 128, 22 + d.y * 142 - 1.5, d.z * 106 - 46)
		head.add_child(t)
	# shoulders, chest and the arm we are standing at the end of
	var bb := Batch.new()
	var f := head.basis.orthonormalized()
	var hp := head.position
	var sp := func(r: Vector3, p: Vector3, m: Material):
		var s := SphereMesh.new()
		s.radius = 1; s.height = 2; s.radial_segments = 48; s.rings = 24
		bb.add(s, Transform3D(f * Basis.from_scale(r), hp + f * p), m)
	sp.call(Vector3(330, 130, 170), Vector3(0, -330, -60), skin)
	sp.call(Vector3(120, 120, 120), Vector3(-330, -330, -40), skin)
	sp.call(Vector3(120, 120, 120), Vector3(330, -330, -40), skin)
	sp.call(Vector3(280, 330, 150), Vector3(0, -600, -70), plate)
	var sh := hp + f * Vector3(330, -330, -40)
	var elbow := Vector3(0, -60, 420)
	_limb(bb, sh, elbow, 85, 62, skin)
	Kit.shape(world, bb.commit(), Vector3.ZERO, null)
	# far mountains above the cloud
	var mm := Batch.new()
	var rock := Kit.mat(Color(0.3, 0.36, 0.44))
	for i in 26:
		var a := i * TAU / 26 + 0.1
		var r := 2600.0 + 500 * sin(i * 2.1)
		mm.cyl(10, 420 + 130 * sin(i * 3.3), 560 + 220 * sin(i * 1.7), Vector3(cos(a) * r, CLOUD_Y + 60, sin(a) * r), rock, Vector3(0, i, 0), 7)
	Kit.shape(world, mm.commit(), Vector3.ZERO, null)

func _limb(b: Batch, p: Vector3, q: Vector3, r0: float, r1: float, m: Material) -> void:
	var y := (p - q).normalized()
	var x := y.cross(Vector3.FORWARD).normalized()
	var c := CylinderMesh.new()
	c.top_radius = r0; c.bottom_radius = r1; c.height = p.distance_to(q); c.radial_segments = 32
	b.add(c, Transform3D(Basis(x, y, x.cross(y)), (p + q) / 2), m)

func _sky() -> void:
	env = Kit.environment(self)
	sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.25, 0.45, 0.72)
	sky.sky_horizon_color = Color(0.82, 0.86, 0.88)
	sky.ground_horizon_color = Color(0.82, 0.86, 0.88)
	sky.ground_bottom_color = Color(0.6, 0.66, 0.7)
	sky.sky_curve = 0.2
	var s := Sky.new()
	s.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.8, 0.86)
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color(0.68, 0.74, 0.76)
	env.fog_density = fog_target
	env.fog_sky_affect = 1.0
	env.fog_sun_scatter = 0.1
	var l := Kit.sun(self, Vector3(-0.75, -0.62, -0.25), Color(1.0, 0.92, 0.78), 1.5, 700.0)
	l.name = "Sun"

# ---------------------------------------------------------------- waking

func _process(dt: float) -> void:
	env.fog_density = lerpf(env.fog_density, fog_target, 1.0 - exp(-dt * fog_speed))
	if stage >= 1 and not waking:
		beat += dt
		if beat > [11.0, 11.0, 8.0, 4.0][stage]:
			beat = 0.0
			Sfx.play("thump", -7.0 + stage * 2.0)
			player.shake(0.12 + 0.05 * stage)

func _open_lids(v: float) -> void:
	for l in lids: l[0].scale.y = 1.0 - v

func _wake() -> void:
	if stage != 3 or waking: return
	waking = true
	player.respawn = ground(6, 6, 0.4)
	for i in 5:
		_pulse()
		await get_tree().create_timer(1.0 - i * 0.14, false).timeout
	Sfx.play("rumble", 2.0); Sfx.play("groan", 2.0, 0.7)
	player.shake(1.0)
	Sfx.loop("wind", -5.0, 5.0)
	Sfx.loop("drone_fog", -60.0, 6.0)
	# rise: the rest of the world sinks away
	var tw := create_tween()
	tw.tween_property(world, "position:y", -LIFT, 24.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 4:
		var f: Array = fingers[i]
		var t2 := create_tween().set_parallel()
		t2.tween_property(f[0], "rotation:x", 0.34 + 0.05 * (i % 2), 20.0).set_trans(Tween.TRANS_SINE).set_delay(1.0 + i * 0.6)
		t2.tween_property(f[1], "rotation:x", 0.62, 20.0).set_trans(Tween.TRANS_SINE).set_delay(1.4 + i * 0.6)
	fog_speed = 0.7
	fog_target = 0.012
	# into the cloud
	await get_tree().create_timer(6.0, false).timeout
	fog_target = 0.07
	Sfx.play("rumble", -2.0)
	# and out above it
	await get_tree().create_timer(4.6, false).timeout
	Sfx.play("awe_sleeper", 1.0)
	fog_speed = 0.8
	fog_target = 0.00035
	var t3 := create_tween().set_parallel()
	t3.tween_property(env, "fog_sky_affect", 0.0, 6.0)
	t3.tween_property(env, "ambient_light_energy", 0.45, 6.0)
	t3.tween_property(get_node("Sun"), "light_energy", 2.6, 6.0)
	await tw.finished
	Sfx.play("boom", -4.0)
	player.shake(0.6)
	await get_tree().create_timer(3.0, false).timeout
	# the eye
	Sfx.play("groan", 3.0, 0.6)
	player.shake(0.5)
	var t4 := create_tween()
	t4.tween_method(_open_lids, 0.0, 0.86, 5.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	t4.parallel().tween_property(iris_mat, "emission_energy_multiplier", 4.0, 4.0)
	t4.parallel().tween_property(eye_light, "light_energy", 14.0, 5.0)
	t4.tween_interval(1.2)
	t4.tween_property(iris, "scale", Vector3(0.8, 0.8, 1), 1.2).set_trans(Tween.TRANS_SINE)
	t4.tween_property(head, "rotation:z", 0.11, 4.0).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(9.0, false).timeout
	HUD.now("...", 2.5)
	HUD.say("How long?", 4.0)
	await get_tree().create_timer(10.0, false).timeout
	HUD.end_card("The Sleeper", "End of prototype.\n\nWhen did you know it was a hand?", Color(0.05, 0.06, 0.07))
