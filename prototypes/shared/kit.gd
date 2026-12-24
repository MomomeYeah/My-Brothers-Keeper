class_name Kit
## Small helpers for building greybox worlds in code.
## Collision layers: 1 solid | 2 interactable | 4 mirror (beam only) | 8 player-only blocker

static var _noise: NoiseTexture2D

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

static func box(parent: Node3D, size: Vector3, pos: Vector3, m: Material, solid := true, rot := Vector3.ZERO) -> Node3D:
	var bm := BoxMesh.new()
	bm.size = size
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

static func ball(parent: Node3D, r: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r; sm.height = r * 2.0
	return shape(parent, sm, pos, m) as MeshInstance3D

## Invisible hit-box the player can look at. `prompt` returns the text ("" = inactive).
static func use(parent: Node3D, size: Vector3, pos: Vector3, prompt: Callable, act: Callable, alt := Callable()) -> StaticBody3D:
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
	parent.add_child(b)
	return b

static func note(parent: Node3D, pos: Vector3, rot_y: float, title: String, body: String, m: Material = null) -> StaticBody3D:
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation.y = rot_y
	parent.add_child(holder)
	box(holder, Vector3(0.5, 0.65, 0.05), Vector3.ZERO, m if m else mat(Color(0.75, 0.68, 0.5), 0.8), false)
	for i in 5:
		box(holder, Vector3(0.34 - 0.05 * (i % 2), 0.025, 0.01), Vector3(-0.02, 0.18 - i * 0.08, 0.028), mat(Color(0.2, 0.17, 0.12)), false)
	return use(holder, Vector3(0.7, 0.85, 0.3), Vector3.ZERO, func(): return "Read", func(): HUD.note(title, body))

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
	l.directional_shadow_split_1 = 0.03
	l.directional_shadow_split_2 = 0.12
	l.directional_shadow_split_3 = 0.4
	l.shadow_normal_bias = 1.0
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
