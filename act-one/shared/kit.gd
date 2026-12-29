class_name Kit
## Small helpers for building greybox worlds in code.
## Collision layers: 1 solid | 2 interactable | 4 mirror (beam only) | 8 player-only blocker

static var _noise: NoiseTexture2D
static var _paper: ArrayMesh
static var _board: ShaderMaterial

static func mat(c: Color, rough := 0.9, metal := 0.0, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	return m

static func stone(c: Color, tile := 0.15, rough := 0.92, metal := 0.0, world := true, block := Vector2.ZERO, seam := 0.02, contrast := 0.35) -> ShaderMaterial:
	if _noise == null:
		var n := FastNoiseLite.new()
		n.frequency = 0.012
		n.fractal_octaves = 6
		_noise = NoiseTexture2D.new()
		_noise.width = 512; _noise.height = 512
		_noise.seamless = true; _noise.generate_mipmaps = true
		_noise.noise = n
	var m := ShaderMaterial.new()
	m.shader = load("res://shared/stone.gdshader")
	for p in {"color": c, "noise": _noise, "tile": tile, "rough": rough, "metal": metal, "world": world, "block": block, "seam": seam, "contrast": contrast}.keys():
		m.set_shader_parameter(p, {"color": c, "noise": _noise, "tile": tile, "rough": rough, "metal": metal, "world": world, "block": block, "seam": seam, "contrast": contrast}[p])
	return m

static func shape(parent: Node3D, mesh: Mesh, pos: Vector3, m: Material, col: Shape3D = null, rot := Vector3.ZERO) -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	if col == null:
		mi.position = pos
		mi.rotation = rot
		parent.add_child(mi)
		return mi
	var b := StaticBody3D.new()
	b.position = pos
	b.rotation = rot
	var cs := CollisionShape3D.new()
	cs.shape = col
	b.add_child(cs)
	b.add_child(mi)
	parent.add_child(b)
	return b

## No two boxes end up with a face in exactly the same plane, which is what makes surfaces flicker.
static var _count := 0
static func proud(s: Vector3) -> Vector3:
	_count += 1
	return s if minf(s.x, minf(s.y, s.z)) < 0.1 else s + Vector3.ONE * 0.0016 * (1 + _count % 16)

static func box(parent: Node3D, size: Vector3, pos: Vector3, m: Material, solid := true, rot := Vector3.ZERO) -> Node3D:
	var bm: Mesh
	if Batch.bevel: bm = Batch.slab(proud(size))
	else: bm = BoxMesh.new(); bm.size = proud(size)
	var s: BoxShape3D = null
	if solid:
		s = BoxShape3D.new()
		s.size = size
	return shape(parent, bm, pos, m, s, rot)

## Box given by its two corners, which is much easier to reason about for walls.
static func wall(parent: Node3D, a: Vector3, b: Vector3, m: Material, solid := true) -> Node3D:
	return box(parent, (b - a).abs(), (a + b) * 0.5, m, solid)

static func cyl(parent: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, m: Material, solid := true, rot := Vector3.ZERO) -> Node3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h
	cm.radial_segments = 48
	var s: CylinderShape3D = null
	if solid:
		s = CylinderShape3D.new()
		s.radius = maxf(r_top, r_bot); s.height = h
	return shape(parent, cm, pos, m, s, rot)

## A round bar bent along a path. `r` is its thickness, or one thickness per point.
static func tube(q: PackedVector3Array, r, sides := 20) -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	var side := Vector3.ZERO
	for i in q.size():
		var t := (q[mini(i + 1, q.size() - 1)] - q[maxi(i - 1, 0)]).normalized()
		side = t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized() if i == 0 else (side - t * side.dot(t)).normalized()
		var thick: float = r[i] if r is Array else r
		for j in sides:
			var d := side.rotated(t, j * TAU / sides)
			v.append(q[i] + d * thick); n.append(d)
			if i < q.size() - 1:
				var a := i * sides + j
				var b := i * sides + (j + 1) % sides
				idx.append_array([a, a + sides, b, b, a + sides, b + sides])
	for end in [0, q.size() - 1]:            # closed at both ends
		var out := (q[end] - q[1 if end == 0 else end - 1]).normalized()
		var c := v.size()
		for j in sides: v.append(v[end * sides + j]); n.append(out)
		for j in range(1, sides - 1): idx.append_array([c, c + j, c + j + 1] if end == 0 else [c, c + j + 1, c + j])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am

static func ball(parent: Node3D, r: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r; sm.height = r * 2.0
	return shape(parent, sm, pos, m) as MeshInstance3D

## Invisible hit-box the player can look at. `prompt` returns the text ("" = inactive).
static func use(parent: Node3D, size: Vector3, pos: Vector3, prompt: Callable, act: Callable, alt := Callable(), alt_prompt := Callable()) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 2
	b.collision_mask = 0
	b.position = pos
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	cs.shape = s
	b.add_child(cs)
	b.set_meta("prompt", prompt)
	b.set_meta("act", act)
	if alt.is_valid():
		b.set_meta("alt", alt)
		b.set_meta("alt_prompt", alt_prompt)
	parent.add_child(b)
	return b

static func note(parent: Node3D, pos: Vector3, rot_y: float, title: String, body: String, m: Material = null) -> StaticBody3D:
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation.y = rot_y
	parent.add_child(holder)
	if _paper == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 8:
			for i in 6:
				for o in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
					var u := Vector2((i + o[0]) / 6.0, (j + o[1]) / 8.0)
					var c := pow(absf(u.x - 0.5) * 2.0, 3.0) * 0.03 + pow(u.y, 5.0) * 0.05        # it curls away from the wall
					st.set_uv(u); st.add_vertex(Vector3((u.x - 0.5) * 0.5, (0.5 - u.y) * 0.65, c))
		st.generate_normals(); st.generate_tangents()
		_paper = st.commit()
		var pm := StandardMaterial3D.new()
		pm.albedo_texture = load("res://assets/baked/page.png"); pm.albedo_color = Color(1.35, 1.38, 1.42)      # paler than any wall it hangs on
		pm.emission_enabled = true; pm.emission_texture = pm.albedo_texture; pm.emission_energy_multiplier = 0.12; pm.roughness = 0.9; pm.cull_mode = BaseMaterial3D.CULL_DISABLED
		_paper.surface_set_material(0, pm)
		_board = stone(Color(0.13, 0.085, 0.055), 0.9, 0.8, 0.0, false, Vector2.ZERO, 0.02, 0.9)
	# pinned to a dark board, so that it stands out from stone of any colour
	box(holder, Vector3(0.74, 0.9, 0.05), Vector3(0, 0, 0.0), _board, false)
	for s in [-1.0, 1.0]: box(holder, Vector3(0.8, 0.05, 0.075), Vector3(0, 0.45 * s, 0.006), _board, false)
	shape(holder, _paper, Vector3(0, 0, 0.034), m)
	cyl(holder, 0.018, 0.018, 0.03, Vector3(0, 0.29, 0.046), mat(Color(0.5, 0.36, 0.2), 0.4, 0.7), false, Vector3(PI / 2, 0, 0))
	return use(holder, Vector3(0.8, 0.95, 0.3), Vector3.ZERO, func(): return "Read", func(): HUD.note(title, body))

static func blocker(parent: Node3D, size: Vector3, pos: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 8
	b.position = pos
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	cs.shape = s
	b.add_child(cs)
	parent.add_child(b)
	return b

static func lamp(parent: Node3D, pos: Vector3, c: Color, energy: float, rng: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos; l.light_color = c; l.light_energy = energy
	l.omni_range = rng; l.shadow_enabled = shadow
	parent.add_child(l)
	return l

static func text(parent: Node3D, t: String, pos: Vector3, rot: Vector3, px: float, c: Color, size := 64) -> Label3D:
	var l := Label3D.new()
	l.text = t; l.position = pos; l.rotation = rot
	l.pixel_size = px; l.font_size = size; l.modulate = c
	l.outline_size = 0
	parent.add_child(l)
	return l

static func sun(parent: Node3D, dir: Vector3, c: Color, energy: float, dist: float) -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.basis = Basis.looking_at(dir.normalized())
	l.light_color = c; l.light_energy = energy
	l.shadow_enabled = true
	l.directional_shadow_max_distance = dist
	# each band is coarser than the last: small shadows, like a chimney on its wall, vanish in a band too coarse for them
	l.directional_shadow_split_1 = 60.0 / dist
	l.directional_shadow_split_2 = 110.0 / dist
	l.directional_shadow_split_3 = 230.0 / dist
	l.shadow_normal_bias = 0.4
	parent.add_child(l)
	return l

static func environment(parent: Node3D) -> Environment:
	var e := Environment.new()
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.ssao_enabled = true
	e.ssao_radius = 1.5
	e.glow_enabled = true
	e.glow_intensity = 0.7
	e.glow_bloom = 0.05
	e.glow_hdr_threshold = 1.1
	var w := WorldEnvironment.new()
	w.environment = e
	parent.add_child(w)
	return e

## A brass compass laid flat. North is -z, towards the ridges.
static func compass(parent: Node3D, pos: Vector3, r: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	var brass := mat(Color(0.8, 0.6, 0.3), 0.35, 0.6)
	var dark := mat(Color(0.12, 0.1, 0.08), 0.6)
	cyl(n, r, r, r * 0.02, Vector3.ZERO, dark, false)
	var tm := TorusMesh.new()
	tm.inner_radius = r * 0.94; tm.outer_radius = r; tm.rings = 64
	shape(n, tm, Vector3.ZERO, brass).scale.y = 0.4
	for k in 8:
		var a := k * PI / 4
		var l := r * (0.62 if k == 0 else (0.5 if k % 2 == 0 else 0.28))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.UP)
		for v in [Vector3(-l * 0.16, 0, 0), Vector3(0, 0, -l), Vector3(l * 0.16, 0, 0)]: st.add_vertex(v.rotated(Vector3.UP, -a) + Vector3(0, r * (0.02 + 0.003 * (k % 2)), 0))
		shape(n, st.commit(), Vector3.ZERO, brass)
	for q in [["N", 0, -1], ["E", 1, 0], ["S", 0, 1], ["W", -1, 0]]:
		text(n, q[0], Vector3(q[1], 0.03, q[2]) * r * Vector3(0.78, 1, 0.78), Vector3(-PI / 2, 0, 0), r * 0.0036, Color(0.95, 0.78, 0.45))
	return n
