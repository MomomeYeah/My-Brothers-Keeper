class_name Ground
## Building land in code, for the two act three tests: meshes from a height function, and what stands on them.

static var _n: FastNoiseLite
static var _tex: NoiseTexture2D
static var _tree: ArrayMesh
static var _tuft: ArrayMesh

static func noise(x: float, z: float) -> float:
	if _n == null:
		_n = FastNoiseLite.new()
		_n.frequency = 0.02; _n.fractal_octaves = 4; _n.seed = 23
	return _n.get_noise_2d(x, z)

static func noise3(p: Vector3) -> float:
	noise(0, 0)
	return _n.get_noise_3dv(p)

static func tex() -> NoiseTexture2D:
	if _tex == null:
		var n := FastNoiseLite.new()
		n.frequency = 0.012; n.fractal_octaves = 5
		_tex = NoiseTexture2D.new()
		_tex.width = 512; _tex.height = 512; _tex.seamless = true; _tex.generate_mipmaps = true
		_tex.noise = n
	return _tex

static func shader(path: String, set := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://head/%s.gdshader" % path)
	m.set_shader_parameter("noise", tex())
	for k in set: m.set_shader_parameter(k, set[k])
	return m

## A w by h sheet. f(i, j) gives each place; paint(i, j) its colour. `wrap`: the first and last columns are the same line.
static func grid(w: int, h: int, f: Callable, paint := Callable(), wrap := false) -> ArrayMesh:
	var v := PackedVector3Array(); var col := PackedColorArray(); var idx := PackedInt32Array()
	v.resize(w * h); col.resize(w * h); idx.resize((w - 1) * (h - 1) * 6)
	for j in h:
		for i in w:
			v[j * w + i] = f.call(i, j)
			col[j * w + i] = paint.call(i, j) if paint.is_valid() else Color(0, 0, 0)
	var k := 0
	var nn := PackedVector3Array(); nn.resize(w * h)
	for j in h - 1:
		for i in w - 1:
			var a := j * w + i
			for t in [[a, a + 1, a + w], [a + 1, a + w + 1, a + w]]:
				var c := (v[t[2]] - v[t[0]]).cross(v[t[1]] - v[t[0]])
				for q in 3:
					idx[k] = t[q]; k += 1
					nn[t[q]] += c
	if wrap:
		for j in h:
			var s := nn[j * w] + nn[j * w + w - 1]
			nn[j * w] = s; nn[j * w + w - 1] = s
	for q in nn.size(): nn[q] = nn[q].normalized()
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am

static func polar(r: float, a: float, y := 0.0) -> Vector3: return Vector3(r * sin(a), y, r * cos(a))

static func show(parent: Node3D, mesh: Mesh, m: Material, solid: CollisionObject3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = m
	parent.add_child(mi)
	if solid:
		var cs := CollisionShape3D.new()
		cs.shape = mesh.create_trimesh_shape()
		solid.add_child(cs)
	return mi

## Land from an inner edge out to the edge of the head, then the side of the head going down. inner(angle) is a distance.
## The head is an oval, `wide` and `long` from the middle to its edge.
static func edge(a: float, wide: float, long: float) -> float:
	return wide * long / sqrt(pow(long * sin(a), 2.0) + pow(wide * cos(a), 2.0))

static func rim(parent: Node3D, inner: Callable, wide: float, long: float, height: Callable, paint: Callable, m: Material) -> void:
	var b := StaticBody3D.new()
	parent.add_child(b)
	var w := 721; var h := 64
	var at := func(i: int, j: int) -> Vector3:
		var a := (i % (w - 1)) * TAU / (w - 1)
		var r: float = lerpf(inner.call(a), edge(a, wide, long), float(j) / (h - 1))
		return polar(r, a)
	var top := grid(w, h, func(i: int, j: int):
		var p: Vector3 = at.call(i, j)
		p.y = height.call(p.x, p.z)
		return p, func(i: int, j: int):
			var p: Vector3 = at.call(i, j)
			return paint.call(p.x, p.z), true)
	var mi := show(b, top, m, b)
	for q in ["channel", "on", "half_way"]: mi.set_instance_shader_parameter(q, 1.0)
	# the side of the head: cheek, jaw and plates, going down into the cloud
	show(b, grid(361, 40, func(i: int, j: int):
		var a := (i % 360) * TAU / 360
		var t := j / 39.0
		var r := edge(a, wide, long)
		var p := polar(r, a)
		var y: float = height.call(p.x, p.z)
		var out := 1.0 + 0.10 * sin(t * PI * 0.8) - 0.34 * t * t
		p = polar(r * out + 9.0 * noise3(Vector3(p.x * 0.5, t * 200.0, p.z * 0.5)) * minf(1.0, t * 8.0), a)
		return Vector3(p.x, y - 430.0 * t, p.z), Callable(), true), m, b)
	# the inside of the hole
	show(b, grid(361, 14, func(i: int, j: int):
		var a := (i % 360) * TAU / 360
		var p := polar(inner.call(a), a)
		return Vector3(p.x, lerpf(height.call(p.x, p.z), -320.0, 1.0 - j / 13.0), p.z), Callable(), true), m, b)
	# ears: great iron drums
	for s: float in [-1.0, 1.0]:
		for k in 3:
			Kit.cyl(b, 62.0 - k * 17, 66.0 - k * 17, 20.0, Vector3(s * (wide + 10 + k * 15), -75, -10), Kit.stone(Color(0.33, 0.32, 0.31), 0.02, 0.6, 0.5, true, Vector2(12, 6), 0.15, 0.8), true, Vector3(0, 0, PI / 2))

static func tree_mesh() -> ArrayMesh:
	if _tree == null:
		var b := Batch.new()
		var bark := Kit.mat(Color(0.2, 0.15, 0.11)); var leaf := Kit.mat(Color(0.12, 0.2, 0.11)); var leaf2 := Kit.mat(Color(0.17, 0.26, 0.12))
		b.cyl(0.12, 0.24, 3, Vector3(0, 1.0, 0), bark, Vector3.ZERO, 7)
		for i in 5: b.cyl(0.05, 1.75 - i * 0.3, 1.9, Vector3(0.05 * (i % 2), 2.0 + i * 1.0, 0), leaf if i % 2 else leaf2, Vector3(0.04, i * 0.7, 0), 9)
		_tree = b.commit()
	return _tree

static func many(parent: Node3D, mesh: Mesh, at: Array, m: Material = null, shade := true) -> void:
	if at.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh; mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_custom_data(i, Color(fmod(i * 0.618, 1.0), 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if m: mi.material_override = m
	if not shade: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

static func grass(parent: Node3D, at: Array) -> void:
	if _tuft == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 5:
			var a := k * 2.4
			var o := Vector3(cos(a * 1.7), 0, sin(a * 1.7)) * 0.16
			var d := Vector3(cos(a), 0, sin(a)) * 0.032
			for q in [[o - d, 0.0], [o * 2.0 + Vector3(0, 0.36 + 0.07 * (k % 3), 0), 1.0], [o + d, 0.0]]:
				st.set_uv(Vector2(0, q[1])); st.set_normal(Vector3.UP); st.add_vertex(q[0])
		_tuft = st.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://sleeper/blade.gdshader")
	many(parent, _tuft, at, m, false)

static func stand(p: Vector3, turn: float, s: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * s), p)

## What is left of a building: a few broken walls and a doorway. Solid.
static func ruin(parent: Node3D, at: Vector3, turn: float, s: float, seed_: int) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = seed_
	var n := Node3D.new()
	n.position = at; n.rotation.y = turn
	parent.add_child(n)
	var m := Kit.stone(Color(0.62, 0.58, 0.5), 0.12, 0.95, 0.0, false, Vector2(1.2, 0.6), 0.05, 0.7)
	for k in 4:
		var side := Basis(Vector3.UP, k * PI / 2)
		for q in 4:
			if k == 0 and q in [1, 2]: continue
			var h := s * rng.randf_range(0.35, 1.5)
			Kit.box(n, Vector3(s * 0.5, h + 1.5, 0.5), side * Vector3((q - 1.5) * s * 0.5, h * 0.5 - 0.75, s), m, true, Vector3(0, k * PI / 2, 0))
	for x in [-0.5, 0.5]: Kit.box(n, Vector3(0.6, s * 1.5 + 1.5, 0.7), Vector3(x * s, s * 0.75 - 0.75, s), m)
	Kit.box(n, Vector3(s * 1.0 + 1.2, 0.6, 0.8), Vector3(0, s * 1.5, s), m)

## A shaft of light over something worth walking to.
static func shaft(parent: Node3D, at: Vector3, r: float, h: float, c: Color, power := 0.5) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r; cm.bottom_radius = r; cm.height = h; cm.cap_top = false; cm.cap_bottom = false
	var mi := MeshInstance3D.new()
	mi.mesh = cm; mi.position = at + Vector3(0, h * 0.5, 0)
	mi.material_override = shader("glow", {"color": c, "power": power})
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

const AMBER := Color(1.0, 0.55, 0.15)          # something to pick up
const BLUE := Color(0.3, 0.7, 1.0)             # a table
const WHITE := Color(1.0, 0.92, 0.75)          # the last thing to do

## A tall beam over somewhere worth going. It starts out dark: light it with beam_to.
static func beacon(parent: Node3D, at: Vector3, c: Color, r := 1.6, h := 190.0) -> ShaderMaterial:
	var m: ShaderMaterial = shaft(parent, at, r, h, c, 0.0).material_override
	m.set_shader_parameter("near", 26.0)
	return m

static func beam_to(parent: Node, m: ShaderMaterial, power: float) -> void:
	var now: float = m.get_shader_parameter("power")
	if absf(now - power) > 0.001: parent.create_tween().tween_method(func(v: float): m.set_shader_parameter("power", v), now, power, 1.2)

## One of the missing pieces. Its beam is the meta "beam". take() is called when it is picked up.
static func piece(parent: Node3D, at: Vector3, player: Callable, take: Callable) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	var iron := Kit.mat(Color(0.25, 0.25, 0.27), 0.5, 0.6)
	Kit.cyl(n, 0.9, 1.1, 0.8, Vector3(0, 0.2, 0), iron)
	var lit := shard(n, Vector3(0, 1.25, 0), 1.0)
	n.set_meta("beam", beacon(n, Vector3.ZERO, AMBER, 2.6))
	n.set_meta("got", false)
	Kit.use(n, Vector3(2.2, 2.6, 2.2), Vector3(0, 1.1, 0), func(): return "" if n.get_meta("got") else "Take the piece", func():
		if n.get_meta("got"): return
		n.set_meta("got", true)
		lit.queue_free(); beam_to(n, n.get_meta("beam"), 0.0)
		Sfx.play("chime", -6.0)
		var held := shard(player.call().hand, Vector3(0, 0, 0.1), 0.35)
		take.call(held))
	return n

static func shard(parent: Node3D, at: Vector3, s: float) -> Node3D:
	var n := Node3D.new()
	n.position = at; n.scale = Vector3.ONE * s
	parent.add_child(n)
	var g := Kit.mat(Color(1.0, 0.62, 0.22), 0.4, 0, 2.6)
	Kit.cyl(n, 0.0, 0.42, 0.5, Vector3(0, 0.25, 0), g, false)
	Kit.cyl(n, 0.42, 0.0, 0.5, Vector3(0, -0.25, 0), g, false)
	Kit.cyl(n, 0.5, 0.5, 0.07, Vector3.ZERO, Kit.mat(Color(0.2, 0.2, 0.22), 0.5, 0.6), false)
	return n
