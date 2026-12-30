class_name ActTwoLook extends Node3D
## The realistic look for act two, built from scanned surfaces (see assets/). F2 switches between it and the simple one at any time.
## Both show the same place and play the same: only surfaces, light, air and small details differ.
## What each kind of thing is made of: scan, metres to a tile, how much bigger the second layer is, the scan's average brightness,
## how much of its colour to keep, bumps, metal, roughness, rust, cloth, brightness
const KINDS := {
	"iron": ["blue_metal_plate", 2.6, 9.0, 0.0438, 0.12, 1.0, 0.72, 1.55, 0.75, 0.0, 1.0],
	"deck": ["metal_plate", 1.1, 11.0, 0.0364, 0.3, 1.1, 0.7, 0.85, 0.35, 0.0, 1.0],
	"shell": ["metal_plate_02", 5.0, 17.0, 0.072, 0.5, 1.3, 0.45, 1.05, 0.9, 0.0, 1.0],
	"worn": ["blue_metal_plate", 0.9, 9.0, 0.0438, 0.0, 0.8, 0.8, 1.2, 0.2, 0.0, 0.95],
	"bone": ["plaster_grey_04", 7.0, 13.0, 0.2766, 0.6, 1.5, 0.0, 0.95, 0.12, 0.0, 1.1],
	"mould": ["plaster_grey_04", 1.8, 7.0, 0.2766, 0.5, 1.2, 0.0, 1.0, 0.5, 0.0, 1.0],
	"cast": ["rust_coarse_01", 1.4, 5.0, 0.0656, 0.35, 1.0, 0.6, 0.75, 0.25, 0.0, 1.0],
	"cloth": ["hessian_380", 0.27, 9.0, 0.313, 0.5, 0.6, 0.0, 1.6, 0.0, 1.0, 0.85],
	"dark": ["hessian_380", 0.4, 9.0, 0.313, 0.2, 0.5, 0.0, 1.6, 0.0, 0.3, 1.0]}

var g                                                       # act_two.gd
var on := false
var built := false
var extra: Node3D                                           # everything that exists only in this look
var melts: Array = []
var plain: Array = []                                       # ordinary materials that get a surface: [material, rough, metal, colour]
var bulbs: Array = []                                       # [material, lamp, its brightness]
var shades: Array = []                                      # lamps that cast shadows
var robes: Array = []                                       # [multimesh, simple mesh, better mesh]
var sky: ShaderMaterial
var embers: GPUParticles3D
var motes: GPUParticles3D
var flick := 0.0
var haze := 0.0                                             # how thick the simple look's haze is

static func add(game: Node3D) -> ActTwoLook:
	var l := ActTwoLook.new()
	l.g = game
	game.add_child(l)
	l.use(Graphics.high())
	return l

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F2:
		if not built: Save.mark()          # building the realistic look here is as heavy as loading it
		use(not on)
		Graphics.choose("high" if on else "low")

static func _t(n: String, k: String) -> Texture2D: return load("res://act_two/assets/%s/%s.jpg" % [n, k])

# ------------------------------------------------------------ building it, the first time it is switched on

func _build() -> void:
	built = true
	extra = Node3D.new()
	add_child(extra)
	for m: ShaderMaterial in g.hall.mats:
		var k: Array = KINDS[m.get_meta("kind")]
		for q in [["tex_c", "diffuse"], ["tex_n", "nor_gl"], ["tex_a", "arm"]]: m.set_shader_parameter(q[0], _t(k[0], q[1]))
		m.set_shader_parameter("rust_c", _t("rust_coarse_01", "diffuse"))
		var names := ["size", "wide", "mean", "hue", "bump", "shine", "rough_by", "rust", "soft", "lift"]
		for i in names.size(): m.set_shader_parameter(names[i], k[i + 1])
		m.set_shader_parameter("broad", 0.0 if m.get_meta("kind") in ["deck", "cloth", "dark"] else 1.0)
	for m: ShaderMaterial in [g.heart_m, g.mini_m]:
		for q in [["tex_c", "diffuse"], ["tex_n", "nor_gl"], ["tex_a", "arm"]]: m.set_shader_parameter(q[0], _t("metal_plate_02", q[1]))
		m.set_shader_parameter("rust_c", _t("rust_coarse_01", "diffuse"))
	g.mini_m.set_shader_parameter("big", 0.4)
	_find()
	_fixtures()
	_glass()
	_air()
	_sky()
	for q in g.foundry.near: robes.append([q[0], q[0].mesh, _fine(q[1])])
	for mm in g.crowd.near_ones: robes.append([mm, mm.mesh, _fine("robe")])

## Every molten surface, and every ordinary material worth giving a surface to.
func _find() -> void:
	var seen := {}
	for n: GeometryInstance3D in g.find_children("*", "GeometryInstance3D", true, false):
		var ms := [n.material_override]
		if n is MeshInstance3D and n.mesh:
			for q in n.mesh.get_surface_count(): ms.append(n.mesh.surface_get_material(q))
		for m in ms:
			if m == null or seen.has(m): continue
			seen[m] = true
			if m is ShaderMaterial and m.shader.resource_path == "res://act_two/melt.gdshader":
				m.set_shader_parameter("tex_c", _t("metal_plate_02", "diffuse")); m.set_shader_parameter("tex_n", _t("metal_plate_02", "nor_gl"))
				melts.append(m)
			elif m is StandardMaterial3D and not m.emission_enabled and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED or m is StandardMaterial3D and m.metallic > 0.2:
				plain.append([m, m.roughness, m.metallic, m.albedo_color])

## The lamps over each platform have always been bare points of light. Here they come from somewhere: a caged bulb on a post at each corner.
func _fixtures() -> void:
	for d in g.decks_made:
		var on_: Node3D = d[0]; var p: Array = d[1]
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.9, 0.8, 0.65); glass.emission_enabled = true; glass.emission = Color(1, 0.72, 0.42); glass.emission_energy_multiplier = 0.0
		bulbs.append([glass, d[2][0], d[2][1]])
		var holder := Node3D.new()
		on_.add_child(holder); holder.add_to_group("fine")
		var b := Batch.new()
		var y := float(p[4])
		for x in [p[0], p[1]]:
			for z in [p[2], p[3]]:
				var at := Vector3(x, y, z)
				var inw := Vector3(signf((p[0] + p[1]) / 2.0 - x), 0, signf((p[2] + p[3]) / 2.0 - z))
				b.cyl(0.045, 0.055, 2.5, at + Vector3(0, 1.25, 0), g.hall.iron, Vector3.ZERO, 10)
				b.box(Vector3(0.26, 0.05, 0.26), at + Vector3(0, 0.03, 0), g.hall.iron)
				b.add(Chest.tube(PackedVector3Array([at + Vector3(0, 2.48, 0), at + Vector3(0, 2.62, 0) + inw * 0.14, at + Vector3(0, 2.6, 0) + inw * 0.3]), 0.035, 8), Transform3D.IDENTITY, g.hall.iron)
				var c := at + Vector3(0, 2.42, 0) + inw * 0.3
				b.cyl(0.07, 0.2, 0.14, c + Vector3(0, 0.13, 0), g.hall.iron, Vector3.ZERO, 16)
				var bulb := SphereMesh.new()
				bulb.radius = 0.085; bulb.height = 0.24; bulb.radial_segments = 14; bulb.rings = 8
				b.add(bulb, Transform3D(Basis.IDENTITY, c), glass)
				for j in 4: b.cyl(0.008, 0.008, 0.27, c + Vector3(sin(j * PI / 2) * 0.11, -0.03, cos(j * PI / 2) * 0.11), g.hall.iron, Vector3.ZERO, 5)
				b.cyl(0.115, 0.115, 0.014, c - Vector3(0, 0.16, 0), g.hall.iron, Vector3.ZERO, 14)
		var mi := Chest._node(b.commit())
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mi)

## The tanks have thick glass between their bars.
func _glass() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.86, 0.7, 0.07); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08; m.metallic_specular = 0.9; m.rim_enabled = true; m.rim = 0.6
	var c := CylinderMesh.new()
	c.top_radius = 1.38; c.bottom_radius = 1.38; c.height = g.TANK + 0.1; c.radial_segments = 40; c.cap_top = false; c.cap_bottom = false
	for n: Node3D in g.tank_nodes:
		var mi := Kit.shape(n, c, Vector3(0, g.TANK / 2, 0), m) as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.add_to_group("fine")

static func _dot(c: Color, power: float, soft := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var t := GradientTexture2D.new()
	t.width = 64; t.height = 64
	t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5)
	t.gradient = Gradient.new()
	t.gradient.offsets = [0.0, 0.25, 1.0]; t.gradient.colors = [Color.WHITE, Color(1, 1, 1, 0.45 + soft), Color(1, 1, 1, 0)]
	m.albedo_texture = t
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(c.r * power, c.g * power, c.b * power, c.a)
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.proximity_fade_enabled = soft > 0.0; m.proximity_fade_distance = 1.5
	m.disable_fog = true
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA      # one right in front of you would be a great blot
	m.distance_fade_min_distance = 2.0; m.distance_fade_max_distance = 8.0
	return m

static func _fade(up := 0.1, down := 0.7) -> GradientTexture1D:
	var r := Gradient.new()
	r.offsets = [0.0, up, down, 1.0]; r.colors = [Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 0.4, 0.2, 0)]
	var t := GradientTexture1D.new()
	t.gradient = r
	return t

func _cloud(n: int, life: float, ext: Vector3, size: float, m: Material) -> GPUParticles3D:
	var q := GPUParticles3D.new()
	q.amount = n; q.lifetime = life; q.preprocess = life; q.local_coords = false
	q.visibility_aabb = AABB(-ext * 2.0 - Vector3.ONE * 40, ext * 4.0 + Vector3.ONE * 80)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = ext
	pm.scale_min = 0.35; pm.scale_max = 1.3
	pm.color_ramp = _fade()
	pm.turbulence_enabled = true; pm.turbulence_noise_scale = 6.0; pm.turbulence_noise_strength = 0.5; pm.turbulence_influence_min = 0.03; pm.turbulence_influence_max = 0.1
	q.process_material = pm
	var d := QuadMesh.new()
	d.size = Vector2.ONE * size; d.material = m
	q.draw_pass_1 = d
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra.add_child(q)
	return q

## Sparks that drift up from far below, and dust that shows wherever there is light.
func _air() -> void:
	embers = _cloud(900, 9.0, Vector3(34, 14, 34), 0.045, _dot(Color(1.0, 0.36, 0.08), 3.5))
	embers.process_material.gravity = Vector3(0, 0.25, 0)
	embers.process_material.direction = Vector3.UP; embers.process_material.spread = 25.0
	embers.process_material.initial_velocity_min = 0.8; embers.process_material.initial_velocity_max = 2.6
	motes = _cloud(500, 12.0, Vector3(11, 5, 11), 0.014, _dot(Color(1.0, 0.72, 0.5, 0.5), 0.8))
	motes.draw_pass_1.material.distance_fade_min_distance = 0.4; motes.draw_pass_1.material.distance_fade_max_distance = 1.5
	motes.process_material.gravity = Vector3.ZERO
	motes.process_material.initial_velocity_max = 0.15

## What polished iron reflects: the heart in one direction, the lit ribs all round, and blackness below.
func _sky() -> void:
	sky = ShaderMaterial.new()
	sky.shader = load("res://act_two/reflect.gdshader")
	var s := Sky.new()
	s.sky_material = sky
	s.process_mode = Sky.PROCESS_MODE_REALTIME; s.radiance_size = Sky.RADIANCE_SIZE_256
	g.hall.env.sky = s

## A shower of sparks, for metal meeting something cold. `wide` is how far apart they start.
func sparks(at: Vector3, many := 90, wide := Vector3(1.0, 0.1, 1.0), hard := 1.0) -> void:
	if not on: return
	var q := GPUParticles3D.new()
	q.amount = many; q.lifetime = 1.5; q.one_shot = true; q.explosiveness = 0.7; q.local_coords = false
	q.visibility_aabb = AABB(-wide - Vector3.ONE * 12, wide * 2.0 + Vector3.ONE * 24)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = wide
	pm.direction = Vector3.UP; pm.spread = 62.0
	pm.initial_velocity_min = 1.0 * hard; pm.initial_velocity_max = 5.0 * hard
	pm.gravity = Vector3(0, -8.5, 0); pm.scale_min = 0.4; pm.scale_max = 1.2
	pm.color_ramp = _fade(0.01, 0.4)
	pm.particle_flag_align_y = true
	q.process_material = pm
	var d := QuadMesh.new()
	d.size = Vector2(0.022, 0.13)
	var m := _dot(Color(1.0, 0.55, 0.18), 14.0)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; m.billboard_keep_scale = true
	d.material = m
	q.draw_pass_1 = d
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra.add_child(q)
	q.global_position = at
	q.emitting = true
	get_tree().create_timer(3.5, false).timeout.connect(q.queue_free)

# ------------------------------------------------------------ better figures, for the ones you walk past

var _made := {}
func _fine(kind: String) -> ArrayMesh:
	if not _made.has(kind): _made[kind] = Robe.build(kind == "empty", g.foundry.cloth, g.foundry.dark) if kind != "blank" else Foundry.blank(30, g.foundry.frame, g.hall.iron)
	return _made[kind]

# ------------------------------------------------------------ switching

func use(v: bool) -> void:
	on = v
	Graphics.apply(on, g.hall.env, get_window())
	if on and not built: _build()
	if not built: return
	extra.visible = on
	for n in get_tree().get_nodes_in_group("fine"): n.visible = on
	for m in g.hall.mats: m.shader = load("res://act_two/surface_real.gdshader" if on else "res://act_two/chest.gdshader")
	for m in melts: m.shader = load("res://act_two/melt_real.gdshader" if on else "res://act_two/melt.gdshader")
	for m in [g.heart_m, g.mini_m]: m.shader = load("res://act_two/heart_real.gdshader" if on else "res://act_two/heart.gdshader")
	for q in robes: q[0].mesh = q[2] if on else q[1]
	for q in plain:
		var m: StandardMaterial3D = q[0]
		m.uv1_triplanar = on; m.uv1_scale = Vector3.ONE * 1.3
		m.normal_enabled = on; m.normal_texture = _t("rust_coarse_01", "nor_gl") if on else null
		m.roughness_texture = _t("rust_coarse_01", "arm") if on else null; m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.metallic = 0.92 if on and q[2] > 0.2 else q[2]
		m.roughness = 0.5 if on and q[2] > 0.2 else q[1]
	_light()

func _light() -> void:
	var e: Environment = g.hall.env
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if on else Environment.REFLECTION_SOURCE_BG
	e.tonemap_mode = Environment.TONE_MAPPER_AGX if on else Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.5 if on else 1.0
	e.adjustment_enabled = on
	e.adjustment_contrast = 1.1; e.adjustment_saturation = 1.18
	e.ssao_radius = 1.8 if on else 1.5
	e.ssao_intensity = 3.0 if on else 2.0
	e.ssao_light_affect = 0.15 if on else 0.0
	e.ssil_enabled = on                                     # the metal lights whatever is beside it
	e.ssil_radius = 7.0; e.ssil_intensity = 1.6
	e.ssr_enabled = on
	e.ssr_max_steps = 96; e.ssr_fade_in = 0.1; e.ssr_fade_out = 1.5; e.ssr_depth_tolerance = 0.4
	e.volumetric_fog_enabled = on                           # the air itself, so that light has a shape
	if haze == 0.0: haze = e.fog_density
	e.fog_density = haze * (0.55 if on else 1.0)
	e.volumetric_fog_density = 0.0028; e.volumetric_fog_albedo = Color(0.86, 0.76, 0.68)
	e.volumetric_fog_length = 260.0; e.volumetric_fog_detail_spread = 2.2; e.volumetric_fog_anisotropy = 0.45
	e.volumetric_fog_ambient_inject = 0.0; e.volumetric_fog_sky_affect = 0.0
	e.glow_intensity = 0.75 if on else 0.55
	e.glow_bloom = 0.03 if on else 0.05
	e.glow_hdr_threshold = 1.0 if on else 1.1
	e.ambient_light_color = Color(0.21, 0.25, 0.34) if on else Color(0.35, 0.45, 0.65)
	get_viewport().use_taa = on
	g.moon.shadow_enabled = on
	g.moon.directional_shadow_max_distance = 130.0; g.moon.shadow_blur = 1.6; g.moon.light_volumetric_fog_energy = 0.25
	for l in g.heart_l:
		l[0].shadow_enabled = on and l == g.heart_l[0]
		l[0].light_size = 6.0 if on else 0.0; l[0].light_volumetric_fog_energy = 0.4
	for d in g.decks_made:
		var l: OmniLight3D = d[2][0]
		l.shadow_enabled = on; l.shadow_blur = 1.5; l.light_size = 0.12 if on else 0.0
		l.distance_fade_enabled = true; l.distance_fade_begin = 90.0; l.distance_fade_shadow = 45.0; l.distance_fade_length = 15.0

func _process(dt: float) -> void:
	if not on or not is_instance_valid(g.player): return
	var p: Vector3 = g.player.global_position
	embers.global_position = p + Vector3(0, -6, 0)
	motes.global_position = p + Vector3(0, 2.5, 0)
	embers.amount_ratio = lerpf(1.0, 0.55, smoothstep(0.0, 0.4, g.base))      # thickest when the hall is dark, where they show best
	motes.amount_ratio = clampf(0.1 + g.lit, 0.0, 1.0)
	flick += dt
	for q in bulbs: q[0].emission_energy_multiplier = 5.0 * clampf(q[1].light_energy / maxf(q[2], 0.1), 0.0, 1.2) * (1.0 + 0.04 * sin(flick * 17.0))
	sky.set_shader_parameter("heart", g.hall.heart); sky.set_shader_parameter("level", g.hall.level); sky.set_shader_parameter("above", g.hall.above)
	sky.set_shader_parameter("to", (g.CHEST.heart - p).normalized()); sky.set_shader_parameter("ambient", g.hall.env.ambient_light_energy)
