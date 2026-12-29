extends Node3D
## THE HEART: the dark opening, and one full loop of act two.
## The heart can only push metal along the low channel. Anything higher has to be carried up, as a wheel.
const FROM := {                                             # name, from, to
	"near": ["the bridge", Vector3(0, 0, -10), Vector3(0, 0, -20)],
	"high": ["the high bridge", Vector3(17, 4, -28), Vector3(27, 4, -28)],
	"far": ["the far bridge", Vector3(13, 4, -36), Vector3(13, 4, -50)],
}
const DECKS := [                                            # x, x, z, z, y, openings in the railings: [point, half width]
	[-8, 8, 12, -10, 0, [[Vector3(0, 0, -10), 1.2]]],
	[-9, 9, -20, -36, 0, [[Vector3(0, 0, -20), 1.2]]],
	[9, 17, -20, -36, 4, [[Vector3(9, 4, -33), 1.9], [Vector3(17, 4, -28), 1.2], [Vector3(13, 4, -36), 1.2]]],
	[27, 41, -21, -35, 4, [[Vector3(27, 4, -28), 1.2]]],
	[5, 21, -50, -64, 4, [[Vector3(13, 4, -50), 1.2]]],
]
const BEST := 10                                            # fewest times the metal can be worked
const HEART := Vector3(0, 13, 29)
const BIG := 1.75
const HIGH_X := 6.5
const LOW_X := -10.0
const TINY := 1.0 / 42.0
const TABLE := Vector3(-5.2, 0.9, 1.0)                     # where the model's own (12, 0, -19) sits
const MOULD := Vector3(-6.6, 0.0, -27)
const CUP := Vector3(15.6, 4.0, -30.6)
const AXLE := Vector3(34.7, 5.2, -30.4)

var hall: Cavern
var player: Player
var s := start()
var busy := true
var begun := false                                          # the heart is going
var solved := false
var moves := 0
var pump := 0.0                                             # how hard it is beating right now
var base := 0.0                                             # the light it gives between beats
var heart_m: ShaderMaterial
var slab := {}
var solid := {}
var glow := {}
var branch := {}                                            # name -> [material, length, where it leaves the low channel]
var low: ShaderMaterial
var high: ShaderMaterial
var high_len := 0.0
var ingots: Array = []
var handles: Array = []                                     # [handle, bridge]
var lamps: Array = []                                       # [light, energy]
var moon: DirectionalLight3D
var lever: Node3D
var stream: ShaderMaterial
var cast: Node3D                                            # the wheel lying in its mould
var cast_m: ShaderMaterial
var fitted: Node3D                                          # the wheel on the gate
var bars: Node3D
var pipe: Node3D                                            # the missing pipe: lying behind the gate, in the hall, on the model
var pipe_real: Node3D
var pipe_model: Node3D
var ghost: Node3D
var held_wheel: Node3D
var held_pipe: Node3D
var _next := 3.0

# ------------------------------------------------------------ the rules, shared with the automated player

static func start() -> Dictionary:
	return {"near": false, "high": false, "far": false, "wheel": "none", "axle": false, "gate": false, "pipe": "there"}

static func total(q: Dictionary) -> int: return 3 if q.pipe == "fitted" else 2

static func spare(q: Dictionary) -> int:
	return total(q) - int(q.near) - int(q.high) - int(q.far) - int(q.wheel != "none") - int(q.axle)

static func can(what: String, q: Dictionary) -> bool:
	match what:
		"near": return q.near or spare(q) > 0
		"high", "far": return q[what] or (q.pipe == "fitted" and spare(q) > 0)
		"cast": return q.wheel == "none" and spare(q) > 0
		"take": return q.wheel == "mould"
		"return": return q.wheel == "held"
		"cup": return q.wheel == "held" and not q.high
		"fit": return q.wheel == "held" and not q.gate
		"unfit": return q.axle and q.wheel == "none"
		"pipe": return q.pipe == "there" and q.gate
		"mend": return q.pipe == "held"
	return false

static func after(what: String, q: Dictionary) -> Dictionary:
	var n := q.duplicate()
	match what:
		"near", "high", "far": n[what] = not q[what]
		"cast": n.wheel = "mould"
		"take": n.wheel = "held"
		"unfit": n.wheel = "held"; n.axle = false
		"return": n.wheel = "none"
		"cup": n.wheel = "none"; n.high = true
		"fit": n.wheel = "none"; n.axle = true; n.gate = true
		"pipe": n.pipe = "held"
		"mend": n.pipe = "fitted"
	return n

# ------------------------------------------------------------ building

func _ready() -> void:
	hall = Cavern.new()
	add_child(hall)
	hall.build(14, -1, Cavern.TIERS, false)                 # no figures: they are kept for the end of the act
	hall.heart = 0.0; hall.env.ambient_light_energy = 0.015
	moon = DirectionalLight3D.new()
	moon.basis = Basis.looking_at(Vector3(0.35, -0.7, -0.6)); moon.light_color = Color(0.55, 0.68, 1.0); moon.light_energy = 0.0
	add_child(moon)
	var deck := hall.mat(Color(0.3, 0.29, 0.28), 0.4, 0.7, 0.2)
	for d in DECKS: _deck(d, deck)
	_ramp(deck)
	for k in FROM: _span(k)
	_heart()
	_channels()
	_post(Vector3(-2.4, 0, -8.2), "near", deck); _post(Vector3(-2.4, 0, -21.8), "near", deck)
	_post(Vector3(15.6, 4, -25.4), "high", deck); _post(Vector3(10.6, 4, -34.4), "far", deck)
	_mould(deck)
	_gate(deck)
	_model(deck)
	_start_lever(deck)
	player = Player.spawn(self, Vector3(0, 0.1, -7), PI)
	player.step_sound = "step_metal"
	player.kill_y = -25
	Cavern.cast_shadow_as(player, Figure.build(1, 0, hall.stone, hall.iron))
	held_wheel = Node3D.new(); held_pipe = Node3D.new()
	for h in [held_wheel, held_pipe]: player.hand.add_child(h); h.hide()
	_wheel(held_wheel, Kit.mat(Color(0.35, 0.3, 0.27), 0.5, 0.5)); held_wheel.scale = Vector3.ONE * 0.5; held_wheel.rotation.x = 1.1
	_pipe_shape(held_pipe, 0.03, Kit.mat(Color(0.62, 0.45, 0.24), 0.45, 0.5)); held_pipe.position = Vector3(-0.8, 0.02, 0)
	HUD.title("The Heart", "")
	Sfx.loop("drone_deep", -20.0, 4.0)

func _deck(d: Array, m: Material) -> void:
	var y := float(d[4])
	var a := Vector3(d[0], y, d[2]); var c := Vector3(d[1], y, d[3])
	Kit.box(hall, Vector3(c.x - a.x, 0.4, a.z - c.z), (a + c) / 2 - Vector3(0, 0.2, 0), m)
	Kit.box(hall, Vector3(5, 90, 6), (a + c) / 2 - Vector3(0, 45.4, 0), hall.shell, false)
	var l := Kit.lamp(hall, (a + c) / 2 + Vector3(0, 3.4, 0), Color(1, 0.75, 0.5), 0.0, 14.0)
	lamps.append([l, 2.4])
	for e in [[a, Vector3(c.x, y, a.z)], [Vector3(a.x, y, c.z), c], [a, Vector3(a.x, y, c.z)], [Vector3(c.x, y, a.z), c]]:
		var u: Vector3 = (e[1] - e[0]).normalized()
		var at: Vector3 = e[0]
		for g in d[5]:
			if Geometry3D.get_closest_point_to_segment(g[0], e[0], e[1]).distance_to(g[0]) < 0.1:
				hall.rail(at, g[0] - u * g[1]); at = g[0] + u * g[1]
		hall.rail(at, e[1])

func _ramp(m: Material) -> void:
	var run := Vector2(10, 4)
	Kit.box(hall, Vector3(3, 0.3, run.length()), Vector3(7.5, 1.86, -26), m, true, Vector3(atan2(4, 10), 0, 0))
	Kit.box(hall, Vector3(3, 0.4, 4), Vector3(7.5, 3.8, -33), m)
	hall.rail(Vector3(6, 4, -31), Vector3(6, 4, -35)); hall.rail(Vector3(6, 4, -35), Vector3(9, 4, -35))
	for y in [0.55, 1.05]: Kit.box(hall, Vector3(0.07, 0.07, run.length()), Vector3(6, 2.0 + y, -26), hall.iron, false, Vector3(atan2(4, 10), 0, 0))
	Kit.blocker(hall, Vector3(0.1, 7, 9), Vector3(6, 3.5, -26.5))

func _span(k: String) -> void:
	var a: Vector3 = FROM[k][1]; var c: Vector3 = FROM[k][2]
	var L := a.distance_to(c)
	var n := Node3D.new()
	n.position = (a + c) / 2; n.basis = Basis.looking_at((c - a).normalized())
	hall.add_child(n)
	for e in [-1.0, 1.0]: Kit.box(n, Vector3(0.12, 0.3, L), Vector3(e * 1.2, -0.12, 0), hall.iron, false)
	for j in int(L / 2) + 1: Kit.box(n, Vector3(2.4, 0.08, 0.1), Vector3(0, -0.24, -L / 2 + j * 2), hall.iron, false)
	var m := Cavern.melt(L, 0.35, true, 2.2)
	var line := PackedVector3Array([Vector3(0, 0, L / 2), Vector3.ZERO, Vector3(0, 0, -L / 2)])
	for y in [-0.02, -0.2]: Kit.shape(n, Cavern.ribbon(line, 2.3), Vector3(0, y, 0), m)
	slab[k] = m
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 0.3, L + 0.1)
	cs.shape = box; cs.position.y = -0.17; cs.disabled = true
	b.add_child(cs); n.add_child(b)
	solid[k] = cs
	for e in [-1.0, 1.0]: Kit.blocker(n, Vector3(0.1, 3, L), Vector3(e * 1.2, 1.5, 0))
	glow[k] = Kit.lamp(n, Vector3(0, 1.2, 0), Color(1, 0.42, 0.12), 0.0, 14.0)

# the heart itself: a few swellings run together
const LOBES := [[Vector3(0, -1.0, 0), Vector3(5.4, 6.6, 4.6)], [Vector3(-1.4, -5.8, -0.8), Vector3(2.8, 4.2, 2.7)],
	[Vector3(-4.0, 4.4, 0), Vector3(3.2, 2.9, 3.0)], [Vector3(3.8, 4.8, 0.4), Vector3(3.3, 3.2, 3.1)], [Vector3(0.6, 5.6, 0), Vector3(2.6, 3.2, 2.4)]]

static func _field(p: Vector3) -> float:
	var d := 99.0
	for l in LOBES:
		var r: Vector3 = l[1]
		var e: float = (((p - l[0]) / r).length() - 1.0) * minf(r.x, minf(r.y, r.z))
		var h := clampf(0.5 + 0.5 * (d - e) / 1.1, 0.0, 1.0)
		d = lerpf(d, e, h) - 1.1 * h * (1.0 - h)
	return d

static func heart_mesh() -> ArrayMesh:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := 72; var h := 44
	for i in h + 1:
		for j in w:
			var a := PI * i / h; var o := TAU * j / w
			var d := Vector3(sin(a) * cos(o), cos(a), sin(a) * sin(o))
			var r0 := 0.5; var r1 := 14.0
			for q in 13:
				var mid := (r0 + r1) / 2
				if _field(d * mid) < 0.0: r0 = mid
				else: r1 = mid
			t.add_vertex(d * r0)
			if i < h:
				var k := i * w + j; var k2 := i * w + (j + 1) % w
				for q in [k, k + w, k2, k2, k + w, k2 + w]: t.add_index(q)     # clockwise from outside, or it shows inside out
	t.generate_normals()
	return t.commit()

static func _high_line() -> PackedVector3Array:            # from the top of the heart over to the high channel
	var c := Curve3D.new()
	c.add_point(Vector3(6.5, 25, 28), Vector3.ZERO, Vector3(0, 8, 0))
	c.add_point(Vector3(HIGH_X, 7.2, 14), Vector3(0, 19, 1.0), Vector3.ZERO)
	return c.tessellate_even_length(5, 0.6)

static func _part(p: PackedVector3Array, a: float, b: float) -> PackedVector3Array:
	return p.slice(int(a * (p.size() - 1)), int(b * (p.size() - 1)) + 1)

func _heart() -> void:
	heart_m = ShaderMaterial.new()
	heart_m.shader = load("res://heart/heart.gdshader")
	heart_m.set_shader_parameter("noise", Cavern.noise())
	var mesh := heart_mesh()
	Kit.shape(hall, mesh, HEART, heart_m).scale = Vector3.ONE * BIG
	set_meta("mesh", mesh)
	# vessels, and what holds it up
	for v in [[Vector3(-7, 20, 29), Vector3(-1, 13, 1), Vector3(-34, 27, 40), Vector3(8, 5, -4), 2.4], [Vector3(1, 25, 29), Vector3(0, 10, 0), Vector3(-2, 90, 31), Vector3(0, -20, 0), 2.7],
			[Vector3(8.5, 15, 29), Vector3(8, 4, -1), Vector3(32, 10, 40), Vector3(-7, 4, -5), 1.9], [Vector3(-7, 9, 27), Vector3(-6, 2, -3), Vector3(LOW_X, 1.0, 18), Vector3(0, 5, 1), 1.1]]:
		var c := Curve3D.new()
		c.add_point(v[0], Vector3.ZERO, v[1]); c.add_point(v[2], v[3], Vector3.ZERO)
		var p := c.tessellate_even_length(5, 1.2)
		Kit.shape(hall, Cavern.tube(p, v[4], 16), Vector3.ZERO, hall.iron)
		for i in range(3, p.size() - 1, 5): Kit.shape(hall, Cavern.tube(p.slice(i, i + 2), v[4] * 1.16, 16), Vector3.ZERO, hall.shell)
	for q in [[Vector3(-15, 5, 14), Color(1, 0.55, 0.3), 9.0], [Vector3(15, 24, 13), Color(0.6, 0.72, 1.0), 7.0]]:
		lamps.append([Kit.lamp(hall, q[0], q[1], 0.0, 34.0), q[2]])
	var line := _high_line()
	for q in [[0.0, 0.22], [0.8, 1.0]]: Kit.shape(hall, Cavern.tube(_part(line, q[0], q[1]), 0.95), Vector3.ZERO, hall.iron)
	pipe_real = Kit.shape(hall, Cavern.tube(_part(line, 0.2, 0.82), 1.15), Vector3(0, 70, 0), hall.iron)
	pipe_real.hide()
	# the way up from below, dry until you open it
	for e in 4: Kit.cyl(hall, 0.25, 0.25, 70, Vector3(-1.2 + 2.6 * (e % 2) - 1.3, -34, 24 + 2.6 * int(e / 2)), hall.iron, false)
	stream = Cavern.melt(70.0, 0.2, true, 1.8)
	Kit.shape(hall, Cavern.ribbon(PackedVector3Array([Vector3(-1.3, -69, 25), Vector3(-1.3, -30, 25), Vector3(-1.3, 1, 25)]), 2.0, Vector3.RIGHT), Vector3.ZERO, stream)

func _run(p: PackedVector3Array, w: float, trough := true) -> ShaderMaterial:
	var m := Cavern.melt(Cavern.length_of(p), 0.2)
	Kit.shape(hall, Cavern.ribbon(p, w), Vector3.ZERO, m)
	if trough:
		for i in range(1, p.size()):
			var n := Node3D.new()
			n.position = (p[i] + p[i - 1]) / 2 - Vector3(0, 0.3, 0)
			n.basis = Basis.looking_at((p[i] - p[i - 1]).normalized())
			hall.add_child(n)
			var L := p[i].distance_to(p[i - 1])
			Kit.box(n, Vector3(w + 0.4, 0.35, L), Vector3(0, 0, 0), hall.iron, false)
			for e in [-1.0, 1.0]: Kit.box(n, Vector3(0.14, 0.6, L), Vector3(e * (w / 2 + 0.13), 0.1, 0), hall.iron, false)
	return m

func _channels() -> void:
	low = _run(PackedVector3Array([Vector3(LOW_X, 0.9, 18), Vector3(LOW_X, 0.9, -10), Vector3(LOW_X, 0.9, -34)]), 1.0)
	var h := PackedVector3Array([Vector3(HIGH_X, 7, 14), Vector3(HIGH_X, 7, -20), Vector3(HIGH_X, 7, -44)])
	high = _run(h, 1.0); high_len = Cavern.length_of(h)
	for e in [-1.0, 1.0]:                                   # slits, so that you can see from below when it is full
		Kit.shape(hall, Cavern.ribbon(h, 0.2, Vector3.UP), Vector3(e * 0.72, -0.2, 0), high)
	Kit.shape(hall, Cavern.ribbon(h, 0.3), Vector3(0, -0.5, 0), high)
	for i in 6:                                             # hung from far above
		for e in [-0.75, 0.75]: Kit.box(hall, Vector3(0.08, 60, 0.08), Vector3(HIGH_X + e, 37, 12 - i * 11), hall.iron, false)
	for i in 5: Kit.box(hall, Vector3(0.5, 60, 0.5), Vector3(LOW_X, -29.6, 14 - i * 11), hall.iron, false)
	var ways := {
		"near": [PackedVector3Array([Vector3(LOW_X, 0.88, -15), Vector3(-5, 0.4, -15), Vector3(-1.2, 0.0, -15)]), 33.0],
		"cast": [PackedVector3Array([Vector3(LOW_X, 0.88, -27), Vector3(-8.5, 0.86, -27), Vector3(-7.2, 0.84, -27)]), 45.0],
		"high": [PackedVector3Array([Vector3(HIGH_X, 6.95, -18.5), Vector3(21, 5.4, -18.5), Vector3(21.01, 4.1, -26.8)]), 0.0],
		"far": [PackedVector3Array([Vector3(HIGH_X, 6.95, -43), Vector3(9, 5.6, -43), Vector3(11.8, 4.1, -43)]), 0.0],
	}
	for k in ways: branch[k] = [_run(ways[k][0], 0.6), Cavern.length_of(ways[k][0]), ways[k][1]]
	# the cup that feeds the high bridge
	var chute := PackedVector3Array([Vector3(CUP.x, 5.0, CUP.z), Vector3(17.6, 4.9, -30.3), Vector3(18.6, 4.1, -29.2)])
	branch["cup"] = [_run(chute, 0.45), Cavern.length_of(chute), 0.0]

## A post with a lever, and the metal you have left shown on top.
func _post(at: Vector3, k: String, m: Material) -> void:
	Kit.box(hall, Vector3(0.7, 0.95, 0.9), at + Vector3(0, 0.475, 0), m)
	var h := Node3D.new()
	h.position = at + Vector3(0.12, 0.95, 0); h.rotation.x = 0.5
	hall.add_child(h)
	Kit.box(h, Vector3(0.05, 0.4, 0.05), Vector3(0, 0.2, 0), hall.stone, false)
	Kit.ball(h, 0.06, Vector3(0, 0.42, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.4))
	handles.append([h, k])
	for u in 3:
		var e := Kit.mat(Color(1, 0.4, 0.1), 0.7, 0.0, 2.5)
		ingots.append([u, e, Kit.box(hall, Vector3(0.12, 0.07, 0.2), at + Vector3(-0.2, 0.99, -0.27 + u * 0.27), e, false)])
	Kit.use(hall, Vector3(0.8, 0.8, 0.9), at + Vector3(0, 1.25, 0), func(): return _say(k), func(): act(k))

func _wheel(n: Node3D, m: Material) -> void:
	var t := TorusMesh.new()
	t.inner_radius = 0.34; t.outer_radius = 0.46
	Kit.shape(n, t, Vector3.ZERO, m)
	for j in 3: Kit.box(n, Vector3(0.78, 0.06, 0.07), Vector3.ZERO, m, false, Vector3(0, j * PI / 3, 0))

func _pipe_shape(n: Node3D, k: float, m: Material) -> void:
	var p := _part(_high_line(), 0.2, 0.82)
	var mid := (p[0] + p[-1]) / 2
	for i in p.size(): p[i] = (p[i] - mid) * k
	Kit.shape(n, Cavern.tube(p, 1.15 * k), Vector3.ZERO, m)

func _mould(m: Material) -> void:
	Kit.box(hall, Vector3(1.5, 0.8, 1.5), MOULD + Vector3(0, 0.4, 0), m)
	var t := TorusMesh.new()
	t.inner_radius = 0.5; t.outer_radius = 0.62
	Kit.shape(hall, t, MOULD + Vector3(0, 0.82, 0), hall.iron)
	cast = Node3D.new()
	cast.position = MOULD + Vector3(0, 0.84, 0)
	hall.add_child(cast)
	cast_m = Cavern.melt(1.0, 0.8, false, 2.2)
	cast_m.set_shader_parameter("hi", 2.0)
	_wheel(cast, cast_m); cast.hide()
	Kit.use(hall, Vector3(1.4, 0.7, 1.4), MOULD + Vector3(0, 1.0, 0), func(): return _say("wheel"), func(): act({"mould": "take", "held": "return"}.get(s.wheel, "cast")))
	Kit.cyl(hall, 0.42, 0.25, 0.5, CUP + Vector3(0, 0.85, 0), m, false)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.36; rim.outer_radius = 0.5
	Kit.shape(hall, rim, CUP + Vector3(0, 1.1, 0), hall.stone)
	Kit.cyl(hall, 0.36, 0.36, 0.02, CUP + Vector3(0, 1.1, 0), Kit.mat(Color(0.16, 0.035, 0.012), 0.9, 0.0, 0.6), false)
	lamps.append([Kit.lamp(hall, CUP + Vector3(-0.6, 2.4, 0), Color(1, 0.7, 0.45), 0.0, 4.5), 2.0])
	Kit.box(hall, Vector3(0.5, 0.7, 0.5), CUP + Vector3(0, 0.35, 0), m)
	Kit.use(hall, Vector3(1.0, 0.9, 1.0), CUP + Vector3(0, 0.95, 0), func(): return _say("cup"), func(): act("cup"))

func _gate(m: Material) -> void:
	for i in 29:
		var z := -21.0 - i * 0.5
		if absf(z + 28.0) > 1.3: Kit.box(hall, Vector3(0.1, 4.2, 0.1), Vector3(35.5, 6.1, z), hall.iron, false)
	for y in [5.2, 8.1]:
		for q in [[-21.0, -26.7], [-29.3, -35.0]]: Kit.box(hall, Vector3(0.18, 0.18, 5.7), Vector3(35.5, y, (q[0] + q[1]) / 2), hall.iron, false)
	for q in [-23.85, -32.15]: Kit.blocker(hall, Vector3(0.3, 5, 5.7), Vector3(35.5, 6.5, q))
	for e in [-1.0, 1.0]: Kit.box(hall, Vector3(0.5, 5.4, 0.4), Vector3(35.5, 6.7, -28 + e * 1.45), hall.iron)
	Kit.box(hall, Vector3(0.5, 0.5, 3.3), Vector3(35.5, 9.4, -28), hall.iron, false)
	bars = Node3D.new()
	bars.position = Vector3(35.5, 4, -28)
	hall.add_child(bars)
	for i in 6: Kit.box(bars, Vector3(0.12, 3.4, 0.12), Vector3(0, 1.8, -1.0 + i * 0.4), hall.stone, false)
	for y in [0.6, 3.0]: Kit.box(bars, Vector3(0.16, 0.16, 2.4), Vector3(0, y, 0), hall.stone, false)
	Kit.blocker(bars, Vector3(0.3, 5, 2.6), Vector3(0, 2.5, 0))
	Kit.box(hall, Vector3(0.5, 1.8, 0.5), Vector3(AXLE.x + 0.4, 4.9, AXLE.z), m)
	Kit.cyl(hall, 0.08, 0.08, 0.5, AXLE + Vector3(0.1, 0, 0), hall.stone, false, Vector3(0, 0, PI / 2))
	fitted = Node3D.new()
	fitted.position = AXLE - Vector3(0.1, 0, 0); fitted.basis = Basis(Vector3.BACK, PI / 2)
	hall.add_child(fitted)
	_wheel(fitted, hall.stone); fitted.hide()
	Kit.use(hall, Vector3(0.8, 1.2, 1.2), AXLE, func(): return _say("axle"), func(): act("unfit" if s.axle else "fit"))
	Kit.box(hall, Vector3(1, 0.9, 1), Vector3(39, 4.45, -28), m)
	lamps.append([Kit.lamp(hall, Vector3(38.4, 6.6, -28), Color(1, 0.8, 0.5), 0.0, 6.0), 3.0])
	pipe = Node3D.new()
	pipe.position = Vector3(39, 5.2, -28); pipe.rotation.y = PI / 2
	hall.add_child(pipe)
	_pipe_shape(pipe, 0.075, Kit.mat(Color(0.62, 0.45, 0.24), 0.45, 0.5, 0.12))
	Kit.use(hall, Vector3(1.2, 1.2, 1.2), Vector3(39, 5.2, -28), func(): return "Take the pipe" if can("pipe", s) and not busy else "", func(): act("pipe"))

## The same place, sixty times smaller. It uses the same metal, so it always shows what is really there.
func _model(m: Material) -> void:
	var brass := Kit.mat(Color(0.72, 0.56, 0.34), 0.55, 0.15)
	var dark := Kit.mat(Color(0.2, 0.17, 0.14), 0.6, 0.4)
	Kit.box(hall, Vector3(1.6, 0.12, 2.6), TABLE - Vector3(0, 0.14, 0), m)
	Kit.box(hall, Vector3(1.1, 0.7, 1.9), TABLE - Vector3(0, 0.55, 0), m)
	var n := Node3D.new()
	n.position = TABLE - Vector3(12, 0, -19) * TINY; n.scale = Vector3.ONE * TINY
	hall.add_child(n)
	for d in DECKS:
		var c := Vector3((d[0] + d[1]) / 2.0, d[4] - 0.7, (d[2] + d[3]) / 2.0)
		Kit.box(n, Vector3(d[1] - d[0], 1.4, d[2] - d[3]), c, brass, false)
		Kit.box(n, Vector3(3, d[4] + 3.0, 3), Vector3(c.x, d[4] / 2.0 - 2.5, c.z), dark, false)
	Kit.box(n, Vector3(3, 1, 10.8), Vector3(7.5, 1.9, -26), brass, false, Vector3(atan2(4, 10), 0, 0))
	for k in FROM:
		var a: Vector3 = FROM[k][1]; var c: Vector3 = FROM[k][2]
		var side := (c - a).normalized().cross(Vector3.UP)
		for e in [-1.5, 1.5]: Kit.shape(n, Cavern.tube(PackedVector3Array([a + side * e, c + side * e]), 0.22, 6), Vector3.ZERO, dark)
		Kit.shape(n, Cavern.ribbon(PackedVector3Array([a, (a + c) / 2, c]), 2.6), Vector3(0, 0.1, 0), slab[k])
	for q in [[LOW_X, 0.9, 18.0, -34.0, low], [HIGH_X, 7.0, 14.0, -44.0, high]]:
		var p := PackedVector3Array([Vector3(q[0], q[1], q[2]), Vector3(q[0], q[1], (q[2] + q[3]) / 2), Vector3(q[0], q[1], q[3])])
		Kit.shape(n, Cavern.ribbon(p, 1.7), Vector3(0, 0.6, 0), q[4])
		Kit.box(n, Vector3(2.3, 1.0, q[2] - q[3]), Vector3(q[0], q[1], (q[2] + q[3]) / 2), dark, false)
	for z in [10.0, -14.0, -42.0]: Kit.box(n, Vector3(0.6, 9, 0.6), Vector3(HIGH_X, 2.5, z), dark, false)
	Kit.shape(n, get_meta("mesh"), HEART, heart_m).scale = Vector3.ONE * BIG
	Kit.box(n, Vector3(1.5, 9, 1.5), Vector3(0, -3, 27), dark, false)
	var line := _high_line()
	for q in [[0.0, 0.22], [0.8, 1.0]]: Kit.shape(n, Cavern.tube(_part(line, q[0], q[1]), 1.1), Vector3.ZERO, brass)
	pipe_model = Kit.shape(n, Cavern.tube(_part(line, 0.2, 0.82), 1.3), Vector3.ZERO, brass); pipe_model.hide()
	var g := Kit.mat(Color(1, 0.6, 0.15, 0.4), 0.6, 0.0, 0.8); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost = Kit.shape(n, Cavern.tube(_part(line, 0.2, 0.82), 1.3), Vector3.ZERO, g); ghost.hide()
	for i in 6:                                             # the ribs over it, cut away on your side
		var p := PackedVector3Array()
		for j in 12: p.append(Vector3(41 - 58 * (1.0 - cos(j / 11.0 * 1.25)), -2 + 42 * sin(j / 11.0 * 1.25), 14 - i * 15))
		Kit.shape(n, Cavern.tube(p, 0.7, 6), Vector3.ZERO, dark)
	lamps.append([Kit.lamp(hall, TABLE + Vector3(0.9, 1.7, 0.2), Color(1, 0.82, 0.62), 0.0, 5.0), 4.0])
	Kit.use(hall, Vector3(1.5, 0.9, 2.5), TABLE + Vector3(0, 0.3, 0), func(): return _say("model"), func(): act("mend"))

func _start_lever(m: Material) -> void:
	var at := Vector3(1.8, 0, 9.6)
	Kit.box(hall, Vector3(0.7, 1.0, 0.7), at + Vector3(0, 0.5, 0), m)
	lever = Node3D.new()
	lever.position = at + Vector3(0, 1.0, 0); lever.rotation.x = -0.6
	hall.add_child(lever)
	Kit.box(lever, Vector3(0.07, 0.7, 0.07), Vector3(0, 0.35, 0), hall.stone, false)
	Kit.ball(lever, 0.09, Vector3(0, 0.72, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.5))
	Kit.lamp(hall, at + Vector3(0, 2.4, -0.6), Color(1, 0.6, 0.3), 0.9, 5.0)
	Kit.lamp(hall, Vector3(0, 2.2, -3), Color(1, 0.65, 0.4), 0.35, 6.0)
	Kit.use(hall, Vector3(0.9, 1.3, 0.9), at + Vector3(0, 1.3, 0), func(): return "" if begun else "Pull the lever", begin)

# ------------------------------------------------------------ what happens

func begin() -> void:
	if begun: return
	begun = true
	_next = 1e9
	create_tween().tween_property(lever, "rotation:x", 0.7, 0.6).set_trans(Tween.TRANS_BACK)
	Sfx.play("clang", -6.0, 0.7)
	await get_tree().create_timer(1.4, false).timeout
	Sfx.play("rumble", -5.0, 0.7); player.shake(0.35)
	var t := create_tween()
	t.tween_method(func(v: float): stream.set_shader_parameter("hi", v), 0.0, 71.0, 2.6).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func(): Sfx.play("sizzle", -8.0, 0.5))
	t.tween_method(func(v: float): heart_m.set_shader_parameter("fill", v), 0.02, 1.0, 4.5).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(self, "base", 0.16, 4.5)
	await t.finished
	await get_tree().create_timer(1.6, false).timeout      # full, and still. Then:
	Sfx.play("awe_sleeper", -6.0)
	_beat(1.6)
	player.shake(0.7)
	var w := create_tween().set_parallel()
	w.tween_property(self, "base", 0.3, 2.5)
	w.tween_property(moon, "light_energy", 0.5, 5.0)
	w.tween_property(hall.env, "ambient_light_energy", 0.5, 5.0)
	for l in lamps: w.tween_property(l[0], "light_energy", l[1], 4.0)
	w.tween_property(hall, "front", 70.0, 5.0).from(0.0)
	_next = 4.2
	busy = false
	await get_tree().create_timer(6.0, false).timeout
	HUD.now("There is only enough metal for two things at a time.", 5.0)

func _beat(hard := 1.0) -> void:
	Sfx.play("boom", (-9.0 if begun else -11.0) + 5.0 * (hard - 1.0), 0.55)
	var t := create_tween()
	t.tween_property(self, "pump", hard, 0.13).set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "pump", 0.25 * hard, 0.24)
	t.tween_callback(func(): Sfx.play("thump", -12.0, 0.5))
	t.tween_property(self, "pump", 0.6 * hard, 0.12)
	t.tween_property(self, "pump", 0.0, 0.9).set_trans(Tween.TRANS_SINE)

func _say(k: String) -> String:
	if busy or solved: return ""
	match k:
		"near", "high", "far":
			if s[k]: return "Melt %s and take the metal back" % FROM[k][0]
			if k != "near" and s.pipe != "fitted": return "The heart is too weak to push metal up here"
			return "Pour %s" % FROM[k][0] if spare(s) > 0 else "No metal left"
		"wheel":
			if s.wheel == "mould": return "Take the wheel"
			if s.wheel == "held": return "Melt the wheel and take the metal back"
			return "Cast a wheel" if spare(s) > 0 else "No metal left"
		"cup":
			if s.high: return ""
			return "Melt the wheel into the high bridge" if s.wheel == "held" else "A melting cup, for metal you bring yourself"
		"axle":
			if s.axle: return "Take the wheel back" if s.wheel == "none" else ""
			if s.gate: return ""
			return "Fit the wheel and turn it" if s.wheel == "held" else "The wheel is missing"
		"model":
			if s.pipe == "fitted": return ""
			return "Fit the pipe" if s.pipe == "held" else "A pipe is missing from the top of the heart"
	return ""

func act(what: String) -> void:
	if busy or solved: return
	if not can(what, s):
		Sfx.play("clang", -16.0, 1.4)
		return
	busy = true
	var was := s
	s = after(what, s)
	if not what in ["take", "pipe", "unfit"]: moves += 1
	match what:
		"near", "high", "far":
			for h in handles:
				if h[1] == what: create_tween().tween_property(h[0], "rotation:x", -0.5 if s[what] else 0.5, 0.3)
			Sfx.play("clang", -9.0, 0.9); _beat()
			if was[what]: await _drain(what)
			else:
				await _send(what)
				await _harden(what)
		"cast":
			_beat()
			await _send("cast")
			cast.show(); cast_m.set_shader_parameter("cool", 0.0); Sfx.play("sizzle", -10.0, 0.7)
			await create_tween().tween_method(func(v: float): cast_m.set_shader_parameter("cool", v), 0.0, 1.0, 1.8).finished
			Sfx.play("thump", -8.0, 1.2)
		"take": cast.hide(); Sfx.play("click", -5.0, 0.6)
		"return":
			cast.show(); Sfx.play("sizzle", -10.0, 0.5)
			await create_tween().tween_method(func(v: float): cast_m.set_shader_parameter("cool", v), 1.0, 0.0, 0.9).finished
			cast.hide()
			await _back("cast")
		"cup":
			Sfx.play("clang", -8.0, 1.1); Sfx.play("sizzle", -9.0, 0.6)
			await _slug(branch["cup"][0], 0.0, branch["cup"][1], 1.2)
			await _harden("high")
		"fit":
			fitted.show(); Sfx.play("clang", -6.0, 1.0)
			var t := create_tween()
			t.tween_interval(0.4)
			t.tween_callback(func(): Sfx.play("groan", -6.0, 0.9))
			t.tween_method(func(v: float): fitted.basis = Basis(Vector3.BACK, PI / 2) * Basis(Vector3.UP, v), 0.0, TAU, 2.6).set_trans(Tween.TRANS_QUAD)
			t.parallel().tween_property(bars, "position:y", 8.4, 2.6).set_trans(Tween.TRANS_QUAD)
			await t.finished
			Sfx.play("thump", -5.0, 0.8)
		"unfit": fitted.hide(); Sfx.play("clang", -9.0, 1.2)
		"pipe": pipe.hide(); Sfx.play("click", -5.0, 0.7)
		"mend": await _mend()
	busy = false

## Metal along the low channel and into a mould. The high ones are fed straight from the full high channel.
func _send(k: String) -> void:
	Sfx.play("rumble", -12.0, 0.9)
	if branch[k][2] > 0.0: await _slug(low, 0.0, branch[k][2], branch[k][2] / 38.0)
	await _slug(branch[k][0], 0.0, branch[k][1], 0.5)

func _back(k: String) -> void:
	await _slug(branch[k][0], branch[k][1], 0.0, 0.4)
	if branch[k][2] > 0.0: await _slug(low, branch[k][2], 0.0, branch[k][2] / 38.0)
	_beat(0.8)

func _slug(m: ShaderMaterial, a: float, b: float, time: float) -> void:
	var t := create_tween()
	t.tween_method(func(v: float):
		var tail := v - signf(b - a) * minf(absf(v - a), 12.0)
		m.set_shader_parameter("lo", minf(v, tail)); m.set_shader_parameter("hi", maxf(v, tail)), a, b, time)
	await t.finished
	m.set_shader_parameter("lo", 0.0); m.set_shader_parameter("hi", 0.0)

func _harden(k: String) -> void:
	var m: ShaderMaterial = slab[k]
	m.set_shader_parameter("cool", 0.0)
	Sfx.play("sizzle", -12.0, 0.6)
	var L: float = FROM[k][1].distance_to(FROM[k][2])
	var t := create_tween()
	t.tween_method(func(v: float): m.set_shader_parameter("hi", v), 0.0, L + 0.2, 1.3)
	t.parallel().tween_property(glow[k], "light_energy", 3.5, 1.3)
	t.tween_interval(0.4)
	t.tween_method(func(v: float): m.set_shader_parameter("cool", v), 0.0, 1.0, 1.7)
	t.parallel().tween_property(glow[k], "light_energy", 0.7, 1.7)
	await t.finished
	solid[k].set_deferred("disabled", false)
	Sfx.play("thump", -4.0, 0.8)

func _drain(k: String) -> void:
	solid[k].set_deferred("disabled", true)
	var m: ShaderMaterial = slab[k]
	var L: float = FROM[k][1].distance_to(FROM[k][2])
	Sfx.play("sizzle", -12.0, 0.5)
	var t := create_tween()
	t.tween_method(func(v: float): m.set_shader_parameter("cool", v), 1.0, 0.0, 0.8)
	t.parallel().tween_property(glow[k], "light_energy", 3.5, 0.8)
	t.tween_method(func(v: float): m.set_shader_parameter("hi", v), L + 0.2, 0.0, 0.9)
	t.parallel().tween_property(glow[k], "light_energy", 0.0, 0.9)
	await t.finished
	await _back(k)

## The model is mended, and so is the hall behind you: more metal, and a channel you could not use before.
func _mend() -> void:
	pipe_model.show()
	Sfx.play("clang", -7.0, 1.1)
	await get_tree().create_timer(0.7, false).timeout
	pipe_real.show()
	Sfx.play("groan", -3.0, 0.7)
	await create_tween().tween_property(pipe_real, "position:y", 0.0, 3.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).finished
	Sfx.play("clang", -3.0, 0.5); player.shake(0.4)
	await get_tree().create_timer(0.8, false).timeout
	_beat(1.7)
	Sfx.play("rumble", -6.0, 0.7)
	var t := create_tween().set_parallel()
	t.tween_property(self, "base", 0.45, 3.0)
	t.tween_property(hall, "front", 190.0, 4.0)
	t.tween_method(func(v: float): high.set_shader_parameter("hi", v), 0.0, high_len + 1.0, 3.0)
	await t.finished
	HUD.now("The heart is stronger. There is more metal, and it reaches higher.", 5.0)

func _finish() -> void:
	solved = true
	_next = 1e9
	await get_tree().create_timer(1.0, false).timeout
	for i in 4:                                             # each beat pushes the light further down the hall
		_beat(1.2 + i * 0.25)
		player.shake(0.25 + i * 0.05)
		create_tween().tween_property(hall, "front", [330.0, 560.0, 900.0, 1500.0][i], 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		create_tween().tween_property(self, "base", 0.5 + i * 0.12, 2.0)
		if i == 0: Sfx.play("awe_sleeper", -4.0)
		await get_tree().create_timer(3.0, false).timeout
	await get_tree().create_timer(4.0, false).timeout
	HUD.end_card("The Heart", "You worked the metal %d times. The fewest is %d.\n\nWhen did you see that the wheel could be a bridge?" % [moves, BEST])

func _process(dt: float) -> void:
	_next -= dt
	if _next <= 0.0 and not HUD.ending:
		_beat(1.0 if begun else 0.8)
		_next = 4.5 if begun else 6.0
	hall.heart = base * (1.0 + pump * 0.55) + (0.0 if begun else pump * 0.05)
	heart_m.set_shader_parameter("beat", pump)
	for q in ingots:
		q[1].emission_energy_multiplier = 2.5 if begun and q[0] < spare(s) else 0.02
		q[2].visible = q[0] < total(s)
	held_wheel.visible = s.wheel == "held"; held_pipe.visible = s.pipe == "held"
	ghost.visible = s.pipe == "held"
	if player.is_on_floor():                                # a fall puts you back on the deck you left
		var at := player.global_position
		for d in DECKS:
			if at.x > d[0] + 0.8 and at.x < d[1] - 0.8 and at.z < d[2] - 0.8 and at.z > d[3] + 0.8 and absf(at.y - d[4]) < 0.3: player.respawn = at
		if at.z < -52.0 and not solved and not busy: _finish()
