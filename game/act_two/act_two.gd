extends "res://act_two/parts.gd"
## ACT TWO: the climb past the heart. Three levels, each lifted to the next by a piece bolted onto the heart, then the last lever and what it feeds.
## The rules are in rules.gd, the production line in foundry.gd, the racks on the walls in crowd.gd, and the realistic look in look.gd.
const RISE := 70.0
const RIDE := 12.0
const SPINE := [0.32, 0.56, 0.78, 1.0]                      # how much of the spine is full on each level. It passes behind the heart, and ends overhead
const SWING := 7.0                                          # how long a piece takes to swing into the heart
const FULL := 210.0                                         # the last stop
const N := 3                                                # levels with a puzzle
const YAW := [0.0, 0.0, PI / 2, 0.0]                     # each level is drawn running away along -z, then turned
## x, x, z, z, y
const PLACES := [
	{"A": [-6, 6, -17, -29, 0], "T": [-6, 6, -39, -51, 0]},
	{"A": [-8, 13, -17, -31, 0], "C": [9, 21, 5, -9, 8], "D": [8, 22, 29, 15, 8]},
	{"A": [-6, 6, -17, -29, 0], "B": [-6, 6, -39, -51, 0], "T": [-7, 7, -61, -76, 0], "M": [-13, -7, 5, -5, 0]},
]
const WAYS := {                                             # each bridge, from and to
	"a1": [Vector3(0, 0, -7), Vector3(0, 0, -17)], "a2": [Vector3(0, 0, -29), Vector3(0, 0, -39)],
	"b1": [Vector3(0, 0, -7), Vector3(0, 0, -17)], "bc": [Vector3(15, 8, 5), Vector3(15, 8, 15)],
	"d1": [Vector3(0, 0, -7), Vector3(0, 0, -17)], "d2": [Vector3(0, 0, -29), Vector3(0, 0, -39)], "dc": [Vector3(0, 0, -51), Vector3(0, 0, -61)],
}
const CHANNELS := [                                         # one to a level, starting under its tanks
	[Vector3(-9.2, 0.2, 17), Vector3(-9.2, 0.2, -10), Vector3(-9.2, 0.2, -46)],
	[Vector3(-9.2, 0.2, 17), Vector3(-9.2, 0.2, -8), Vector3(-9.2, 0.2, -29)],
	[Vector3(-9.2, 0.2, 26), Vector3(-9.2, 0.2, 8.5), Vector3(-15, 0.2, 8.5), Vector3(-15, 0.2, -8.5), Vector3(-9.2, 0.2, -8.5), Vector3(-9.2, 0.2, -46)],
]
const TANK := 7.0                                           # how tall they are, and how far apart
const APART := 4.6
const SIDES := {"N": Vector3(0, 0, -1), "S": Vector3(0, 0, 1), "W": Vector3(-1, 0, 0), "E": Vector3(1, 0, 0)}
const HUB_WAYS := [{"N": "a1"}, {"N": "b1"}, {"W": "d1", "S": "open"}, {"N": "last"}]
const MOULDS := {1: Vector3(-5.6, 0, -25), 2: Vector3(-10.6, 0, 0)}
const CUPS := {1: Vector3(17.6, 8, 2.7), 2: Vector3(3.6, 0, -48.8)}
const PIECES := ["the lower pipe", "the upper pipe", "the last pipe"]
const TABLE := Vector3(4.1, 0, 4.1)
const MINI := 0.085 / 16.0                                  # the model of the heart
const LEVER := Vector3(-4.2, 0, 5.0)
const SUNK := -1.7                                          # how far under the floor they wait
const LAST := -170.0                                        # where the walkway along the production line starts
# the carriage and its rails. To move the line, change where the way goes (see _plan_way)
const HALF := Vector2(2.8, 3.25)                            # half the carriage's width and length
const GAUGE := 1.9                                          # how far each rail is from the middle
const DROP := 1.15                                          # and how far under the floor
const TRIP := 22.0                                          # how long the journey takes, and how much of it is spent getting up to speed, and again slowing down
const EASE := 3.5
const DOCK := 10.5                                          # this much of the rails is iron and always there
const FORE := 16.0                                          # how far ahead of the carriage they form, and how far behind it they last
const AFT := 9.0

var root: Array[Node3D] = []
var places: Array = []
var posts := {}                                             # bridge -> {end: [level, where]}, for the automated player
var chan: Array = []                                        # one per level: [node, material, length, height]
var glints: Array = []                                      # light from each channel: [lamp, level]
var tank_nodes: Array = []
var tanks: Array = []                                       # per level, a list of [material, lamp]
var full: Array = []                                        # how full each of those is, 0 to 1
var rows_l: Array = []                                      # each level's own lamps
var runs := {}                                              # the pipes down from the heart: name -> [material, length]
var fitted_real: Array = []
var fitted_mini: Array = []
var ghosts: Array = []
var pickups: Array = []
var held: Array = []
var casts := {}
var wheels := {}
var barred := {}
var crowd: Crowd
var middle := 0.0                                           # the soft light on the spine and the breastbone
var mid_m: Array[ShaderMaterial] = []
var foundry: Foundry
var look: ActTwoLook
var way := PackedVector3Array()                             # the line the carriage follows, at floor height, and how long it is
var way_len := 0.0
var car: Node3D
var went := HALF.y                                          # how far along the way its middle is, and for how long it has been going
var gone := 0.0
var fore := DOCK                                            # the rails are there from aft to fore
var aft := DOCK
var way_m: Array[ShaderMaterial] = []                       # the rails, then the metal running forward along the top of them
var ends_l: Array = []                                      # the light where they form, and where they melt
var pipes: Array = []                                       # the metal that feeds them: [material, length]
var _spark := 0.0
var _clack := 0.0
var way_out: Node3D                                         # everything past the last stop that can be seen, hidden until it is needed
var line_lit := false
var risers: Array = []                                      # the levers on the rising platform: [post, level]
var last_post: Node3D
var last_handle: Node3D
var last_lamp: OmniLight3D
var first_post: Node3D                                      # the lever that starts it all. It sinks away once it has been used
var stage := "climb"                                        # climb, ready, pour, ride, there, line, reveal, end, over

# ------------------------------------------------------------ building

func _ready() -> void:
	Batch.bevel = true
	s = Rules.start()
	hall = Chest.new()
	add_child(hall)
	hall.raise()
	for q in hall.mats: if not q in [hall.stone, hall.iron]: mid_m.append(q)
	moon = DirectionalLight3D.new()
	moon.basis = Basis.looking_at(Vector3(0.35, -0.7, 0.5)); moon.light_color = Color(0.55, 0.68, 1.0); moon.light_energy = 0.0
	add_child(moon)
	var deck := hall.mat(Color(0.3, 0.29, 0.28), 0.4, 0.7, 0.2, "deck")
	links = Node3D.new()
	hall.add_child(links)
	_heart()
	hall.resize(CHEST.k, CHEST.off, CHEST.heart, CHEST.f)
	core.position = CHEST.heart; core.scale = Vector3.ONE * CHEST.f
	heart_m.set_shader_parameter("fine", CHEST.fine); heart_m.set_shader_parameter("swell", CHEST.swell)
	for l in heart_l: l[0].position = CHEST.heart + l[1] * CHEST.f; l[0].omni_range = 52.0 * CHEST.f
	_hub_deck(deck)
	for i in N: _level(i, deck)
	_plan_way()
	_carriage(deck)
	_shaft()
	_supply()
	_trim()
	var plain := hall.mat(Color(0.3, 0.29, 0.28), 0.4, 0.7, 0.2)
	_table(plain)
	_start_lever(plain)
	_last_way()
	foundry = Foundry.new()
	foundry.hall = hall
	foundry.cloth = hall.mat(Color(0.4, 0.36, 0.32), 0.6, 0.95, 0.0, "cloth"); foundry.dark = hall.mat(Color(0.04, 0.035, 0.03), 0.5, 0.6, 0.0, "dark")
	foundry.frame = hall.mat(Color(0.42, 0.4, 0.38), 0.6, 0.5, 0.3, "cast"); foundry.mould = hall.mat(Color(0.26, 0.23, 0.21), 0.5, 0.8, 0.0, "mould")
	hall.add_child(foundry)
	foundry.build(); foundry.see(0.12); foundry.hide()
	crowd = Crowd.new()
	hall.add_child(crowd)
	crowd.cloth = hall.mat(Color(0.5, 0.45, 0.4), 0.6, 0.95, 0.0, "cloth"); crowd.dark = hall.mat(Color(0.05, 0.045, 0.04), 0.5, 0.6, 0.0, "dark"); crowd.rail = hall.shell
	crowd.build(); crowd.see(0.12)
	player = Player.spawn(self, Vector3(0, 0.1, -4.5), PI)
	player.look_dir(PI, 0.55)
	player.step_sounds = ["step_iron_0", "step_iron_1", "step_iron_2", "step_iron_3"]
	player.step_db = -19.0
	player.kill_y = -25
	Chest.cast_shadow_as(player, Figure.build(hall.stone, hall.iron))
	held_wheel = Node3D.new()
	player.hand.add_child(held_wheel); held_wheel.hide()
	_wheel(held_wheel, Kit.mat(Color(0.35, 0.3, 0.27), 0.5, 0.5)); held_wheel.scale = Vector3.ONE * 0.5; held_wheel.rotation.x = 1.1
	var brass := Kit.mat(Color(0.62, 0.45, 0.24), 0.45, 0.5)
	for i in N:
		var h := Node3D.new()
		player.hand.add_child(h); h.hide()
		_piece_shape(h, i, 0.6, brass); h.position = Vector3(-0.15, 0.0, 0)
		held.append(h)
	Batch.bevel = false
	HUD.title("", "")
	Sfx.loop("drone_deep", -20.0, 4.0)
	moves = Save.s.worked
	if Save.s.stop >= 0: start_at(Save.s.stop)
	look = ActTwoLook.add(self)

## Remembers how far up you are. Halfway through a puzzle is not saved: each one starts afresh.
func _keep(stop: int) -> void:
	Save.s.act = 2; Save.s.stop = stop; Save.s.worked = moves
	Save.store()

func objective() -> String:
	if not begun: return "It is dark. There is a lever on the platform."
	match stage:
		"ready": return "The heart is whole. A gate has opened, and there is one more lever."
		"pour", "ride": return "Wait. It is taking you somewhere."
		"there": return "The gate is open."
		"climb":
			if s.piece == "held": return "Bring %s to the heart on the table." % PIECES[s.level]
			if s.piece == "there" and s.gate: return "The heart on the table is missing pieces. One of them is out there on its stand. Metal sets into bridges, and can be melted again."
			return ["", "The way to the piece is barred, and its wheel is missing. A wheel can be cast, and a wheel can be melted.", "Every wheel you cast is metal you can carry past the channel."][s.level]
	return ""

func _hub_deck(m: Material) -> void:
	hub = Node3D.new()
	hall.add_child(hub)
	var gaps := []
	for q in SIDES: gaps.append([SIDES[q] * 7.0, 1.2])
	_deck(hub, [-7, 7, 7, -7, 0, gaps], m)
	Kit.cyl(hub, 2.4, 2.4, 480, Vector3(0, -240.4, 0), hall.iron, false)
	for y in 48: Kit.cyl(hub, 2.8, 2.8, 0.8, Vector3(0, -3 - y * 5, 0), hall.shell, false)
	Kit.cyl(hall, 4.2, 4.6, 70, Vector3(0, -39, 0), hall.shell, false)
	for q in SIDES: _barrier(hub, "hub:" + q, SIDES[q] * 7.0, -SIDES[q])

func _level(i: int, m: Material) -> void:
	var on := Node3D.new()
	on.position.y = RISE * i; on.rotation.y = YAW[i]
	hall.add_child(on); root.append(on)
	var keep := lamps
	lamps = []
	var l: Dictionary = Rules.LEVELS[i]
	var here := {}
	for d in PLACES[i]:
		var p: Array = PLACES[i][d]
		var gaps := []
		for k in l.bridges:
			for e in 2:
				if l.bridges[k][e] == d: gaps.append([WAYS[k][e], 1.2])
		if d == "M": gaps.append([Vector3(-7, 0, 0), 1.2])
		if i == 1 and d == "C": gaps.append([Vector3(11.5, 8, -9), 1.5])
		var q := [p[0], p[1], p[2], p[3], p[4], gaps]
		_deck(on, q, m)
		here[d] = q
	places.append(here)
	# the channel, the brackets that hold it, and the tanks that feed it
	var line := PackedVector3Array(CHANNELS[i])
	chan.append(_flow(on, line, Vector3.ZERO, 1.5))
	chan[i][1].set_shader_parameter("lo", 0.0)
	_trough(line, 1.5, 0.6, on)
	var L := Chest.length_of(line)
	for j in int(L / 9.0) + 1: glints.append([Kit.lamp(on, _along(line, minf(4.0 + j * 9.0, L)) + Vector3(0, 1.1, 0), Color(1, 0.45, 0.15), 0.0, 9.0), i])
	for d in here:
		if d in ["M", "C", "D"]: continue
		var p: Array = here[d]
		var z: float = (p[2] + p[3]) / 2.0
		Kit.box(on, Vector3(absf(-9.2 - p[0]) + 1.4, 0.3, 0.6), Vector3((-9.2 + p[0]) / 2.0, -0.62, z), hall.iron, false)
	_tanks_of(on, i)
	for k in l.bridges: _bridge(on, i, k, m)
	_moulds(on, i, m)
	if i == 1: _climb_ramp(on, m)
	# the piece, on its stand
	var frame := Node3D.new()
	on.add_child(frame)
	if i == 1: frame.position = Vector3(15, 8, 22); frame.rotation.y = -PI / 2
	elif i == 2: frame.position = Vector3(0, 0, -67); frame.rotation.y = PI / 2
	else: frame.position = Vector3(0, 0, -43); frame.rotation.y = PI / 2
	if l.has("axle"): _cage(frame, i, m)
	if l.has("axle"): _axle(frame, i, Vector3(1.1, 0, -2.4), m)
	Kit.box(frame, Vector3(1, 0.7, 1), Vector3(5, 0.35, 0), m)
	lamps.append([Kit.lamp(frame, Vector3(4.4, 2.8, 0), Color(1, 0.8, 0.5), 0.0, 6.0), 3.0])
	var piece := Node3D.new()
	piece.position = Vector3(5, 1.35, 0)
	frame.add_child(piece)
	_piece_shape(piece, i, 1.1, Kit.mat(Color(0.62, 0.45, 0.24), 0.45, 0.5, 0.12))
	pickups.append(piece)
	Kit.use(frame, Vector3(1.3, 1.5, 1.3), Vector3(5, 1.2, 0), func(): return "Take %s" % PIECES[i] if s.level == i and not busy and Rules.can("piece", s) else "", func(): act("piece"))
	rows_l.append(lamps)
	lamps = keep

## Each pour of metal has its own tank. Pouring empties one, and melting something fills it again.
func _tanks_of(on: Node3D, i: int) -> void:
	var got := []
	var many: int = Rules.LEVELS[i].pours
	var z: float = CHANNELS[i][0].z + 1.4
	Kit.box(on, Vector3(APART * many - 1.0, 0.8, 3.8), Vector3(-9.2 - APART * (many - 1) / 2.0, -1.1, z), hall.iron, false)
	for j in many:
		var n := Node3D.new()
		n.position = Vector3(-9.2 - j * APART, 0, z)
		on.add_child(n); tank_nodes.append(n)
		var m := Chest.melt(TANK, 0.25, true, 1.5)
		m.set_shader_parameter("tank", true)
		Kit.shape(n, _round(1.25, TANK), Vector3(0, 0.1, 0), m)
		for y in [-0.35, TANK + 0.35]: Kit.cyl(n, 1.7, 1.7, 0.7, Vector3(0, y, 0), hall.iron, false)
		for y in [TANK * 0.33, TANK * 0.67]: Kit.cyl(n, 1.5, 1.5, 0.22, Vector3(0, y, 0), hall.iron, false)
		for q in 6: Kit.box(n, Vector3(0.2, TANK + 0.4, 0.2), Vector3(sin(q * PI / 3) * 1.45, TANK / 2, cos(q * PI / 3) * 1.45), hall.iron, false, Vector3(0, q * PI / 3, 0))
		if j > 0: Kit.cyl(n, 0.35, 0.35, APART, Vector3(APART / 2, TANK + 0.4, 0), hall.iron, false, Vector3(0, 0, PI / 2))
		got.append([m, Kit.lamp(n, Vector3(0, TANK * 0.5, 0), Color(1, 0.45, 0.15), 0.0, 16.0)])
	tanks.append(got)
	var none := []
	none.resize(many); none.fill(0.0)
	full.append(none)

## An upright round wall whose UV.x runs from the bottom to the top.
static func _round(radius: float, h: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:
		var a := TAU * i / 24.0
		var d := Vector3(sin(a), 0, cos(a))
		for e in [0.0, 1.0]: st.set_normal(d); st.set_uv(Vector2(e, i / 6.0)); st.add_vertex(d * radius + Vector3(0, e * h, 0))
		if i > 0:
			for o in [i * 2 - 2, i * 2 - 1, i * 2, i * 2, i * 2 - 1, i * 2 + 1]: st.add_index(o)
	return st.commit()

func _set_full(v: float, i: int, j: int) -> void:
	full[i][j] = v

## Moves the tanks on this level to what is really left.
func _settle(time: float) -> void:
	if s.level >= N: return
	var i: int = s.level
	for j in full[i].size():
		var want := 1.0 if j < Rules.spare(s) else 0.0
		if full[i][j] != want: create_tween().tween_method(_set_full.bind(i, j), full[i][j], want, time).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(self, "amount", 1.0 if Rules.spare(s) > 0 else 0.0, time)

## Where the rails go: straight out of the shaft, in one long bend, and straight up to the production line.
func _plan_way() -> void:
	var z := -7.0 - 0.25
	while z > LAST + 0.2:
		way.append(Vector3(4.5 * (1.0 - cos(TAU * clampf((-25.0 - z) / 125.0, 0.0, 1.0))), FULL, z))
		z -= 1.0
	way.append(Vector3(0, FULL, LAST + 0.2))
	way_len = Chest.length_of(way)

## A place on the way, facing along it.
func _way_at(d: float) -> Transform3D:
	var t := _along(way, minf(d + 1.6, way_len)) - _along(way, maxf(d - 1.6, 0.0))
	return Transform3D(Basis.looking_at(t.normalized()), _along(way, d))

## The last stop: a carriage waiting at the edge of the platform, with the last lever on it. Fenced all round, with a gate at each end.
func _carriage(m: Material) -> void:
	var on := Node3D.new()
	on.position.y = FULL
	hall.add_child(on); root.append(on)
	places.append({})
	var keep := lamps
	lamps = []
	car = Node3D.new()
	car.transform = _way_at(went)
	hall.add_child(car)
	var x := HALF.x; var z := HALF.y
	_deck(car, [-x, x, z, -z, 0, [[Vector3(0, 0, z), 1.2], [Vector3(0, 0, -z), 1.2]]], m)
	lamps[0][1] = 2.2
	_barrier(car, "car:back", Vector3(0, 0, z), Vector3(0, 0, -1)); _barrier(car, "car:front", Vector3(0, 0, -z), Vector3(0, 0, 1))
	var b := Batch.new(); var w := Batch.new()
	for e in [-1.0, 1.0]:
		b.box(Vector3(0.24, 0.3, z * 2.0 - 0.3), Vector3(e * GAUGE, -0.54, 0), hall.iron)
		b.box(Vector3(x * 2.0 - 0.3, 0.24, 0.24), Vector3(0, -0.52, e * 2.3), hall.iron)
		for q in [-1.0, 1.0]:                               # wheels with a flange inside the rail, like a train's
			w.cyl(0.36, 0.36, 0.2, Vector3(e * GAUGE, -DROP + 0.36, q * 2.3), hall.stone, Vector3(0, 0, PI / 2), 28)
			w.cyl(0.45, 0.45, 0.05, Vector3(e * (GAUGE - 0.2), -DROP + 0.36, q * 2.3), hall.iron, Vector3(0, 0, PI / 2), 28)
			w.cyl(0.08, 0.08, 0.5, Vector3(e * GAUGE, -DROP + 0.36, q * 2.3), hall.iron, Vector3(0, 0, PI / 2), 12)
			b.box(Vector3(0.1, 0.5, 0.5), Vector3(e * (GAUGE + 0.2), -0.75, q * 2.3), hall.iron)
	car.add_child(Chest._node(b.commit())); car.add_child(Chest._node(w.commit()))
	# the lever, in the front corner, out of the way of the gate
	last_post = Node3D.new()
	last_post.position = Vector3(2.05, 0, -1.9)
	car.add_child(last_post)
	Kit.box(last_post, Vector3(0.7, 1.0, 0.7), Vector3(0, 0.5, 0), m)
	Kit.box(last_post, Vector3(0.95, 0.1, 0.95), Vector3(0, 0.05, 0), hall.iron, false)
	last_handle = Node3D.new()
	last_handle.position.y = 1.0; last_handle.rotation.x = 0.6
	last_post.add_child(last_handle)
	Kit.box(last_handle, Vector3(0.09, 0.8, 0.09), Vector3(0, 0.4, 0), hall.stone, false)
	Kit.ball(last_handle, 0.12, Vector3(0, 0.84, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 2.5))
	last_lamp = Kit.lamp(car, Vector3(0.6, 3.2, -1.2), Color(1, 0.68, 0.4), 0.0, 12.0)
	Kit.use(car, Vector3(1.0, 1.5, 1.0), last_post.position + Vector3(0, 1.3, 0), func(): return "Pull the lever" if stage == "ready" and not busy and _aboard() else "", _last_pour)
	rows_l.append(lamps)
	lamps = keep
	# the part of the rails that is always there, and what holds it up
	var d := Batch.new()
	for e in [-1.0, 1.0]:
		d.box(Vector3(0.3, 0.36, DOCK), Vector3(e * GAUGE, FULL - DROP - 0.18, way[0].z - DOCK / 2.0), hall.iron)
		d.box(Vector3(0.5, 1.0, 0.5), Vector3(e * GAUGE, FULL - DROP - 0.85, -17.4), hall.shell)
	for j in 6: d.box(Vector3(GAUGE * 2.0, 0.16, 0.36), Vector3(0, FULL - DROP - 0.24, way[0].z - 0.6 - j * 1.9), hall.iron)
	hall.add_child(Chest._node(d.commit()))
	# and the metal that makes the rest of them, from the heart, past both sides of the platform
	for e in [-1.0, 1.0]:
		var c := Curve3D.new()
		c.add_point(front(e * 24.0, 4.0), Vector3.ZERO, Vector3(0, 0, -30))
		c.add_point(Vector3(e * 8.3, FULL - 1.5, 9), Vector3(0, 0, 16), Vector3(0, 0, -6))
		c.add_point(Vector3(e * 8.3, FULL - 1.5, -7), Vector3(0, 0, 5), Vector3(0, 0, -6))
		c.add_point(Vector3(e * GAUGE, FULL - DROP - 0.3, way[0].z - DOCK), Vector3(0, 0, 5), Vector3.ZERO)
		var pm := Chest.melt(1.0, 0.25, true, 2.4)
		pipes.append([pm, _slit(c.tessellate_even_length(5, 1.0), 0.42, Vector3.UP, pm)])

func _aboard() -> bool:
	var at: Vector3 = car.global_transform.affine_inverse() * player.global_position
	return absf(at.x) < HALF.x and absf(at.z) < HALF.y and at.y > -1.0

## The whole of both rails and what ties them together, in one piece. UV.x runs along them, so that the metal can fill them.
func _rails() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(p: Array, n: Vector3, u0: float, u1: float) -> void:      # p goes round it: the first two are at u0
		var uv := [Vector2(u0, 0), Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0)]
		for j in [0, 1, 2, 0, 2, 3]: st.set_normal(n); st.set_uv(uv[j]); st.add_vertex(p[j])
	var many := int((way_len - DOCK) / 1.5)
	var step := (way_len - DOCK) / many
	for i in many:
		var a := DOCK + i * step; var c := a + step
		var A := _way_at(a); var C := _way_at(c)
		var u0 := a / way_len; var u1 := c / way_len
		for e in [-1.0, 1.0]:
			var q := func(T: Transform3D, x: float, y: float) -> Vector3: return T * Vector3(e * GAUGE + x, -DROP + y, 0)
			quad.call([q.call(A, -0.15, 0.0), q.call(A, 0.15, 0.0), q.call(C, 0.15, 0.0), q.call(C, -0.15, 0.0)], Vector3.UP, u0, u1)
			quad.call([q.call(A, -0.15, -0.36), q.call(A, 0.15, -0.36), q.call(C, 0.15, -0.36), q.call(C, -0.15, -0.36)], Vector3.DOWN, u0, u1)
			for x in [-0.15, 0.15]: quad.call([q.call(A, x, 0.0), q.call(A, x, -0.36), q.call(C, x, -0.36), q.call(C, x, 0.0)], A.basis.x * signf(x), u0, u1)
		var F := _way_at(a + step / 2.0)
		var m := (a + step / 2.0) / way_len; var h := 0.18 / way_len
		var r := func(x: float, y: float, z: float) -> Vector3: return F * Vector3(x * (GAUGE - 0.15), -DROP + y, z)
		for y in [-0.16, -0.32]: quad.call([r.call(-1, y, 0.18), r.call(1, y, 0.18), r.call(1, y, -0.18), r.call(-1, y, -0.18)], Vector3.UP if y > -0.2 else Vector3.DOWN, m - h, m + h)
		for z in [0.18, -0.18]: quad.call([r.call(-1, -0.16, z), r.call(1, -0.16, z), r.call(1, -0.32, z), r.call(-1, -0.32, z)], F.basis.z * signf(z), m - h * signf(z), m - h * signf(z) + 0.16 / way_len)
	return st.commit()

static func _along(p: PackedVector3Array, d: float) -> Vector3:
	for i in range(1, p.size()):
		var L := p[i].distance_to(p[i - 1])
		if d <= L: return p[i - 1].move_toward(p[i], d)
		d -= L
	return p[-1]

func _bridge(on: Node3D, i: int, k: String, m: Material) -> void:
	var a: Vector3 = WAYS[k][0]; var c: Vector3 = WAYS[k][1]
	var cup_fed: bool = Rules.LEVELS[i].bridges[k][2] == "cup"
	var L := a.distance_to(c)
	var way := (c - a).normalized()
	var n := Node3D.new()
	n.position = (a + c) / 2; n.basis = Basis.looking_at(way)
	on.add_child(n)
	for e in [-1.0, 1.0]: Kit.box(n, Vector3(0.12, 0.3, L), Vector3(e * 1.2, -0.12, 0), hall.iron, false)
	for j in int(L / 2) + 1: Kit.box(n, Vector3(2.4, 0.08, 0.1), Vector3(0, -0.24, -L / 2 + j * 2), hall.iron, false)
	var sm := Chest.melt(L, 0.35, true, 2.2)
	var line := PackedVector3Array([Vector3(0, 0, L / 2), Vector3.ZERO, Vector3(0, 0, -L / 2)])
	for y in [-0.02, -0.2]: Kit.shape(n, Chest.ribbon(line, 2.3), Vector3(0, y, 0), sm)
	slab[k] = sm
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 0.3, L + 0.1)
	cs.shape = box; cs.position.y = -0.17; cs.disabled = true
	b.add_child(cs); n.add_child(b)
	solid[k] = cs
	for e in [-1.0, 1.0]: Kit.blocker(n, Vector3(0.1, 3, L), Vector3(e * 1.2, 1.5, 0))
	glow[k] = Kit.lamp(n, Vector3(0, 1.2, 0), Color(1, 0.42, 0.12), 0.0, 14.0)
	var ends: Array = Rules.LEVELS[i].bridges[k]
	if ends[0] != "H": _barrier(on, k, a, -way)
	_barrier(on, k, c, way)
	# the levers. The ones on the rising platform stay under its floor until they are needed
	var side := -1.0
	posts[k] = {}
	for e in ends[3]:
		var out := -way if e == 0 else way                  # back onto the platform
		var at: Vector3 = WAYS[k][e] + Vector3(side * 2.4, 0, 0) + out * 1.5
		if ends[e] == "H":
			var n2 := Node3D.new()
			n2.rotation.y = YAW[i]; n2.position.y = SUNK; n2.hide()
			hub.add_child(n2)
			_post(n2, at, k, m)
			risers.append([n2, i])
		else: _post(on, at, k, m)
		posts[k][e] = [i, at, WAYS[k][e] + Vector3(side * 1.4, 0, 0) + out * 2.3]
	# from the channel, through a sluice, to the bridge; and from under the bridge, back to the heart
	var mid := (a + c) / 2
	if cup_fed:
		var cup: Vector3 = CUPS[i]
		chute["cup%d" % i] = _spill(on, PackedVector3Array([cup + Vector3(0, 1.0, 0.3 * way.z), cup + way * 3.0 + Vector3(0, 0.7, 0), Vector3(1.2 * signf(cup.x - a.x) + a.x, a.y + 0.05, a.z + way.z * 2.6)]), false)
	else:
		chute[k] = _spill(on, PackedVector3Array([Vector3(side * 8.4, 0.12, mid.z), Vector3(side * 5.0, 0.08, mid.z), Vector3(side * 1.2, 0.0, mid.z)]), true)
	var way_back := []
	if i == 1 and k == "bc": way_back = [mid + Vector3(0, -1, 0), Vector3(7, 2.0, 13), Vector3(2.4, -7.2, 26)]
	elif i < 2: way_back = [mid + Vector3(0, -1, 0), Vector3(7.3 if i == 1 else -7.3, -2.2, mid.z), Vector3(7.3 if i == 1 else -7.3, -4.5, 9), Vector3(2, -7.4, 25)]
	else: way_back = [mid + Vector3(0, -1, 0), Vector3(-7.3, -2.2, mid.z), Vector3(-7.3, -5, 14)]
	_gutter(on, k, way_back)

func _spill(on: Node3D, p: PackedVector3Array, sluice: bool) -> Array:
	var plate: Node3D = null
	if sluice:
		plate = Node3D.new()
		plate.position = p[0] + Vector3(0, 0.1, 0)
		on.add_child(plate)
		Kit.box(plate, Vector3(0.12, 0.8, 0.9), Vector3.ZERO, hall.stone, false)
		Kit.box(plate, Vector3(0.08, 0.9, 0.08), Vector3(0, 0.8, 0), hall.stone, false)
		for e in [-1.0, 1.0]: Kit.box(on, Vector3(0.2, 2.0, 0.2), plate.position + Vector3(0, 0.5, e * 0.6), hall.iron, false)
		Kit.box(on, Vector3(0.2, 0.2, 1.4), plate.position + Vector3(0, 1.5, 0), hall.iron, false)
	return [_run(p, 0.7, on), Chest.length_of(p), plate]

func _gutter(on: Node3D, k: String, points: Array) -> void:
	var p := PackedVector3Array(points)
	var m := Chest.melt(Chest.length_of(p), 0.2, true, 2.4)
	Kit.shape(on, Chest.ribbon(p, 0.8), Vector3.ZERO, m)
	Kit.shape(on, Chest.ribbon(p, 0.4, Vector3.UP), Vector3(0, 0.15, 0), m)
	_trough(p, 0.9, 0.3, on)
	gutter[k] = [m, Chest.length_of(p)]

func _climb_ramp(on: Node3D, m: Material) -> void:
	var keep := hall.position                               # the ramp is built straight into the hall, and then moved
	var before := hall.get_child_count()
	_ramp(m)
	for n in hall.get_children().slice(before): n.reparent(on, false)
	hall.position = keep

func _moulds(on: Node3D, i: int, m: Material) -> void:
	if not MOULDS.has(i): return
	var at: Vector3 = MOULDS[i]; var cup: Vector3 = CUPS[i]
	Kit.box(on, Vector3(2.1, 0.06, 2.1), at + Vector3(0, 0.03, 0), hall.iron)
	Kit.box(on, Vector3(1.78, 0.1, 1.78), at + Vector3(0, 0.05, 0), Kit.mat(Color(0.2, 0.045, 0.015), 0.9, 0.0, 0.7), false)     # still warm from the last one
	Kit.shape(on, _wheel_block(), at, hall.mat(Color(0.62, 0.55, 0.46), 0.8, 0.9, 0.0, "mould"))
	Kit.blocker(on, Vector3(1.8, 0.26, 1.8), at + Vector3(0, 0.13, 0))
	var n := Node3D.new()
	n.position = at + Vector3(0, 0.19, 0)
	on.add_child(n)
	var cm := Chest.melt(1.0, 0.8, false, 2.2)
	cm.set_shader_parameter("hi", 2.0)
	_wheel(n, cm); n.hide()
	casts[i] = [n, cm]
	Kit.use(on, Vector3(1.6, 0.6, 1.6), at + Vector3(0, 0.3, 0), func(): return _say("wheel") if s.level == i else "", func(): act({"mould": "take", "held": "return"}.get(s.wheel, "cast")))
	var from := -8.4 if i == 1 else -14.2
	chute["cast%d" % i] = _spill(on, PackedVector3Array([Vector3(from, 0.24, at.z), Vector3((from + at.x - 0.9) / 2, 0.23, at.z), Vector3(at.x - 0.9, 0.22, at.z)]), true)
	if i == 1: _gutter(on, "cast1", [at + Vector3(0, -1, 0), Vector3(7.3, -2.2, -25), Vector3(7.3, -4.5, 9), Vector3(2, -7.4, 25)])
	else: _gutter(on, "cast2", [at + Vector3(0, -1, 0), Vector3(-10.6, -3.5, 9), Vector3(-7.3, -5, 14)])
	Kit.cyl(on, 0.42, 0.25, 0.5, cup + Vector3(0, 0.85, 0), m, false)
	Kit.box(on, Vector3(0.5, 0.7, 0.5), cup + Vector3(0, 0.35, 0), m)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.36; rim.outer_radius = 0.5
	Kit.shape(on, rim, cup + Vector3(0, 1.1, 0), hall.stone)
	Kit.cyl(on, 0.36, 0.36, 0.02, cup + Vector3(0, 1.1, 0), Kit.mat(Color(0.16, 0.035, 0.012), 0.9, 0.0, 0.6), false)
	Kit.use(on, Vector3(1.0, 0.9, 1.0), cup + Vector3(0, 0.95, 0), func(): return _say("cup") if s.level == i else "", func(): act("cup"))

## The top of the wheel mould: a slab with the shape of the wheel sunk into it, rim, spokes and all, and a notch where the metal runs in.
static func _wheel_block() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lo := 0.1; var hi := 0.26
	var block := func(p: PackedVector2Array) -> void:       # stands a flat shape up into a solid one
		for i in range(1, p.size() - 1):
			for v in [p[0], p[i], p[i + 1]]: st.set_normal(Vector3.UP); st.add_vertex(Vector3(v.x, hi, v.y))
		for i in p.size():
			var a := p[i]; var c := p[(i + 1) % p.size()]
			var out := Vector3(c.y - a.y, 0, a.x - c.x).normalized()
			for v in [Vector3(a.x, hi, a.y), Vector3(a.x, lo, a.y), Vector3(c.x, hi, c.y), Vector3(c.x, hi, c.y), Vector3(a.x, lo, a.y), Vector3(c.x, lo, c.y)]: st.set_normal(out); st.add_vertex(v)
	var many := 72
	for i in many:                                          # outside the rim
		var a := TAU * i / many; var c := TAU * (i + 1) / many
		if absf(angle_difference((a + c) / 2, PI)) < 0.24: continue
		var u := Vector2(cos(a), sin(a)); var v := Vector2(cos(c), sin(c))
		block.call(PackedVector2Array([u * 0.49, u * 0.9 / maxf(absf(u.x), absf(u.y)), v * 0.9 / maxf(absf(v.x), absf(v.y)), v * 0.49]))
	for i in 6:                                             # and between the spokes
		var a := i * PI / 3; var c := a + PI / 3
		var in_a := asin(0.055 / 0.31); var tip := 0.055 / sin(PI / 6)
		var p := PackedVector2Array([Vector2.from_angle((a + c) / 2) * maxf(tip, 0.16)])
		for j in 11: p.append(Vector2.from_angle(lerpf(a + in_a, c - in_a, j / 10.0)) * 0.31)
		block.call(p)
	return st.commit()

const CABLE := 4.95
func _raise_door(y: float, i: int) -> void:
	barred[i][0].position.y = y
	for c in barred[i][1]: c.scale.y = (CABLE - y) / CABLE

## A fence across a platform with barred doorway in it. Built pointing along +x.
func _cage(g: Node3D, i: int, _m: Material) -> void:
	for j in 29:
		var z := 7.0 - j * 0.5
		if absf(z) > 1.3: Kit.box(g, Vector3(0.1, 4.2, 0.1), Vector3(1.5, 2.1, z), hall.iron, false)
	for y in [1.2, 4.1]:
		for e in [-1.0, 1.0]: Kit.box(g, Vector3(0.18, 0.18, 5.7), Vector3(1.5, y, e * 4.15), hall.iron, false)
	for e in [-1.0, 1.0]:
		Kit.blocker(g, Vector3(0.3, 5, 5.7), Vector3(1.5, 2.5, e * 4.15))
		Kit.box(g, Vector3(0.5, 5.4, 0.4), Vector3(1.5, 2.7, e * 1.45), hall.iron)
	for e in [-1.0, 1.0]:                                   # two beams, with room for the door to be drawn up between them
		Kit.box(g, Vector3(0.14, 0.5, 3.3), Vector3(1.5 + e * 0.2, 5.4, 0), hall.iron, false)
		for x in [-0.11, 0.11]: Kit.box(g, Vector3(0.05, 8.4, 0.09), Vector3(1.5 + x, 4.2, e * 1.215), hall.iron, false)      # and the channels it runs in
	Kit.box(g, Vector3(0.34, 0.16, 2.8), Vector3(1.5, 8.46, 0), hall.iron, false)
	var door := Node3D.new()
	door.position = Vector3(1.5, 0, 0)
	g.add_child(door)
	var flat := Batch.new(); var bars := Batch.new()
	for j in 9:
		var z := -1.0 + j * 0.25
		bars.cyl(0.036, 0.036, 3.2, Vector3(0, 1.86, z), hall.iron, Vector3.ZERO, 12)
		bars.cyl(0.036, 0.004, 0.16, Vector3(0, 0.18, z), hall.iron, Vector3.ZERO, 12)
	for e in [-1.0, 1.0]: flat.box(Vector3(0.09, 3.3, 0.1), Vector3(0, 1.85, e * 1.17), hall.iron)
	for y in [0.55, 1.95, 3.35]:
		for x in [-0.05, 0.05]:
			flat.box(Vector3(0.022, 0.13, 2.36), Vector3(x, y, 0), hall.stone)
			for j in 9: bars.cyl(0.024, 0.024, 0.024, Vector3(x * 1.4, y, -1.0 + j * 0.25), hall.iron, Vector3(0, 0, PI / 2), 6)
	for q in [flat, bars]: door.add_child(Chest._node(q.commit()))
	var cables: Array = []                                  # from the top bar down to the door: they shorten as it is wound up
	for e in [-1.0, 1.0]:
		var c := Node3D.new()
		c.position = Vector3(1.5, 8.4, e * 0.75)
		g.add_child(c); cables.append(c)
		Kit.cyl(c, 0.022, 0.022, CABLE, Vector3(0, -CABLE / 2, 0), hall.iron, false)
		Kit.cyl(g, 0.13, 0.13, 0.07, Vector3(1.5, 8.32, e * 0.75), hall.stone, false, Vector3(PI / 2, 0, 0))
	Kit.blocker(door, Vector3(0.3, 5, 2.6), Vector3(0, 2.5, 0))
	barred[i] = [door, cables]
	if i == 2: lamps.append([Kit.lamp(g, Vector3(0.4, 4.6, 0), Color(1, 0.8, 0.5), 0.0, 9.0), 4.0])     # so that it shows from the other end

func _axle(on: Node3D, i: int, at: Vector3, m: Material) -> void:
	var g := Node3D.new()
	g.position = at
	on.add_child(g)
	Kit.box(g, Vector3(0.5, 1.8, 0.5), Vector3(0, 0.9, 0), m)
	Kit.cyl(g, 0.08, 0.08, 0.5, Vector3(-0.3, 1.2, 0), hall.stone, false, Vector3(0, 0, PI / 2))
	var w := Node3D.new()
	w.position = Vector3(-0.5, 1.2, 0); w.basis = Basis(Vector3.BACK, PI / 2)
	g.add_child(w)
	_wheel(w, hall.stone); w.hide()
	wheels[i] = w
	Kit.use(g, Vector3(0.8, 1.2, 1.2), Vector3(-0.4, 1.2, 0), func(): return _say("axle") if s.level == i else "", func(): act("fit"))

# ------------------------------------------------------------ what holds it all up

const LEGS := [Vector3(-13.0, 0, -12.4), Vector3(14.1, 0, -11.2), Vector3(11.4, 0, 13.2), Vector3(-13.5, 0, 12.0)]
const ROUND := 17.6                                         # the rings are this far out
const OPEN := 0.95                                          # they stop short on the heart's side, this far round each way

## An open shaft that the platform with the table climbs up inside. Every level is bracketed to it.
func _shaft() -> void:
	var b := Batch.new()
	var foot := -300.0; var head := FULL - 1.5
	for l in LEGS:
		b.cyl(0.62, 0.62, head - foot, l + Vector3(0, (head + foot) / 2, 0), hall.shell, Vector3.ZERO, 16)
		var y := -58.8
		while y < head:
			b.cyl(0.85, 0.85, 0.7, l + Vector3(0, y, 0), hall.iron, Vector3.ZERO, 16)
			y += RISE / 4.0
	for n in range(-3, 13):                                 # a heavy ring under every level, and lighter ones between
		var y := n * RISE / 4.0 - 2.7
		var big := 0.55 if n % 4 == 0 else 0.26
		var p := PackedVector3Array()
		for j in 49:
			var a := OPEN + (TAU - OPEN * 2.0) * j / 48.0
			p.append(Vector3(sin(a) * ROUND, y, cos(a) * ROUND))
		b.add(Chest.oval(p, big * 0.7, big), Transform3D.IDENTITY, hall.iron)
		for l in LEGS:                                      # and what joins them to the legs
			var o: Vector3 = l.normalized() * ROUND
			if absf(atan2(l.x, l.z)) > OPEN: _beam(b, l + Vector3(0, y, 0), o + Vector3(0, y, 0), big * 0.8)
	for i in N:
		var T: Transform3D = root[i].transform
		if i == 1:
			for x in [-5.0, 4.0]: _beam(b, T * Vector3(x, -1.0, -16.0), T * Vector3(x, -1.0, -30.5), 0.45)
			_prop(b, T, Vector3(-5, -1.2, -27), 0); _prop(b, T, Vector3(4, -1.2, -27), 1)
			_beam(b, T * Vector3(-7.5, -1.0, -17.4), T * Vector3(12.5, -1.0, -17.4), 0.4)
			# the two high platforms, either side of the high bridge
			_beam(b, T * (LEGS[1] + Vector3(0, 6.9, 0)), T * Vector3(14.6, 6.9, 4.6), 0.5)
			_beam(b, T * (LEGS[2] + Vector3(0, 6.9, 0)), T * Vector3(18.5, 6.9, 28.0), 0.5)
			_prop(b, T, Vector3(15.5, 6.8, 21.5), 2); _prop(b, T, Vector3(14.5, 6.8, 2.0), 1)
			continue
		var to: float = -50.0 if i == 0 else -75.0
		for x in [-3.4, 3.4]:                               # two long girders, with struts between
			_beam(b, T * Vector3(x, -1.1, -16.6), T * Vector3(x, -1.1, to), 0.42)
			var z := -20.0
			while z > to + 4.0:
				_beam(b, T * Vector3(x, -1.1, z), T * Vector3(-x, -1.1, z - 4.0), 0.16)
				z -= 8.0
		var near := [0, 1] if i == 0 else [3, 0]            # local left and right
		for e in 2:
			var x: float = [-3.4, 3.4][e]
			_prop(b, T, Vector3(x, -1.3, -26.0), near[e]); _prop(b, T, Vector3(x, -1.3, to * 0.86), near[e], 34.0)
	_beam(b, LEGS[3] + Vector3(0, RISE * 2 - 1.6, 0), LEGS[2] + Vector3(0, RISE * 2 - 1.6, 0), 0.5)      # under the wheel mould
	_beam(b, LEGS[0] + Vector3(0, FULL - 2.0, 0), LEGS[1] + Vector3(0, FULL - 2.0, 0), 0.42)             # and under the rails where the carriage waits
	for i in N:                                             # the tanks
		var many: int = Rules.LEVELS[i].pours
		var c: Vector3 = root[i].transform * Vector3(-9.2 - APART * (many - 1) / 2.0, -1.6, CHANNELS[i][0].z + 1.4)
		var l: Vector3 = LEGS[3] if i < 2 else LEGS[2]
		_beam(b, Vector3(l.x, c.y, l.z), c, 0.5); _beam(b, Vector3(l.x, c.y - 9.0, l.z), c, 0.32)
	Kit.shape(hall, b.commit(), Vector3.ZERO, hall.iron)

static func _beam(b: Batch, from: Vector3, to: Vector3, r: float) -> void:
	b.add(Chest.tube(PackedVector3Array([from, from.lerp(to, 0.5), to]), r, 8), Transform3D.IDENTITY, null)

## A strut up from one of the legs to a point under a platform.
func _prop(b: Batch, T: Transform3D, to: Vector3, leg: int, down := 14.0) -> void:
	var at: Vector3 = T * to
	_beam(b, LEGS[leg] + Vector3(0, at.y - down, 0), at, 0.32)

## The frame round the heart: bands and uprights that follow its shape, and small lights to show how big it is.
func _trim() -> void:
	trim = Node3D.new()
	hall.add_child(trim)
	trim.position = CHEST.heart
	_boss.size = Vector3.ONE * 2.3
	var by: float = CHEST.f * BIG
	var b := Batch.new()
	var at := PackedVector3Array()
	var rings := []
	var y := -8.2 * by
	while y < 7.6 * by:
		var p := PackedVector3Array()
		for v in _ring(y / by): p.append(v * by + Vector3(v.x, 0, v.z).normalized() * 1.5)
		b.add(Chest.oval(p, 0.5, 1.0, 8), Transform3D.IDENTITY, hall.iron)
		var run := 0.0
		for j in range(1, p.size()):
			run += p[j].distance_to(p[j - 1])
			if run > 9.0: run = 0.0; at.append(p[j] + Vector3(p[j].x, 0, p[j].z).normalized() * 0.9)
		rings.append(p)
		y += 15.0
	for j in range(0, 64, 8):
		var p := PackedVector3Array()
		for r in rings: p.append(r[j])
		b.add(Chest.tube(p, 0.85, 8), Transform3D.IDENTITY, hall.iron)
		for v in p: b.add(_boss, Transform3D(Basis.IDENTITY, v), hall.iron)
	Kit.shape(trim, b.commit(), Vector3.ZERO, hall.iron)
	_lamps(trim, at, 0.5)
	_rib_lamps()
var _boss := BoxMesh.new()

# ------------------------------------------------------------ the heart, its pieces and the pipes to each level

## A point on the front of the heart, measured in metres from its middle.
static func front(dx: float, dy: float) -> Vector3:
	var z := -11.0
	while z < 6.0 and HeartShape.field(Vector3(dx / 16.0, dy / 16.0, z)) > 0.0: z += 0.05
	return Vector3(dx, dy, z * 16.0) + CHEST.heart

func _start_of(i: int) -> Vector3:                          # the top of its first tank
	return Transform3D(Basis(Vector3.UP, YAW[i]), Vector3(0, RISE * i, 0)) * (CHANNELS[i][0] + Vector3(0, TANK + 0.4, 1.4))

## Each piece as a line of pipe, from the heart outwards.
func _line_of(i: int) -> PackedVector3Array:
	match i:
		0: return _curve(front(-45, -70), Vector3(-6, 2, -22), _start_of(1), Vector3(-2, 26, 16))
		1: return _curve(front(38, -28), Vector3(4, 14, -26), _start_of(2), Vector3(6, 24, 18))
	return _curve(front(-40, 30), Vector3(-6, 14, -34), front(42, 36), Vector3(6, 14, -34))

func _pipework(on: Node3D, key: String, p: PackedVector3Array, r: float, m: ShaderMaterial = null) -> void:
	var keep := links
	links = on
	if m == null: m = Chest.melt(1.0, 0.2, true, 2.0)
	runs[key] = [m, _slit(p, r, Vector3(0, 0, -1), m)]
	m.set_shader_parameter("hi", 0.0)
	links = keep

func _supply() -> void:
	riser_len = _slit(_curve(BASIN + Vector3(0, -1, 0), Vector3(0, 60, 0), CHEST.heart + Vector3(0, -133, -20), Vector3(0, -40, -10)), 2.7, Vector3(0, 0, -1), riser)
	feed_len = _slit(_curve(front(-20, -112), Vector3(-10, -6, -20), _start_of(0), Vector3(-3, 24, 24)), 1.7, Vector3(0, 0, -1), feed)
	for i in N:
		var n := Node3D.new()
		links.add_child(n); n.hide()
		fitted_real.append(n)
		_pipework(n, "whole" if i == N - 1 else str(i + 1), _line_of(i), 3.4 if i == N - 1 else 1.6)
	# the way back up to the heart from the upper level
	Kit.shape(links, Chest.tube(_curve(root[2].transform * Vector3(-7.3, -5, 14), Vector3(0, -4, 8), front(-24, -85), Vector3(0, 6, -30)), 0.8, 12), Vector3.ZERO, hall.iron)

## A piece on its own, fitted into a box `big` metres across.
func _piece_shape(on: Node3D, i: int, big: float, m: Material) -> void:
	var p := _part(_line_of(i), 0.0, 0.45 if i < N - 1 else 1.0)
	var box := AABB(p[0], Vector3.ZERO)
	for v in p: box = box.expand(v)
	var k := big / box.get_longest_axis_size()
	var q := PackedVector3Array()
	for v in p: q.append((v - box.get_center()) * k)
	Kit.shape(on, Chest.tube(q, big * 0.075, 12), Vector3.ZERO, m)
	for e in [q[0], q[-1]]: Kit.ball(on, big * 0.1, e, m)

## The table: the heart and nothing else. The pieces go on here, and the same thing happens to the real one.
func _table(m: Material) -> void:
	Kit.cyl(hub, 1.25, 1.1, 0.46, TABLE + Vector3(0, 0.23, 0), m)
	Kit.blocker(hub, Vector3(1.9, 3, 1.9), TABLE + Vector3(0, 1.5, 0))
	Kit.cyl(hub, 0.05, 0.08, 0.5, TABLE + Vector3(-0.1, 0.66, 0), hall.iron, false)
	mini = Node3D.new()
	mini.position = TABLE + Vector3(0, 1.58, 0) - CHEST.heart * MINI; mini.scale = Vector3.ONE * MINI
	hub.add_child(mini)
	mini_m.set_shader_parameter("fine", 0.8)
	Kit.shape(mini, get_meta("mesh"), CHEST.heart, mini_m).scale = Vector3.ONE * 16.0
	var brass := Kit.mat(Color(0.72, 0.56, 0.34), 0.45, 0.3, 0.05)
	var dark := Kit.mat(Color(0.2, 0.17, 0.14), 0.6, 0.4)
	var clear := Kit.mat(Color(1, 0.6, 0.15, 0.4), 0.6, 0.0, 0.8); clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in N:
		var got := []
		var p := _line_of(i)
		for look in [brass, clear]:
			var n := Kit.shape(mini, Chest.tube(_part(p, 0.0, 0.5 if i < N - 1 else 1.0), 4.6, 12), Vector3.ZERO, look)
			n.hide(); got.append(n)
		fitted_mini.append(got[0]); ghosts.append(got[1])
		for v in ([p[0]] if i < N - 1 else [p[0], p[-1]]): Kit.ball(mini, 7.5, v, dark)      # an empty socket, wherever a piece is missing
	lamps.append([Kit.lamp(hub, TABLE + Vector3(-1.6, 2.6, -1.8), Color(1, 0.82, 0.62), 0.0, 6.0), 3.2])
	Kit.use(hub, Vector3(2.0, 2.4, 2.0), TABLE + Vector3(0, 1.2, 0), func(): return _say("model"), func(): act("mend"))

func _start_lever(m: Material) -> void:
	first_post = Node3D.new()
	hub.add_child(first_post)
	Kit.box(first_post, Vector3(0.7, 1.0, 0.7), LEVER + Vector3(0, 0.5, 0), m)
	lever = Node3D.new()
	lever.position = LEVER + Vector3(0, 1.0, 0); lever.rotation.x = -0.6
	first_post.add_child(lever)
	Kit.box(lever, Vector3(0.07, 0.7, 0.07), Vector3(0, 0.35, 0), hall.stone, false)
	Kit.ball(lever, 0.09, Vector3(0, 0.72, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.5))
	basin_l.set_meta("lever", Kit.lamp(hub, LEVER + Vector3(0, 2.4, -0.6), Color(1, 0.6, 0.3), 0.8, 5.0))
	Kit.use(first_post, Vector3(0.9, 1.3, 0.9), LEVER + Vector3(0, 1.3, 0), func(): return "Pull the lever" if not begun else "", begin)

## It has done its job, and nothing on the platform should look as if it still foundry.
func _sink_lever(time: float) -> void:
	if not is_instance_valid(first_post): return
	var t := create_tween()
	t.tween_property(first_post, "position:y", -2.2, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(basin_l.get_meta("lever"), "light_energy", 0.0, time)
	t.tween_callback(first_post.queue_free)

## The rails, and the walkway at the far end. There is only enough metal for a short stretch of rail at a time.
func _last_way() -> void:
	way_out = Node3D.new(); way_out.hide()
	hall.add_child(way_out)
	var m := Chest.melt(way_len, 0.3, true, 1.6)
	m.set_shader_parameter("across", 2.0)
	m.set_shader_parameter("speed", 0.0)                    # it is the ends that move
	Kit.shape(hall, _rails(), Vector3.ZERO, m)
	way_m.append(m)
	var run := Chest.melt(way_len, 0.3, true, 3.2)
	run.set_shader_parameter("speed", 40.0)
	for e in [-1.0, 1.0]:
		var p := PackedVector3Array()
		for i in way.size(): p.append(_way_at(minf(i, way_len)) * Vector3(e * GAUGE, -DROP + 0.012, 0))
		Kit.shape(hall, Chest.ribbon(p, 0.09), Vector3.ZERO, run)
	way_m.append(run)
	for i in 2: ends_l.append(Kit.lamp(hall, _along(way, DOCK), Color(1, 0.42, 0.12), 0.0, 20.0))
	_show_rails()
	var L := LAST - Foundry.TO
	Kit.box(way_out, Vector3(5, 0.4, L), Vector3(0, FULL - 0.2, LAST - L / 2), hall.iron)
	for e in [-1.0, 1.0]:
		Kit.blocker(hall, Vector3(0.2, 4, L), Vector3(e * 2.4, FULL + 2, LAST - L / 2))
		Kit.blocker(hall, Vector3(1.2, 4, 0.2), Vector3(e * 1.9, FULL + 2, LAST))
	Kit.blocker(hall, Vector3(5, 4, 0.3), Vector3(0, FULL + 2, Foundry.TO))
	hall.rail_on(way_out, Vector3(-2.4, FULL, Foundry.TO + 0.1), Vector3(2.4, FULL, Foundry.TO + 0.1))

# ------------------------------------------------------------ what happens

func _level_on(i: int, time := 4.0) -> void:
	for l in rows_l[i]: create_tween().tween_property(l[0], "light_energy", l[1], time)

## Only the levers for this level stand on the rising platform. -1 is none of them.
func _raise_levers(i: int, time := 1.4) -> void:
	for r in risers:
		var n: Node3D = r[0]
		var up: bool = r[1] == i
		if up == n.visible and absf(n.position.y - (0.0 if up else SUNK)) < 0.01: continue
		n.visible = true
		var t := create_tween()
		t.tween_property(n, "position:y", 0.0 if up else SUNK, time).set_trans(Tween.TRANS_SINE)
		if not up: t.tween_callback(n.hide)

func _wake(time: float) -> void:
	var w := create_tween().set_parallel()
	w.tween_property(self, "base", 0.42, time * 0.5)
	w.tween_property(self, "lit", 1.0, time)
	w.tween_property(self, "middle", 0.85, time)
	w.tween_property(moon, "light_energy", 0.8, time)
	w.tween_property(hall.env, "ambient_light_energy", 0.85, time)
	for l in lamps: w.tween_property(l[0], "light_energy", l[1], time)
	for l in heart_l: w.tween_property(l[0], "light_energy", l[2] * CHEST.f, time)

func begin() -> void:
	if begun: return
	begun = true
	_next = 1e9
	create_tween().tween_property(lever, "rotation:x", 0.7, 0.6).set_trans(Tween.TRANS_BACK)
	Sfx.play("clang", -6.0, 0.7)
	await get_tree().create_timer(1.2, false).timeout
	Sfx.play("rumble", -5.0, 0.7); player.shake(0.3)
	var t := create_tween()
	t.tween_method(func(v: float): basin.set_shader_parameter("power", v), 0.0, 1.7, 1.6)
	t.parallel().tween_property(basin_l, "light_energy", 5.0, 1.6)
	t.tween_method(func(v: float): riser.set_shader_parameter("hi", v), 0.0, riser_len + 1.0, 3.2).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): Sfx.play("sizzle", -10.0, 0.5))
	t.tween_method(_fill_heart, 0.02, 1.0, 4.0).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(self, "base", 0.2, 4.0)
	await t.finished
	await get_tree().create_timer(1.8, false).timeout
	Sfx.play("awe_sleeper", -7.0)
	_sink_lever(2.5)
	_beat(1.6)
	player.shake(0.6)
	_wake(5.0)
	_level_on(0); _breast(0)
	hall.light(0, 3.0)
	_next = 7.0
	var f := create_tween()
	f.tween_method(func(v: float): feed.set_shader_parameter("hi", v), 0.0, feed_len + 1.0, 2.2)
	f.tween_callback(_fill_tanks.bind(0))
	f.tween_interval(3.0)
	await f.finished
	hall.light(1, 3.0)
	_raise_levers(0)
	busy = false
	_keep(0)

func _fill_heart(v: float) -> void:
	heart_m.set_shader_parameter("fill", v); mini_m.set_shader_parameter("fill", v)

func _flood(v: float, i: int) -> void:
	chan[i][1].set_shader_parameter("hi", v * (chan[i][2] + 1.0))

## One tank fills after another, each with a thud, and then the channel runs.
func _fill_tanks(i: int) -> void:
	for j in full[i].size():
		var t := create_tween()
		t.tween_interval(j * 1.0)
		t.tween_method(_set_full.bind(i, j), 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE)
		t.tween_callback(func(): Sfx.play("thump", -6.0, 1.0 + j * 0.12))
	amount = 1.0
	create_tween().tween_method(_flood.bind(i), 0.0, 1.0, 1.4).set_delay(full[i].size() * 1.0)

## True while you are on a bridge, or in the air over it.
func _on_bridge(k: String) -> bool:
	var at: Vector3 = root[s.level].transform.affine_inverse() * player.global_position
	var a: Vector3 = WAYS[k][0]; var c: Vector3 = WAYS[k][1]
	return absf(at.x - a.x) < 1.6 and at.z > minf(a.z, c.z) - 0.1 and at.z < maxf(a.z, c.z) + 0.1 and absf(at.y - a.y) < 4.0

func _say(k: String) -> String:
	if busy or stage != "climb" or not begun: return ""
	var l: Dictionary = Rules.LEVELS[s.level]
	if WAYS.has(k):
		if not l.bridges.has(k): return ""
		if s.up[k]: return "~Step off the bridge to melt it" if _on_bridge(k) else "Melt the bridge"
		if l.bridges[k][2] == "cup": return "~No channel comes up here"
		return "Pour the bridge" if Rules.spare(s) > 0 else "~The tanks are empty"
	match k:
		"wheel":
			if s.wheel == "mould": return "Take the wheel"
			if s.wheel == "held": return "Melt the wheel"
			return "Cast a wheel" if Rules.can("cast", s) else "~The tanks are empty"
		"cup":
			if s.up[l.cup[1]]: return ""
			return "Melt the wheel into a bridge" if s.wheel == "held" else "~A melting cup, for metal you bring yourself"
		"axle":
			if s.gate: return ""
			return "Fit the wheel and turn it" if s.wheel == "held" else "~The wheel is missing"
		"model":
			if s.piece == "held": return "Fit %s" % PIECES[s.level]
			return "~The heart. Pieces are missing"
	return ""

func act(what: String) -> void:
	if busy or stage != "climb" or not begun: return
	if not Rules.can(what, s) or WAYS.has(what) and s.up[what] and _on_bridge(what):
		Sfx.play("clang", -18.0, 1.4)
		return
	busy = true
	var was := s
	var i: int = s.level
	s = Rules.after(what, s)
	if not what in Rules.FREE: moves += 1
	if WAYS.has(what):
		for h in handles:
			if h[1] == what: create_tween().tween_property(h[0], "rotation:z", 0.5 if s.up[what] else -0.5, 0.3)
		Sfx.play("clang", -9.0, 0.9)
		if was.up[what]: await _drain(what)
		else: await _pour(what, _harden.bind(what))
	match what:
		"cast": await _pour("cast%d" % i, _cast_wheel)
		"take": casts[i][0].hide(); Sfx.play("click", -5.0, 0.6)
		"return":
			casts[i][0].show(); Sfx.play("sizzle", -10.0, 0.5)
			await create_tween().tween_method(func(v: float): casts[i][1].set_shader_parameter("cool", v), 1.0, 0.0, 0.9).finished
			casts[i][0].hide()
			await _back("cast%d" % i)
		"cup":
			Sfx.play("clang", -8.0, 1.1); Sfx.play("sizzle", -9.0, 0.6)
			await _open_chute("cup%d" % i, 0.8)
			await _harden(Rules.LEVELS[i].cup[1])
			_shut_chute("cup%d" % i)
		"fit":
			wheels[i].show(); Sfx.play("clang", -6.0, 1.0)
			var t := create_tween()
			t.tween_interval(0.4)
			t.tween_callback(func(): Sfx.play("groan", -6.0, 0.9))
			t.tween_method(func(v: float): wheels[i].basis = Basis(Vector3.BACK, PI / 2) * Basis(Vector3.UP, v), 0.0, TAU, 2.6).set_trans(Tween.TRANS_QUAD)
			t.parallel().tween_method(_raise_door.bind(i), 0.0, 4.4, 2.6).set_trans(Tween.TRANS_QUAD)
			await t.finished
			Sfx.play("thump", -5.0, 0.8)
		"piece": pickups[i].hide(); Sfx.play("click", -5.0, 0.7)
		"mend": await _fit(i)
	busy = false

func _pour(k: String, into: Callable) -> void:
	Sfx.play("rumble", -13.0, 0.9)
	await _open_chute(k)
	_settle(1.8)
	get_tree().create_timer(1.5, false).timeout.connect(_shut_chute.bind(k))
	await into.call()

func _cast_wheel() -> void:
	var c: Array = casts[s.level]
	c[0].show(); c[1].set_shader_parameter("cool", 0.0); Sfx.play("sizzle", -10.0, 0.7)
	look.sparks(c[0].global_position, 60, Vector3(0.4, 0.05, 0.4), 0.7)
	await create_tween().tween_method(func(v: float): c[1].set_shader_parameter("cool", v), 0.0, 1.0, 2.4).finished
	Sfx.play("thump", -8.0, 1.2)

func _harden(k: String) -> void:
	var m: ShaderMaterial = slab[k]
	m.set_shader_parameter("cool", 0.0)
	Sfx.play("sizzle", -12.0, 0.6)
	look.sparks(glow[k].global_position - Vector3(0, 1.2, 0), 140, Vector3(1.0, 0.1, 1.0) + (glow[k].global_basis.z * 4.0).abs(), 0.8)
	var t := create_tween()
	t.tween_method(func(v: float): m.set_shader_parameter("hi", v), 0.0, 10.2, 1.3)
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
	Sfx.play("sizzle", -12.0, 0.5)
	var t := create_tween()
	t.tween_method(func(v: float): m.set_shader_parameter("cool", v), 1.0, 0.0, 0.8)
	t.parallel().tween_property(glow[k], "light_energy", 3.5, 0.8)
	t.tween_method(func(v: float): m.set_shader_parameter("hi", v), 10.2, 0.0, 0.9)
	t.parallel().tween_property(glow[k], "light_energy", 0.0, 0.9)
	get_tree().create_timer(0.9, false).timeout.connect(_back.bind(k, true))
	await t.finished
	await get_tree().create_timer(1.5, false).timeout
	await _arrive()

func _arrive() -> void:
	var t := create_tween()
	t.tween_property(basin_l, "light_energy", 11.0, 0.2)
	t.tween_property(basin_l, "light_energy", 5.0, 1.2)
	_beat(1.15)
	_next = 7.0
	_settle(1.3)
	await get_tree().create_timer(1.35, false).timeout

func _send(i: int, time: float) -> void:
	var q: Array = runs[str(i)]
	await create_tween().tween_method(func(v: float): q[0].set_shader_parameter("hi", v), 0.0, q[1] + 1.0, time).finished
	_fill_tanks(i)
	await get_tree().create_timer(full[i].size() + 1.5, false).timeout

func _fit(i: int) -> void:
	fitted_mini[i].show()
	Sfx.play("seat", -11.0, 1.5)
	_raise_levers(-1)
	await get_tree().create_timer(1.0, false).timeout
	var n: Node3D = fitted_real[i]
	n.show()
	Sfx.play("groan", -4.0, 0.7); Sfx.play("rumble", -12.0, 0.6)
	await create_tween().tween_property(n, "position", Vector3.ZERO, SWING).from(Vector3(-150 if i != 1 else 150, 80, -30)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).finished
	Sfx.play("seat", -1.0, 0.85); player.shake(0.45)
	await get_tree().create_timer(1.6, false).timeout
	_beat(1.6)
	_next = 5.0
	hall.light(i + 2, 4.0)
	create_tween().tween_property(self, "base", 0.42 + 0.1 * (i + 1), 3.0)
	Sfx.play("rumble", -6.0, 0.7)
	if i == N - 1:                                          # whole
		var w: Array = runs.whole
		await create_tween().tween_method(func(v: float): w[0].set_shader_parameter("hi", v), 0.0, w[1] + 1.0, 3.0).finished
		_beat(1.8); player.shake(0.5); _next = 5.0
		hall.light(5, 5.0)
		await get_tree().create_timer(1.8, false).timeout
	create_tween().tween_property(self, "amount", 0.0, 1.0)
	for j in full[i].size(): create_tween().tween_method(_set_full.bind(i, j), full[i][j], 0.0, 1.5)
	_level_on(i + 1, 6.0); _breast(i + 1, 8.0)
	Sfx.play("rumble", -9.0, 0.55)
	await create_tween().tween_property(self, "lift", RISE * (i + 1), RIDE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).finished
	Sfx.play("thump", -3.0, 0.7); _beat(1.3)
	_next = 7.0
	chan[i][1].set_shader_parameter("hi", 0.0)
	for l in rows_l[i]: create_tween().tween_property(l[0], "light_energy", 0.0, 3.0)
	_keep(i + 1)
	if i < N - 1: await _send(i + 1, 1.4); _raise_levers(i + 1)
	else:
		create_tween().tween_property(last_lamp, "light_energy", 8.0, 2.0)
		stage = "ready"

## Straight to a level, for testing and for playing one again. 3 is the last lever, and 4 the start of the production line.
func start_at(i: int) -> void:
	if busy and begun: return
	begun = true
	stage = "climb"
	s = Rules.start(mini(i, N))
	_sink_lever(0.01); _raise_levers(i if i < N else -1, 0.01); _breast(mini(i, N), 0.5)
	basin.set_shader_parameter("power", 1.7); basin_l.light_energy = 5.0
	riser.set_shader_parameter("hi", riser_len + 1.0); feed.set_shader_parameter("hi", feed_len + 1.0)
	_fill_heart(1.0)
	_wake(0.5)
	create_tween().tween_property(self, "base", 0.42 + 0.1 * mini(i, N), 0.5)
	for j in N:
		fitted_mini[j].visible = j < i; fitted_real[j].visible = j < i; pickups[j].visible = j >= i
		for l in rows_l[j]: l[0].light_energy = l[1] if j == i else 0.0
		_flood(1.0 if j == i else 0.0, j)
		for q in full[j].size(): full[j][q] = 1.0 if j == i else 0.0
	for l in rows_l[N]: l[0].light_energy = l[1] if i == N else 0.0
	for r in runs: runs[r][0].set_shader_parameter("hi", runs[r][1] + 1.0 if r == str(i) or r == "whole" and i >= N else 0.0); runs[r][0].set_shader_parameter("lo", 0.0)
	for k in slab: slab[k].set_shader_parameter("hi", 0.0); solid[k].set_deferred("disabled", true); glow[k].light_energy = 0.0
	for h in handles: h[0].rotation.z = -0.5
	for j in barred: _raise_door(0.0, j); wheels[j].hide(); casts[j][0].hide()
	for j in mini(i, N) + 2 + int(i >= N): hall.light(j, 0.4)
	amount = 1.0
	lift = RISE * mini(i, N); hub.position.y = lift
	player.position = Vector3(0, lift + 0.1, 0); player.velocity = Vector3.ZERO; player.respawn = player.position; player.kill_y = lift - 25.0
	last_lamp.light_energy = 0.0
	_put_carriage(HALF.y); fore = DOCK; aft = DOCK; _show_rails()
	if i == N: player.look_dir(0.0, 0.0)
	if i >= N: stage = "ready"; last_lamp.light_energy = 8.0
	if i > N:
		_darken(0.8)
		_uncover()
		_put_carriage(way_len - HALF.y); fore = way_len; aft = way_len - HALF.y * 2.0 - AFT; _show_rails()
		player.position = Vector3(0, FULL + 0.1, LAST - 3.0); player.look_dir(0.0, 0.0); player.respawn = player.position
		stage = "there"
	busy = false
	_next = 3.0

# ------------------------------------------------------------ the end

## Everything the heart has goes into the rails. The gate shuts behind you, the hall goes dark, and there is only the way in front.
func _last_pour() -> void:
	if busy or stage != "ready" or not _aboard(): return
	busy = true
	stage = "pour"                                          # which shuts both gates
	_next = 1e9
	create_tween().tween_property(last_handle, "rotation:x", -0.7, 0.7).set_trans(Tween.TRANS_BACK)
	Sfx.play("clang", -4.0, 0.6)
	await get_tree().create_timer(1.0, false).timeout
	Sfx.play("rumble", -3.0, 0.6); Sfx.play("sizzle", -7.0, 0.5); player.shake(0.6)
	_darken(5.0)
	await get_tree().create_timer(1.6, false).timeout
	# out of the heart and past you on both sides
	Sfx.play("sizzle", -8.0, 0.6)
	var t := create_tween().set_parallel()
	for q in pipes: t.tween_method(func(v: float): q[0].set_shader_parameter("hi", v), 0.0, q[1] + 1.0, 2.6)
	await t.finished
	_uncover()                                              # it is dark now, so nobody sees them arrive
	Sfx.play("groan", -9.0, 0.6)
	await create_tween().tween_method(func(v: float): fore = v; _show_rails(), DOCK, HALF.y * 2.0 + FORE, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).finished
	Sfx.play("thump", -5.0, 0.7); player.shake(0.3)
	gone = 0.0; _spark = 0.0; _clack = 0.0
	stage = "ride"
	_next = 2.0
	busy = false
	for q in pipes: create_tween().tween_method(func(v: float): q[0].set_shader_parameter("lo", v), 0.0, q[1] + 1.0, 5.0).set_delay(3.0)

## How far it has gone after so many seconds: gently away, steadily along, and gently to a stop.
func _gone_by(time: float) -> float:
	var v := 1.0 / (TRIP - EASE)
	var x := clampf(time, 0.0, TRIP)
	var part := v * x * x / (2.0 * EASE) if x < EASE else (1.0 - v * (TRIP - x) * (TRIP - x) / (2.0 * EASE) if x > TRIP - EASE else v * (x - EASE / 2.0))
	return part * (way_len - HALF.y * 2.0)

func _put_carriage(d: float) -> void:
	went = d
	car.transform = _way_at(d)

## Moves the carriage, and you with it, wherever on it you are standing or jumping.
func _travel(dt: float) -> void:
	gone += dt
	var was := car.global_transform
	_put_carriage(HALF.y + _gone_by(gone))
	var by := car.global_transform * was.affine_inverse()
	player.global_position = by * player.global_position
	player.velocity = by.basis * player.velocity
	player.rotation.y += by.basis.get_euler().y
	player.respawn = car.global_transform * Vector3(0, 0.1, 0.5); player.kill_y = player.respawn.y - 20.0
	fore = maxf(fore, minf(went + HALF.y + FORE, way_len)); aft = maxf(DOCK, went - HALF.y - AFT)
	_show_rails()
	_spark -= dt; _clack -= dt
	if _spark <= 0.0 and fore < way_len:
		_spark = 0.5
		look.sparks(_way_at(fore) * Vector3(0, -DROP, 0), 40, Vector3(GAUGE, 0.1, 0.5), 0.7)
	if _clack <= 0.0:
		_clack = 4.0
		if gone < TRIP - 5.0: Sfx.play("rumble", -13.0, 0.6)
	if not line_lit and way_len - went < 45.0: _light_line()
	if gone >= TRIP:
		stage = "there"
		Sfx.play("thump", -4.0, 0.7); Sfx.play("clang", -14.0, 0.6); player.shake(0.3)

## Molten where they form and where they melt, and hard under the wheels.
func _show_rails() -> void:
	for m in way_m: m.set_shader_parameter("hi", fore + (1.0 if fore >= way_len else 0.0)); m.set_shader_parameter("lo", aft)
	way_m[0].set_shader_parameter("set_a", went - HALF.y - 1.0); way_m[0].set_shader_parameter("set_b", went + HALF.y + 3.0)
	var there := fore > DOCK + 0.5
	ends_l[0].global_position = _way_at(fore) * Vector3(0, 0.2, 1.0); ends_l[0].light_energy = 5.0 if there and fore < way_len else 0.0
	ends_l[1].global_position = _way_at(aft) * Vector3(0, 0.2, -1.0); ends_l[1].light_energy = 3.0 if aft > DOCK + 0.5 and stage == "ride" else 0.0

## The production line and the way to it. From lower down they would only be odd shapes in the air, so they aren't there until the hall is dark.
func _uncover() -> void:
	foundry.show(); way_out.show()

## How far up the breastbone and the spine the metal has climbed by each level: always past where you are standing.
func _breast(i: int, time := 4.0) -> void:
	var m := hall.plate_m
	m.set_shader_parameter("lo", 0.0); m.set_shader_parameter("speed", 1.0)
	create_tween().tween_method(func(v: float): m.set_shader_parameter("hi", v), m.get_shader_parameter("hi") if m.get_shader_parameter("hi") else 0.0, 62.0 + 24.0 * i, time).set_trans(Tween.TRANS_SINE)
	var b := hall.spine_m
	b.set_shader_parameter("lo", 0.0)
	create_tween().tween_method(func(v: float): b.set_shader_parameter("hi", v), b.get_shader_parameter("hi") if b.get_shader_parameter("hi") else 0.0, hall.spine_len * SPINE[i] + 1.0, time).set_trans(Tween.TRANS_SINE)

## The metal leaves everything else.
func _darken(time: float) -> void:
	var w := create_tween().set_parallel()
	for r in runs:
		var q: Array = runs[r]
		w.tween_method(func(v: float): q[0].set_shader_parameter("lo", v), 0.0, q[1] + 1.0, time * 0.6)
	w.tween_method(func(v: float): feed.set_shader_parameter("lo", v), 0.0, feed_len + 1.0, time * 0.6)
	for l in hall.rib_m.size():
		var rm: ShaderMaterial = hall.rib_m[l]
		w.tween_method(func(v: float): rm.set_shader_parameter("lo", v), 0.0, hall.rib_len[l] + 1.0, time * 0.8)
	w.tween_method(func(v: float): hall.spine_m.set_shader_parameter("lo", v), 0.0, hall.spine_len + 1.0, time * 0.8)
	w.tween_method(func(v: float): hall.plate_m.set_shader_parameter("lo", v), 0.0, hall.plate_len + 1.0, time * 0.8)
	w.tween_property(hall, "level", 0.0, time)
	w.tween_property(self, "base", 0.1, time)
	w.tween_property(self, "lit", 0.0, time)
	w.tween_property(self, "middle", 0.05, time)
	w.tween_property(moon, "light_energy", 0.0, time)
	w.tween_property(last_lamp, "light_energy", 0.0, time)
	w.tween_property(hall.env, "ambient_light_energy", 0.2, time)
	w.tween_method(_fill_heart, 1.0, 0.12, time)
	for l in heart_l + lamps: w.tween_property(l[0], "light_energy", 0.0, time)
	for l in rows_l[N]: w.tween_property(l[0], "light_energy", l[1] * 0.9, time)      # enough to see what you are standing on

## The metal reaches the production line and runs on into it. You are still on your way, so you can see that there is somewhere to go.
func _light_line() -> void:
	if line_lit: return
	line_lit = true
	Sfx.play("rumble", -4.0, 0.6); Sfx.play("groan", -5.0, 0.6); _beat(1.5); player.shake(0.4)
	_next = 6.0
	create_tween().tween_property(self, "base", 0.3, 6.0)
	create_tween().tween_property(hall.env, "ambient_light_energy", 0.3, 8.0)
	foundry.run()

## You have stepped off the carriage.
func _start_line() -> void:
	stage = "line"
	_light_line()
	_keep(4)

## Once you are among the finished ones: the light runs down the ribs from the top, and they are everywhere.
func _reveal() -> void:
	stage = "reveal"
	_next = 1e9
	Sfx.play("awe_sleeper", -2.0, 0.8)
	_beat(1.8); player.shake(0.6)
	create_tween().tween_property(hall.env, "ambient_light_energy", 0.95, 12.0)
	create_tween().tween_property(moon, "light_energy", 0.9, 10.0)
	create_tween().tween_property(self, "base", 0.9, 8.0)
	create_tween().tween_property(self, "lit", 1.0, 10.0)
	create_tween().tween_property(self, "middle", 0.3, 10.0)
	create_tween().tween_method(_fill_heart, 0.12, 1.0, 9.0)
	create_tween().tween_method(crowd.see, 0.12, 1.0, 9.0)
	hall.spine_m.set_shader_parameter("lo", 0.0)
	create_tween().tween_method(func(v: float): hall.spine_m.set_shader_parameter("hi", v), 0.0, hall.spine_len + 1.0, 4.0)
	hall.plate_m.set_shader_parameter("speed", -1.0)         # down from the top, this time, and running that way
	hall.plate_m.set_shader_parameter("hi", hall.plate_len + 1.0)
	create_tween().tween_method(func(v: float): hall.plate_m.set_shader_parameter("lo", v), hall.plate_len + 1.0, 0.0, 12.0).set_delay(1.0)
	for n in Chest.HOOPS:
		var i := Chest.HOOPS - 1 - n
		var m: ShaderMaterial = hall.rib_m[i]
		m.set_shader_parameter("lo", 0.0); m.set_shader_parameter("hi", 0.0)
		create_tween().tween_method(func(v: float): m.set_shader_parameter("hi", v), 0.0, hall.rib_len[i] + 1.0, 1.6)
		create_tween().tween_property(hall, "above", float(i), 1.2)
		Sfx.play("boom", -8.0 - n * 0.3, 0.9 - n * 0.03)
		if n % 2 == 0: _beat(1.2)
		player.shake(0.3)
		await get_tree().create_timer(1.3, false).timeout
	_next = 5.0
	stage = "end"

func _close() -> void:
	stage = "over"
	HUD.end_card("End of act two", "You worked the metal %d times. The fewest is %d." % [moves, _fewest()])

static func _fewest() -> int:
	var n := 0
	for i in N: n += Rules.search(i).fewest
	return n

# ------------------------------------------------------------ every frame

func _tend_gates() -> void:
	var here: Dictionary = HUB_WAYS[s.level]
	var home := absf(hub.position.y - RISE * s.level) < 0.01
	for g in gates:
		var k: String = g.span
		if k.begins_with("hub:"): k = here.get(k.substr(4), "") if home else ""
		var open := false
		if k == "open": open = true
		elif k in ["last", "car:back"]: open = stage == "ready"
		elif k == "car:front": open = stage in ["there", "line", "reveal", "end", "over"]
		elif k != "": open = s.up.get(k, false) and not solid[k].disabled
		if open == g.open: continue
		g.open = open
		g.wall.set_deferred("disabled", open)
		create_tween().tween_property(g.leaf, "rotation:y", g.swing if open else 0.0, 0.7 if open else 0.3).set_trans(Tween.TRANS_SINE)
		if g.leaf.global_position.distance_to(player.global_position) < 25.0: Sfx.play("clang", -20.0, 1.5)

func _physics_process(dt: float) -> void:
	if stage == "ride": _travel(dt)
	var d := lift - hub.position.y
	if d == 0.0: return
	hub.position.y = lift
	if absf(player.position.x) < 7.2 and absf(player.position.z) < 7.2: player.position.y += d

func _process(dt: float) -> void:
	_tend_gates()
	trim.scale = Vector3.ONE * (1.0 + pump * 0.066 * CHEST.swell)
	lamp_m.emission_energy_multiplier = 3.0 * lit
	for m in mid_m: m.set_shader_parameter("middle", middle)
	_next -= dt
	if _next <= 0.0 and not HUD.ending:
		_beat(1.0 if not stage in ["pour", "ride"] else 0.7)
		_next = 8.4
	hall.heart = base * (1.0 + pump * 0.55) + (0.0 if begun else pump * 0.05)
	heart_m.set_shader_parameter("beat", pump); mini_m.set_shader_parameter("beat", pump)
	var now: int = s.level
	for i in N:
		var q: Array = chan[i]
		q[0].position.y = -(1.0 - (amount if i == now else 1.0)) * 0.24
		q[0].visible = i <= now and (amount > 0.03 or i != now)
		q[1].set_shader_parameter("power", 2.0 + pump * 0.7)
		for j in tanks[i].size():
			tanks[i][j][0].set_shader_parameter("hi", full[i][j] * (TANK + 0.1)); tanks[i][j][0].set_shader_parameter("power", 1.5 + pump * 0.5)
			tanks[i][j][1].light_energy = 5.0 * full[i][j] * (1.0 + pump * 0.4); tanks[i][j][1].visible = full[i][j] > 0.01
	for l in glints:
		var q: Array = chan[l[1]]
		var part: float = clampf(q[1].get_shader_parameter("hi") / q[2], 0.0, 1.0) if l[1] == now else 0.0
		l[0].light_energy = 3.6 * amount * part * (1.0 + pump * 0.4)
		l[0].visible = l[0].light_energy > 0.01
	for m in [riser, feed]: m.set_shader_parameter("power", 1.7 + pump * 1.2)
	held_wheel.visible = s.wheel == "held"
	for i in N:
		held[i].visible = s.level == i and s.piece == "held"
		ghosts[i].visible = held[i].visible
	if stage in ["there", "line", "reveal", "end"]: _on_the_way()
	elif stage in ["ready", "pour"] and _aboard(): player.respawn = car.global_transform * Vector3(0, 0.1, 0.5); player.kill_y = FULL - 20.0
	elif player.is_on_floor():
		for d in places[now].values() + [[-7, 7, 7, -7, 0]]:
			var at: Vector3 = (root[now].transform.affine_inverse() if d.size() > 5 else hub.transform.affine_inverse()) * player.global_position
			if at.x > d[0] + 0.8 and at.x < d[1] - 0.8 and at.z < d[2] - 0.8 and at.z > d[3] + 0.8 and absf(at.y - d[4]) < 0.3:
				player.respawn = player.global_position; player.kill_y = player.global_position.y - 25.0

func _on_the_way() -> void:
	var z := player.global_position.z
	if player.is_on_floor(): player.respawn = Vector3(clampf(player.global_position.x, -0.8, 0.8), player.global_position.y + 0.1, z); player.kill_y = FULL - 20.0
	if stage == "there" and z < LAST - 1.0: _start_line()
	if stage == "line" and z < -286.0: _reveal()
	if stage == "end" and z < Foundry.TO + 5.0: _close()
