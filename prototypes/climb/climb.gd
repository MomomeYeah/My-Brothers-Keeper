extends Node3D
## THE CLIMB: The Heart again, in the chest of a giant sitting upright. The heart is far above, and you work your way up to it.
## Metal always runs in the channel. A lever lets some out beside it, and what you melt runs back to the heart.
const Old := preload("res://heart/heart.gd")
const TOP := 18.0                                           # where the upper things are built. They move up with `upper`
# how tall the heart is, how far the lift goes, the chest's size and place, the heart's size and place, and how finely it is plated
const SIZES := [
	{"tall": 45, "top": 18.0, "k": 1.0, "off": Vector3.ZERO, "f": 1.0, "heart": Vector3(0, 52, 48), "fine": 1.0, "swell": 1.0, "slow": 1.0, "ride": 8.0},
	{"tall": 150, "top": 80.0, "k": 2.7, "off": Vector3(0, 10, -70), "f": 3.33, "heart": Vector3(0, 118, 92), "fine": 2.0, "swell": 0.7, "slow": 1.7, "ride": 10.0},
	{"tall": 300, "top": 100.0, "k": 4.3, "off": Vector3(0, 36, -80), "f": 6.67, "heart": Vector3(0, 200, 160), "fine": 3.0, "swell": 0.55, "slow": 2.4, "ride": 12.0},
]
static var size := 2                                        # kept when you restart
const SPAN := {                                             # name, from, to
	"near": ["the bridge", Vector3(0, 0, -7), Vector3(0, 0, -17)],
	"high": ["the high bridge", Vector3(15, 8, 5), Vector3(15, 8, 15)],
	"far": ["the far bridge", Vector3(-7, TOP, 0), Vector3(-21, TOP, 0)],
}
const HUB := [-7, 7, 7, -7, 0, [[Vector3(0, 0, -7), 1.2], [Vector3(-7, 0, 0), 1.2]]]
const DECKS := [                                            # x, x, z, z, y, openings in the railings: [point, half width]
	[-8, 13, -17, -31, 0, [[Vector3(0, 0, -17), 1.2]]],
	[9, 21, 5, -9, 8, [[Vector3(11.5, 8, -9), 1.5], [Vector3(15, 8, 5), 1.2]]],
	[8, 22, 29, 15, 8, [[Vector3(15, 8, 15), 1.2]]],
	[-35, -21, 7, -7, TOP, [[Vector3(-21, TOP, 0), 1.2]]],
]
const BEST := 10
const HEART := Vector3(0, 52, 48)                           # where the first heart hung: the vessels are drawn round it
const BIG := 2.4
const LOW_X := -9.2
const TINY := 1.0 / 75.0
const MODEL := Vector3(3.4, 0.5, 0.6)                       # on the hub: where the model's (0, -40, 20) sits
const MOULD := Vector3(-5.6, 0, -25)
const CUP := Vector3(17.6, 8, 2.7)
const AXLE := Vector3(17.4, 9.2, 22.7)
const BASIN := Vector3(0, -8, 30)

var hall: Chest
var player: Player
var hub: Node3D
var upper: Node3D                                           # the platform, bridge and channel the lift takes you to
var core: Node3D                                            # the heart, and the great vessels it hangs from
var trim: Node3D                                            # walkways, ladders and lamps on the heart: always human-sized
var links: Node3D                                           # the pipes between the heart and where you are
var mini: Node3D                                            # the model
var mini_w: Node3D                                          # what is inside it, in the world's own metres
var lamp_m: StandardMaterial3D
var heart_l: Array = []
var top := TOP
var s := start()
var busy := true
var begun := false
var solved := false
var moves := 0
var pump := 0.0
var base := 0.0
var amount := 0.0                                           # how full the channels are, 0 to 1
var lift := 0.0                                             # how high the hub should be
var heart_m: ShaderMaterial
var mini_m: ShaderMaterial                                  # the model's heart: fewer plates, or they turn to speckles
var slab := {}
var solid := {}
var glow := {}
var chute := {}                                             # name -> [material, length, sluice gate]
var gutter := {}                                            # name -> [material, length]
var low: Array = []                                         # [node, material, length], in the hall and on the model
var high: Array = []
var shine: Array = []                                       # light from the metal in the channels: [lamp, channel]
var feed: ShaderMaterial
var feed_len := 0.0
var riser: ShaderMaterial
var riser_len := 0.0
var basin: ShaderMaterial
var basin_l: OmniLight3D
var handles: Array = []
var lamps: Array = []
var moon: DirectionalLight3D
var lever: Node3D
var cast: Node3D
var cast_m: ShaderMaterial
var fitted: Node3D
var bars: Node3D
var pipe: Node3D
var pipe_real: Node3D
var pipe_m: ShaderMaterial
var pipe_len := 1.0
var pipe_model: Node3D
var ghost: Node3D
var hub_model: Node3D
var gates: Array = []                                       # one at each end of every bridge, open only while there is a bridge to walk on
var held_wheel: Node3D
var held_pipe: Node3D
var lit := 0.0                                              # the small lamps
var _next := 3.0

# ------------------------------------------------------------ the rules, shared with the automated player

static func start() -> Dictionary:
	return {"near": false, "high": false, "far": false, "wheel": "none", "axle": false, "gate": false, "pipe": "there"}

static func total(q: Dictionary) -> int: return 3 if q.pipe == "fitted" else 2

static func spare(q: Dictionary) -> int:
	return total(q) - int(q.near) - int(q.high) - int(q.far) - int(q.wheel != "none") - int(q.axle)

static func can(what: String, q: Dictionary) -> bool:
	match what:
		"near": return q.pipe != "fitted" and (q.near or spare(q) > 0)
		"high": return q.high                               # no channel comes up here: it can only be drained
		"far": return q.pipe == "fitted" and (q.far or spare(q) > 0)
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
	Chest.drop = 16.0
	hall = Chest.new()
	add_child(hall)
	hall.raise()
	moon = DirectionalLight3D.new()
	moon.basis = Basis.looking_at(Vector3(0.35, -0.7, 0.5)); moon.light_color = Color(0.55, 0.68, 1.0); moon.light_energy = 0.0
	add_child(moon)
	var deck := hall.mat(Color(0.3, 0.29, 0.28), 0.4, 0.7, 0.2)
	hub = Node3D.new()
	hall.add_child(hub)
	upper = Node3D.new()
	hall.add_child(upper)
	_deck(hub, HUB, deck)
	Kit.cyl(hub, 2.4, 2.4, 240, Vector3(0, -120.4, 0), hall.iron, false)
	for y in 22: Kit.cyl(hub, 2.8, 2.8, 0.8, Vector3(0, -3 - y * 5, 0), hall.shell, false)
	Kit.cyl(hall, 4.2, 4.6, 70, Vector3(0, -39, 0), hall.shell, false)
	_barrier(hub, "near", Vector3(0, 0, -7), Vector3(0, 0, 1), 0.0); _barrier(hall, "near", Vector3(0, 0, -17), Vector3(0, 0, -1), 0.0)
	_barrier(hall, "high", Vector3(15, 8, 5), Vector3(0, 0, -1)); _barrier(hall, "high", Vector3(15, 8, 15), Vector3(0, 0, 1))
	_barrier(hub, "far", Vector3(-7, 0, 0), Vector3(1, 0, 0), TOP); _barrier(upper, "far", Vector3(-21, TOP, 0), Vector3(-1, 0, 0), TOP)
	for d in DECKS:
		var on := upper if d == DECKS[3] else hall
		_deck(on, d, deck); _pillar(on, d)
	_ramp(deck)
	for k in SPAN: _span(k)
	_heart()
	_channels()
	_post(hub, Vector3(-5.8, 0, -5.0), "near", deck); _post(hall, Vector3(-5.8, 0, -18.8), "near", deck)
	_post(hall, Vector3(12.4, 8, 3.4), "high", deck); _post(hub, Vector3(-5.8, 0, 4.8), "far", deck)
	_mould(deck)
	_gate(deck)
	_model(deck)
	_start_lever(deck)
	player = Player.spawn(self, Vector3(0, 0.1, -4.5), PI)
	player.look_dir(PI, 0.55)
	player.step_sounds = ["step_iron_0", "step_iron_1", "step_iron_2", "step_iron_3"]
	player.step_db = -20.0
	player.kill_y = -25
	Cavern.cast_shadow_as(player, Figure.build(1, 0, hall.stone, hall.iron))
	held_wheel = Node3D.new(); held_pipe = Node3D.new()
	for h in [held_wheel, held_pipe]: player.hand.add_child(h); h.hide()
	_wheel(held_wheel, Kit.mat(Color(0.35, 0.3, 0.27), 0.5, 0.5)); held_wheel.scale = Vector3.ONE * 0.5; held_wheel.rotation.x = 1.1
	_pipe_shape(held_pipe, 0.014, Kit.mat(Color(0.62, 0.45, 0.24), 0.45, 0.5)); held_pipe.position = Vector3(-0.8, 0.02, 0)
	set_size(size, true)
	HUD.title("The Climb", "Keys 1, 2 and 3 change how big it is")
	Sfx.loop("drone_deep", -20.0, 4.0)

func _deck(on: Node3D, d: Array, m: Material) -> void:
	var y := float(d[4])
	var a := Vector3(d[0], y, d[2]); var c := Vector3(d[1], y, d[3])
	Kit.box(on, Vector3(c.x - a.x, 0.4, a.z - c.z), (a + c) / 2 - Vector3(0, 0.2, 0), m)
	lamps.append([Kit.lamp(on, (a + c) / 2 + Vector3(0, 3.6, 0), Color(1, 0.75, 0.5), 0.0, 15.0), 4.0])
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
	leaf.position = at - along * 1.15
	on.add_child(leaf)
	for y in [0.35, 0.7, 1.05]: Kit.box(leaf, Vector3(0.07, 0.07, 0.07) + along.abs() * 2.2, along * 1.15 + Vector3(0, y, 0), hall.stone, false)
	for i in 4: Kit.box(leaf, Vector3(0.08, 1.1, 0.08), along * (0.05 + i * 0.73) + Vector3(0, 0.55, 0), hall.stone, false)
	var wall := Kit.blocker(on, Vector3(0.12, 3, 0.12) + along.abs() * 2.4, at + Vector3(0, 1.5, 0))
	gates.append({"span": k, "leaf": leaf, "wall": wall.get_child(0), "lift": at_lift, "open": false,
		"swing": PI / 2 * (1.0 if along.rotated(Vector3.UP, PI / 2).dot(inward) > 0.0 else -1.0)})

func _tend_gates() -> void:
	for g in gates:
		var open: bool = not solid[g.span].disabled and (g.lift < 0.0 or absf(hub.position.y - (top if g.lift == TOP else g.lift)) < 0.01) and s[g.span]
		if open == g.open: continue
		g.open = open
		g.wall.set_deferred("disabled", open)
		create_tween().tween_property(g.leaf, "rotation:y", g.swing if open else 0.0, 0.7 if open else 0.3).set_trans(Tween.TRANS_SINE)
		if g.leaf.global_position.distance_to(player.global_position) < 25.0: Sfx.play("clang", -20.0, 1.5)

func _pillar(on: Node3D, d: Array) -> void:
	Kit.box(on, Vector3(5, 300, 5), Vector3((d[0] + d[1]) / 2.0, d[4] - 150.4, (d[2] + d[3]) / 2.0), hall.shell, false)

func _ramp(m: Material) -> void:
	var L := Vector2(20, 8).length()
	var tilt := Vector3(-atan2(8, 20), 0, 0)
	Kit.box(hall, Vector3(3, 0.3, L), Vector3(11.5, 3.86, -19), m, true, tilt)
	for x in [10.0, 13.0]:
		for y in [0.55, 1.05]: Kit.box(hall, Vector3(0.07, 0.07, L), Vector3(x, 4.0 + y, -19), hall.iron, false, tilt)
		for i in 9: Kit.box(hall, Vector3(0.09, 1.1, 0.09), Vector3(x, 0.55 + i, -29 + i * 2.5), hall.iron, false)
		Kit.blocker(hall, Vector3(0.1, 14, 18.6), Vector3(x, 7, -18.3))

func _span(k: String) -> void:
	var a: Vector3 = SPAN[k][1]; var c: Vector3 = SPAN[k][2]
	var L := a.distance_to(c)
	var n := Node3D.new()
	n.position = (a + c) / 2; n.basis = Basis.looking_at((c - a).normalized())
	(upper if k == "far" else hall).add_child(n)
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

static func _curve(a: Vector3, out: Vector3, b: Vector3, back: Vector3) -> PackedVector3Array:
	var c := Curve3D.new()
	c.add_point(a, Vector3.ZERO, out); c.add_point(b, back, Vector3.ZERO)
	return c.tessellate_even_length(5, 1.0)

static func _pipe_line() -> PackedVector3Array:            # from the heart to the upper channel
	return _curve(Vector3(-6, 50, 40), Vector3(0, 4, -18), Vector3(-7.4, 19.3, 9), Vector3(0, 18, 0))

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
	Kit.shape(links, Cavern.tube(p, r, 16), Vector3.ZERO, hall.iron)
	for i in range(4, p.size() - 2, 8): Kit.shape(links, Cavern.tube(p.slice(i, i + 2), r * 1.15, 16), Vector3.ZERO, hall.shell)
	var L := Cavern.length_of(p)
	m.set_shader_parameter("len", L)
	Kit.shape(links, Cavern.ribbon(_beside(p, off, r * 1.06), r * 0.5, Vector3.RIGHT), Vector3.ZERO, m)
	return L

func _heart() -> void:
	heart_m = ShaderMaterial.new()
	heart_m.shader = load("res://heart/heart.gdshader")
	heart_m.set_shader_parameter("noise", Cavern.noise())
	mini_m = heart_m.duplicate(); mini_m.set_shader_parameter("fine", 0.55)
	var mesh: ArrayMesh = Old.heart_mesh()
	set_meta("mesh", mesh)
	core = Node3D.new()
	hall.add_child(core)
	Kit.shape(core, mesh, Vector3.ZERO, heart_m).scale = Vector3.ONE * BIG
	for v in [[Vector3(-12, 62, 50), Vector3(-8, 14, 0), Vector3(-50, 84, 74), Vector3(14, 6, -8), 3.2], [Vector3(2, 70, 48), Vector3(16 if hall.bony else 0, 16, 0), Vector3(44 if hall.bony else 0, 190, 60), Vector3(0, -40, 0), 3.8],
			[Vector3(12, 60, 50), Vector3(14, 8, 0), Vector3(48, 40, 78), Vector3(-10, 14, -6), 2.8]]:
		var p := _curve(v[0] - HEART, v[1], v[2] - HEART, v[3])
		Kit.shape(core, Cavern.tube(p, v[4], 16), Vector3.ZERO, hall.iron)
		for i in range(4, p.size() - 2, 8): Kit.shape(core, Cavern.tube(p.slice(i, i + 2), v[4] * 1.15, 16), Vector3.ZERO, hall.shell)
	riser = Cavern.melt(1.0, 0.2, true, 2.0); feed = Cavern.melt(1.0, 0.2, true, 2.0); pipe_m = Cavern.melt(1.0, 0.2, true, 2.0)
	gutter["far"] = [Cavern.melt(1.0, 0.2, true, 2.4), 1.0]
	for m in [riser, feed, pipe_m, gutter["far"][0]]: m.set_shader_parameter("hi", 0.0)
	lamp_m = Kit.mat(Color(1, 0.86, 0.62), 1.0, 0.0, 0.01)
	# the basin everything runs back to
	for e in [-1.0, 1.0]:
		Kit.box(hall, Vector3(0.8, 3.4, 11), BASIN + Vector3(e * 5.4, -0.8, 0), hall.iron, false)
		Kit.box(hall, Vector3(11, 3.4, 0.8), BASIN + Vector3(0, -0.8, e * 5.4), hall.iron, false)
	Kit.box(hall, Vector3(5, 290, 5), BASIN - Vector3(0, 147, 0), hall.shell, false)
	basin = Cavern.melt(10.4, 0.2, true, 0.0)
	basin.set_shader_parameter("hi", 11.0)
	Kit.shape(hall, Cavern.ribbon(PackedVector3Array([BASIN + Vector3(0, 0, -5.2), BASIN, BASIN + Vector3(0, 0, 5.2)]), 10.4), Vector3.ZERO, basin)
	basin_l = Kit.lamp(hall, BASIN + Vector3(0, 3, 0), Color(1, 0.4, 0.1), 0.0, 34.0)
	for q in [[Vector3(-22, -18, -26), Color(1, 0.55, 0.3), 12.0], [Vector3(24, 22, -26), Color(0.6, 0.72, 1.0), 10.0]]:
		heart_l.append([Kit.lamp(hall, Vector3.ZERO, q[1], 0.0, 52.0), q[0], q[2]])

# ------------------------------------------------------------ how big it is

## The lines of the pipes, from the heart at its present size to where you are.
func _lines() -> Dictionary:
	var h: Vector3 = SIZES[size].heart
	var f: float = SIZES[size].f
	var near := Vector3(-7.4, top + 1.3, 9)
	var g := (h + Vector3(-6, -2, -8) * f).distance_to(near) / 44.0
	return {
		"riser": _curve(BASIN + Vector3(0, -1, 0), Vector3(0, 14, 0) * f, h + Vector3(0, -20, -3) * f, Vector3(0, -12, -2) * f),
		"feed": _curve(h + Vector3(-11, -8, -2) * f, Vector3(-8, -6, -8) * f, Vector3(LOW_X, 0.7, 15), Vector3(-1, 24, 6) * minf(f, 4.0)),
		"pipe": _curve(h + Vector3(-6, -2, -8) * f, Vector3(0, 4, -18) * g, near, Vector3(0, 18, 0) * g),
	}

func set_size(i: int, first := false) -> void:
	size = i
	var z: Dictionary = SIZES[i]
	var was := top
	top = z.top
	hall.resize(z.k, z.off, z.heart, z.f)
	core.position = z.heart; core.scale = Vector3.ONE * z.f
	heart_m.set_shader_parameter("fine", z.fine); heart_m.set_shader_parameter("swell", z.swell)
	for l in heart_l:
		l[0].position = z.heart + l[1] * z.f; l[0].omni_range = 52.0 * z.f
		if begun: l[0].light_energy = l[2] * z.f
	upper.position.y = top - TOP
	if s.pipe == "fitted":                                  # already up there: the platform goes to the new height, and you with it
		lift = top; hub.position.y = top
		if player.position.y > was - 1.0: player.position.y += top - was
		player.respawn.y += top - was
	_link()
	_trim()
	_fill_model()
	if first: return
	HUD._fade.color = Color.BLACK
	create_tween().tween_property(HUD._fade, "color:a", 0.0, 0.9)
	HUD.now("A heart %d metres tall" % z.tall, 2.5)

func _link() -> void:
	if links: links.free()
	links = Node3D.new()
	hall.add_child(links)
	var f: float = SIZES[size].f
	var at := _lines()
	riser_len = _slit(at.riser, 1.4 * pow(f, 0.35), Vector3(0, 0, -1), riser)
	feed_len = _slit(at.feed, 0.9 * pow(f, 0.35), Vector3(0, 0, -1), feed)
	if begun: riser.set_shader_parameter("hi", riser_len + 1.0); feed.set_shader_parameter("hi", feed_len + 1.0)
	var r := 1.1 * pow(f, 0.2)
	var line: PackedVector3Array = at.pipe
	for q in [[0.0, 0.2], [0.86, 1.0]]: Kit.shape(links, Cavern.tube(_part(line, q[0], q[1]), r, 16), Vector3.ZERO, hall.iron)
	pipe_real = Node3D.new()
	links.add_child(pipe_real)
	var mid := _part(line, 0.18, 0.88)
	Kit.shape(pipe_real, Cavern.tube(mid, r * 1.22, 16), Vector3.ZERO, hall.stone)
	pipe_len = Cavern.length_of(mid)
	pipe_m.set_shader_parameter("len", pipe_len)
	for e in [-1.0, 1.0]: Kit.shape(pipe_real, Cavern.ribbon(_beside(mid, Vector3(0, 0, -1) if e < 0 else Vector3.RIGHT, r * 1.29), r * 0.7, Vector3.RIGHT if e < 0 else Vector3(0, 0.7, 0.7)), Vector3.ZERO, pipe_m)
	pipe_real.visible = s.pipe == "fitted"
	if s.pipe == "fitted": pipe_m.set_shader_parameter("hi", pipe_len + 1.0)
	var p := PackedVector3Array([Vector3(-14, top - 1.0, 0), Vector3(-13, top * 0.45, 14), Vector3(-3, -7.2, 27)])
	var m: ShaderMaterial = gutter["far"][0]
	gutter["far"][1] = Cavern.length_of(p); m.set_shader_parameter("len", gutter["far"][1])
	Kit.shape(links, Cavern.ribbon(p, 0.8), Vector3.ZERO, m)
	Kit.shape(links, Cavern.ribbon(p, 0.4, Vector3.UP), Vector3(0, 0.15, 0), m)
	_trough(p, 0.9, 0.3, links)

## Where the heart's surface is, going out from its middle at one height. In the heart mesh's own units.
static var _rings := {}
static func _ring(y: float) -> PackedVector3Array:
	var key := snappedf(y, 0.001)
	if _rings.has(key): return _rings[key]
	var p := PackedVector3Array()
	for j in 65:
		var a := TAU * j / 64.0
		var d := Vector3(sin(a), 0, cos(a))
		var r := 9.0
		while r > 0.4 and Old._field(d * r + Vector3(0, y, 0)) > 0.0: r -= 0.5
		var lo := r; var hi := r + 0.5
		for q in 5:
			var m := (lo + hi) / 2
			if Old._field(d * m + Vector3(0, y, 0)) > 0.0: hi = m
			else: lo = m
		p.append(d * hi + Vector3(0, y, 0))
	_rings[key] = p
	return p

## Walkways round the heart, ladders between them, and lamps there and along the ribs. They stay the size of a person,
## so that you can see how big everything else is.
func _trim() -> void:
	if trim: trim.free()
	trim = Node3D.new()
	hall.add_child(trim)
	var z: Dictionary = SIZES[size]
	trim.position = z.heart
	var by: float = z.f * BIG                               # from the mesh's units to metres
	var step := 10.0 if size == 0 else 15.0
	var lamps_at := PackedVector3Array()
	var b := Batch.new()
	var y := -8.2 * by
	var n := 0
	var before := PackedVector3Array()
	while y < 7.6 * by:
		var ring := _ring(y / by)
		var mid := PackedVector3Array(); var out := PackedVector3Array()
		for v in ring:
			var o := Vector3(v.x, 0, v.z).normalized()
			mid.append(v * by + o * 0.9); out.append(v * by + o * 1.7)
		b.add(Cavern.ribbon(mid, 1.6), Transform3D.IDENTITY, hall.iron)
		for up in [0.0, 0.6, 1.1]: b.add(Cavern.ribbon(out, 0.1 if up > 0.0 else 0.35, Vector3.UP), Transform3D(Basis.IDENTITY, Vector3(0, up, 0)), hall.stone)
		var run := 0.0
		for j in range(1, out.size()):
			run += out[j].distance_to(out[j - 1])
			if run > 9.0:
				run = 0.0
				lamps_at.append(out[j] + Vector3(0, 1.7, 0))
				b.box(Vector3(0.12, 1.7, 0.12), out[j] + Vector3(0, 0.85, 0), hall.stone)
		if not before.is_empty():
			for j in [(n * 7 + 25) % 64, (n * 11 + 38) % 64]:    # on the side you can see
				var a: Vector3 = before[j]; var c: Vector3 = mid[j]
				var side := (c - a).normalized().cross(Vector3(a.x, 0, a.z).normalized()).normalized()
				for e in [-0.45, 0.45]: b.add(Cavern.tube(PackedVector3Array([a + side * e, c + side * e]), 0.1, 4), Transform3D.IDENTITY, hall.stone)
				for q in int(a.distance_to(c) / 0.9): b.add(Cavern.tube(PackedVector3Array([a.move_toward(c, q * 0.9) - side * 0.45, a.move_toward(c, q * 0.9) + side * 0.45]), 0.06, 3), Transform3D.IDENTITY, hall.stone)
		before = mid
		y += step; n += 1
	trim.add_child(Chest._node(b.commit()))
	_lamps(trim, lamps_at, 0.32 if size == 0 else 0.5)
	_rib_lamps()

func _rib_lamps() -> void:
	var z: Dictionary = SIZES[size]
	var ribs := PackedVector3Array()
	for i in range(-1, Chest.HOOPS):
		for e in [-1.0, 1.0]:
			var p := Chest.hoop(i, e, 3.4)
			for j in range(1, p.size()):
				var a: Vector3 = p[j - 1] * z.k + z.off; var c: Vector3 = p[j] * z.k + z.off
				var many := maxi(1, int(a.distance_to(c) / 14.0))
				for q in many: ribs.append(a.lerp(c, float(q) / many) - Vector3(0, 2.6 * z.k, 0))
	var holder := Node3D.new()                              # these don't swell with the heart
	links.add_child(holder)
	_lamps(holder, ribs, 0.3 if size == 0 else 0.75)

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
	var m := Cavern.melt(Cavern.length_of(p), 0.2, true, 2.2)
	if on == null: on = hall
	Kit.shape(on, Cavern.ribbon(p, w), Vector3.ZERO, m)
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

func _channels() -> void:
	# the two main channels. The metal in them gets lower and narrower as it is used
	var lo := PackedVector3Array([Vector3(0, 0, 15), Vector3(0, 0, -7), Vector3(0, 0, -29)])
	var hi := PackedVector3Array([Vector3(-6.4, 0, 0), Vector3(-20, 0, 0), Vector3(-34, 0, 0)])
	low.append(_flow(hall, lo, Vector3(LOW_X, 0.2, 0), 1.5)); high.append(_flow(upper, hi, Vector3(0, TOP + 0.3, 9), 1.5))
	for q in [[lo, Vector3(LOW_X, 0.2, 0)], [hi, Vector3(0, TOP + 0.3, 9)]]:
		var p := PackedVector3Array()
		for v in q[0]: p.append(v + q[1])
		_trough(p, 1.5, 0.6, hall if q[0] == lo else upper)
	for z in [10.0, 1.0, -8.0, -17.0, -26.0]: shine.append([Kit.lamp(hall, Vector3(LOW_X, 1.3, z), Color(1, 0.45, 0.15), 0.0, 9.0), low])
	for x in [-9.0, -18.0, -28.0]: shine.append([Kit.lamp(upper, Vector3(x, TOP + 1.4, 9), Color(1, 0.45, 0.15), 0.0, 9.0), high])
	for z in [10.0, -8.0, -24.0]: Kit.box(hall, Vector3(0.6, 60, 0.6), Vector3(LOW_X, -30.1, z), hall.iron, false)
	for x in [-16.0, -30.0]: Kit.box(upper, Vector3(0.6, 300, 0.6), Vector3(x, TOP - 150.0, 9), hall.iron, false)
	var ways := {
		"near0": [Vector3(LOW_X + 0.8, 0.12, -8.6), Vector3(-5, 0.08, -9.4), Vector3(-1.2, 0.0, -9.8)],
		"near1": [Vector3(LOW_X + 0.8, 0.12, -15.4), Vector3(-5, 0.08, -14.6), Vector3(-1.2, 0.0, -14.2)],
		"cast": [Vector3(LOW_X + 0.8, 0.24, -25), Vector3(-7.4, 0.22, -25), Vector3(-6.2, 0.2, -25)],
		"far": [Vector3(-11.6, TOP + 0.24, 8.2), Vector3(-11.6, TOP + 0.12, 4), Vector3(-11.6, TOP, 1.2)],
		"cup": [Vector3(CUP.x, 9.0, CUP.z + 0.3), Vector3(17.5, 8.9, 5.6), Vector3(16.2, 8.05, 7.6)],
	}
	for k in ways:
		var p := PackedVector3Array(ways[k])
		var plate: Node3D = null
		var on := upper if k == "far" else hall
		if k != "cup":                                      # a sluice gate in the side of the channel, worked by the lever
			plate = Node3D.new()
			plate.position = p[0] + Vector3(0, 0.1, 0)
			if k == "far": plate.rotation.y = PI / 2
			on.add_child(plate)
			Kit.box(plate, Vector3(0.12, 0.8, 0.9), Vector3.ZERO, hall.stone, false)
			Kit.box(plate, Vector3(0.08, 0.9, 0.08), Vector3(0, 0.8, 0), hall.stone, false)
			for e in [-1.0, 1.0]: Kit.box(on, Vector3(0.2, 2.0, 0.2), plate.position + plate.basis * Vector3(0, 0.5, e * 0.6), hall.iron, false)
			Kit.box(on, Vector3(0.2, 0.2, 1.4) if k != "far" else Vector3(1.4, 0.2, 0.2), plate.position + Vector3(0, 1.5, 0), hall.iron, false)
		chute[k] = [_run(p, 0.7, on), Cavern.length_of(p), plate]
	# the way back: gutters under every mould, all running down to the basin
	var ends := {
		"near": [Vector3(0, -1.0, -12), Vector3(6, -2.4, -11.5), Vector3(6.2, -4.5, 9), Vector3(2, -7.4, 25)],
		"cast": [Vector3(-5.6, -1.0, -25), Vector3(6.2, -2.0, -25), Vector3(6, -2.4, -11.5), Vector3(6.2, -4.5, 9), Vector3(2, -7.4, 25)],
		"high": [Vector3(15, 7.0, 10), Vector3(7, 2.0, 13), Vector3(2.4, -7.2, 26)],
	}
	for k in ends:
		var p := PackedVector3Array(ends[k])
		var m := Cavern.melt(Cavern.length_of(p), 0.2, true, 2.4)
		Kit.shape(hall, Cavern.ribbon(p, 0.8), Vector3.ZERO, m)
		Kit.shape(hall, Cavern.ribbon(p, 0.4, Vector3.UP), Vector3(0, 0.15, 0), m)      # stands above the sides, so it shows from anywhere
		if k != "cast": _trough(p, 0.9)
		else: _trough(p.slice(0, 3), 0.9)
		gutter[k] = [m, Cavern.length_of(p)]

func _flow(on: Node3D, p: PackedVector3Array, at: Vector3, w: float) -> Array:
	var n := Node3D.new()
	n.position = at
	on.add_child(n)
	var m := Cavern.melt(Cavern.length_of(p), 0.2, true, 2.2)
	Kit.shape(n, Cavern.ribbon(p, w), Vector3.ZERO, m)
	m.set_shader_parameter("hi", 0.0)
	return [n, m, Cavern.length_of(p), at.y]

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

func _pipe_shape(n: Node3D, k: float, m: Material) -> void:
	var p := _part(_pipe_line(), 0.18, 0.88)
	var mid := (p[0] + p[-1]) / 2
	for i in p.size(): p[i] = (p[i] - mid) * k
	Kit.shape(n, Cavern.tube(p, 1.6 * k, 12), Vector3.ZERO, m)

func _mould(m: Material) -> void:
	Kit.box(hall, Vector3(1.6, 0.16, 1.6), MOULD + Vector3(0, 0.08, 0), m)
	var t := TorusMesh.new()
	t.inner_radius = 0.5; t.outer_radius = 0.62
	Kit.shape(hall, t, MOULD + Vector3(0, 0.17, 0), hall.iron)
	cast = Node3D.new()
	cast.position = MOULD + Vector3(0, 0.2, 0)
	hall.add_child(cast)
	cast_m = Cavern.melt(1.0, 0.8, false, 2.2)
	cast_m.set_shader_parameter("hi", 2.0)
	_wheel(cast, cast_m); cast.hide()
	Kit.use(hall, Vector3(1.6, 0.6, 1.6), MOULD + Vector3(0, 0.3, 0), func(): return _say("wheel"), func(): act({"mould": "take", "held": "return"}.get(s.wheel, "cast")))
	Kit.cyl(hall, 0.42, 0.25, 0.5, CUP + Vector3(0, 0.85, 0), m, false)
	Kit.box(hall, Vector3(0.5, 0.7, 0.5), CUP + Vector3(0, 0.35, 0), m)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.36; rim.outer_radius = 0.5
	Kit.shape(hall, rim, CUP + Vector3(0, 1.1, 0), hall.stone)
	Kit.cyl(hall, 0.36, 0.36, 0.02, CUP + Vector3(0, 1.1, 0), Kit.mat(Color(0.16, 0.035, 0.012), 0.9, 0.0, 0.6), false)
	Kit.use(hall, Vector3(1.0, 0.9, 1.0), CUP + Vector3(0, 0.95, 0), func(): return _say("cup"), func(): act("cup"))

func _gate(m: Material) -> void:
	var g := Node3D.new()                                   # built pointing along +x, then turned to face +z
	g.position = Vector3(15, 8, 22); g.rotation.y = -PI / 2
	hall.add_child(g)
	for i in 29:
		var z := 7.0 - i * 0.5
		if absf(z) > 1.3: Kit.box(g, Vector3(0.1, 4.2, 0.1), Vector3(1.5, 2.1, z), hall.iron, false)
	for y in [1.2, 4.1]:
		for e in [-1.0, 1.0]: Kit.box(g, Vector3(0.18, 0.18, 5.7), Vector3(1.5, y, e * 4.15), hall.iron, false)
	for e in [-1.0, 1.0]:
		Kit.blocker(g, Vector3(0.3, 5, 5.7), Vector3(1.5, 2.5, e * 4.15))
		Kit.box(g, Vector3(0.5, 5.4, 0.4), Vector3(1.5, 2.7, e * 1.45), hall.iron)
	Kit.box(g, Vector3(0.5, 0.5, 3.3), Vector3(1.5, 5.4, 0), hall.iron, false)
	bars = Node3D.new()
	bars.position = Vector3(1.5, 0, 0)
	g.add_child(bars)
	for i in 6: Kit.box(bars, Vector3(0.12, 3.4, 0.12), Vector3(0, 1.8, -1.0 + i * 0.4), hall.stone, false)
	for y in [0.6, 3.0]: Kit.box(bars, Vector3(0.16, 0.16, 2.4), Vector3(0, y, 0), hall.stone, false)
	Kit.blocker(bars, Vector3(0.3, 5, 2.6), Vector3(0, 2.5, 0))
	Kit.box(g, Vector3(0.5, 1.8, 0.5), Vector3(1.1, 0.9, -2.4), m)
	Kit.cyl(g, 0.08, 0.08, 0.5, Vector3(0.8, 1.2, -2.4), hall.stone, false, Vector3(0, 0, PI / 2))
	fitted = Node3D.new()
	fitted.position = Vector3(0.6, 1.2, -2.4); fitted.basis = Basis(Vector3.BACK, PI / 2)
	g.add_child(fitted)
	_wheel(fitted, hall.stone); fitted.hide()
	Kit.use(g, Vector3(0.8, 1.2, 1.2), Vector3(0.7, 1.2, -2.4), func(): return _say("axle"), func(): act("unfit" if s.axle else "fit"))
	Kit.box(g, Vector3(1, 0.7, 1), Vector3(5, 0.35, 0), m)
	lamps.append([Kit.lamp(g, Vector3(4.4, 2.8, 0), Color(1, 0.8, 0.5), 0.0, 6.0), 3.0])
	pipe = Node3D.new()
	pipe.position = Vector3(5, 1.35, 0)
	g.add_child(pipe)
	_pipe_shape(pipe, 0.036, Kit.mat(Color(0.62, 0.45, 0.24), 0.45, 0.5, 0.12))
	Kit.use(g, Vector3(1.2, 1.4, 1.2), Vector3(5, 1.2, 0), func(): return "Take the pipe" if can("pipe", s) and not busy else "", func(): act("pipe"))

## The same chest on a table, and the same metal in it. The cage is always the same size here, so what is inside it shrinks as the chest grows.
func _model(m: Material) -> void:
	var dark := Kit.mat(Color(0.2, 0.17, 0.14), 0.6, 0.4)
	Kit.cyl(hub, 1.35, 1.2, 0.46, Vector3(MODEL.x, 0.23, MODEL.z), m)
	Kit.blocker(hub, Vector3(2.0, 3, 1.9), MODEL + Vector3(0, 1.5, 0))
	mini = Node3D.new()
	mini.position = MODEL - Vector3(0, -40, 20) * TINY; mini.scale = Vector3.ONE * TINY
	hub.add_child(mini)
	for i in 8:
		for e in [-1.0, 1.0]:
			Kit.shape(mini, Cavern.tube(Chest.hoop(i, e), 1.2, 6), Vector3.ZERO, dark)
			Kit.shape(mini, Cavern.ribbon(Chest.hoop(i, e, 1.3), 1.1, Vector3.UP), Vector3.ZERO, hall.rib_m[i])
	for i in 15: Kit.box(mini, Vector3(9, 8, 8), Vector3(0, -36 + i * 13, 107), dark, false)
	for i in 7: Kit.box(mini, Vector3(10, 22, 3), Vector3(0, -45 + i * 26, 20 - 84 * Chest.narrow(-45 + i * 26.0)), dark, false)
	lamps.append([Kit.lamp(hub, MODEL + Vector3(-2.2, 2.4, -1.6), Color(1, 0.82, 0.62), 0.0, 6.0), 3.2])
	Kit.use(hub, Vector3(2.1, 2.2, 2.1), MODEL + Vector3(0, 1.1, 0), func(): return _say("model"), func(): act("mend"))

func _fill_model() -> void:
	var z: Dictionary = SIZES[size]
	var k: float = z.k
	if mini_w: mini_w.free()
	low.resize(1); high.resize(1)
	mini_w = Node3D.new()
	mini_w.scale = Vector3.ONE / k; mini_w.position = -z.off / k
	mini.add_child(mini_w)
	var brass := Kit.mat(Color(0.72, 0.56, 0.34), 0.55, 0.15)
	var dark := Kit.mat(Color(0.2, 0.17, 0.14), 0.6, 0.4)
	var up := Vector3(0, top - TOP, 0)
	var floor_y: float = -40.0 * k + z.off.y                # where the table top is
	hub_model = Node3D.new()
	mini_w.add_child(hub_model)
	hub_model.position.y = hub.position.y
	for d in DECKS + [HUB]:
		var on := hub_model if d == HUB else mini_w
		var c := Vector3((d[0] + d[1]) / 2.0, d[4] - 0.8, (d[2] + d[3]) / 2.0) + (up if d == DECKS[3] else Vector3.ZERO)
		Kit.box(on, Vector3(d[1] - d[0], 1.6, d[2] - d[3]), c, brass, false)
		var tall: float = c.y - 0.8 - floor_y
		Kit.box(mini_w, Vector3(2.4, tall, 2.4), Vector3(c.x, floor_y + tall / 2.0, c.z), dark, false)
	Kit.box(mini_w, Vector3(3, 1, 21.5), Vector3(11.5, 3.6, -19), brass, false, Vector3(-atan2(8, 20), 0, 0))
	for q in SPAN:
		var o := up if q == "far" else Vector3.ZERO
		var a: Vector3 = SPAN[q][1] + o; var c: Vector3 = SPAN[q][2] + o
		var side := (c - a).normalized().cross(Vector3.UP)
		for e in [-1.5, 1.5]: Kit.shape(mini_w, Cavern.tube(PackedVector3Array([a + side * e, c + side * e]), 0.25, 6), Vector3.ZERO, dark)
		Kit.shape(mini_w, Cavern.ribbon(PackedVector3Array([a, (a + c) / 2, c]), 3.0), Vector3(0, 0.1, 0), slab[q])
	for q in [[low, Vector3(LOW_X, 1.6, 0), Vector3(LOW_X, 0.6, -7), Vector3(2.4, 1, 44)], [high, Vector3(0, TOP + 2, 9) + up, Vector3(-20, TOP + 1.0, 9) + up, Vector3(28, 1, 2.4)]]:
		var c := Node3D.new()
		c.position = q[1]
		mini_w.add_child(c)
		var from: Array = q[0][0]
		Kit.shape(c, from[0].get_child(0).mesh, Vector3.ZERO, from[1])
		q[0].append([c, from[1], from[2], q[1].y])
		Kit.box(mini_w, q[3], q[2], dark, false)
	Kit.shape(mini_w, get_meta("mesh"), z.heart, mini_m).scale = Vector3.ONE * BIG * z.f
	var at := _lines()
	for q in [at.riser, at.feed]: Kit.shape(mini_w, Cavern.tube(q, 1.0 * k, 8), Vector3.ZERO, brass)
	Kit.box(mini_w, Vector3(10, 3, 10), BASIN, dark, false)
	for q in [[0.0, 0.2], [0.86, 1.0]]: Kit.shape(mini_w, Cavern.tube(_part(at.pipe, q[0], q[1]), 1.2 * k, 8), Vector3.ZERO, brass)
	var mid := Cavern.tube(_part(at.pipe, 0.18, 0.88), 1.5 * k, 10)
	pipe_model = Kit.shape(mini_w, mid, Vector3.ZERO, brass); pipe_model.visible = s.pipe == "fitted"
	var g := Kit.mat(Color(1, 0.6, 0.15, 0.4), 0.6, 0.0, 0.8); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost = Kit.shape(mini_w, mid, Vector3.ZERO, g); ghost.hide()

func _start_lever(m: Material) -> void:
	var at := Vector3(-1.4, 0, 5.6)
	Kit.box(hub, Vector3(0.7, 1.0, 0.7), at + Vector3(0, 0.5, 0), m)
	lever = Node3D.new()
	lever.position = at + Vector3(0, 1.0, 0); lever.rotation.x = -0.6
	hub.add_child(lever)
	Kit.box(lever, Vector3(0.07, 0.7, 0.07), Vector3(0, 0.35, 0), hall.stone, false)
	Kit.ball(lever, 0.09, Vector3(0, 0.72, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.5))
	Kit.lamp(hub, at + Vector3(0, 2.4, -0.6), Color(1, 0.6, 0.3), 0.8, 5.0)
	Kit.use(hub, Vector3(0.9, 1.3, 0.9), at + Vector3(0, 1.3, 0), func(): return "" if begun else "Pull the lever", begin)

# ------------------------------------------------------------ what happens

func begin() -> void:
	if begun: return
	begun = true
	_next = 1e9
	create_tween().tween_property(lever, "rotation:x", 0.7, 0.6).set_trans(Tween.TRANS_BACK)
	Sfx.play("clang", -6.0, 0.7)
	await get_tree().create_timer(1.2, false).timeout
	# the basin floods, and the metal climbs to the heart
	Sfx.play("rumble", -5.0, 0.7); player.shake(0.3)
	var t := create_tween()
	t.tween_method(func(v: float): basin.set_shader_parameter("power", v), 0.0, 1.7, 1.6)
	t.parallel().tween_property(basin_l, "light_energy", 5.0, 1.6)
	t.tween_method(func(v: float): riser.set_shader_parameter("hi", v), 0.0, riser_len + 1.0, 3.2).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): Sfx.play("sizzle", -10.0, 0.5))
	t.tween_method(func(v: float): heart_m.set_shader_parameter("fill", v); mini_m.set_shader_parameter("fill", v), 0.02, 1.0, 4.0).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(self, "base", 0.2, 4.0)
	await t.finished
	await get_tree().create_timer(1.8, false).timeout      # full, and still. Then:
	Sfx.play("awe_sleeper", -7.0)
	_beat(1.6)
	player.shake(0.6)
	var w := create_tween().set_parallel()
	w.tween_property(self, "base", 0.42, 2.5)
	w.tween_property(self, "lit", 1.0, 5.0)
	w.tween_property(moon, "light_energy", 0.8, 5.0)
	w.tween_property(hall.env, "ambient_light_energy", 0.85, 5.0)
	for l in lamps: w.tween_property(l[0], "light_energy", l[1], 4.0)
	for l in heart_l: w.tween_property(l[0], "light_energy", l[2] * SIZES[size].f, 4.0)
	hall.light(0, 3.0)
	_next = 7.0
	var f := create_tween()
	f.tween_method(func(v: float): feed.set_shader_parameter("hi", v), 0.0, feed_len + 1.0, 2.2)
	f.tween_property(self, "amount", 1.0, 1.6)
	f.parallel().tween_method(func(v: float): _fill(low, v), 0.0, 1.0, 1.6)
	await f.finished
	hall.light(1, 3.0)
	busy = false
	HUD.now("Keys 1, 2 and 3 change how big it is.", 5.0)

func _fill(which: Array, v: float) -> void:                 # how far along its length a channel has filled
	for q in which: q[1].set_shader_parameter("hi", v * (q[2] + 1.0))

func _beat(hard := 1.0) -> void:                            # the sound has both thuds in it, the second after 0.38 s
	var slow: float = SIZES[size].slow
	var pitch := 1.0 - 0.13 * (slow - 1.0)                  # something this big is lower and slower, and you see it before you hear it
	var db := (-15.0 if begun else -12.0) + 14.0 * (hard - 1.0)
	if size == 0: Sfx.play("heartbeat", db)
	else: get_tree().create_timer(0.2 * size, false).timeout.connect(func(): Sfx.play("heartbeat", db + 1.5 * size, pitch))
	var up := 0.1 * slow
	var t := create_tween()
	t.tween_property(self, "pump", hard, up).set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "pump", 0.2 * hard, 0.38 / pitch - up)
	t.tween_property(self, "pump", 0.6 * hard, up)
	t.tween_property(self, "pump", 0.0, 1.3 * slow).set_trans(Tween.TRANS_SINE)
	hall.wave_amp = hard if begun else 0.0                  # its light takes a moment to reach the far ribs
	create_tween().tween_property(hall, "wave", 260.0, 1.8 + 0.9 * slow).from(0.0)

func _say(k: String) -> String:
	if busy or solved: return ""
	match k:
		"near", "high", "far":
			if k == "near" and s.pipe == "fitted" or k == "far" and s.pipe != "fitted": return ""
			if s[k]: return "Melt %s" % SPAN[k][0]
			if k == "high": return "No channel comes up here"
			return "Pour %s" % SPAN[k][0] if spare(s) > 0 else "The channel is dry"
		"wheel":
			if s.wheel == "mould": return "Take the wheel"
			if s.wheel == "held": return "Melt the wheel"
			return "Cast a wheel" if spare(s) > 0 else "The channel is dry"
		"cup":
			if s.high: return ""
			return "Melt the wheel into the high bridge" if s.wheel == "held" else "A melting cup, for metal you bring yourself"
		"axle":
			if s.axle: return "Take the wheel back" if s.wheel == "none" else ""
			if s.gate: return ""
			return "Fit the wheel and turn it" if s.wheel == "held" else "The wheel is missing"
		"model":
			if s.pipe == "fitted": return ""
			return "Fit the pipe" if s.pipe == "held" else "A pipe is missing below the heart"
	return ""

func act(what: String) -> void:
	if busy or solved: return
	if not can(what, s):
		Sfx.play("clang", -18.0, 1.4)
		return
	busy = true
	var was := s
	s = after(what, s)
	if not what in ["take", "pipe", "unfit"]: moves += 1
	match what:
		"near", "high", "far":
			for h in handles:
				if h[1] == what: create_tween().tween_property(h[0], "rotation:z", 0.5 if s[what] else -0.5, 0.3)
			Sfx.play("clang", -9.0, 0.9)
			if was[what]: await _drain(what)
			else: await _pour(what if what == "far" else ("near0" if player.global_position.z > -12.0 else "near1"), _harden.bind(what))
		"cast":
			await _pour("cast", _cast_wheel)
		"take": cast.hide(); Sfx.play("click", -5.0, 0.6)
		"return":
			cast.show(); Sfx.play("sizzle", -10.0, 0.5)
			await create_tween().tween_method(func(v: float): cast_m.set_shader_parameter("cool", v), 1.0, 0.0, 0.9).finished
			cast.hide()
			await _back("cast")
		"cup":
			Sfx.play("clang", -8.0, 1.1); Sfx.play("sizzle", -9.0, 0.6)
			await _open_chute("cup", 0.8)
			await _harden("high")
			_shut_chute("cup")
		"fit":
			fitted.show(); Sfx.play("clang", -6.0, 1.0)
			var t := create_tween()
			t.tween_interval(0.4)
			t.tween_callback(func(): Sfx.play("groan", -6.0, 0.9))
			t.tween_method(func(v: float): fitted.basis = Basis(Vector3.BACK, PI / 2) * Basis(Vector3.UP, v), 0.0, TAU, 2.6).set_trans(Tween.TRANS_QUAD)
			t.parallel().tween_property(bars, "position:y", 4.4, 2.6).set_trans(Tween.TRANS_QUAD)
			await t.finished
			Sfx.play("thump", -5.0, 0.8)
		"unfit": fitted.hide(); Sfx.play("clang", -9.0, 1.2)
		"pipe": pipe.hide(); Sfx.play("click", -5.0, 0.7)
		"mend": await _mend()
	busy = false

func _open_chute(k: String, time := 0.6) -> void:
	var c: Array = chute[k]
	if c[2]: create_tween().tween_property(c[2], "position:y", 0.75, 0.35).as_relative()
	c[0].set_shader_parameter("lo", 0.0)
	await create_tween().tween_method(func(v: float): c[0].set_shader_parameter("hi", v), 0.0, c[1] + 0.2, time).finished

func _shut_chute(k: String) -> void:
	var c: Array = chute[k]
	if c[2]: create_tween().tween_property(c[2], "position:y", -0.75, 0.35).as_relative()
	create_tween().tween_method(func(v: float): c[0].set_shader_parameter("lo", v), 0.0, c[1] + 0.4, 0.7)

## The sluice opens, metal runs out of the channel beside you, and the channel drops.
func _pour(k: String, into: Callable) -> void:
	Sfx.play("rumble", -13.0, 0.9)
	await _open_chute(k)
	create_tween().tween_property(self, "amount", float(spare(s)) / total(s), 1.6)
	get_tree().create_timer(1.5, false).timeout.connect(_shut_chute.bind(k))
	await into.call()

func _cast_wheel() -> void:
	cast.show(); cast_m.set_shader_parameter("cool", 0.0); Sfx.play("sizzle", -10.0, 0.7)
	await create_tween().tween_method(func(v: float): cast_m.set_shader_parameter("cool", v), 0.0, 1.0, 2.4).finished
	Sfx.play("thump", -8.0, 1.2)

func _harden(k: String) -> void:
	var m: ShaderMaterial = slab[k]
	m.set_shader_parameter("cool", 0.0)
	Sfx.play("sizzle", -12.0, 0.6)
	var L: float = SPAN[k][1].distance_to(SPAN[k][2])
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
	var L: float = SPAN[k][1].distance_to(SPAN[k][2])
	Sfx.play("sizzle", -12.0, 0.5)
	var t := create_tween()
	t.tween_method(func(v: float): m.set_shader_parameter("cool", v), 1.0, 0.0, 0.8)
	t.parallel().tween_property(glow[k], "light_energy", 3.5, 0.8)
	t.tween_method(func(v: float): m.set_shader_parameter("hi", v), L + 0.2, 0.0, 0.9)
	t.parallel().tween_property(glow[k], "light_energy", 0.0, 0.9)
	get_tree().create_timer(0.9, false).timeout.connect(_back.bind(k, true))
	await t.finished
	await get_tree().create_timer(1.5, false).timeout
	await _arrive()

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

func _arrive() -> void:
	var t := create_tween()
	t.tween_property(basin_l, "light_energy", 11.0, 0.2)
	t.tween_property(basin_l, "light_energy", 5.0, 1.2)
	_beat(1.15)
	_next = 7.0
	await create_tween().tween_property(self, "amount", float(spare(s)) / total(s), 1.3).finished

func _mend() -> void:
	pipe_model.show()
	Sfx.play("clang", -7.0, 1.1)
	await get_tree().create_timer(0.7, false).timeout
	pipe_real.show()
	Sfx.play("groan", -4.0, 0.7)
	await create_tween().tween_property(pipe_real, "position", Vector3.ZERO, 3.0).from(Vector3(-60, 30, -10) * sqrt(SIZES[size].f)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).finished
	Sfx.play("clang", -3.0, 0.5); player.shake(0.35)
	await get_tree().create_timer(0.9, false).timeout
	_beat(1.6)
	_next = 5.0
	hall.light(2, 4.0)
	create_tween().tween_method(func(v: float): pipe_m.set_shader_parameter("hi", v), 0.0, pipe_len + 1.0, 4.0)
	Sfx.play("rumble", -6.0, 0.7)
	var t := create_tween()                                 # the metal lifts you to the next level
	t.tween_property(self, "base", 0.6, 3.0)
	t.parallel().tween_property(self, "lift", top, SIZES[size].ride).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func(): Sfx.play("thump", -3.0, 0.7); hall.light(3, 3.5); _beat(1.3))
	t.tween_property(self, "amount", float(spare(s)) / total(s), 1.4)
	t.parallel().tween_method(func(v: float): _fill(high, v), 0.0, 1.0, 1.4)
	await t.finished
	_next = 7.0

func _finish() -> void:
	solved = true
	_next = 1e9
	await get_tree().create_timer(1.0, false).timeout
	Sfx.play("awe_sleeper", -4.0)
	for i in range(4, Chest.HOOPS):                         # each beat lights the next rib, up past the heart
		_beat(1.2 + (i - 4) * 0.08)
		player.shake(0.2 + i * 0.02)
		hall.light(i, 2.0)
		create_tween().tween_property(self, "base", 0.6 + (i - 3) * 0.08, 1.5)
		await get_tree().create_timer(2.3, false).timeout
	await get_tree().create_timer(4.0, false).timeout
	HUD.end_card("The Climb", "You worked the metal %d times. The fewest is %d.\n\nDid the flowing metal show you what would work?" % [moves, BEST])

func _physics_process(_dt: float) -> void:                  # the hub, and you with it
	var d := lift - hub.position.y
	if d != 0.0:
		hub.position.y = lift
		if absf(player.position.x) < 7.2 and absf(player.position.z) < 7.2: player.position.y += d
		hub_model.position.y = lift

func _process(dt: float) -> void:
	_tend_gates()
	var key := Cavern.keys()
	if key > 0 and key - 1 != size and (not busy or not begun) and not solved and not HUD.blocking(): set_size(key - 1)
	trim.scale = Vector3.ONE * (1.0 + pump * 0.066 * SIZES[size].swell)
	lamp_m.emission_energy_multiplier = 3.0 * lit
	_next -= dt
	if _next <= 0.0 and not HUD.ending:
		_beat(1.0)
		_next = 6.0 + SIZES[size].slow
	hall.heart = base * (1.0 + pump * 0.55) + (0.0 if begun else pump * 0.05)
	heart_m.set_shader_parameter("beat", pump); mini_m.set_shader_parameter("beat", pump)
	for q in low + high:
		var side := q[0].get_child(0) as Node3D
		var wide := lerpf(0.45, 1.0, amount)
		side.scale = Vector3(wide, 1, 1) if q in low else Vector3(1, 1, wide)
		q[0].position.y = q[3] - (1.0 - amount) * 0.24
		q[0].visible = amount > 0.03
		q[1].set_shader_parameter("power", 2.0 + pump * 0.7)
	for l in shine:
		var full: float = l[1][0][1].get_shader_parameter("hi") / l[1][0][2]
		l[0].light_energy = 3.6 * amount * clampf(full, 0.0, 1.0) * (1.0 + pump * 0.4)
	for m in [riser, feed]: m.set_shader_parameter("power", 1.7 + pump * 1.2)
	held_wheel.visible = s.wheel == "held"; held_pipe.visible = s.pipe == "held"
	ghost.visible = s.pipe == "held"
	if player.is_on_floor():
		var at := player.global_position
		for d in DECKS + [HUB]:
			var y: float = d[4] + (hub.position.y if d == HUB else (upper.position.y if d == DECKS[3] else 0.0))
			if at.x > d[0] + 0.8 and at.x < d[1] - 0.8 and at.z < d[2] - 0.8 and at.z > d[3] + 0.8 and absf(at.y - y) < 0.3:
				player.respawn = at; player.kill_y = y - 25.0
		if at.x < -23.0 and at.y > top - 1.0 and not solved and not busy: _finish()
