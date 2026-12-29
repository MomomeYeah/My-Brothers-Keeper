class_name Foundry extends Node3D
## The production line on both sides of the last walkway: empty moulds, castings, bare figures, hoods coming down, and the finished ones on their hooks.
## Everything faces along the line, never at you. The metal from the last rails runs in and heats the castings.
const Y := 210.0
const FROM := -170.0
const TO := -334.0
const LANES := 8
const HOOK := 4.7                                           # how high the overhead rail is
const HANG := 0.45                                          # how far off the floor they hang
const MOULDS := [-178.0, 3.2, 8]                            # the first row, how far apart, how many
const CASTS := [-204.0, 3.2, 11]
const FRAMES := [-241.0, 2.4, 9]
const HOODS := [-264.0, 2.4, 11]
const DONE := [-292.0, 2.2, 20]
const HOT := 4                                              # castings heat up in this many groups
var hall: Chest
var cloth: ShaderMaterial
var dark: ShaderMaterial
var frame: ShaderMaterial
var mould: ShaderMaterial
var troughs: Array = []                                     # the two channels beside the walkway
var spurs: Array = []                                       # the ones that run out to each row of castings: [material, length, z]
var hot: Array[ShaderMaterial] = []
var warm: ShaderMaterial
var lamps: Array = []                                       # [lamp, brightness, z]
var trough_len := 0.0
var near: Array = []                                        # [multimesh, what it is], for the ones close enough to need more detail (look.gd)

static func lane(j: int, e: float) -> Vector3: return Vector3(e * (4.9 + 3.4 * j), Y - 1.1 * j, 0)

static func put(to: PackedFloat32Array, p: Vector3, way: Vector3, big := 1.0, flat := 1.0) -> void:
	var b := Basis.looking_at(way) * Basis.from_scale(Vector3(big, big, big * flat))
	to.append_array([b.x.x, b.y.x, b.z.x, p.x, b.x.y, b.y.y, b.z.y, p.y, b.x.z, b.y.z, b.z.z, p.z])

static func many(on: Node3D, buffer: PackedFloat32Array, mesh: Mesh, over: Material = null, begin := 0.0, end := 0.0, mid := Vector3.ZERO) -> MultiMesh:
	if buffer.is_empty(): return null
	var b := buffer.duplicate()
	for i in range(0, b.size(), 12): b[i + 3] -= mid.x; b[i + 7] -= mid.y; b[i + 11] -= mid.z
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = b.size() / 12
	mm.buffer = b
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm; mi.position = mid; mi.material_override = over
	mi.visibility_range_begin = begin; mi.visibility_range_end = end
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(mi)
	return mm

## A robe with its hood, empty or with someone in it: head down, arms loose, feet pointing at the floor.
static func hung(n: int, a: Material, iron: Material, empty := false) -> ArrayMesh:
	var b := Batch.new()
	Figure._ball(b, Vector3(0.155, 0.19, 0.18), Vector3(0, 1.59, -0.045), a, n)
	Figure._ball(b, Vector3(0.105, 0.125, 0.07), Vector3(0, 1.52, -0.18), iron, n)
	Figure._cyl(b, 0.12, 0.27, 0.28, Vector3(0, 1.36, 0.02), a, n, Vector3.ZERO, 0.75)
	Figure._cyl(b, 0.25, 0.23, 0.52, Vector3(0, 0.98, 0.01), a, n, Vector3.ZERO, 0.7)
	Figure._cyl(b, 0.23, 0.29, 0.74, Vector3(0, 0.38, 0), a, n, Vector3.ZERO, 0.8)
	for s in [-1.0, 1.0]:
		Figure._cyl(b, 0.075, 0.085, 0.68, Vector3(s * 0.265, 1.03, -0.02), a, n, Vector3(0, 0, s * 0.03))
		if not empty: b.box(Vector3(0.1, 0.24, 0.08), Vector3(s * 0.1, -0.08, 0.0), iron, Vector3(0.3, 0, 0))
	return b.commit()

## What comes out of a mould: a plain hollow figure with a seam down each side. Smooth all over, with nothing on its face.
static func blank(n: int, a: Material, iron: Material) -> ArrayMesh:
	var b := Batch.new()
	Figure._ball(b, Vector3(0.12, 0.165, 0.14), Vector3(0, 1.62, 0), a, n)
	Figure._cyl(b, 0.055, 0.07, 0.14, Vector3(0, 1.44, 0), iron, n)
	Figure._cyl(b, 0.2, 0.15, 0.5, Vector3(0, 1.14, 0), a, n, Vector3.ZERO, 0.62)
	Figure._ball(b, Vector3(0.2, 0.07, 0.125), Vector3(0, 1.39, 0), a, n)
	Figure._cyl(b, 0.15, 0.17, 0.16, Vector3(0, 0.82, 0), a, n, Vector3.ZERO, 0.68)
	for s in [-1.0, 1.0]:
		Figure._ball(b, Vector3.ONE * 0.075, Vector3(s * 0.235, 1.34, 0), a, n)
		Figure._cyl(b, 0.06, 0.045, 0.62, Vector3(s * 0.26, 1.02, 0), a, n, Vector3(0, 0, s * 0.05))
		Figure._ball(b, Vector3(0.05, 0.075, 0.05), Vector3(s * 0.275, 0.68, 0), a, n)
		Figure._cyl(b, 0.085, 0.055, 0.72, Vector3(s * 0.095, 0.42, 0), a, n)
		b.box(Vector3(0.1, 0.07, 0.22), Vector3(s * 0.095, 0.035, -0.04), a)
	return b.commit()

func build() -> void:
	warm = ShaderMaterial.new()
	warm.shader = load("res://act_two/cast.gdshader")
	warm.set_shader_parameter("noise", Chest.noise()); warm.set_shader_parameter("heat", 0.0)
	for i in HOT: hot.append(warm.duplicate())
	var robe := hung(12, cloth, dark); var empty := hung(12, cloth, dark, true)
	robe.set_meta("kind", "robe"); empty.set_meta("kind", "empty")
	var black := Kit.mat(Color(0.012, 0.01, 0.01), 1.0)
	var chain := hall.iron
	# the floor of each lane, the rail over it and what holds the rail up
	var b := Batch.new()
	var L := FROM - TO
	for e in [-1.0, 1.0]:
		for j in LANES:
			var at := lane(j, e)
			b.box(Vector3(3.4, 0.3, L), at + Vector3(0, -0.15, (FROM + TO) / 2), hall.iron)
			b.box(Vector3(0.28, 0.4, -238.0 - TO), at + Vector3(0, HOOK + 0.2, (TO - 238.0) / 2), mould)
			var z := -239.0
			while z > TO:
				b.box(Vector3(0.24, HOOK + 0.4, 0.24), at + Vector3(e * 1.6, (HOOK + 0.4) / 2, z), hall.iron)
				b.box(Vector3(1.8, 0.2, 0.2), at + Vector3(e * 0.8, HOOK + 0.45, z), hall.iron)
				z -= 12.0
	add_child(Chest._node(b.commit()))
	var shape := Batch.new()                                # open towards you as you walk up to it
	shape.box(Vector3(1.4, 2.6, 0.2), Vector3(0, 1.3, -0.42), mould)
	shape.box(Vector3(1.6, 0.25, 1.1), Vector3(0, 0.12, 0), mould)
	shape.box(Vector3(1.4, 0.22, 0.75), Vector3(0, 2.55, -0.1), mould)
	shape.cyl(0.42, 0.16, 0.5, Vector3(0, 2.9, -0.1), mould, Vector3.ZERO, 12)       # where it is poured in
	shape.cyl(0.46, 0.46, 0.1, Vector3(0, 3.15, -0.1), hall.iron, Vector3.ZERO, 12)
	for x in [-0.35, 0.35]: shape.cyl(0.06, 0.06, 0.5, Vector3(x * 1.5, 2.85, -0.1), hall.iron, Vector3.ZERO, 8)
	var open := Basis(Vector3.UP, 1.9)                      # the other half, swung back on its hinge
	shape.box(Vector3(1.3, 2.3, 0.3), Vector3(0.72, 1.35, 0.36) + open * Vector3(-0.65, 0, 0), mould, Vector3(0, 1.9, 0))
	for y in [0.6, 1.35, 2.1]: shape.box(Vector3(1.36, 0.14, 0.42), Vector3(0.72, y, 0.36) + open * Vector3(-0.65, 0, 0), hall.iron, Vector3(0, 1.9, 0))
	for s in [-1.0, 1.0]:
		shape.box(Vector3(0.2, 2.4, 0.75), Vector3(s * 0.6, 1.3, -0.1), mould)
		for y in [0.7, 1.9]: shape.box(Vector3(0.14, 0.16, 0.95), Vector3(s * 0.74, y, -0.05), hall.iron)
	var box := shape.commit()
	var bare: Array = [blank(12, frame, chain), blank(6, frame, chain)]
	bare[0].set_meta("kind", "blank")
	_rows(MOULDS, 0.0, box, box); _rows(CASTS, 0.0, box, box)
	_rows(MOULDS, 0.28, bare[0], bare[1], black, Vector3(0, 0, -0.3), 0.12)     # the hollow that is left when one is taken out
	for g in HOT:
		var part := [CASTS[0] - CASTS[1] * int(g * 11.0 / HOT), CASTS[1], int((g + 1) * 11.0 / HOT) - int(g * 11.0 / HOT)]
		_rows(part, 0.28, bare[0], bare[1], hot[g], Vector3(0, 0, -0.1))
	_rows([FRAMES[0], FRAMES[1], 4], HANG, bare[0], bare[1], warm)              # not long out of the moulds
	_rows([FRAMES[0] - FRAMES[1] * 4, FRAMES[1], FRAMES[2] - 4], HANG, bare[0], bare[1])
	_rows(HOODS, HANG, bare[0], bare[1])
	for i in HOODS[2] - 1:                                  # each hood is a little lower than the one before
		var down := 2.05 * (1.0 - float(i) / (HOODS[2] - 1))
		_rows([HOODS[0] - i * HOODS[1], 1.0, 1], HANG + down, empty, hung(6, cloth, dark, true))
	_rows([HOODS[0] - (HOODS[2] - 1) * HOODS[1], 1.0, 1], HANG, robe, hung(6, cloth, dark))
	_rows(DONE, HANG, robe, hung(6, cloth, dark))
	var rod := CylinderMesh.new()
	rod.top_radius = 0.035; rod.bottom_radius = 0.035; rod.height = HOOK - HANG - 1.7; rod.radial_segments = 5; rod.rings = 1
	for q in [FRAMES, HOODS, DONE]: _rows(q, (HOOK + HANG + 1.7) / 2, rod, rod, chain)
	# the metal: a channel on each side of the walkway, and a spur along every row of castings
	var last: float = CASTS[0] - CASTS[1] * (CASTS[2] - 1)
	for e in [-1.0, 1.0]:
		var p := PackedVector3Array([Vector3(e * 2.85, Y + 0.06, FROM), Vector3(e * 2.85, Y + 0.06, (FROM + last) / 2), Vector3(e * 2.85, Y + 0.06, last)])
		trough_len = Chest.length_of(p)
		var m := Chest.melt(trough_len, 0.2, true, 2.2)
		Kit.shape(self, Chest.ribbon(p, 0.55), Vector3.ZERO, m)
		for x in [2.5, 3.2]: Kit.box(self, Vector3(0.12, 0.2, trough_len), Vector3(e * x, Y + 0.08, (FROM + last) / 2), hall.iron, false)
		troughs.append(m)
		for i in CASTS[2]:
			var z: float = CASTS[0] - CASTS[1] * i + 0.85
			var q := PackedVector3Array([Vector3(e * 2.9, Y + 0.05, z)])
			for j in LANES:
				var at := lane(j, e)
				q.append(at + Vector3(-e * 1.6, 0.05, z)); q.append(at + Vector3(e * 1.65, 0.05, z))
			var sm := Chest.melt(Chest.length_of(q), 0.3, true, 2.0)
			Kit.shape(self, Chest.ribbon(q, 0.3, Vector3.BACK), Vector3.ZERO, sm)
			spurs.append([sm, Chest.length_of(q), z])
	for q in [[-184, Color(1, 0.66, 0.42), 9.0], [-207, Color(1, 0.4, 0.12), 5.0], [-221, Color(1, 0.4, 0.12), 5.5], [-234, Color(1, 0.42, 0.14), 4.5], [-249, Color(1, 0.78, 0.58), 4.0],
			[-265, Color(0.95, 0.9, 0.85), 4.0], [-281, Color(0.8, 0.87, 1.0), 6.0], [-298, Color(0.72, 0.82, 1.0), 6.5], [-316, Color(0.72, 0.82, 1.0), 6.5], [-331, Color(0.72, 0.82, 1.0), 6.0]]:
		for e in ([-1.0, 1.0] if q[0] < -200 and q[0] > -238 else [0.0]):
			var l := Kit.lamp(self, Vector3(e * 9.0, Y + (3.0 if e != 0.0 else 6.5), q[0]), q[1], 0.0, 24.0 if e != 0.0 else 30.0)
			l.hide(); lamps.append([l, q[2] * (0.6 if e != 0.0 else 1.0), float(q[0])])

## One kind of thing in every lane, close up and further off.
func _rows(q: Array, up: float, close: Mesh, far: Mesh, over: Material = null, shift := Vector3.ZERO, flat := 1.0) -> void:
	var buffer := PackedFloat32Array()
	for e in [-1.0, 1.0]:
		for j in LANES:
			for i in q[2]: put(buffer, lane(j, e) + Vector3(0, up, q[0] - q[1] * i) + shift, Vector3(0, 0, -1), 1.0, flat)
	var mid := Vector3(0, Y, q[0] - q[1] * (q[2] - 1) / 2.0)
	if close == far: many(self, buffer, close, over, 0.0, 0.0, mid); return
	var mm := many(self, buffer, close, over, 0.0, 40.0, mid)
	if close.has_meta("kind"): near.append([mm, close.get_meta("kind")])
	many(self, buffer, far, over, 40.0, 0.0, mid)

func see(v: float) -> void:
	for m in [cloth, dark]: m.set_shader_parameter("seen", v)

## The metal arrives. Each part of the line lights as it gets there.
func run() -> void:
	for m in troughs: create_tween().tween_method(func(v: float): m.set_shader_parameter("hi", v), 0.0, trough_len + 1.0, 5.0)
	for q in spurs:
		var wait: float = (FROM - q[2]) / trough_len * 5.0
		create_tween().tween_method(func(v: float): q[0].set_shader_parameter("hi", v), 0.0, q[1] + 1.0, 1.6).set_delay(wait)
	for g in HOT: create_tween().tween_property(hot[g], "shader_parameter/heat", 1.5, 3.0).set_delay(2.0 + g * 0.8).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(warm, "shader_parameter/heat", 0.42, 3.0).set_delay(5.5)
	for l in lamps:
		l[0].show()
		create_tween().tween_property(l[0], "light_energy", l[1], 1.2).set_delay(0.6 + (FROM - l[2]) / 26.0)
	create_tween().tween_method(see, 0.12, 1.0, 5.0)
