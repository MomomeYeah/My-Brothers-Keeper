extends Node3D
## What the climb is built from: platforms, gates, channels, pipes, levers and the heart. act_two.gd puts them together.
const BIG := 2.4                                            # the heart's mesh is drawn this much bigger, before CHEST.f
const HEART := Vector3(0, 52, 48)                           # where the vessels were first drawn round it
const BASIN := Vector3(0, -8, 30)
## The chest's size and place, how much bigger the heart is than it was first drawn, where it hangs, how finely it is plated, how far it swells and how slowly it beats
const CHEST := {"k": 4.3, "off": Vector3(0, 36, -80), "f": 6.67, "heart": Vector3(0, 200, 160), "fine": 3.0, "swell": 0.55, "slow": 2.4}

var hall: Chest
var player: Player
var hub: Node3D                                             # the platform with the table, which rises
var core: Node3D                                            # the heart, and the great vessels it hangs from
var trim: Node3D                                            # the frame round it
var links: Node3D                                           # the pipes between the heart and where you are
var mini: Node3D                                            # the model
var lamp_m: StandardMaterial3D
var heart_l: Array = []
var s := {}
var busy := true
var begun := false
var moves := 0
var pump := 0.0
var base := 0.0
var amount := 0.0                                           # how full the channel is, 0 to 1
var lift := 0.0                                             # how high the hub should be
var heart_m: ShaderMaterial
var mini_m: ShaderMaterial                                  # the model's heart: fewer plates, or they turn to speckles
var slab := {}
var solid := {}
var glow := {}
var chute := {}                                             # name -> [material, length, sluice gate]
var gutter := {}                                            # name -> [material, length]
var feed: ShaderMaterial
var feed_len := 0.0
var riser: ShaderMaterial
var riser_len := 0.0
var basin: ShaderMaterial
var basin_l: OmniLight3D
var handles: Array = []
var lamps: Array = []
var decks_made: Array = []                                  # [what it is part of, its place, its lamp], for look.gd
var moon: DirectionalLight3D
var lever: Node3D
var gates: Array = []                                       # one at each end of every bridge, open only while there is a bridge to walk on
var gate_made: Array = []                                   # the meshes every one of them shares
var held_wheel: Node3D
var lit := 0.0                                              # the small lamps
var _next := 3.0
static var _rings := {}

func _say(_k: String) -> String: return ""
func act(_what: String) -> void: pass
func _arrive() -> void: pass

func _deck(on: Node3D, d: Array, m: Material) -> void:
	var y := float(d[4])
	var a := Vector3(d[0], y, d[2]); var c := Vector3(d[1], y, d[3])
	Kit.box(on, Vector3(c.x - a.x, 0.4, a.z - c.z), (a + c) / 2 - Vector3(0, 0.2, 0), m)
	lamps.append([Kit.lamp(on, (a + c) / 2 + Vector3(0, 3.6, 0), Color(1, 0.75, 0.5), 0.0, 15.0), 4.0])
	decks_made.append([on, d, lamps[-1]])
	for e in [[a, Vector3(c.x, y, a.z)], [Vector3(a.x, y, c.z), c], [a, Vector3(a.x, y, c.z)], [Vector3(c.x, y, a.z), c]]:
		var u: Vector3 = (e[1] - e[0]).normalized()
		var at: Vector3 = e[0]
		for g in d[5]:
			if Geometry3D.get_closest_point_to_segment(g[0], e[0], e[1]).distance_to(g[0]) < 0.1:
				hall.rail_on(on, at, g[0] - u * g[1]); at = g[0] + u * g[1]
		hall.rail_on(on, at, e[1])

## A gate across the end of a bridge. `inward` points onto the deck, the way it swings. `at_lift` is where the hub must be for the bridge to meet it.
func _barrier(on: Node3D, k: String, at: Vector3, inward: Vector3, at_lift := -1.0) -> void:
	var along := inward.cross(Vector3.UP)
	var leaf := Node3D.new()
	leaf.position = at - along * 1.12
	on.add_child(leaf)
	if gate_made.is_empty(): _gate_parts()
	for q in [[leaf, 0], [on, 1]]:                          # what swings, and what it hangs from
		for m in gate_made[q[1]]:
			var n := Chest._node(m)
			n.basis = Basis(along, Vector3.UP, -inward)
			if q[1] == 1: n.position = leaf.position
			q[0].add_child(n)
	var wall := Kit.blocker(on, Vector3(0.12, 3, 0.12) + along.abs() * 2.4, at + Vector3(0, 1.5, 0))
	gates.append({"span": k, "leaf": leaf, "wall": wall.get_child(0), "lift": at_lift, "open": false,
		"swing": PI / 2 * (1.0 if along.rotated(Vector3.UP, PI / 2).dot(inward) > 0.0 else -1.0)})

## A swinging gate, made once. The hinge pin stands at the origin, the gate reaches along +x, and it opens towards -z.
## Boxes and round bars are kept in separate meshes, because only the boxes carry colours.
func _gate_parts() -> void:
	var flat := Batch.new(); var bars := Batch.new()
	var post := Batch.new(); var pins := Batch.new()
	var across := Vector3(0, 0, PI / 2); var facing := Vector3(PI / 2, 0, 0)
	for x in [0.075, 2.17]: bars.cyl(0.034, 0.034, 1.04, Vector3(x, 0.64, 0), hall.iron, Vector3.ZERO, 14)
	for y in [0.15, 1.13]: bars.cyl(0.032, 0.032, 2.13, Vector3(1.122, y, 0), hall.iron, across, 14)
	for i in 9: bars.cyl(0.014, 0.014, 0.96, Vector3(0.285 + i * 0.21, 0.64, 0), hall.iron, Vector3.ZERO, 8)
	var a := Vector3(0.1, 0.2, 0.034); var c := Vector3(2.14, 1.08, 0.034)      # the brace, from the bottom hinge to the far top corner
	bars.cyl(0.018, 0.018, a.distance_to(c), (a + c) / 2, hall.iron, Vector3(0, 0, atan2(c.y - a.y, c.x - a.x) - PI / 2), 10)
	for y in [0.3, 0.98]:
		for z in [-0.04, 0.04]:                             # a strap down each side of the gate, bolted through
			flat.box(Vector3(0.62, 0.075, 0.014), Vector3(0.31, y, z), hall.stone)
			for x in [0.17, 0.34, 0.51]: bars.cyl(0.017, 0.017, 0.02, Vector3(x, y, z * 1.32), hall.iron, facing, 6)
		for e in [-1.0, 1.0]: bars.cyl(0.043, 0.043, 0.055, Vector3(0, y + e * 0.062, 0), hall.stone, Vector3.ZERO, 16)
		pins.cyl(0.043, 0.043, 0.062, Vector3(0, y, 0), hall.stone, Vector3.ZERO, 16)
		pins.cyl(0.017, 0.017, 0.25, Vector3(0, y, 0), hall.iron, Vector3.ZERO, 10)
		for e in [-1.0, 1.0]: pins.cyl(0.028, 0.028, 0.02, Vector3(0, y + e * 0.125, 0), hall.iron, Vector3.ZERO, 12)
		post.box(Vector3(0.05, 0.05, 0.05), Vector3(-0.035, y, 0), hall.stone)
		post.box(Vector3(0.014, 0.24, 0.13), Vector3(-0.053, y, 0), hall.stone)
	# the latch: a bar that rests in a hook on the far post
	flat.box(Vector3(0.15, 0.15, 0.014), Vector3(2.13, 0.78, -0.04), hall.stone)
	flat.box(Vector3(0.36, 0.035, 0.022), Vector3(2.2, 0.78, -0.088), hall.stone)
	bars.cyl(0.016, 0.016, 0.06, Vector3(2.08, 0.78, -0.07), hall.iron, facing, 10)
	post.box(Vector3(0.05, 0.03, 0.09), Vector3(2.345, 0.745, -0.1), hall.stone)
	post.box(Vector3(0.05, 0.08, 0.018), Vector3(2.345, 0.77, -0.14), hall.stone)
	for x in [-0.13, 2.37]:
		post.box(Vector3(0.14, 1.3, 0.14), Vector3(x, 0.65, 0), hall.iron)
		post.box(Vector3(0.24, 0.03, 0.24), Vector3(x, 0.015, 0), hall.iron)
		post.box(Vector3(0.18, 0.04, 0.18), Vector3(x, 1.32, 0), hall.iron)
	gate_made = [[flat.commit(), bars.commit()], [post.commit(), pins.commit()]]

func _ramp(m: Material) -> void:
	var L := Vector2(20, 8).length()
	var tilt := Vector3(-atan2(8, 20), 0, 0)
	Kit.box(hall, Vector3(3, 0.3, L), Vector3(11.5, 3.86, -19), m, true, tilt)
	for x in [10.0, 13.0]:
		for y in [0.55, 1.05]: Kit.box(hall, Vector3(0.07, 0.07, L), Vector3(x, 4.0 + y, -19), hall.iron, false, tilt)
		for i in 9: Kit.box(hall, Vector3(0.09, 1.1, 0.09), Vector3(x, 0.55 + i, -29 + i * 2.5), hall.iron, false)
		Kit.blocker(hall, Vector3(0.1, 14, 18.6), Vector3(x, 7, -18.3))

static func _curve(a: Vector3, out: Vector3, b: Vector3, back: Vector3) -> PackedVector3Array:
	var c := Curve3D.new()
	c.add_point(a, Vector3.ZERO, out); c.add_point(b, back, Vector3.ZERO)
	return c.tessellate_even_length(5, 1.0)

static func _part(p: PackedVector3Array, a: float, b: float) -> PackedVector3Array:
	return p.slice(int(a * (p.size() - 1)), int(b * (p.size() - 1)) + 1)

## The same line, moved off to one side of itself, so that it lies along the outside of a pipe however the pipe leans.
func _beside(p: PackedVector3Array, way: Vector3, far: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in p.size():
		var t := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		out.append(p[i] + (way - t * way.dot(t)).normalized() * far)
	return out

## A pipe with a slit down its front, so that you can see the metal in it. Returns its length.
func _slit(p: PackedVector3Array, r: float, off: Vector3, m: ShaderMaterial) -> float:
	Kit.shape(links, Chest.tube(p, r, 16), Vector3.ZERO, hall.iron)
	for i in range(4, p.size() - 2, 8): Kit.shape(links, Chest.tube(p.slice(i, i + 2), r * 1.15, 16), Vector3.ZERO, hall.shell)
	var L := Chest.length_of(p)
	m.set_shader_parameter("len", L)
	Kit.shape(links, Chest.ribbon(_beside(p, off, r * 1.06), r * 0.5, Vector3.RIGHT), Vector3.ZERO, m)
	return L

func _heart() -> void:
	heart_m = ShaderMaterial.new()
	heart_m.shader = load("res://act_two/heart.gdshader")
	heart_m.set_shader_parameter("noise", Chest.noise())
	mini_m = heart_m.duplicate(); mini_m.set_shader_parameter("fine", 0.55)
	var mesh: ArrayMesh = HeartShape.mesh()
	set_meta("mesh", mesh)
	core = Node3D.new()
	hall.add_child(core)
	Kit.shape(core, mesh, Vector3.ZERO, heart_m).scale = Vector3.ONE * BIG
	for v in [[Vector3(-12, 62, 50), Vector3(-8, 14, 0), Vector3(-50, 84, 74), Vector3(14, 6, -8), 3.2], [Vector3(2, 70, 48), Vector3(16, 16, 0), Vector3(44, 190, 60), Vector3(0, -40, 0), 3.8],
			[Vector3(12, 60, 50), Vector3(14, 8, 0), Vector3(48, 40, 78), Vector3(-10, 14, -6), 2.8]]:
		var p := _curve(v[0] - HEART, v[1], v[2] - HEART, v[3])
		Kit.shape(core, Chest.tube(p, v[4], 16), Vector3.ZERO, hall.iron)
		for i in range(4, p.size() - 2, 8): Kit.shape(core, Chest.tube(p.slice(i, i + 2), v[4] * 1.15, 16), Vector3.ZERO, hall.shell)
	riser = Chest.melt(1.0, 0.2, true, 2.0); feed = Chest.melt(1.0, 0.2, true, 2.0)
	for m in [riser, feed]: m.set_shader_parameter("hi", 0.0)
	lamp_m = Kit.mat(Color(1, 0.86, 0.62), 1.0, 0.0, 0.01)
	# the basin everything runs back to
	for e in [-1.0, 1.0]:
		Kit.box(hall, Vector3(0.8, 3.4, 11), BASIN + Vector3(e * 5.4, -0.8, 0), hall.iron, false)
		Kit.box(hall, Vector3(11, 3.4, 0.8), BASIN + Vector3(0, -0.8, e * 5.4), hall.iron, false)
	Kit.box(hall, Vector3(5, 290, 5), BASIN - Vector3(0, 147, 0), hall.shell, false)
	basin = Chest.melt(10.4, 0.2, true, 0.0)
	basin.set_shader_parameter("hi", 11.0)
	Kit.shape(hall, Chest.ribbon(PackedVector3Array([BASIN + Vector3(0, 0, -5.2), BASIN, BASIN + Vector3(0, 0, 5.2)]), 10.4), Vector3.ZERO, basin)
	basin_l = Kit.lamp(hall, BASIN + Vector3(0, 3, 0), Color(1, 0.4, 0.1), 0.0, 34.0)
	for q in [[Vector3(-22, -18, -26), Color(1, 0.55, 0.3), 12.0], [Vector3(24, 22, -26), Color(0.6, 0.72, 1.0), 10.0]]:
		heart_l.append([Kit.lamp(hall, Vector3.ZERO, q[1], 0.0, 52.0), q[0], q[2]])

static func _ring(y: float) -> PackedVector3Array:
	var key := snappedf(y, 0.001)
	if _rings.has(key): return _rings[key]
	var p := PackedVector3Array()
	for j in 65:
		var a := TAU * j / 64.0
		var d := Vector3(sin(a), 0, cos(a))
		var r := 9.0
		while r > 0.4 and HeartShape.field(d * r + Vector3(0, y, 0)) > 0.0: r -= 0.5
		var lo := r; var hi := r + 0.5
		for q in 5:
			var m := (lo + hi) / 2
			if HeartShape.field(d * m + Vector3(0, y, 0)) > 0.0: hi = m
			else: lo = m
		p.append(d * hi + Vector3(0, y, 0))
	_rings[key] = p
	return p

func _rib_lamps() -> void:
	var ribs := PackedVector3Array()
	for i in range(-1, Chest.HOOPS):
		for e in [-1.0, 1.0]:
			var p := Chest.hoop(i, e, 3.4)
			for j in range(1, p.size()):
				var a: Vector3 = p[j - 1] * CHEST.k + CHEST.off; var c: Vector3 = p[j] * CHEST.k + CHEST.off
				var many := maxi(1, int(a.distance_to(c) / 14.0))
				for q in many: ribs.append(a.lerp(c, float(q) / many) - Vector3(0, 2.6 * CHEST.k, 0))
	var holder := Node3D.new()                              # these don't swell with the heart
	links.add_child(holder)
	_lamps(holder, ribs, 0.75)

func _lamps(on: Node3D, at: PackedVector3Array, big: float) -> void:
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * big; bm.material = lamp_m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bm; mm.instance_count = at.size()
	for i in at.size(): mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, at[i]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(mi)

## A trough along some points, with metal in it.
func _run(p: PackedVector3Array, w: float, on: Node3D = null) -> ShaderMaterial:
	var m := Chest.melt(Chest.length_of(p), 0.2, true, 2.2)
	if on == null: on = hall
	Kit.shape(on, Chest.ribbon(p, w), Vector3.ZERO, m)
	_trough(p, w, 0.3, on)
	return m

func _trough(p: PackedVector3Array, w: float, deep := 0.3, on: Node3D = null) -> void:
	for i in range(1, p.size()):
		var n := Node3D.new()
		n.position = (p[i] + p[i - 1]) / 2 - Vector3(0, deep, 0)
		n.basis = Basis.looking_at((p[i] - p[i - 1]).normalized())
		(on if on else hall).add_child(n)
		var L := p[i].distance_to(p[i - 1]) + 0.1
		Kit.box(n, Vector3(w + 0.4, 0.2, L), Vector3.ZERO, hall.iron, false)
		for e in [-1.0, 1.0]: Kit.box(n, Vector3(0.14, deep + 0.12, L), Vector3(e * (w / 2 + 0.13), (deep + 0.02) / 2, 0), hall.iron, false)

func _flow(on: Node3D, p: PackedVector3Array, at: Vector3, w: float) -> Array:
	var n := Node3D.new()
	n.position = at
	on.add_child(n)
	var m := Chest.melt(Chest.length_of(p), 0.2, true, 2.2)
	Kit.shape(n, Chest.ribbon(p, w), Vector3.ZERO, m)
	m.set_shader_parameter("hi", 0.0)
	return [n, m, Chest.length_of(p), at.y]

func _post(on: Node3D, at: Vector3, k: String, m: Material) -> void:
	Kit.box(on, Vector3(0.6, 0.95, 0.7), at + Vector3(0, 0.475, 0), m)
	var h := Node3D.new()
	h.position = at + Vector3(0, 0.95, 0); h.rotation.z = -0.5
	on.add_child(h)
	Kit.box(h, Vector3(0.05, 0.45, 0.05), Vector3(0, 0.22, 0), hall.stone, false)
	Kit.ball(h, 0.07, Vector3(0, 0.46, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.4))
	handles.append([h, k])
	Kit.use(on, Vector3(0.8, 0.8, 0.8), at + Vector3(0, 1.25, 0), func(): return _say(k), func(): act(k))

func _wheel(n: Node3D, m: Material) -> void:
	var t := TorusMesh.new()
	t.inner_radius = 0.34; t.outer_radius = 0.46
	Kit.shape(n, t, Vector3.ZERO, m)
	for j in 3: Kit.box(n, Vector3(0.78, 0.06, 0.07), Vector3.ZERO, m, false, Vector3(0, j * PI / 3, 0))
	Kit.cyl(n, 0.1, 0.1, 0.09, Vector3.ZERO, m, false)

func _open_chute(k: String, time := 0.6) -> void:
	var c: Array = chute[k]
	if c[2]: create_tween().tween_property(c[2], "position:y", 0.75, 0.35).as_relative()
	c[0].set_shader_parameter("lo", 0.0)
	await create_tween().tween_method(func(v: float): c[0].set_shader_parameter("hi", v), 0.0, c[1] + 0.2, time).finished

func _shut_chute(k: String) -> void:
	var c: Array = chute[k]
	if c[2]: create_tween().tween_property(c[2], "position:y", -0.75, 0.35).as_relative()
	create_tween().tween_method(func(v: float): c[0].set_shader_parameter("lo", v), 0.0, c[1] + 0.4, 0.7)

func _beat(hard := 1.0) -> void:                            # the sound has both thuds in it, the second after 0.38 s
	var slow: float = CHEST.slow
	var pitch := 1.0 - 0.13 * (slow - 1.0)                  # something this big is lower and slower, and you see it before you hear it
	var db := (-15.0 if begun else -12.0) + 14.0 * (hard - 1.0)
	get_tree().create_timer(0.4, false).timeout.connect(func(): Sfx.play("heartbeat", db + 3.0, pitch))
	var up := 0.1 * slow
	var t := create_tween()
	t.tween_property(self, "pump", hard, up).set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "pump", 0.2 * hard, 0.38 / pitch - up)
	t.tween_property(self, "pump", 0.6 * hard, up)
	t.tween_property(self, "pump", 0.0, 1.3 * slow).set_trans(Tween.TRANS_SINE)
	hall.wave_amp = hard if begun else 0.0                  # its light takes a moment to reach the far ribs
	create_tween().tween_property(hall, "wave", 260.0, 1.8 + 0.9 * slow).from(0.0)

## Down the gutter to the basin; then a beat sends it round again and the channel fills.
func _back(k: String, only_run := false) -> void:
	var g: Array = gutter[k]
	Sfx.play("rumble", -14.0, 0.8)
	var t := create_tween()
	t.tween_method(func(v: float):
		g[0].set_shader_parameter("hi", v); g[0].set_shader_parameter("lo", maxf(v - 26.0, 0.0)), 0.0, g[1] + 26.0, 2.5)
	if only_run: return
	await t.finished
	await _arrive()
