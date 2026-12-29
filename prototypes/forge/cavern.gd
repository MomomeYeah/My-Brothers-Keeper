class_name Cavern extends Node3D
## The inside of the chest, shared by the act two tests. The walkway is at y = 0 and the hall runs towards -z.
const BAY := 50.0
const BAYS := 26
const TIERS := 54
const UNDER := 12
const EACH := 20                                 # figures to a bay, on each tier
const HAZE := Color(0.30, 0.105, 0.03)

var env: Environment
var mats: Array[ShaderMaterial] = []
var stone: ShaderMaterial
var shell: ShaderMaterial
var iron: ShaderMaterial
var vein: ShaderMaterial
var front := -100.0
var chan := -100.0
var heart := 0.06
var crowd: Array = []                            # [multimesh, detail, armless]
var look := 0
var count := 0
var _from := 0
var _skip := -1
var _seat := 0                                   # the lowest tier with figures on it

static func noise() -> Texture2D:
	Kit.stone(Color.WHITE)
	return Kit._noise

func mat(c: Color, tile := 0.1, rough := 0.9, metal := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://forge/hall.gdshader")
	m.set_shader_parameter("noise", noise())
	m.set_shader_parameter("color", c); m.set_shader_parameter("tile", tile)
	m.set_shader_parameter("rough", rough); m.set_shader_parameter("metal", metal)
	mats.append(m)
	return m

static func melt(length: float, grain := 0.25, hollow := false, power := 2.6) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://forge/melt.gdshader")
	m.set_shader_parameter("noise", noise())
	m.set_shader_parameter("len", length); m.set_shader_parameter("grain", grain)
	m.set_shader_parameter("hollow", hollow); m.set_shader_parameter("power", power)
	return m

## Where tier k is: x out from the middle, and height. Below 0 they go down into the dark.
static func tier(k: int) -> Vector2:
	if k < 0: return Vector2(12.0 + k * 0.25, k * 3.0)
	var x := 5.0 * k
	return Vector2(12.0 + x, 0.58 * x + 0.001 * x * x)

## A flat ribbon along some points. UV.x runs from 0 to 1 along it.
static func ribbon(p: PackedVector3Array, w: float, side := Vector3.ZERO) -> ArrayMesh:
	var total := 0.0
	for i in range(1, p.size()): total += p[i].distance_to(p[i - 1])
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := 0.0
	for i in p.size():
		if i > 0: at += p[i].distance_to(p[i - 1])
		var t := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		var o := side if side != Vector3.ZERO else t.cross(Vector3.UP).normalized()
		for e in [-1.0, 1.0]:
			s.set_normal(o.cross(t).normalized()); s.set_uv(Vector2(at / total, e * 0.5 + 0.5)); s.add_vertex(p[i] + o * w * 0.5 * e)
		if i > 0:
			var k := i * 2
			for j in [k - 2, k - 1, k, k, k - 1, k + 1]: s.add_index(j)
	return s.commit()

static func length_of(p: PackedVector3Array) -> float:
	var total := 0.0
	for i in range(1, p.size()): total += p[i].distance_to(p[i - 1])
	return total

## A round beam along some points.
static func tube(p: PackedVector3Array, r: float, n := 10, thin := 1.0, over := 0.0) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in p.size():
		var t := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		var u := t.cross(Vector3.BACK if absf(t.z) < 0.9 else Vector3.UP).normalized()
		var v := t.cross(u)
		for j in n + 1:
			var a := TAU * j / n
			var d := u * cos(a) + v * sin(a)
			s.set_normal(d); s.add_vertex(p[i] + d * r * (lerpf(thin, 1.0, clampf(i / over, 0.0, 1.0)) if over > 0.0 else 1.0))
			if i > 0 and j < n:
				var k := i * (n + 1) + j
				for q in [k - n - 1, k, k - n, k - n, k, k + 1]: s.add_index(q)
	return s.commit()

## One side of a rib: up the wall, then over to the middle of the roof.
static func rib_line(first: int, over := true) -> PackedVector3Array:
	var p := PackedVector3Array()
	if first > 0 and first < TIERS:              # with no rows at the bottom, it comes up out of the dark
		for i in 8: p.append(Vector3(tier(first).x - 1.0, tier(first).y - 260.0 + i * 32.0, 0))
	for k in range(first, TIERS + 1):
		var t := tier(k)
		p.append(Vector3(t.x - 1.0, t.y + lerpf(0.6, 3.0, clampf(k / 24.0, 0.0, 1.0)), 0))     # slim near the walkway, so the rows show
	if over:
		var e := p[-1]
		for i in range(1, 17):
			var a := PI / 2 * i / 16.0
			p.append(Vector3(e.x * cos(a), e.y + 130.0 * sin(a), 0))
	return p

func build(first := 0, skip := -1, seat := 0, mouth := true) -> void:
	_from = first; _skip = skip; _seat = maxi(first, seat)
	env = Kit.environment(self)
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.45, 0.65)
	env.ambient_light_energy = 0.10
	env.fog_enabled = true
	env.fog_density = 0.0017
	env.glow_intensity = 0.55
	stone = mat(Color(0.46, 0.41, 0.35), 0.5)
	shell = mat(Color(0.2, 0.18, 0.165), 0.03)
	iron = mat(Color(0.16, 0.15, 0.15), 0.4, 0.55, 0.4)
	vein = melt(1.0, 0.12, false, 2.4)
	vein.set_shader_parameter("rib", true)
	_walls()
	_crowd()
	# the wall behind, with the mouth of the furnace in it
	Kit.box(self, Vector3(640, 560, 10), Vector3(0, 120, 45), shell, false)
	ember = Kit.mat(Color(1, 0.25, 0.05), 1.0, 0.0, 0.5)
	if not mouth: _process(0.0); return
	Kit.cyl(self, 15, 15, 6, Vector3(0, 6, 40), iron, false, Vector3(PI / 2, 0, 0))
	Kit.cyl(self, 11.5, 11.5, 6.4, Vector3(0, 6, 40), ember, false, Vector3(PI / 2, 0, 0))
	for i in 7: Kit.box(self, Vector3(0.9, 24, 1), Vector3(-9 + i * 3, 6, 36.4), iron, false)
	_process(0.0)
var ember: StandardMaterial3D

func _walls() -> void:
	var b := Batch.new()
	for k in range(_from, TIERS):
		var t := tier(k); var u := tier(k + 1)
		b.box(Vector3(5.0, 1.0, BAY), Vector3(t.x + 0.9, t.y - 0.5, 0), shell)
		b.box(Vector3(1.0, u.y - t.y, BAY), Vector3(u.x - 1.1, (t.y + u.y) / 2 - 0.5, 0), shell)
	if _from == 0:
		for k in range(-UNDER, 0):
			var t := tier(k)
			b.box(Vector3(1.5, 0.4, BAY), Vector3(t.x + 0.1, t.y - 0.2, 0), shell)
			b.box(Vector3(1.0, 3.0, BAY), Vector3(t.x + 1.3, t.y + 1.3, 0), shell)
	if _from > 0: b.box(Vector3(2, 300, BAY), Vector3(tier(_from).x - 0.6, tier(_from).y - 150.0, 0), shell)
	var top := rib_line(TIERS)
	for i in range(1, top.size()):
		var d := top[i] - top[i - 1]
		b.box(Vector3(d.length() + 1.0, 4, BAY), (top[i] + top[i - 1]) / 2 + Vector3(2, 6, 0), shell, Vector3(0, 0, atan2(d.y, d.x)))
	_repeat(b.commit(), BAY / 2)
	var line := rib_line(_from)
	var rb := Batch.new()
	rb.add(tube(line, 2.6, 10, 0.2, 24.0), Transform3D.IDENTITY, iron)
	for i in range(1, line.size() - 1, 2):       # knuckles along it, for scale
		var big := lerpf(1.1, 6.4, clampf((i + _from) / 24.0, 0.0, 1.0))
		rb.box(Vector3(minf(big, 3.4), big, big), line[i], shell, Vector3(0, 0, atan2(line[i + 1].y - line[i].y, line[i + 1].x - line[i].x)))
	_repeat(rb.commit(), 0.0)
	var inner := PackedVector3Array()
	for i in line.size():
		var t := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		inner.append(line[i] + Vector3(-t.y, t.x, 0) * lerpf(0.75, 3.6, clampf((i + _from) / 24.0, 0.0, 1.0)))
	var v := ribbon(inner, 2.0, Vector3.BACK)
	v.surface_set_material(0, vein)
	_repeat(v, 0.0)

## Copies one bay down both sides of the hall.
func _repeat(m: Mesh, z: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = BAYS * 2
	for i in BAYS:
		for s in 2:
			mm.set_instance_transform(i * 2 + s, Transform3D(Basis(Vector3.UP, PI * s), Vector3(0, 0, -i * BAY - z)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

static func spot(bay: int, i: int) -> float: return -(bay * BAY + 1.25 + i * 2.5)

func _crowd() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var groups := [[-UNDER, 0], [0, 4], [4, 12], [12, 28], [28, TIERS]]
	for bay in BAYS:
		for side in [-1.0, 1.0]:
			for g in groups:
				var list := [[], []]
				for k in range(g[0], g[1]):
					if k < _seat: continue
					var t := tier(k)
					for i in EACH:
						if k == 0 and side > 0 and bay * EACH + i == _skip: continue
						# the ones nearest the forge have been used; the rest never were
						var worn := 1.0 if rng.randf() < 1.1 - (bay * BAY + i * 2.5) / 110.0 and k < 9 else 0.0
						var tilt := Vector3(rng.randf_range(-0.1, 0.16), rng.randf_range(-0.35, 0.35), rng.randf_range(-0.09, 0.09)) * worn
						var xf := Transform3D(Basis(Vector3.UP, side * PI / 2) * Basis.from_euler(tilt), Vector3(side * t.x, t.y, spot(bay, i)))
						list[1 if worn > 0.0 and rng.randf() < 0.45 else 0].append([xf, worn])
				for broken in 2:
					if list[broken].is_empty(): continue
					count += list[broken].size()
					var near: bool = g[1] <= 12
					if near and bay < 9: _group(list[broken], 0, broken == 1, 0.0, 50.0)
					_group(list[broken], 1, broken == 1, 50.0 if near and bay < 9 else 0.0, 420.0)
					_group(list[broken], 2, broken == 1, 420.0, 0.0)

func _group(list: Array, detail: int, armless: bool, begin: float, end: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _figure(detail, armless)
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i][0]); mm.set_instance_custom_data(i, Color(list[i][1], 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.visibility_range_begin = begin; mi.visibility_range_end = end
	if detail > 0: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	crowd.append([mm, detail, armless])

var _made := {}
func _figure(detail: int, armless: bool) -> ArrayMesh:
	var key := [look, detail, armless]
	if not _made.has(key): _made[key] = Figure.build(look, detail, stone, iron, armless)
	return _made[key]

func dress(which: int) -> void:
	look = which
	for c in crowd: c[0].mesh = _figure(c[1], c[2])

func _process(_dt: float) -> void:
	for m in mats:
		m.set_shader_parameter("front", front); m.set_shader_parameter("chan", chan); m.set_shader_parameter("heart", heart)
	vein.set_shader_parameter("front", front)
	var lit := clampf(maxf(front, 0.0) / 1300.0, 0.0, 1.0)
	var haze := HAZE * (0.015 + heart * 0.05 + lit * 0.9)
	env.background_color = haze; env.fog_light_color = haze
	ember.emission_energy_multiplier = 0.35 + heart * 5.0

## Working light for the puzzle tests: enough to read shapes by, and still a dark hall.
func work_light() -> void:
	env.ambient_light_energy = 0.55
	var m := DirectionalLight3D.new()
	m.basis = Basis.looking_at(Vector3(0.35, -0.7, -0.6)); m.light_color = Color(0.55, 0.68, 1.0); m.light_energy = 0.5
	add_child(m)

## A walkway along the hall, with railings that hold you in.
func walkway(z0: float, z1: float, gap := Vector2.ZERO, w := 4.0) -> void:
	Kit.box(self, Vector3(w, 0.3, absf(z1 - z0)), Vector3(0, -0.15, (z0 + z1) / 2), iron)
	for s in [-1.0, 1.0]:
		var spans := [[z0, z1]]
		if s > 0 and gap != Vector2.ZERO: spans = [[z0, gap.x], [gap.y, z1]]
		for q in spans: rail(Vector3(s * w / 2, 0, q[0]), Vector3(s * w / 2, 0, q[1]))

func rail(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var along := absf(d.z) > absf(d.x)
	var size := Vector3(0.07, 0.07, d.length()) if along else Vector3(d.length(), 0.07, 0.07)
	for y in [0.55, 1.05]: Kit.box(self, size, (a + b) / 2 + Vector3(0, y, 0), iron, false)
	var n := int(d.length() / 2.5)
	for i in n + 1: Kit.box(self, Vector3(0.09, 1.1, 0.09), a + d * (float(i) / maxi(n, 1)) + Vector3(0, 0.55, 0), iron, false)
	Kit.blocker(self, Vector3(0.1, 3, d.length()) if along else Vector3(d.length(), 3, 0.1), (a + b) / 2 + Vector3(0, 1.5, 0))

static func cast_shadow_as(p: Player, m: Mesh) -> void:
	for c in p.get_children():
		if c is MeshInstance3D and c.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			c.mesh = m; c.position.y = 0.0

static func keys() -> int:                      # 1, 2 or 3 pressed, else 0
	for i in 3: if Input.is_physical_key_pressed(KEY_1 + i): return i + 1
	return 0
