class_name Chest extends Cavern
## The chest of a giant sitting upright. The ribs are hoops all the way round you, from the spine to the front.
## The model on the table is built from the same numbers.
const HOOPS := 10
const MID := Vector3(0, 0, 20)
const A := 90.0
const B := 85.0
static var drop := 16.0                                     # how far the ribs slope down on their way to the front
var bony := false                                           # The Ascent: real ribs, a spine that arches overhead, and a breastbone
var plate_m: ShaderMaterial                                 # the metal down the breastbone
var spine_len := 260.0
var plate_len := 200.0
var level := 0.0
var above := 100.0                                          # every rib from this one up is lit as well
var rib_m: Array = []                                       # the metal in each hoop, shared with the model
var rib_len: Array = []
var spine_m: ShaderMaterial
var far: Node3D                                             # everything you never touch: it can be any size
var k := 1.0
var off := Vector3.ZERO
var hpos := Vector3(0, 52, 48)
var hs := 1.0
var wave := -100.0
var wave_amp := 0.0

static func narrow(y: float) -> float: return 1.0 - 0.58 * pow(clampf((y - 40.0) / 160.0, 0.0, 1.0), 1.6)

static func hoop(i: int, side: float, inward := 0.0) -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in 33:
		var t := j / 32.0
		var th := t * 2.92
		var y := -40.0 + 26.0 * i - drop * t * t
		var k := narrow(y)
		p.append(Vector3(side * (A * k - inward) * sin(th), y, MID.z + (B * k - inward) * cos(th)))
	return p

func mat(c: Color, tile := 0.1, rough := 0.9, metal := 0.0) -> ShaderMaterial:
	var m := super(c, tile, rough, metal)
	m.shader = load("res://climb/chest.gdshader")
	m.set_shader_parameter("drop", drop)
	return m

func raise() -> void:
	far = Node3D.new()
	add_child(far)
	env = Kit.environment(self)
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.45, 0.65)
	env.ambient_light_energy = 0.012
	env.fog_enabled = true
	env.fog_density = 0.0022
	env.glow_intensity = 0.55
	heart = 0.0
	stone = mat(Color(0.46, 0.41, 0.35), 0.5)
	shell = mat(Color(0.2, 0.18, 0.165), 0.05)
	iron = mat(Color(0.16, 0.15, 0.15), 0.4, 0.55, 0.4)
	for i in HOOPS:
		rib_len.append(length_of(hoop(i, 1.0)))
		rib_m.append(melt(rib_len[i], 0.1, false, 2.0))
	spine_m = melt(260.0, 0.1, false, 2.0)
	_shell()
	if bony: _bones(); _process(0.0); return
	for i in range(-3, HOOPS):
		for e in [-1.0, 1.0]:
			var p := hoop(i, e)
			Kit.shape(far, tube(p, 2.5, 10), Vector3.ZERO, iron)
			var b := Batch.new()
			for j in range(1, 32, 3): b.box(Vector3(6.5, 6.5, 2.2), p[j], shell, Vector3(0, atan2(p[j + 1].x - p[j].x, p[j + 1].z - p[j].z), 0))
			far.add_child(_node(b.commit()))
			if i >= 0: Kit.shape(far, ribbon(hoop(i, e, 2.7), 1.5, Vector3.UP), Vector3.ZERO, rib_m[i])
	# the spine at the back, and the plate the ribs meet at in front
	var s := Batch.new()
	for i in 24:
		s.box(Vector3(17, 9.5, 13), Vector3(0, -100 + i * 13, 109), shell)
		s.box(Vector3(10, 4, 9), Vector3(0, -93.5 + i * 13, 109), iron)
		for e in [-1.0, 1.0]: s.box(Vector3(9, 3, 5), Vector3(e * 11, -100 + i * 13, 108), iron, Vector3(0, 0, e * 0.3))
	for i in 9: s.box(Vector3(26 * narrow(i * 26.0 - 40), 23, 5), Vector3(0, -56 + i * 26, 20 - 84 * narrow(-56 + i * 26.0)), iron)
	far.add_child(_node(s.commit()))
	Kit.shape(far, ribbon(PackedVector3Array([Vector3(0, -60, 102), Vector3(0, 70, 102), Vector3(0, 200, 102)]), 1.8, Vector3.RIGHT), Vector3.ZERO, spine_m)
	_process(0.0)

## A curve with an oval section: `tall` up and down, `deep` in and out.
static func oval(p: PackedVector3Array, deep: float, tall: float, n := 12, grow := 1.0) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in p.size():
		var t := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		var out := t.cross(Vector3.UP).normalized()
		var up := out.cross(t)
		var g := lerpf(1.0, grow, float(i) / (p.size() - 1))
		for j in n + 1:
			var a := TAU * j / n
			s.set_normal((out * cos(a) / deep + up * sin(a) / tall).normalized()); s.add_vertex(p[i] + (out * cos(a) * deep + up * sin(a) * tall) * g)
			if i > 0 and j < n:
				var q := i * (n + 1) + j
				for o in [q - n - 1, q, q - n, q - n, q, q + 1]: s.add_index(o)
	return s.commit()

static func plate_z(y: float) -> float: return MID.z - 84.0 * narrow(y)

## Up the back wall, then over the roof to the front.
static func spine_line(inward := 0.0) -> PackedVector3Array:
	var c := Curve3D.new()
	for y in range(-100, 181, 20): c.add_point(Vector3(0, y, MID.z + (88.0 - inward) * narrow(y)))
	c.add_point(Vector3(0, 199 - inward * 0.7, 44)); c.add_point(Vector3(0, 206 - inward, 22)); c.add_point(Vector3(0, 203 - inward, 0)); c.add_point(Vector3(0, 190 - inward * 0.5, -16 + inward * 0.5))
	return c.tessellate_even_length(3, 3.0)

func _bones() -> void:
	var bone := mat(Color(0.34, 0.3, 0.26), 0.05)
	var pale := mat(Color(0.47, 0.42, 0.36), 0.05)          # the spine and the breastbone, which should stand out
	for i in range(-3, HOOPS):
		for e in [-1.0, 1.0]:
			var p := hoop(i, e)
			Kit.shape(far, oval(p, 2.8, 4.8), Vector3.ZERO, bone)
			if i >= 0: Kit.shape(far, ribbon(hoop(i, e, 3.0), 1.5, Vector3.UP), Vector3.ZERO, rib_m[i])
			# straight on into the side of the breastbone, or a blunt end if it is too low to reach it
			var way := (p[-1] - p[-2]).normalized()
			var y := p[-1].y - 4.0
			if y < TIP + 12.0:
				Kit.shape(far, oval(PackedVector3Array([p[-1], p[-1] + way * 2.0, p[-1] + way * 4.0]), 2.8, 4.8, 12, 0.35), Vector3.ZERO, bone)
				Kit.shape(far, _nub(), p[-1] + way * 4.0, bone)
				continue
			var into := Vector3(e * breadth(y) * 0.55, y, plate_z(y) - 0.6)
			Kit.shape(far, oval(PackedVector3Array([p[-1], p[-1].lerp(into, 0.5), into]), 2.8, 4.8, 12, 1.25), Vector3.ZERO, bone)
	var s := Batch.new()
	var line := spine_line()
	var run := 0.0; var at := 0.0
	var total := length_of(line)
	for i in range(1, line.size() - 1):
		run += line[i].distance_to(line[i - 1]); at += line[i].distance_to(line[i - 1])
		if run < 22.0: continue
		run -= 22.0
		var t := (line[i + 1] - line[i - 1]).normalized()
		var b := Basis(Vector3.RIGHT, t, Vector3.RIGHT.cross(t))
		var turn := b.get_euler()
		s.cyl(15.6, 17.0, 2.8, line[i] - t * 5.6, pale, turn, 24)
		s.cyl(15.6, 15.6, 9.0, line[i], pale, turn, 24)
		s.cyl(17.0, 15.6, 2.8, line[i] + t * 5.6, pale, turn, 24)
		Kit.shape(far, _disc(line[i] + t * 6.8, line[i] + t * 15.2, 13.8, (at + 6.8) / total, (at + 15.2) / total), Vector3.ZERO, spine_m)      # the metal shows between them
		for e in [-1.0, 1.0]:                               # what the ribs are joined to
			s.box(Vector3(22, 6.0, 8), line[i] + b * Vector3(e * 21.0, 1.5, 1.0), pale, (b * Basis(Vector3.BACK, e * 0.28)).get_euler())
	far.add_child(_node(s.commit()))
	Kit.shape(far, _breastbone(), Vector3.ZERO, pale)
	var lit := spine_line(17.6)
	spine_len = length_of(lit)
	spine_m.set_shader_parameter("len", spine_len)
	Kit.shape(far, ribbon(lit, 3.2, Vector3.RIGHT), Vector3.ZERO, spine_m)
	var p := PackedVector3Array()
	for i in 25:                                            # upwards, like the spine
		var y := TIP + 6.0 + i * (TOP - TIP - 12.0) / 24.0
		p.append(Vector3(0, y, plate_z(y) + 3.5))
	plate_len = length_of(p)
	plate_m = melt(plate_len, 0.1, true, 2.0)
	Kit.shape(far, ribbon(p, 1.3, Vector3.RIGHT), Vector3.ZERO, plate_m)

const TIP := -62.0                                          # the breastbone, from here
const TOP := 156.0                                          # to here

## Half its width: a broad head, a waist, and a long blade that narrows to a tip.
static func breadth(y: float) -> float:
	var at := [[-62.0, 1.5], [-48.0, 5.0], [-28.0, 8.5], [0.0, 10.5], [28.0, 10.0], [62.0, 8.6], [92.0, 8.6], [108.0, 10.5], [122.0, 14.5], [140.0, 15.5], [150.0, 14.0], [156.0, 9.0]]
	for i in range(1, at.size()):
		if y <= at[i][0]: return lerpf(at[i - 1][1], at[i][1], smoothstep(at[i - 1][0], at[i][0], y))
	return at[-1][1]

## All one piece, thickest down the middle.
static func _breastbone() -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 80; var n := 24
	for i in rows + 1:
		var y := lerpf(TIP, TOP, float(i) / rows)
		var w := breadth(y)
		var thick := minf(3.0, w * 0.5) if i > 0 and i < rows else 0.0
		for j in n + 1:
			var a := TAU * j / n
			var c := signf(cos(a)) * pow(absf(cos(a)), 0.75); var d := signf(sin(a)) * pow(absf(sin(a)), 0.75)
			s.add_vertex(Vector3(c * w, y, plate_z(y) + d * thick))
			if i > 0 and j < n:
				var q := i * (n + 1) + j
				for o in [q - n - 1, q, q - n, q - n, q, q + 1]: s.add_index(o)
	s.generate_normals()
	return s.commit()

## A short round wall between two points, with UV.x running from u0 to u1, so that it fills along with the spine.
static func _disc(a: Vector3, b: Vector3, r: float, u0: float, u1: float) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var t := (b - a).normalized()
	for j in 25:
		var w := TAU * j / 24.0
		var d := Vector3.RIGHT * cos(w) + t.cross(Vector3.RIGHT) * sin(w)
		for e in 2: s.set_normal(d); s.set_uv(Vector2([u0, u1][e], j / 6.0)); s.add_vertex([a, b][e] + d * r)
		if j > 0:
			for o in [j * 2 - 2, j * 2 - 1, j * 2, j * 2, j * 2 - 1, j * 2 + 1]: s.add_index(o)
	return s.commit()

static func _nub() -> SphereMesh:
	var b := SphereMesh.new()
	b.radius = 1.7; b.height = 3.4
	return b

static func _node(m: Mesh) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	return n

func _shell() -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 25; var n := 64
	for i in rows:
		var y := -260.0 + i * 20.0
		var k := narrow(y) if i < rows - 1 else 0.0
		for j in n + 1:
			var a := TAU * j / n
			s.add_vertex(Vector3(sin(a) * (A + 7) * k, minf(y, 215.0), MID.z + cos(a) * (B + 7) * k))
			if i > 0 and j < n:
				var q := i * (n + 1) + j
				for o in [q - n - 1, q, q - n, q - n, q, q + 1]: s.add_index(o)
	s.generate_normals()
	Kit.shape(far, s.commit(), Vector3.ZERO, shell)

## Metal climbs the spine to rib i, then runs round it to the front.
func light(i: int, time := 3.5) -> void:
	var t := create_tween()
	if bony: t.tween_interval(time * 0.3)                   # The Ascent fills its spine by itself
	else: t.tween_method(func(v: float): spine_m.set_shader_parameter("hi", v), 20.0 + (i - 1) * 26.0 if i > 0 else 0.0, 20.0 + i * 26.0, time * 0.3)
	t.tween_method(func(v: float): rib_m[i].set_shader_parameter("hi", v), 0.0, rib_len[i] + 1.0, time * 0.7).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(self, "level", i + 1.0, time)

func resize(chest: float, at: Vector3, heart_at: Vector3, heart_by: float) -> void:
	k = chest; off = at; hpos = heart_at; hs = heart_by
	far.position = off; far.scale = Vector3.ONE * k
	env.fog_density = 0.0022 / pow(k, 0.22)
	for m in mats:
		m.set_shader_parameter("k", k); m.set_shader_parameter("off", off); m.set_shader_parameter("hpos", hpos); m.set_shader_parameter("hs", hs)

func _process(_dt: float) -> void:
	for m in mats:
		m.set_shader_parameter("wave", wave); m.set_shader_parameter("wave_amp", wave_amp)
		m.set_shader_parameter("level", level); m.set_shader_parameter("above", above); m.set_shader_parameter("heart", heart)
	var haze := HAZE * (0.01 + heart * 0.05 + maxf(level, HOOPS - above) * 0.022) * (1.0 + 0.5 * (k - 1.0))
	env.background_color = haze; env.fog_light_color = haze

## A railing that can belong to something that moves.
func rail_on(on: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	if d.length() < 0.2: return
	var along := absf(d.z) > absf(d.x)
	var size := Vector3(0.07, 0.07, d.length()) if along else Vector3(d.length(), 0.07, 0.07)
	for y in [0.55, 1.05]: Kit.box(on, size, (a + b) / 2 + Vector3(0, y, 0), iron, false)
	var n := maxi(int(d.length() / 2.5), 1)
	for i in n + 1: Kit.box(on, Vector3(0.09, 1.1, 0.09), a + d * (float(i) / n) + Vector3(0, 0.55, 0), iron, false)
	Kit.blocker(on, Vector3(0.1, 3, d.length()) if along else Vector3(d.length(), 3, 0.1), (a + b) / 2 + Vector3(0, 1.5, 0))
