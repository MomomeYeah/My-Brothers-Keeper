extends Node3D
## THE RINGS (act three, test 1). The face looks at the sky, and is cut into rings that turn like a dial.
## Any table turns any ring that is free, and you ride it if you are on it. Put the face back together, and the light reaches the middle.
## ROUGH: built to judge the idea. Angles are measured from the chin (+z) towards +x. Ring 0 is the inner one, 2 the outer.

const EDGE := [36.0, 78.0, 125.0, 185.0]      # where the middle ends, then each ring
const BASE := [46.0, 34.0, 22.0, 10.0, 0.0]   # how high the land lies: the middle, each ring, the rim
const WIDE := 225.0
const LONG := 300.0
const PATH := [66.0, 110.0, 168.0, 217.0]     # a worn path round each ring, and the rim
const QUARTER := 11.0                         # seconds to turn
const GAP := 0.15
const SHOW := 1.0 / 235.0                     # the model

var player: Player
var vista: Vista
var mat: ShaderMaterial
var turned := RingRules.START.duplicate()
var rings: Array = []
var tables: Array = []
var models: Array = []                        # one for each table, in the same order
var maps: Array = [[], [], []]                # the meshes of each ring in the models
var map: ShaderMaterial
var free := [false, false, true]
var used := false                             # whether anything has been turned yet
var line_up := false                          # whether the models lie the same way round as the land. F4
var last: ShaderMaterial
var pieces: Array = []
var tops: Array = [[], [], [], []]            # meshes to light: each ring, then the middle
var moving := -1
var _on := 3                                  # where the player was when it began to turn: a ring, 3 the rim, -1 the middle
var _mark := -1
var _from := 0.0
var _by := 0.0
var _t := 0.0
var lit := [false, false, false, false]
var won := false

static func slot(i: int) -> float: return deg_to_rad(80.0 + 90.0 * i)

func _ready() -> void:
	mat = Ground.shader("face")
	map = Ground.shader("map")
	vista = Vista.new()
	add_child(vista)
	vista.eye_mats.append(mat)
	_rim()
	var meshes := []
	for k in 3: meshes.append(_ring(k))
	meshes.append(_core())
	_model_parts = meshes
	_pieces()
	_tables()
	last = Ground.beacon(middle, Vector3(0, BASE[0] + 3, 31), Ground.WHITE)
	for k in 2:
		for mi in maps[k]: mi.set_instance_shader_parameter("stuck", 1.0)
	player = Player.spawn(self, Vector3(-11.9, height(-11.9, 256) + 1.2, 256), 0.0)
	player.cam.far = 90000
	player.platform_floor_layers = 0              # carried by _physics_process instead
	player.step_sound = "step_grass"
	player.kill_y = -38.0
	for k in 3: rings[k].rotation.y = turned[k] * PI / 2
	_flow(true)
	_beams()
	vista.add_eyes([Vector3(72, 20, -44), Vector3(-72, 20, -44)])
	HUD.title("The Rings", "")
	Sfx.loop("wind", -12.0)
	Sfx.loop("drone_warm", -22.0, 6.0)
	await get_tree().create_timer(5.5, false).timeout
	if moving < 0 and is_inside_tree(): HUD.now("A face, cut into rings and turned out of place. Turn them back, and the light can reach the middle.", 6.0)

# ---------------------------------------------------------------- the shape of the land

static func _off(x: float, z: float, i: int) -> float:           # metres to the side of a crossing
	var a := wrapf(atan2(x, z) - slot(i), -PI, PI)
	return Vector2(x, z).length() * a if absf(a) < 0.9 else 1e4

static func _lane(u: float, half := 4.5, soft := 4.0) -> float: return 1.0 - smoothstep(half, half + soft, absf(u))
static func _bump(x: float, s: float) -> float: return exp(-x * x / (s * s))

## Nose, brow, cheeks, mouth: what makes it a face, in metres.
static func face(x: float, z: float) -> float:
	var ax := absf(x)
	var y := 8.0 * _bump(x, 12.0 + 6.0 * smoothstep(0, 60, z)) * smoothstep(-34, 20, z) * smoothstep(80, 62, z)      # nose
	y += 9.0 * _bump(z + 92.0 - 14.0 * _bump(ax - 78.0, 40.0) * -1.0, 11.0) * smoothstep(16, 34, ax) * smoothstep(132, 112, ax)      # brow
	y += 7.0 * _bump(ax - 92.0, 26.0) * _bump(z - 42.0, 30.0)                              # cheeks
	var lips := smoothstep(84, 66, ax); var line := z - 142.0 + 0.0016 * x * x
	y += lips * (4.5 * _bump(line + 11.0, 6.0) + 5.0 * _bump(line - 12.0, 7.0) - 6.0 * _bump(line, 4.5))                     # mouth
	var e := Vector2(ax - 72.0, z + 44.0).length()
	y = lerpf(y, -2.5 * (1.0 - pow(minf(e, 24.0) / 24.0, 2.0)), 1.0 - smoothstep(23.0, 25.0, e)) + 2.5 * _bump(e - 28.0, 2.6)      # eyes
	return y

static func eye(x: float, z: float) -> float: return 1.0 - smoothstep(22.5, 24.5, Vector2(absf(x) - 72.0, z + 44.0).length())

static func height(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var k := 3                                              # 3 is the rim, -1 the middle
	if r < EDGE[0]: k = -1
	elif r < EDGE[1]: k = 0
	elif r < EDGE[2]: k = 1
	elif r < EDGE[3]: k = 2
	return land(k, x, z)

static func land(k: int, x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var wild := Ground.noise(x * 2.0, z * 2.0) * 2.6 + face(x, z)
	if k < 0:
		# nearly flat, and a mound by the chin side, to see over the edge from
		wild = Ground.noise(x * 2.0, z * 2.0) * 2.0 * smoothstep(33, 27, r) * (1.0 - _lane(_off(x, z, RingRules.CORE_GAP)) * float(z < 0))
		var high := 1.0 - smoothstep(6.5, 13.0, Vector2(x, minf(z - 28.0, 0.0)).length())        # it runs out to the edge, as a bluff
		return BASE[0] + lerpf(wild + _lip(EDGE[0] - r, _lane(_off(x, z, RingRules.CORE_GAP), 4.0, 3.0)), 3.5, high)
	var inner: float = EDGE[k]; var base: float = BASE[k + 1]; var up: float = BASE[k] - base
	var calm := 1.0 - smoothstep(3.0, 9.0, absf(r - PATH[k]))      # flat along the path, at the edges and at every crossing
	calm = maxf(calm, 1.0 - smoothstep(2.0, 9.0, r - inner))
	var ramps: Array = RingRules.RIM_RAMPS if k == 3 else [RingRules.RAMPS[k]]
	var run: float = [25.0, 29.0, 29.0, 23.0][k]
	var ramp := 0.0
	for i in ramps:
		var u := _off(x, z, i)
		calm = maxf(calm, _lane(u, 7.0, 7.0))
		ramp = maxf(ramp, up * (1.0 - clampf((r - inner - 2.5) / run, 0.0, 1.0)) * _lane(u, 4.5, 5.0))
	var more := 0.0
	var stand := 0.0
	if k == 3:
		var u := _off(x, z, RingRules.OUTCROP)
		var on := _lane(u, 9.0, 4.5) * smoothstep(200.2, 200.9, r) * smoothstep(224.0, 219.0, r)
		calm = maxf(calm, _lane(u, 12.0, 6.0)); stand = on * (BASE[3] + 2.5)
		more = 9.0 * _bump(z - 262.0, 26.0) * _bump(absf(x) - 42.0, 34.0) + 6.0 * smoothstep(-225.0, -270.0, z)      # chin, and the top of the forehead
		more *= smoothstep(0.0, 12.0, r - PATH[3] - 4.0)
		var high := _bump(Vector2(x + 14.0, z - 258.0).length(), 13.0)            # a rise to start from, with a view
		wild *= 1.0 - high; more = lerpf(more, 12.0, high)
		wild = wild * smoothstep(0.0, 14.0, Ground.edge(atan2(x, z), WIDE, LONG) - r)
	else:
		for d in TABLES[k]:                                     # level ground round the tables
			calm = maxf(calm, 1.0 - smoothstep(4.5, 9.0, (Vector2(x, z) - TABLE_R[k] * Vector2(sin(deg_to_rad(d)), cos(deg_to_rad(d)))).length()))
		var outer: float = EDGE[k + 1]
		var open := 0.0
		for i in RingRules.GAPS[k]:
			var u := _off(x, z, i)
			open = maxf(open, _lane(u, 4.5, 3.0)); calm = maxf(calm, _lane(u, 7.0, 7.0) * smoothstep(26.0, 18.0, outer - r))
		if k > 0:
			var u := _off(x, z, RingRules.BRIDGE_MID if k == 1 else RingRules.BRIDGE_OUT)
			open = maxf(open, _lane(u, 4.5, 3.0)); calm = maxf(calm, _lane(u, 7.0, 7.0) * smoothstep(26.0, 18.0, outer - r))
			more = 2.5 * _lane(u, 4.5, 4.0) * smoothstep(11.0, 1.5, outer - r)
		more += _lip(outer - r, open)
		if k == 2:
			var u := _off(x, z, RingRules.KNOLL)
			var on := _lane(u, 8.0, 4.0) * smoothstep(141.2, 141.9, r) * smoothstep(161.0, 156.0, r)
			calm = maxf(calm, _lane(u, 12.0, 6.0) * smoothstep(166, 162, r)); stand = on * (BASE[2] + 2.5 - base)
	return base + maxf(maxf(wild * (1.0 - calm), ramp), stand) + more

## A bank round the edge of a ring, too steep to climb. Open at the crossings.
static func _lip(e: float, open: float) -> float: return 2.6 * smoothstep(3.8, 1.9, e) * (1.0 - open)

static func paint(k: int, x: float, z: float) -> Color:
	var r := Vector2(x, z).length()
	var iron := smoothstep(0.05, 0.4, Ground.noise(x * 0.9 + 300.0, z * 0.9)) * 0.8
	iron = maxf(iron, _bump(Vector2(absf(x) - 72.0, z + 44.0).length() - 28.0, 3.5))
	iron = maxf(iron, _bump(z - 142.0 + 0.0016 * x * x, 6.0) * smoothstep(84, 66, absf(x)))
	iron = maxf(iron, _bump(x, 6.0) * smoothstep(-20, 10, z) * smoothstep(84, 70, z))
	if k < 0: return Color(iron, 0, 0)
	var trod := 1.0 - smoothstep(1.2, 2.8, absf(r - PATH[k]))
	var ins: Array = RingRules.RIM_RAMPS if k == 3 else [RingRules.RAMPS[k]]
	for i in ins: trod = maxf(trod, _lane(_off(x, z, i), 1.2, 1.8) * float(r < PATH[k]))
	if k < 3:
		for i in RingRules.GAPS[k] + ([RingRules.BRIDGE_MID if k == 1 else RingRules.BRIDGE_OUT] if k > 0 else []):
			trod = maxf(trod, _lane(_off(x, z, i), 1.2, 1.8) * float(r > PATH[k]))
	return Color(iron * (1.0 - trod), eye(x, z), trod)

# ---------------------------------------------------------------- building

var _model_parts: Array = []
var _rim_top: Mesh

func _rim() -> void:
	Ground.rim(self, func(_a): return EDGE[3] + GAP, WIDE, LONG, func(x, z): return land(3, x, z), func(x, z): return paint(3, x, z), mat)
	_dress(self, 3, null, 52000, 90)
	_rim_top = Ground.grid(181, 50, func(i: int, j: int):
		var a := (i % 180) * TAU / 180
		var p := Ground.polar(lerpf(EDGE[3] + 1.0, Ground.edge(a, WIDE, LONG), j / 49.0), a)
		return Vector3(p.x, land(3, p.x, p.z), p.z), func(i: int, j: int):
			var a := (i % 180) * TAU / 180
			var p := Ground.polar(lerpf(EDGE[3] + 1.0, Ground.edge(a, WIDE, LONG), j / 49.0), a)
			return paint(3, p.x, p.z), true)

func _ring(k: int) -> Array:
	var b := AnimatableBody3D.new()
	b.sync_to_physics = false
	add_child(b)
	rings.append(b)
	var r0: float = EDGE[k] + GAP; var r1: float = EDGE[k + 1] - GAP
	return _disc(b, k, r0, r1, int(r1 * TAU / 1.5), int((r1 - r0) / 1.1) + 1)

func _core() -> Array:
	var b := AnimatableBody3D.new()
	b.sync_to_physics = false
	add_child(b)
	middle = b
	var out := _disc(b, -1, 0.05, EDGE[0] - GAP, 170, 30)
	# the last lever, facing the chin and everything beyond it
	var iron := Kit.stone(Color(0.33, 0.33, 0.35), 0.3, 0.55, 0.5, false, Vector2(1, 0.5), 0.03, 0.8)
	var at := Vector3(0, land(-1, 0, 31), 31)
	Kit.cyl(b, 3.8, 4.0, 1.6, at + Vector3(0, -0.72, 0), iron)
	Kit.box(b, Vector3(1.0, 1.1, 0.9), at + Vector3(1.7, 0.6, 1.2), iron)
	crown = Node3D.new(); crown.position = at + Vector3(1.7, 1.1, 1.2)
	b.add_child(crown)
	Kit.box(crown, Vector3(0.14, 1.2, 0.14), Vector3(0, 0.6, 0), iron, false)
	Kit.ball(crown, 0.2, Vector3(0, 1.2, 0), Kit.mat(Color(1.0, 0.55, 0.15), 0.5, 0, 1.6))
	crown.rotation.x = -0.6
	Kit.use(b, Vector3(1.6, 2.6, 1.6), at + Vector3(1.7, 1.3, 1.2), func(): return "" if won or moving >= 0 else ("Let the light in" if lit[3] else "Dark. The light doesn't reach this far"), finish)
	_dress(b, -1, null, 5000, 0)
	return out
var crown: Node3D
var middle: Node3D

func _disc(b: CollisionObject3D, k: int, r0: float, r1: float, w: int, h: int) -> Array:
	var n := w - 1
	var at := func(i: int, j: int) -> Vector3: return Ground.polar(lerpf(r0, r1, float(j) / (h - 1)), (i % n) * TAU / n)
	var top := Ground.grid(w, h, func(i: int, j: int):
		var p: Vector3 = at.call(i, j)
		return Vector3(p.x, land(k, p.x, p.z), p.z), func(i: int, j: int):
			var p: Vector3 = at.call(i, j)
			return paint(k, p.x, p.z), true)
	var wall := func(r: float, out: bool): return Ground.grid(w, 9, func(i: int, j: int):
		var t := j / 8.0 if out else 1.0 - j / 8.0
		var p := Ground.polar(r, (i % n) * TAU / n)
		return Vector3(p.x, lerpf(land(k, p.x, p.z), BASE[k + 1] - (34.0 if k >= 0 else 215.0), t), p.z), Callable(), true)
	var list := [top, wall.call(r1, true)]
	if k >= 0: list.append(wall.call(r0, false))
	for m in list:
		var mi := Ground.show(b, m, mat, b)
		mi.set_instance_shader_parameter("channel", 1.0); mi.set_instance_shader_parameter("half_way", 1.0)
		tops[3 if k < 0 else k].append(mi)
	if k >= 0: _dress(b, k, b, [13000, 30000, 52000][k], [14, 34, 70][k])
	if k == 1: _bridge(b, RingRules.BRIDGE_MID, EDGE[2], 18.2, BASE[2] + 2.5)
	if k == 2: _bridge(b, RingRules.BRIDGE_OUT, EDGE[3], 16.6, BASE[3] + 2.5)
	return list

func _bridge(b: Node3D, i: int, r: float, long: float, y: float) -> void:
	var n := Node3D.new()
	n.rotation.y = slot(i)
	b.add_child(n)
	var iron := Kit.stone(Color(0.36, 0.34, 0.33), 0.2, 0.55, 0.5, false, Vector2(1.5, 1.5), 0.05, 0.8)
	Kit.box(n, Vector3(5.0, 0.5, long + 2.0), Vector3(0, y - 0.27, r + long * 0.5 - 1.0), iron)
	for s: float in [-1.0, 1.0]:
		Kit.box(n, Vector3(0.25, 0.9, long), Vector3(s * 2.4, y + 0.3, r + long * 0.5), iron)
		Kit.box(n, Vector3(0.4, 3.4, 0.4), Vector3(s * 2.4, y + 1.4, r + 0.5), iron)
		Kit.ball(n, 0.28, Vector3(s * 2.4, y + 3.3, r + 0.5), Kit.mat(Color(1.0, 0.6, 0.2), 0.5, 0, 2.2))

## Grass, trees and ruins. Trees stay out of the way of paths, crossings and anything that swings over.
func _dress(parent: Node3D, k: int, _b, blades: int, trees: int) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 40 + k
	var r0: float = 1.0 if k < 0 else EDGE[k] + 1.0
	var spot := func() -> Vector3:
		var a := rng.randf() * TAU
		var r1: float = Ground.edge(a, WIDE, LONG) - 2.0 if k == 3 else EDGE[k + 1] - 1.0
		var p := Ground.polar(sqrt(rng.randf_range(r0 * r0, r1 * r1)), a)
		return Vector3(p.x, land(k, p.x, p.z), p.z)
	var g := []
	for q in blades:
		var p: Vector3 = spot.call()
		var c := paint(k, p.x, p.z)
		if c.r > 0.3 or c.g > 0.1 or c.b > 0.25 or absf(p.x) < 2.8 and p.z > 0: continue
		if absf(land(k, p.x + 0.7, p.z) - p.y) + absf(land(k, p.x, p.z + 0.7) - p.y) > 0.75: continue
		g.append(Ground.stand(p - Vector3(0, 0.03, 0), rng.randf() * TAU, rng.randf_range(0.8, 1.9)))
	Ground.grass(parent, g)
	var clear := func(p: Vector3, room: float) -> bool:
		var r := Vector2(p.x, p.z).length()
		if k < 0 or absf(r - PATH[k]) < 3.0 + room or absf(p.x) < 4.0 + room and p.z > 0 or paint(k, p.x, p.z).g > 0.0: return false
		if k == 3 and p.z > 185 and absf(p.x + 14) < 24: return false
		if k == 2 and r < 146.0 + room or k == 3 and r < 205.0 + room: return false
		if k < 3 and EDGE[k + 1] - r < 9.0 + room or r - EDGE[k] < 4.0 + room: return false
		for i in 4:
			if absf(_off(p.x, p.z, i)) < 11.0 + room: return false
		return absf(land(k, p.x + 1.5, p.z) - p.y) + absf(land(k, p.x, p.z + 1.5) - p.y) < 1.6
	var t := []
	for q in trees * 12:
		if t.size() >= trees: break
		var p: Vector3 = spot.call()
		if not clear.call(p, 0.0): continue
		var s := rng.randf_range(0.9, 2.2)
		t.append(Ground.stand(p - Vector3(0, 0.3, 0), rng.randf() * TAU, s))
		if parent is CollisionObject3D:
			var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new()
			cy.radius = 0.3; cy.height = 5.0; cs.shape = cy; cs.position = p + Vector3(0, 2, 0)
			parent.add_child(cs)
	Ground.many(parent, Ground.tree_mesh(), t)
	var left: int = [2, 3, 4, 7][k] if k >= 0 else 0
	for q in 400:
		if left == 0: break
		var p: Vector3 = spot.call()
		if not clear.call(p, 5.0): continue
		Ground.ruin(parent, p, rng.randf() * TAU, rng.randf_range(3.0, 4.6), q + k * 1000)
		left -= 1

const TABLES := [[35.0, 145.0], [35.0, 148.0], [38.0, 215.0]]
const TABLE_R := [57.0, 102.0, 160.0]
const NAMES := ["inner", "middle", "outer"]
const RUN := [25.0, 29.0, 29.0, 23.0]          # how long the way up from each is, and the rim's

func _tables() -> void:
	for k in 3:
		for d in TABLES[k]:
			var a := deg_to_rad(d)
			var p := Ground.polar(TABLE_R[k], a)
			p.y = land(k, p.x, p.z)
			_table(rings[k], p, a, k)
	_table(self, Vector3(-11.5, land(3, -11.5, 253.5), 253.5), 0.0, 3)          # and where you begin
	for m in models: _dots(m)

func _table(parent: Node3D, at: Vector3, face_: float, k: int) -> void:
	var i := tables.size()
	var t := MapTable.make(parent, at, face_, {"area": Vector3(WIDE * 2, 90, LONG * 2) * SHOW, "prompt": _prompt.bind(i), "act": _use.bind(i), "other": func(): return "the other way" if _can(i) else ""})
	t.set_meta("on", k)
	tables.append(t)
	_model(t.table)

## Which ring of the model is being looked at. The middle counts as the inner one, and the rim as the outer.
func _aim(i: int) -> int:
	var l := MapTable.line(models[i].node)
	for k in [0, 1, 2]:
		var t: float = (BASE[k + 1] + 3.0 - l[0].y) / l[1].y if l[1].y < -0.01 else -1.0
		if t > 0.0:
			var p: Vector3 = l[0] + l[1] * t
			if Vector2(p.x, p.z).length() < EDGE[k + 1]: return k
	return 2

func _can(i: int) -> bool: return moving < 0 and not won and free[_aim(i)]
func _prompt(i: int) -> String:
	if moving >= 0 or won: return ""
	var k := _aim(i)
	return ("Turn the %s ring" if free[k] else "The %s ring is stuck. Its piece is missing") % NAMES[k]
func _use(d: int, i: int) -> void:
	if not _can(i): return
	Sfx.play("unlock", -5.0)
	turn(d, _aim(i))

## The same face, small, as a map. Its rings turn with the real ones.
func _model(on: Node3D) -> void:
	var n := Node3D.new()
	n.scale = Vector3.ONE * SHOW
	on.add_child(n)
	var way := Kit.mat(Color(0.9, 0.88, 0.8), 0.8, 0, 0.35)                # every way across is a pale bar
	var parts := []
	for k in 4:
		var holder := Node3D.new()
		n.add_child(holder)
		for m in _model_parts[k]:
			var mi := Ground.show(holder, m, map)
			mi.set_instance_shader_parameter("channel", 1.0); mi.set_instance_shader_parameter("half_way", 1.0)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tops[k].append(mi)
			if k < 3: maps[k].append(mi)
		parts.append(holder)
	var rim := Ground.show(n, _rim_top, map)
	for q in ["channel", "on", "half_way"]: rim.set_instance_shader_parameter(q, 1.0)
	for k in 4:                                                            # the ways up, then the gaps they have to meet, then the bridges
		var to: Node3D = parts[k] if k < 3 else n
		for i in RingRules.RIM_RAMPS if k == 3 else [RingRules.RAMPS[k]]:
			_bar(to, i, EDGE[k], BASE[k] + 1.5, EDGE[k] + 2.5 + RUN[k], BASE[k + 1] + 1.5, way)
		if k < 3:
			for i in RingRules.GAPS[k]: _bar(to, i, EDGE[k + 1] - 11.0, BASE[k + 1] + 1.5, EDGE[k + 1], BASE[k + 1] + 1.5, way)
	_bar(parts[3], RingRules.CORE_GAP, EDGE[0] - 9.0, BASE[0] + 1.5, EDGE[0], BASE[0] + 1.5, way)
	_bar(parts[1], RingRules.BRIDGE_MID, EDGE[2] - 6.0, BASE[2] + 3.5, EDGE[2] + 18.2, BASE[2] + 3.5, way)
	_bar(parts[2], RingRules.BRIDGE_OUT, EDGE[3] - 6.0, BASE[3] + 3.5, EDGE[3] + 16.6, BASE[3] + 3.5, way)
	var you := Node3D.new(); n.add_child(you)
	var red := Kit.mat(Color(1.0, 0.16, 0.08), 0.5, 0, 1.6)
	Kit.cyl(you, 5.0, 0.0, 16.0, Vector3(0, 8, 0), red, false); Kit.ball(you, 5.5, Vector3(0, 18, 0), red)
	models.append({"node": n, "parts": parts, "you": you, "marks": []})

func _bar(on: Node3D, i: int, r0: float, y0: float, r1: float, y1: float, m: Material) -> void:
	var n := Node3D.new(); n.rotation.y = slot(i); on.add_child(n)
	Kit.box(n, Vector3(8.0, 2.5, Vector2(r1 - r0, y1 - y0).length()), Vector3(0, (y0 + y1) * 0.5, (r0 + r1) * 0.5), m, false, Vector3(atan2(y0 - y1, r1 - r0), 0, 0))

## Tables are blue, pieces amber and the last lever white, like the beams over the real ones.
func _dots(m: Dictionary) -> void:
	for t in tables:
		var k: int = t.get_meta("on")
		Kit.ball(m.parts[k] if k < 3 else m.node, 4.2, t.position + Vector3(0, 4, 0), Kit.mat(Ground.BLUE, 0.5, 0, 1.2))
	for p in pieces: m.marks.append(Kit.ball(m.parts[2] if p.get_parent() == rings[2] else m.node, 5.5, p.position + Vector3(0, 6, 0), Kit.mat(Ground.AMBER, 0.5, 0, 0.9)))
	Kit.ball(m.parts[3], 4.5, Vector3(0, BASE[0] + 9, 31), Kit.mat(Ground.WHITE, 0.5, 0, 1.2))

func _pieces() -> void:
	# the outcrop's frees the middle ring, the knoll's the inner one
	var o := Ground.polar(210.0, slot(RingRules.OUTCROP)); o.y = land(3, o.x, o.z)
	pieces.append(Ground.piece(self, o, func(): return player, _got.bind(1)))
	var q := Ground.polar(149.5, slot(RingRules.KNOLL)); q.y = land(2, q.x, q.z)
	pieces.append(Ground.piece(rings[2], q, func(): return player, _got.bind(0)))

func _got(node: Node3D, k: int) -> void:
	create_tween().tween_property(node, "scale", Vector3.ZERO, 0.8).set_delay(1.6)
	_free(k)
	player.shake(0.3); Sfx.play("seat", -2.0)
	HUD.now("The %s ring comes free. Any table can turn it." % NAMES[k])

func _free(k: int) -> void:
	free[k] = true
	for mi in maps[k]: mi.set_instance_shader_parameter("stuck", 0.0)
	for m in models: m.marks[1 - k].visible = false
	_beams()

## Lights the way to what matters now: the next piece, or the last lever. The tables are always marked, and the first one strongly until it has been used.
func _beams() -> void:
	var next := 0 if not free[1] else (1 if not free[0] else -1)
	for i in 2: Ground.beam_to(self, pieces[i].get_meta("beam"), 2.2 if i == next and used else 0.0)
	for i in tables.size(): Ground.beam_to(self, tables[i].beam, 0.0 if won else (0.9 if not used and i == tables.size() - 1 else 0.3))
	Ground.beam_to(self, last, 1.6 if lit[3] and not won else 0.0)

# ---------------------------------------------------------------- turning

func turn(d: int, k: int) -> void:
	if moving >= 0 or won: return
	moving = k; _t = 0.0; used = true
	var r := Vector2(player.global_position.x, player.global_position.z).length()
	_on = 3
	for q in [2, 1, 0, -1]:
		if r < EDGE[q + 1]: _on = q
	_from = rings[k].rotation.y; _by = d * PI / 2
	_from = turned[k] * PI / 2
	turned[k] = posmod(turned[k] + d, 4)
	_flow(false)
	Sfx.play("groan", -3.0, 0.8); Sfx.play("rumble", -2.0, 0.8)
	player.shake(0.45)

func _physics_process(dt: float) -> void:
	if moving < 0: return
	var was := _ease(_t / QUARTER)
	_t = minf(_t + dt, QUARTER)
	var now := _ease(_t / QUARTER)
	var b: Node3D = rings[moving]
	b.rotation.y = _from + _by * now
	b.force_update_transform()
	# if you are on it you go round with it. You can walk about while anything moves, but not off what you are on, nor under the end of a bridge
	var by := _by * (now - was) if _on == moving else 0.0
	var p := player.global_position
	var flat := Vector2(p.x, p.z); var r := flat.length()
	var low: float = 0.0 if _on < 0 else EDGE[_on] + 1.0
	if _on == 2: low = 144.5 if r > 140.0 else low
	if _on == 3 and moving == 2: low = 203.0
	if r > 0.1: flat *= clampf(r, low, EDGE[_on + 1] - 1.0 if _on < 3 else 1e4) / r
	player.global_position = Vector3(flat.x, p.y, flat.y).rotated(Vector3.UP, by)
	player.velocity = player.velocity.rotated(Vector3.UP, by)
	player.rotation.y += by
	if _t >= QUARTER:
		b.rotation.y = turned[moving] * PI / 2
		b.force_update_transform()
		Sfx.play("boom", -2.0, 0.9)
		player.shake(0.6)
		moving = -1
		_flow(false)
		_beams()

## Slow to start and to stop, steady in between.
static func _ease(t: float) -> float: return lerpf(t, smoothstep(0.0, 1.0, t), 0.85)

func _process(_dt: float) -> void:
	var look := -1
	for i in models.size():
		var m: Dictionary = models[i]
		# either always the same way round to you, so that your own ring is seen to turn, or lying as the land does
		if line_up: m.node.global_basis = Basis().scaled(Vector3.ONE * SHOW)
		else: m.node.basis = Basis().scaled(Vector3.ONE * SHOW)
		for k in 3: m.parts[k].rotation.y = rings[k].rotation.y
		m.you.position = player.global_position
		if tables[i].aimed() and moving < 0 and not won: look = _aim(i)
	if moving >= 0: look = moving
	if look != _mark:
		for k in 3:
			for mi in maps[k]: mi.set_instance_shader_parameter("mark", float(k == look))
		_mark = look

## How far in the light gets: as far as the first ring that is out of place.
func _flow(now: bool) -> void:
	var on := true
	for k in [2, 1, 0, 3]:
		if k < 3 and (turned[k] != 0 or moving == k): on = false
		if on == lit[k] and not now: continue
		if on and not lit[k] and not now: Sfx.play("chime", -4.0, 0.7)
		lit[k] = on
		for mi in tops[k]:
			if now: mi.set_instance_shader_parameter("on", float(on))
			else: create_tween().tween_method(func(v): mi.set_instance_shader_parameter("on", v), float(not on), float(on), 1.6)

func finish() -> void:
	if won or not lit[3] or moving >= 0: return
	won = true
	_beams()
	create_tween().tween_property(crown, "rotation:x", 0.6, 0.7)
	vista.reveal(player, middle, EDGE[0] - 1.5)

## For trying things out: F2 frees every ring, F3 puts the face together and takes you to the last lever, F4 changes which way round the models lie.
func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	if e.physical_keycode == KEY_F4:
		line_up = not line_up
		HUD.now("The map lies the same way round as the land" if line_up else "The map stays still, and your ring turns on it")
	if moving >= 0 or won: return
	if e.physical_keycode == KEY_F2: skip(1)
	elif e.physical_keycode == KEY_F3: skip(2)

func skip(n: int) -> void:
	for k in 2:
		if not free[k]:
			pieces[1 - k].visible = false
			_free(k)
	if n < 2: return
	for k in 3:
		turned[k] = 0
		rings[k].rotation.y = 0.0
	_flow(false)
	_beams()
	player.global_position = Vector3(0, land(-1, 0, 31) + 0.6, 31.5)
	player.velocity = Vector3.ZERO
	player.look_dir(PI, -0.1)
