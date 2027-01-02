extends Node3D
## THE CUBE (act three, test 2). The robot's mind: a cube of 26 blocks, half sunk in the open skull and grown over with land.
## Three blocks have fallen out and crashed into the head. The first one's piece is on it. The others' are still in the gaps they left:
## turn the cube until a gap faces you, level with a bridge, and walk in. Fit a piece on the table, and its block tears loose and flies home.
## Then turn slices until every line of light joins up. It sheds its land as it comes right, and sinks into the skull.
## ROUGH: built to judge the idea. Blocks are named by where they belong: x west to east, y down to up, z north to south.

const B := 70.0                                # one block
const P := 71.4                                # from the middle of one to the middle of the next
const UP := 44.4                               # the middle of the cube, so that the gaps of the middle layer are level with the bridges
const PIT := 152.0                             # half the opening. The turning corners reach 150
const WIDE := 238.0
const LONG := 305.0
const LAST := 7.0                              # seconds to turn
const OPEN := 9.0                              # how far the cube parts for a slice to turn
const SHOW := 1.0 / 235.0
const DESK := Vector3(0, 0, 163)               # the table
const HIGH := 9.1                              # how high it stands
const SITES := [Vector3(-97, 0, 212), Vector3(97, 0, 212), Vector3(197, 0, 15)]          # where the three blocks crashed
const TIPS := [[Vector3(1, 0, 0), 0.20], [Vector3(-0.8, 0, 0.6), 0.30], [Vector3(0, 0, -1), 0.24]]    # which way each leans down, and how far
const GAPS := [Vector3i(-1, 1, 1), Vector3i(1, 1, 0), Vector3i(-1, 0, -1)]               # the gaps they left. The second takes one upright turn to reach, the third one level turn
const MIX := [[0, -1, 1], [1, 1, 1], [0, 1, -1]]                                        # axis, layer, which way. Undoing these solves it
const SIDES := [Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1), Vector3i(1, 0, 0), Vector3i(-1, 0, 0)]

var player: Player
var vista: Vista
var turf: ShaderMaterial
var board: ShaderMaterial
var centre: Node3D
var state: PackedByteArray
var blocks: Array = []                         # in the order of CubeRules.homes
var tiles: Array = []                          # {"block", "side", "board", "cover", "land"}
var small: Node3D
var bits: Array = []                           # the model's blocks
var ghosts: Array = []                         # where the missing ones go, on the model
var lost: Array = []                           # which blocks the hills are
var pieces: Array = []
var bodies: Array = []
var carried: Array = []
var fitted := 0                                # how many hills have landed
var sent := 0
var flying: Array = []
var desk: MapTable
var undo_: StaticBody3D
var spots: Array = []                          # where each missing block would be, and the piece that floats there
var bridges: Array = []                        # [node, collision shapes, gate, beam]
var core: Node3D
var works: ShaderMaterial
var ties: MultiMesh                            # beams of energy
var lamps: Array = []                          # lights down the skull, the highest first
var deep: OmniLight3D
var arms: Array = []
var chin: ShaderMaterial
var busy := false                              # the cube is being lifted to let a block in
var arrow: Node3D
var level := false                             # whether you are choosing level slices or upright ones. R, or the wheel
var moving := false
var turned: Array = []                         # every turn so far, so that it can be put back
var best := 3                                  # the fewest turns there have been left
var won := false
var _move: Array = []
var _was: Array = []
var _cells: Array = []
var _ties: Array = []                          # while a slice turns: [block, place on it, block before half way, place, block after, place]
var _open := 0.0
var _more := false                             # still putting it back
var _spin := 0.0
var _t := 0.0
var _long := LAST
var _mark: Array = []

func _ready() -> void:
	CubeRules.setup()
	turf = Ground.shader("brain", {"land": 1.0, "wide": 0.9})
	board = Ground.shader("brain")
	works = Ground.shader("works")
	vista = Vista.new()
	add_child(vista)
	vista.cloud.set_shader_parameter("hole", PIT + 2.0)
	vista.eye_mats.append(board)
	Ground.rim(self, func(a): return PIT / maxf(absf(sin(a)), absf(cos(a))), WIDE, LONG, land, paint, Ground.shader("face"))
	_craters()
	_dress_rim()
	centre = Node3D.new(); centre.position = Vector3(0, UP, 0)
	add_child(centre)
	state = CubeRules.solved()
	for m in MIX: state = CubeRules.turn(state, m[0], m[1], m[2])
	_build()
	_socket()
	_desk()
	_hills()
	_inside()
	for q: float in [-1.0, 1.0]: bridges.append(_bridge(q))
	_lookout()
	player = Player.spawn(self, Vector3(24, base(24, 236) + 0.6, 236), 0.78)          # the cube, the table and the first piece are all in sight from here
	player.cam.far = 90000
	player.platform_floor_layers = 0
	player.step_sound = "step_grass"
	player.kill_y = -14.0
	player.look_dir(0.78, 0.2)
	vista.add_eyes([Vector3(70, 1, -70), Vector3(-70, 1, -70)])
	_glow()
	_beams()
	HUD.title("The Cube", "")
	Sfx.loop("wind", -12.0)
	Sfx.loop("drone_warm", -20.0, 6.0)
	await get_tree().create_timer(5.5, false).timeout
	if is_inside_tree() and sent == 0 and not won: HUD.now("A mind, grown over, with three blocks gone. They fell a long time ago.", 6.0)

# ---------------------------------------------------------------- the land round the opening

static func _pit(x: float, z: float) -> float: return maxf(absf(x), absf(z)) - PIT          # metres from its edge
static func _site(x: float, z: float) -> float:                                              # metres from the nearest hill's edge, less than 0 inside
	var d := 1e4
	for s: Vector3 in SITES: d = minf(d, maxf(absf(x - s.x), absf(z - s.z)) - B * 0.5)
	return d
static func _terrace(x: float, z: float) -> float: return Vector2(maxf(absf(x) - 76.0, 0.0), maxf(z - 171.0, maxf(140.0 - z, 0.0))).length()      # metres from it

static func base(x: float, z: float) -> float:
	var e := Ground.edge(atan2(x, z), WIDE, LONG) - Vector2(x, z).length()
	var wild := Ground.noise(x * 1.6, z * 1.6) * 6.0 + 10.0 * smoothstep(-200.0, -270.0, z)
	wild *= smoothstep(1.0, 16.0, _pit(x, z)) * (1.0 - 0.8 * _trod(x, z)) * smoothstep(0.0, 14.0, e) * smoothstep(4.0, 15.0, _site(x, z))
	wild *= 1.0 - (1.0 - smoothstep(4.5, 16.0, absf(x))) * smoothstep(245.0, 280.0, z)                # level at the chin
	return lerpf(wild, 9.0, 1.0 - smoothstep(0.0, 17.0, _terrace(x, z)))

## Round each crater it drops away, under a finer piece of ground
static func land(x: float, z: float) -> float:
	var s := _site(x, z)
	return base(x, z) - 60.0 * (1.0 - smoothstep(3.5, 8.5, s)) - 0.7 * (1.0 - smoothstep(8.5, 11.5, s))

## The ground where a block came down: thrown up round it, most of all on the side it leans away from, and a torn pit under it
static func crater(k: int, x: float, z: float) -> float:
	var at: Vector3 = SITES[k]; var p := Vector2(x - at.x, z - at.z)
	var s := maxf(absf(p.x), absf(p.y)) - B * 0.5
	var low: Vector3 = TIPS[k][0]; var side := p.normalized().dot(Vector2(low.x, low.z))
	var n := Ground.noise(x * 5.0, z * 5.0); var n2 := Ground.noise(x * 17.0 + 50.0, z * 17.0)
	var heap := 1.0 - smoothstep(0.1, 0.7, side)
	var y := base(x, z) + heap * (4.5 + 7.0 * n + 0.8 * n2) * smoothstep(12.0, 2.5, s) * smoothstep(-5.0, 0.0, s)
	var hole := smoothstep(-3.6, -9.0, s + absf(n) * 5.0 * heap + absf(n2) * 1.5)
	hole = lerpf(hole, floorf(hole * 4.0 + 0.5) / 4.0, 0.35)                                    # broken into ledges
	y = lerpf(y, -40.0 + 16.0 * n + 2.5 * n2, hole)
	return y - 1.4 * smoothstep(10.0, 13.0, s)

func _craters() -> void:
	var m := Ground.shader("face", {"line": 0.42}); var iron := Kit.stone(Color(0.20, 0.19, 0.19), 0.2, 0.55, 0.5, true, Vector2(5, 2), 0.05, 0.8)
	var b := StaticBody3D.new(); add_child(b)
	var rng := RandomNumberGenerator.new(); rng.seed = 9
	for k in 3:
		var c: Vector3 = SITES[k]; var n := 99
		var at := func(i: int, j: int) -> Vector3:
			var x := c.x + clampf(i - 1.0, 0, n - 3.0) - 48.0; var z := c.z + clampf(j - 1.0, 0, n - 3.0) - 48.0
			var e := Ground.edge(atan2(x, z), WIDE, LONG) - 0.7; var r := Vector2(x, z).length()
			if r > e: x *= e / r; z *= e / r                                      # none of it past the edge of the head
			return Vector3(x, crater(k, x, z) - (0.0 if r < e else 1.5), z)
		Ground.show(b, Ground.grid(n, n, at, func(i: int, j: int):
			var p: Vector3 = at.call(i, j); var s := _site(p.x, p.z) + 4.0 * Ground.noise(p.x * 4.0, p.z * 4.0)
			return Color(0, 0, 1.0 - smoothstep(4.0, 10.0, s))), m, b)
		# plates of the skull, bent up round the hole, and pieces thrown clear
		var low: Vector3 = TIPS[k][0]
		for q in 60:
			var a := rng.randf() * TAU; var d := Vector2(sin(a), cos(a)); var near := q < 24
			if d.dot(Vector2(low.x, low.z)) > 0.35: continue
			var r := (35.0 + (rng.randf_range(-1.0, 1.5) if near else rng.randf_range(3.0, 13.0))) / maxf(absf(d.x), absf(d.y))
			var p := Vector3(c.x + d.x * r, 0, c.z + d.y * r)
			if Ground.edge(atan2(p.x, p.z), WIDE, LONG) - Vector2(p.x, p.z).length() < 3.0 or _pit(p.x, p.z) < 3.0: continue
			p.y = crater(k, p.x, p.z)
			if near: Kit.box(self, Vector3(rng.randf_range(3, 8), 0.7, rng.randf_range(4, 9)), p + Vector3(0, -0.2, 0), iron, true, Vector3(-rng.randf_range(0.5, 1.2), (PI / 2 if absf(d.x) > absf(d.y) else 0.0) * signf(d.x) + (PI if absf(d.x) <= absf(d.y) and d.y < 0 else 0.0) + rng.randfn() * 0.2, rng.randfn() * 0.15))
			else: Kit.box(self, Vector3(rng.randf_range(0.6, 3.5), rng.randf_range(0.5, 2.0), rng.randf_range(0.6, 3.5)), p, iron, true, Vector3(rng.randf(), rng.randf() * TAU, rng.randf()))

## A path from the table to the first two hills, and on between the second and the opening to the third
static func _trod(x: float, z: float) -> float:
	var p := Vector2(x, z); var d := 1e4
	for w in [[Vector2(-7, 168), Vector2(-40, 196)], [Vector2(-40, 196), Vector2(-59, 212)]]:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, w[0], w[1])))
	return 1.0 - smoothstep(1.4, 3.2, d)

static func paint(x: float, z: float) -> Color:
	var iron := maxf(smoothstep(0.05, 0.4, Ground.noise(x * 0.9 + 300.0, z * 0.9)) * 0.8, maxf(smoothstep(5.0, 1.0, _pit(x, z)), smoothstep(2.5, 0.5, _terrace(x, z))))
	var trod := _trod(x, z)
	return Color(iron * (1.0 - trod), 0, trod)

func _dress_rim() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	var spot := func() -> Vector3:
		for q in 50:
			var x := rng.randf_range(-WIDE, WIDE); var z := rng.randf_range(-LONG, LONG)
			if _pit(x, z) > 1.0 and _site(x, z) > 11.0 and Ground.edge(atan2(x, z), WIDE, LONG) - Vector2(x, z).length() > 2.0: return Vector3(x, land(x, z), z)
		return Vector3(0, land(0, -250), -250)
	var g := []
	for q in 55000:
		var p: Vector3 = spot.call(); var c := paint(p.x, p.z)
		if c.r > 0.3 or c.b > 0.25 or absf(p.x) < 2.8 and p.z > 0: continue
		g.append(Ground.stand(p - Vector3(0, 0.03, 0), rng.randf() * TAU, rng.randf_range(0.8, 1.9)))
	Ground.grass(self, g)
	var b := StaticBody3D.new(); add_child(b)
	var t := []
	for q in 1200:
		if t.size() >= 100: break
		var p: Vector3 = spot.call()
		if _pit(p.x, p.z) < 8 or _site(p.x, p.z) < 15 or _terrace(p.x, p.z) < 7 or _trod(p.x, p.z) > 0.0 or absf(p.x) < 30 and p.z > 0: continue
		t.append(Ground.stand(p - Vector3(0, 0.3, 0), rng.randf() * TAU, rng.randf_range(0.9, 2.2)))
		var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new()
		cy.radius = 0.3; cy.height = 5.0; cs.shape = cy; cs.position = p + Vector3(0, 2, 0)
		b.add_child(cs)
	Ground.many(self, Ground.tree_mesh(), t)
	var left := 7
	for q in 400:
		if left == 0: break
		var p: Vector3 = spot.call()
		if _pit(p.x, p.z) < 14 or _site(p.x, p.z) < 18 or _trod(p.x, p.z) > 0.0 or Ground.edge(atan2(p.x, p.z), WIDE, LONG) - Vector2(p.x, p.z).length() < 9 or _terrace(p.x, p.z) < 12: continue
		Ground.ruin(self, p, rng.randf() * TAU, rng.randf_range(3.0, 4.6), q); left -= 1

## The inside of the skull: a deep shaft walled with machinery. Its lights come on from the top down as you get nearer.
func _socket() -> void:
	var iron := Kit.stone(Color(0.13, 0.13, 0.15), 0.05, 0.6, 0.5, true, Vector2(14, 14), 0.3, 0.8)
	var dark := Kit.stone(Color(0.09, 0.09, 0.10), 0.1, 0.5, 0.6, true, Vector2(3, 8), 0.1, 0.8)
	Kit.box(self, Vector3(PIT * 2 + 4, 4, PIT * 2 + 4), Vector3(0, -216, 0), iron, false)
	var ring := Ground.show(self, Machine.ring(128.0, 18.0, 4.0, 90), works); ring.position.y = -214.0
	for i in 7: lamps.append(Kit.mat(Color(1.0, 0.5, 0.14), 0.5, 0, 0.02))
	for k in 4:
		var wall := Node3D.new(); wall.rotation.y = k * PI / 2; add_child(wall)
		for x: float in [-74.0, 74.0]:
			var w := Ground.show(wall, Machine.panel(), works)
			w.transform = Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN).scaled(Vector3.ONE * 2.0), Vector3(x, -143, -PIT + 6.2))
		for x: float in [-148.0, -112.0, -37.0, 37.0, 112.0, 148.0]: Kit.box(wall, Vector3(5, 208, 3.6), Vector3(x, -108, -PIT + 1.8), dark, false)
		for x: float in [-20.0, -16.0, 20.0, 24.0, 92.0, -92.0, -96.0]: Kit.cyl(wall, 0.9, 0.9, 70.0, Vector3(x, -38, -PIT + 1.0), dark, false)          # pipes
		for i in 7: Kit.box(wall, Vector3(296, 1.2, 1.0), Vector3(0, -8.0 - 31.0 * i, -PIT + (4.1 if i < 2 else 7.0)), lamps[i], false)
		for x: float in [-62.0, 62.0]:                                     # clamps, which close on it at the end
			var arm := StaticBody3D.new(); wall.add_child(arm); arm.position = Vector3(x, -3.0, -PIT - 26.0); arm.visible = false
			Kit.box(arm, Vector3(18, 5, 46), Vector3.ZERO, dark, false); Kit.box(arm, Vector3(24, 7, 8), Vector3(0, -1.2, 19), iron, false)
			for q: float in [-6.0, 6.0]: Kit.box(arm, Vector3(1.2, 0.3, 44), Vector3(q, 2.45, 0), lamps[0], false)
			var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(18, 5, 46); cs.shape = bs; cs.disabled = true; arm.add_child(cs)
			arms.append([arm, cs])
	deep = Kit.lamp(self, Vector3(0, -170, 0), Color(1.0, 0.6, 0.3), 1.0, 230.0)

func _light(n: int) -> void:
	for i in 7: create_tween().tween_property(lamps[i], "emission_energy_multiplier", 1.5 if i < n else 0.02, 1.0).set_delay(0.25 * i)
	create_tween().tween_property(deep, "light_energy", 1.0 + 1.3 * n, 2.0)

# ---------------------------------------------------------------- the blocks

## The land on each side of a block, in metres above it. Flat round the edges.
static func relief(home: Vector3i, side: Vector3i, x: float, z: float) -> float:
	var edge := smoothstep(1.5, 13.0, B * 0.5 - maxf(absf(x), absf(z)))
	var s := home.x * 37.0 + home.y * 91.0 + home.z * 53.0 + side.x * 400.0 + side.y * 800.0
	var n := Ground.noise(x * 2.0 + s, z * 2.0 - s); var r := Vector2(x, z).length()
	match posmod(home.x * 5 + home.y * 3 + home.z * 7 + side.x * 2 + side.y + side.z * 3, 3):
		0: return edge * maxf(0.2, 2.5 + 6.0 * n)                                                              # rolling
		1: return edge * (11.0 * maxf(0.0, Ground.noise(x * 3.0 + s, z * 3.0) + 0.1) + 1.0)                     # crags
		_: return edge * 5.0 * smoothstep(12, 22, r) * (1.0 + n)                                               # a hollow

static func hill(x: float, z: float) -> float:
	var edge := smoothstep(1.5, 13.0, B * 0.5 - maxf(absf(x), absf(z)))
	return edge * (10.5 * exp(-pow(maxf(Vector2(x, z).length() - 4.0, 0.0) / 17.0, 2.0)) + maxf(0.0, 1.0 + 3.0 * Ground.noise(x * 2.0, z * 2.0 + 70.0)) * smoothstep(5, 14, Vector2(x, z).length()))

static func frame(side: Vector3i) -> Basis:
	var y := Vector3(side); var z := Vector3(0, 0, 1) if side.y != 0 else Vector3(0, -1, 0)
	return Basis(y.cross(z), y, z)

func _build() -> void:
	var iron := Kit.stone(Color(0.10, 0.10, 0.12), 0.06, 0.5, 0.6, false, Vector2(11, 11), 0.25, 0.8)
	var slab := BoxMesh.new(); slab.size = Vector3(B - 0.9, 3.0, B - 0.9)
	var rng := RandomNumberGenerator.new(); rng.seed = 12
	var quad := PlaneMesh.new(); quad.size = Vector2.ONE * (B - 0.5)
	var goes: Array = []
	for i in state.size(): goes.append(CubeRules.goes[state[i]][i])
	for g in GAPS: lost.append(goes.find(g))
	for i in CubeRules.homes.size():
		var home: Vector3i = CubeRules.homes[i]
		var b := Node3D.new(); centre.add_child(b); blocks.append(b)
		Kit.box(b, Vector3.ONE * (B - 6.6), Vector3.ZERO, iron, false)
		var top := Vector3i.ZERO                                     # the side that is the top of a hill
		for k in SIDES.size():
			var side: Vector3i = SIDES[k]
			if home.x * side.x + home.y * side.y + home.z * side.z != 1:             # a hidden side: machinery
				var w := Ground.show(b, Machine.panel(), works); w.transform = Transform3D(frame(side), Vector3(side) * (B - 0.9) * 0.5)
				w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				continue
			Ground.show(b, slab, iron).transform = Transform3D(frame(side), Vector3(side) * (B * 0.5 - 1.95))
			var is_hill := i in lost and top == Vector3i.ZERO
			if is_hill: top = side
			var f := Node3D.new(); f.transform = Transform3D(frame(side), Vector3(side) * B * 0.5)
			b.add_child(f)
			var at := frame(side).transposed() * (Vector3(home) * B)
			var set_up := func(mi: MeshInstance3D):
				mi.set_instance_shader_parameter("cell", Vector2(at.x, at.z)); mi.set_instance_shader_parameter("side", float(k))
			var face := Ground.show(f, quad, board); face.position.y = -0.2; set_up.call(face)
			var cover := Node3D.new(); f.add_child(cover)
			var mesh := _cover(home, side, is_hill)
			var l := Ground.show(cover, mesh, turf); set_up.call(l)
			_dress(cover, home, side, is_hill, rng)
			tiles.append({"block": i, "k": k, "side": side, "board": face, "cover": cover, "land": l, "cell": Vector2(at.x, at.z), "hill": is_hill})
			if is_hill:
				var body := StaticBody3D.new(); b.add_child(body)
				var cs := CollisionShape3D.new(); cs.shape = mesh.create_trimesh_shape(); cs.transform = f.transform
				body.add_child(cs); bodies.append([i, body])
				var sides := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3.ONE * (B - 0.9); sides.shape = bs; body.add_child(sides)
		b.transform = place(i)

func _high(home: Vector3i, side: Vector3i, is_hill: bool, x: float, z: float) -> float: return 0.35 + (hill(x, z) if is_hill else relief(home, side, x, z))

func _cover(home: Vector3i, side: Vector3i, is_hill: bool) -> ArrayMesh:
	var n := 46
	var at := func(i: int, j: int) -> Vector3:
		var x := (clampf((i - 1.0) / (n - 3.0), 0, 1) - 0.5) * (B - 0.1); var z := (clampf((j - 1.0) / (n - 3.0), 0, 1) - 0.5) * (B - 0.1)
		return Vector3(x, _high(home, side, is_hill, x, z) if i > 0 and j > 0 and i < n - 1 and j < n - 1 else -1.5, z)          # with an edge, so that it looks thick
	return Ground.grid(n, n, at, func(i: int, j: int):
		var p: Vector3 = at.call(i, j)
		return Color(smoothstep(0.1, 0.45, Ground.noise(p.x + home.x * 90.0 + side.x * 300.0, p.z + home.z * 90.0 + side.z * 300.0)) * 0.9, 0, 0))

func _dress(cover: Node3D, home: Vector3i, side: Vector3i, is_hill: bool, rng: RandomNumberGenerator) -> void:
	var g := []; var t := []
	var far_ := not is_hill                                         # only ever seen from below, so it needs little grass
	for q in 260 if far_ else 1500:
		var x := rng.randf_range(-33.5, 33.5); var z := rng.randf_range(-33.5, 33.5); var y := _high(home, side, is_hill, x, z)
		if absf(_high(home, side, is_hill, x + 0.7, z) - y) + absf(_high(home, side, is_hill, x, z + 0.7) - y) > 0.8: continue
		g.append(Ground.stand(Vector3(x, y - 0.03, z), rng.randf() * TAU, rng.randf_range(0.8, 1.8) * (1.6 if far_ else 1.0)))
		if t.size() < (9 if far_ else 7) and maxf(absf(x), absf(z)) < (25 if far_ else 30) and Vector2(x, z).length() > 13: t.append(Ground.stand(Vector3(x, y - 0.3, z), rng.randf() * TAU, rng.randf_range(0.9, 1.3 if far_ else 1.7)))
	Ground.grass(cover, g)
	Ground.many(cover, Ground.tree_mesh(), t)
	if is_hill:
		for at: Vector2 in [Vector2(-20, 15), Vector2(21, -17)]: Ground.ruin(cover, Vector3(at.x, _high(home, side, true, at.x, at.y) - 0.3, at.y), rng.randf() * TAU, 3.4, rng.randi())
	elif rng.randf() < 0.4: Ground.ruin(cover, Vector3(-16, _high(home, side, false, -16, 14) - 0.3, 14), rng.randf() * TAU, 4.0, rng.randi())

## Where a block is, from the state
func place(i: int) -> Transform3D:
	var b: Basis = CubeRules.ways[state[i]]
	return Transform3D(b, b * Vector3(CubeRules.homes[i]) * P)

# ---------------------------------------------------------------- the hills

func _hills() -> void:
	var rock := Kit.stone(Color(0.17, 0.16, 0.16), 0.3, 0.8, 0.3, false, Vector2(3, 1.5), 0.06, 0.8)
	var rng := RandomNumberGenerator.new(); rng.seed = 31
	for k in 3:
		var i: int = lost[k]; var b: Node3D = blocks[i]; var low: Vector3 = TIPS[k][0]
		var tilt := Basis(Vector3.UP.cross(low).normalized(), TIPS[k][1])
		for t in tiles:
			if t.block != i or not t.hill: continue
			b.reparent(self)
			b.transform = Transform3D(tilt * frame(t.side).transposed(), SITES[k] + Vector3(0, B * 0.5 * sin(TIPS[k][1]) - 0.5, 0) - tilt.y * B * 0.5)
			for q in 26:                                                        # its edges are chipped and broken
				var e := rng.randf_range(-34, 34); var out := Vector3(e, rng.randf_range(-0.8, 0.5), 34.4) if q % 2 else Vector3(34.4 * (1 if q % 4 else -1), rng.randf_range(-0.8, 0.5), e)
				if (q % 4) == 1: out.z = -out.z
				if (tilt * out).normalized().dot(low) > 0.25: continue
				Kit.box(t.cover, Vector3(rng.randf_range(1, 5), rng.randf_range(0.8, 2.4), rng.randf_range(1, 4)), out, rock, false, Vector3(rng.randf(), rng.randf() * TAU, rng.randf()))
			if k == 0: pieces.append(Ground.piece(self, b.transform * (Transform3D(frame(t.side), Vector3(t.side) * B * 0.5) * Vector3(0, hill(0, 0) + 0.3, 0)), func(): return player, _got.bind(0)))
	for k in 3:
		var n := Node3D.new(); centre.add_child(n); n.position = place(lost[k]).origin; spots.append(n)
		if k > 0: pieces.append(_floating(n, k))

## A piece that is still in the gap its block left, held there by the blocks round it
func _floating(spot: Node3D, k: int) -> Node3D:
	var n := Node3D.new(); spot.add_child(n)
	var lit := Ground.shard(n, Vector3.ZERO, 1.5)
	Kit.lamp(n, Vector3(0, 1, 0), Ground.AMBER, 7.0, 62.0)
	n.set_meta("got", false); n.set_meta("links", [])
	Kit.use(n, Vector3(2.6, 3.0, 2.6), Vector3.ZERO, func(): return "" if n.get_meta("got") else "Take the piece", func():
		if n.get_meta("got"): return
		n.set_meta("got", true); lit.queue_free(); n.set_meta("links", [])
		Sfx.play("chime", -6.0)
		_got(Ground.shard(player.hand, Vector3(0, 0, 0.1), 0.35), k))
	return n

func _got(node: Node3D, k: int) -> void:
	carried.append([k, node])
	node.position.x -= 0.25 * (carried.size() - 1)
	HUD.now("A small copy of the block under you. It fits the model on the table." if k == 0 else "This one fits too. Take it back to the table.")
	_beams()

func _fit() -> void:
	var c: Array = carried.pop_front()
	c[1].queue_free()
	Sfx.play("dock", -7.0, 1.7); player.shake(0.25)
	launch(c[0])

static func round_(a: float) -> Vector2:                               # a square with round corners, 200 m out: the way round the cube
	return Vector2(sin(a), cos(a)) * 200.0 / pow(pow(absf(sin(a)), 6.0) + pow(absf(cos(a)), 6.0), 1.0 / 6.0)

## The block tears loose, flies round the cube to its gap, and locks in
func launch(k: int) -> void:
	sent += 1; busy = true
	_stow()
	var i: int = lost[k]; var b: Node3D = blocks[i]
	for q in bodies:
		if q[0] == i and is_instance_valid(q[1]): q[1].queue_free()
	var f := flight(k); var lift: float = f.lift
	flying.append(f)
	if lift > 0.0:
		var tw := create_tween(); tw.tween_interval(1.0)
		tw.tween_callback(func(): Sfx.play("groan", -2.0, 0.6))
		tw.tween_property(centre, "position:y", UP + lift, 4.5).set_trans(Tween.TRANS_SINE)
	_crumbs(b)
	Sfx.play("groan", 0.0, 0.6); Sfx.play("rumble", 2.0, 0.6); player.shake(0.8)
	_beams()

## The way a block will go, to wherever its gap is now
func flight(k: int) -> Dictionary:
	var i: int = lost[k]; var b: Node3D = blocks[i]; var cell: Vector3i = CubeRules.goes[state[i]][i]
	# It comes in from one side. A low gap has to be lifted clear of the land first.
	var n := Vector3(0, 0, cell.z) if cell.x == 0 or cell.y == 1 and cell.z == 1 else Vector3(cell.x, 0, 0)
	var lift := maxf(0.0, 92.0 - UP - cell.y * P)
	var to := place(i); to.origin += Vector3(0, UP + lift, 0)
	var out := to.origin + n * (200.0 - P)
	var up := Vector3.UP
	for t in tiles: if t.block == i and t.hill: up = (b.basis * Vector3(t.side)).normalized()
	var high := b.position + up * 88.0
	var a0 := atan2(high.x, high.z); var turn_ := wrapf(atan2(out.x, out.z) - a0, -PI, PI)
	return {"i": i, "b": b, "t": 0.0, "from": b.transform, "to": to, "k": k, "high": high, "out": out, "a0": a0, "turn": turn_, "cross": 3.4 + 3.2 * absf(turn_), "lift": lift}

func _crumbs(b: Node3D) -> void:
	var c := CPUParticles3D.new(); var m := BoxMesh.new(); m.size = Vector3.ONE * 1.5
	m.material = Kit.mat(Color(0.20, 0.16, 0.11)); c.mesh = m
	c.local_coords = false; c.amount = 320; c.lifetime = 5.0; c.explosiveness = 0.15
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; c.emission_box_extents = Vector3(34, 34, 34)
	c.direction = Vector3.DOWN; c.spread = 40.0; c.initial_velocity_min = 1.0; c.initial_velocity_max = 7.0; c.gravity = Vector3(0, -16, 0)
	c.scale_amount_min = 0.3; c.scale_amount_max = 2.2; c.angle_max = 180.0; c.angular_velocity_max = 120.0
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(c); c.emitting = true
	get_tree().create_timer(7.0, false).timeout.connect(func(): c.emitting = false)
	get_tree().create_timer(15.0, false).timeout.connect(c.queue_free)

const SHIVER := 1.4
const LIFT := 3.8
const DOCK := 1.5
## Where a flying block is, t seconds after it was sent
static func path(f: Dictionary, t: float) -> Transform3D:
	var a: Transform3D = f.from; var z: Transform3D = f.to; var p := a.origin; var turned_ := 0.0
	var high: Vector3 = f.high; var out: Vector3 = f.out; var cross: float = f.cross
	if t < SHIVER: p += Vector3(sin(t * 61.0), absf(sin(t * 43.0)) * 1.5, sin(t * 53.0)) * 0.25 * t / SHIVER
	elif t < SHIVER + LIFT: p = a.origin.lerp(high, pow((t - SHIVER) / LIFT, 2.0) * (1.0 - 0.35 * pow((t - SHIVER) / LIFT, 4.0)) / 0.65)
	elif t < SHIVER + LIFT + cross:
		var u := smoothstep(0.0, 1.0, (t - SHIVER - LIFT) / cross); turned_ = smoothstep(0.1, 0.9, u)
		var a0: float = f.a0; var a1: float = a0 + f.turn
		var far := lerpf(Vector2(high.x, high.z).length() / round_(a0).length(), Vector2(out.x, out.z).length() / round_(a1).length(), u)
		var q := round_(lerpf(a0, a1, u)) * far
		p = Vector3(q.x, lerpf(high.y, out.y, u) + 45.0 * sin(u * PI), q.y)
	else: turned_ = 1.0; p = out.lerp(z.origin, pow(minf((t - SHIVER - LIFT - cross) / DOCK, 1.0), 2.0))
	return Transform3D(Basis(Quaternion(a.basis.orthonormalized()).slerp(Quaternion(z.basis.orthonormalized()), turned_)), p)

func _fly(dt: float) -> void:
	for f in flying.duplicate():
		f.t += dt
		f.b.transform = path(f, f.t)
		if f.t >= SHIVER + LIFT + f.cross + DOCK:
			flying.erase(f)
			_home(f.k)
			Sfx.play("dock", 4.0, 0.85); Sfx.play("rumble", 0.0, 0.8); player.shake(1.2)
			if f.lift > 0.0:
				var tw := create_tween(); tw.tween_interval(1.2)
				tw.tween_callback(func(): Sfx.play("groan", -2.0, 0.5))
				tw.tween_property(centre, "position:y", UP, 3.6).set_trans(Tween.TRANS_SINE)
				await tw.finished
				Sfx.play("dock", -5.0, 0.7); player.shake(0.6)
			busy = false
			_settle()
			if fitted == 1: HUD.now("It can turn now. The other pieces are still inside, in the gaps. Turn a gap round to one of the bridges.", 7.0)
			elif fitted == 3:
				HUD.now("Whole, but out of order. Turn it until every line joins up. The small lever puts it back as you found it.", 7.0)
				_judge()

func _home(k: int) -> void:
	var b: Node3D = blocks[lost[k]]
	b.reparent(centre); b.transform = place(lost[k])
	fitted += 1
	bits[lost[k]].visible = true; ghosts[k].visible = false
	_light(1 + fitted)

# ---------------------------------------------------------------- the bridges

func _bridge(side: float) -> Array:
	var n := Node3D.new(); n.position = Vector3(side * P, HIGH, PIT + 0.5); add_child(n)
	var long := PIT + 0.5 - 66.0
	var deck := Kit.mat(Color(0.25, 0.65, 1.0, 0.42), 0.3, 0, 0.45); deck.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var edge := Kit.mat(Color(0.55, 0.85, 1.0), 0.4, 0, 1.5)
	var show_ := Node3D.new(); n.add_child(show_); show_.scale.z = 0.001; show_.visible = false
	Kit.box(show_, Vector3(3.4, 0.16, long), Vector3(0, -0.08, -long * 0.5), deck, false)
	for q in int(long / 3.0): Kit.box(show_, Vector3(3.4, 0.05, 0.14), Vector3(0, 0.01, -q * 3.0 - 1.5), edge, false)
	for x: float in [-1.7, 1.7]:
		Kit.box(show_, Vector3(0.12, 0.2, long), Vector3(x, 0, -long * 0.5), edge, false); Kit.box(show_, Vector3(0.05, 0.05, long), Vector3(x, 1.05, -long * 0.5), edge, false)
	var shapes := []
	for w in [[1, Vector3(3.5, 1.0, long + 2.0), Vector3(0, -0.5, -long * 0.5 + 1.0)], [8, Vector3(0.4, 5, long), Vector3(-1.9, 2, -long * 0.5)], [8, Vector3(0.4, 5, long), Vector3(1.9, 2, -long * 0.5)], [8, Vector3(4, 5, 0.4), Vector3(0, 2, -long)]]:
		var b := StaticBody3D.new(); b.collision_layer = w[0]; n.add_child(b); b.position = w[2]
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = w[1]; cs.shape = bs; cs.disabled = true; b.add_child(cs); shapes.append(cs)
	var gate: CollisionShape3D = Kit.blocker(n, Vector3(4.6, 5, 0.4), Vector3(0, 2, 1.0)).get_child(0)
	return [show_, shapes, gate, Ground.beacon(n, Vector3(0, 0, 1.5), Ground.AMBER, 1.8, 90.0)]

func bridge_out(q: int, out: bool) -> void:
	var b: Array = bridges[q]
	if b[0].visible == out: return
	if out: b[0].visible = true; Sfx.play("beam", -10.0, 0.6); Sfx.play("unlock", -6.0, 0.8)
	var tw := create_tween()
	tw.tween_property(b[0], "scale:z", 1.0 if out else 0.001, 1.6 if out else 0.5)
	for cs in b[1]: cs.set_deferred("disabled", true)
	b[2].set_deferred("disabled", false)
	tw.tween_callback(func():
		if not out: b[0].visible = false; return
		for cs in b[1]: cs.set_deferred("disabled", false)
		b[2].set_deferred("disabled", true))
	Ground.beam_to(self, b[3], 1.3 if out else 0.0)

## Before anything moves: the bridges go in, and the pieces rise back to the middle of their gaps
func _stow() -> void:
	for q in 2: bridge_out(q, false)
	for k in [1, 2]: if is_instance_valid(pieces[k]): create_tween().tween_property(pieces[k], "position:y", 0.0, 0.5)

## Once all is still: what holds each piece, and whether a bridge can reach it
func _settle() -> void:
	if won: return
	for k in [1, 2]:
		var n = pieces[k]
		if not is_instance_valid(n) or n.get_meta("got"): continue
		var cell: Vector3i = CubeRules.goes[state[lost[k]]][lost[k]]; var links := []
		for side: Vector3i in SIDES:
			var j := _at(cell + side)
			if j >= 0: links.append([blocks[j], blocks[j].transform.affine_inverse() * ((Vector3(cell) + Vector3(side) * 0.52) * P)])
		n.set_meta("links", links)
		if cell.y == 0 and cell.z == 1 and cell.x != 0 and fitted > 0:
			bridge_out(0 if cell.x < 0 else 1, true)
			create_tween().tween_property(n, "position:y", HIGH + 1.5 - UP, 2.4).set_trans(Tween.TRANS_SINE)

## Which block is at a place now, or -1 if that is a gap, the middle, or outside
func _at(cell: Vector3i) -> int:
	for i in blocks.size():
		if CubeRules.goes[state[i]][i] == cell: return i if blocks[i].get_parent() == centre else -1
	return -1

# ---------------------------------------------------------------- the inside

func _inside() -> void:
	core = Node3D.new(); centre.add_child(core)
	Kit.ball(core, 9.0, Vector3.ZERO, Kit.mat(Color(0.55, 0.85, 1.0), 0.5, 0, 3.0))
	var brass := Kit.mat(Color(0.5, 0.33, 0.12), 0.35, 0.8)
	for k in 3:
		var t := TorusMesh.new(); t.inner_radius = 13.0 + k * 5.0; t.outer_radius = 15.0 + k * 5.0; t.rings = 48; t.ring_segments = 12
		Kit.shape(core, t, Vector3.ZERO, brass, null, Vector3(k * 1.1, 0, k * 0.7))
	Kit.lamp(core, Vector3.ZERO, Color(0.55, 0.82, 1.0), 9.0, 190.0)
	var c := CylinderMesh.new(); c.top_radius = 1.0; c.bottom_radius = 1.0; c.height = 1.0; c.radial_segments = 12; c.rings = 1; c.cap_top = false; c.cap_bottom = false
	ties = MultiMesh.new(); ties.transform_format = MultiMesh.TRANSFORM_3D; ties.mesh = c; ties.instance_count = 40; ties.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new(); mi.multimesh = ties; mi.material_override = ShaderMaterial.new(); mi.material_override.shader = load("res://head/beam.gdshader")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3.ONE * -200, Vector3.ONE * 400)
	centre.add_child(mi)

func _tie(n: int, a: Vector3, b: Vector3, r: float) -> int:
	var d := b - a
	if n >= ties.instance_count or d.length() < 0.5 or r < 0.02: return n
	var y := d.normalized(); var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.8 else Vector3.UP).normalized()
	ties.set_instance_transform(n, Transform3D(Basis(x * r, d, x.cross(y) * r), (a + b) * 0.5))
	return n + 1

## Draw every beam where its two ends are now
func _draw_ties() -> void:
	var n := 0
	for k in [1, 2]:
		if not is_instance_valid(pieces[k]) or pieces[k].get_meta("got"): continue
		var at: Vector3 = spots[k].position + pieces[k].position
		for l in pieces[k].get_meta("links"): n = _tie(n, l[0].transform * l[1], at, 0.55)
	if moving:
		for t in _ties:
			var late: int = 4 if _t / _long > 0.5 else 2
			if t[late] == null: continue
			n = _tie(n, t[0].transform * t[1], t[late].transform * t[late + 1], 1.5 * _open)
	ties.visible_instance_count = n

## The beams between a slice and what it is turning against. Half way, each lets go and catches the socket it is coming to.
func _tie_up(a: int, l: int, after: PackedByteArray) -> void:
	_ties = []
	var was := {}; var will := {}
	for i in blocks.size():
		if blocks[i].get_parent() != centre: continue
		was[CubeRules.goes[state[i]][i]] = i; will[CubeRules.goes[after[i]][i]] = i
	for i in blocks.size():
		var c: Vector3i = CubeRules.goes[state[i]][i]
		if c[a] != l or blocks[i].get_parent() != centre: continue
		for d in ([-l] if l != 0 else [-1, 1]):
			var step := Vector3i.ZERO; step[a] = d
			var mine: Vector3 = blocks[i].transform.affine_inverse() * ((Vector3(c) + Vector3(step) * 0.484) * P)
			var t := [blocks[i], mine]
			for s in [[c + step, was, state], [CubeRules.goes[after[i]][i] + step, will, after]]:
				var j: int = s[1].get(s[0], -1)
				if j >= 0: t.append_array([blocks[j], place(j).affine_inverse() * ((Vector3(s[0]) - Vector3(step) * 0.484) * P)])
				elif s[0] == Vector3i.ZERO: t.append_array([core, Vector3.ZERO])
				else: t.append_array([null, null])
			_ties.append(t)

# ---------------------------------------------------------------- the table

func _desk() -> void:
	var iron := Kit.stone(Color(0.36, 0.34, 0.33), 0.2, 0.55, 0.5, false, Vector2(1.5, 1.5), 0.05, 0.8)
	var col := StaticBody3D.new()
	col.position = DESK + Vector3(0, HIGH, 0); add_child(col)
	Kit.cyl(col, 5.0, 5.2, 4.0, Vector3(0, -2.0, 0), iron)
	desk = MapTable.make(col, Vector3.ZERO, 0.0, {"area": Vector3.ONE * 0.95, "tall": 0.3, "mid": 0.72, "wide": 0.0, "prompt": _prompt, "act": _use, "other": func(): return "the other way     [R] %s" % ("upright slices" if level else "level slices") if _can() else ""})
	small = Node3D.new(); small.scale = Vector3.ONE * SHOW; small.position.y = 0.72
	desk.table.add_child(small)
	var lines := Ground.shader("brain", {"wide": 2.6, "small_": 0.0})
	var dark := Kit.mat(Color(0.03, 0.035, 0.04), 0.6)
	var quad := PlaneMesh.new(); quad.size = Vector2.ONE * (B - 3.0)
	for i in blocks.size():
		var n := Node3D.new(); small.add_child(n); bits.append(n)
		Kit.box(n, Vector3.ONE * (B - 1.5), Vector3.ZERO, dark, false)
		n.visible = not i in lost
	for t in tiles:
		var mi := Ground.show(bits[t.block], quad, lines)
		mi.transform = Transform3D(frame(t.side), Vector3(t.side) * (B * 0.5 - 0.5))
		mi.set_instance_shader_parameter("cell", t.cell); mi.set_instance_shader_parameter("side", float(t.k)); mi.set_instance_shader_parameter("glow", 0.9)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.small = mi
	for i in lost:                                                        # a faint shape where each missing block goes
		var m := Kit.mat(Color(1.0, 0.55, 0.15, 0.22), 0.5, 0, 0.5); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var gh := Kit.box(small, Vector3.ONE * (B - 8.0), place(i).origin, m, false); ghosts.append(gh)
		if ghosts.size() > 1: Kit.ball(gh, 13.0, Vector3.ZERO, Kit.mat(Color(1.0, 0.6, 0.2), 0.5, 0, 2.0))          # there is a piece in this one
	for x: float in [-P, P]: Kit.box(small, Vector3(12, 5, 42), Vector3(x, -33, 130), Kit.mat(Ground.BLUE, 0.5, 0, 0.9), false)          # the bridges
	arrow = Node3D.new(); small.add_child(arrow)
	var am := Kit.mat(Color(0.9, 1.0, 1.0), 0.5, 0, 1.2)
	Kit.cyl(arrow, 0.0, 14.0, 24.0, Vector3(0, 26, 0), am, false); Kit.cyl(arrow, 5.0, 5.0, 20.0, Vector3(0, 6, 0), am, false)
	arrow.visible = false
	# and a small lever to put it back as it was
	Kit.cyl(col, 0.16, 0.24, 0.8, Vector3(1.7, 0.4, 0.5), iron)
	Kit.box(col, Vector3(0.07, 0.5, 0.07), Vector3(1.7, 1.0, 0.5), iron, false, Vector3(0, 0, -0.5))
	Kit.ball(col, 0.09, Vector3(1.82, 1.22, 0.5), Kit.mat(Ground.BLUE, 0.5, 0, 0.35))
	undo_ = Kit.use(col, Vector3(0.8, 1.5, 0.8), Vector3(1.72, 0.8, 0.5), func(): return "Put it back as it was" if not turned.is_empty() and not moving and not won and not busy else "", put_back)
	# a rail along the edge, open at the two bridges
	var n := 50; var step := 152.0 / n
	for q in n + 1:
		var x := -76.0 + q * step
		if absf(absf(x) - P) > 1.9: Kit.box(self, Vector3(0.2, 1.3, 0.2), Vector3(x, HIGH + 0.5, PIT + 1.2), iron, false)
	for r in [[-76.0, -P - 2.0], [-P + 2.0, P - 2.0], [P + 2.0, 76.0]]:
		Kit.box(self, Vector3(r[1] - r[0], 0.14, 0.16), Vector3((r[0] + r[1]) * 0.5, HIGH + 1.15, PIT + 1.2), iron, false)
		Kit.blocker(self, Vector3(r[1] - r[0], 5, 0.3), Vector3((r[0] + r[1]) * 0.5, HIGH + 2, PIT + 1.2))

## At the chin: where to go once the cloud has cleared, to look down over everything
func _lookout() -> void:
	var iron := Kit.stone(Color(0.30, 0.29, 0.28), 0.2, 0.55, 0.5, true, Vector2(2, 2), 0.05, 0.8)
	Kit.box(self, Vector3(8, 1.2, 18), Vector3(0, -0.55, LONG - 1.0), iron)
	for w in [[Vector3(0.07, 0.07, 11), Vector3(-3.9, 1.1, LONG + 2.5)], [Vector3(0.07, 0.07, 11), Vector3(3.9, 1.1, LONG + 2.5)], [Vector3(8, 0.07, 0.07), Vector3(0, 1.1, LONG + 7.9)]]:
		Kit.box(self, w[0], w[1], iron, false); Kit.blocker(self, Vector3(maxf(w[0].x, 0.3), 5, maxf(w[0].z, 0.3)), w[1])
	for p: Vector2 in [Vector2(-3.9, 0), Vector2(3.9, 0), Vector2(-3.9, 4), Vector2(3.9, 4), Vector2(-3.9, 7.9), Vector2(3.9, 7.9)]: Kit.box(self, Vector3(0.12, 1.1, 0.12), Vector3(p.x, 0.6, LONG + p.y), iron, false)
	chin = Ground.beacon(self, Vector3(0, 0, LONG), Ground.WHITE, 2.4)

func _can() -> bool: return fitted > 0 and not busy and not moving and not won and not aim().is_empty()
func _prompt() -> String:
	if moving or won or busy: return ""
	if not carried.is_empty(): return "Fit the piece"
	if fitted == 0: return "Three of its blocks are missing"
	return "Turn this slice" if not aim().is_empty() else ""
func _use(d: int) -> void:
	if moving or won or busy: return
	if not carried.is_empty(): _fit(); return
	if not _can(): return
	var a := aim()
	Sfx.play("unlock", -6.0)
	turn(a[0], a[1], a[2] * d)

## What is being looked at on the model: [axis, layer, which way is "up" or "to the right", a place and a direction for the arrow]
func aim() -> Array:
	var l := MapTable.line(small); var o: Vector3 = l[0]; var d: Vector3 = l[1]
	var near := -1e9; var on := -1; var away := 1e9
	for a in 3:
		if absf(d[a]) < 1e-5: continue
		var t0: float = (-signf(d[a]) * 105.0 - o[a]) / d[a]; var t1: float = (signf(d[a]) * 105.0 - o[a]) / d[a]
		if t0 > near: near = t0; on = a
		away = minf(away, t1)
	if on < 0 or near > away or near < 0.0: return []
	var p := o + d * near
	var axis_ := 0                                                     # which way the slice's axle runs
	if on == 1: axis_ = 2 if level else 0
	elif level: axis_ = 1
	else: axis_ = 2 if on == 0 else 0
	var layer := clampi(roundi(p[axis_] / B), -1, 1)
	var flat := Vector3(d.x, 0, d.z).normalized()
	var want := flat.cross(Vector3.UP) if level else (flat if on == 1 else Vector3.UP)          # to the right, away from you, or up
	var goes := CubeRules.axis(axis_).cross(p)
	var s := 1 if goes.dot(want) >= 0.0 else -1
	var normal := Vector3.ZERO; normal[on] = signf(p[on])
	var dir := (CubeRules.axis(axis_) * s).cross(normal)
	var mid := normal * 112.0 + CubeRules.axis(axis_) * layer * B + dir * 100.0
	return [axis_, layer, s, mid, dir, normal]

func _beams() -> void:
	if is_instance_valid(pieces[0]) and not pieces[0].get_meta("got"): Ground.beam_to(self, pieces[0].get_meta("beam"), 0.0 if won else 1.5)          # one already taken sees to its own
	for k in [1, 2]:
		for q in 2: if bridges[q][0].visible and is_instance_valid(pieces[k]) and pieces[k].get_meta("got") and absf(spots[k].position.x - bridges[q][0].get_parent().position.x) < 2.0: Ground.beam_to(self, bridges[q][3], 0.0)
	Ground.beam_to(self, desk.beam, 0.0 if won else (1.2 if not carried.is_empty() else (0.35 if fitted == 0 else 0.0)))

# ---------------------------------------------------------------- turning

func turn(a: int, l: int, d: int, long := LAST) -> void:
	if moving or won or busy: return
	_stow()
	moving = true; _t = 0.0; _long = long; _move = [a, l, d]
	_was = []; _cells = []
	for i in blocks.size(): _was.append(place(i)); _cells.append(CubeRules.goes[state[i]][i])
	var after := CubeRules.turn(state, a, l, d)
	_tie_up(a, l, after)
	state = after
	if long == LAST: turned.append(_move)
	Sfx.play("unlock", -8.0, 0.5); Sfx.play("groan", -2.0, 0.8); Sfx.play("rumble", -1.0, 0.8)
	player.shake(0.5)

## It parts, the slice goes round, and it slams shut
func _pose(u: float) -> void:
	_open = smoothstep(0.0, 0.17, u) * (1.0 - pow(clampf((u - 0.88) / 0.12, 0.0, 1.0), 2.0))
	var a: int = _move[0]; var l: int = _move[1]; var x := CubeRules.axis(a)
	var go := Transform3D(Basis(x, _move[2] * PI / 2 * lerpf(smoothstep(0.13, 0.88, u), clampf((u - 0.13) / 0.75, 0.0, 1.0), 0.15)))
	for i in blocks.size():
		var c: int = _cells[i][a]; var t: Transform3D = go * _was[i] if c == l else _was[i]
		if u >= 1.0: t = place(i)
		else: t.origin += x * OPEN * _open * (float(c) if l == 0 or c == l else 0.0)
		if blocks[i].get_parent() == centre: blocks[i].transform = t
		else: spots[lost.find(i)].position = t.origin

## Every turn so far, undone, the last first
func put_back() -> void:
	var list := turned.duplicate(); turned.clear()
	list.reverse(); _more = true
	for m in list:
		if m == list[-1]: _more = false
		turn(m[0], m[1], -m[2], clampf(8.0 / list.size(), 0.25, 1.5))
		while moving: await get_tree().physics_frame

func _physics_process(dt: float) -> void:
	var p := player.global_position
	if player.is_on_floor() and _pit(p.x, p.z) > 2.5 and _site(p.x, p.z) > 11.0 and p.y > -3.0: player.respawn = p + Vector3(0, 0.2, 0)
	_fly(dt)
	if not moving: return
	_t = minf(_t + dt, _long)
	_pose(_t / _long)
	if _t >= _long:
		moving = false; _open = 0.0
		Sfx.play("dock", 1.0 if _long == LAST else -8.0, 1.0); player.shake(0.8)
		if _long == LAST: _settle(); _judge()
		elif turned.is_empty() and not _more: _settle()

func _process(dt: float) -> void:
	_spin += dt * (0.9 * _open if moving else (0.25 if busy else 0.0)) * (_move[2] if moving else 1)
	works.set_shader_parameter("spin", _spin)
	core.rotation += Vector3(0.11, 0.3, 0.07) * dt * (1.0 + 5.0 * _open)
	for q in 3: core.get_child(q + 1).rotation.y += dt * (0.4 + 0.3 * q) * (1.0 + 3.0 * _open)
	_draw_ties()
	for k in 3: if ghosts[k].visible: ghosts[k].position = spots[k].position
	for i in bits.size():
		if bits[i].visible: bits[i].transform = blocks[i].transform if blocks[i].get_parent() == centre else place(i)
	var a: Array = aim() if desk.aimed() and _can() else []
	arrow.visible = not a.is_empty()
	var now: Array = a.slice(0, 2) if not moving else _move.slice(0, 2)
	if arrow.visible:
		arrow.position = a[3]
		arrow.basis = Basis((a[4] as Vector3).cross(a[5]), a[4], a[5])
	if now != _mark:
		_mark = now
		for t in tiles:
			var on: bool = not now.is_empty() and CubeRules.goes[state[t.block]][t.block][now[0]] == now[1]
			for m in [t.small, t.land, t.board]: m.set_instance_shader_parameter("mark", float(on))

func _unhandled_input(e: InputEvent) -> void:
	if HUD.blocking(): return
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] or e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_R:
		if desk.aimed() and fitted > 0:
			level = not level
			Sfx.play("blip", -12.0)

## Every time it gets nearer to right than it has ever been, more land falls away and the lines burn brighter
func _judge() -> void:
	var left := CubeRules.left(state)
	if left >= best or fitted < 3: return
	best = left
	Sfx.play("chime", -2.0, 0.7)
	_shed([1.0, 0.67, 0.34][left])
	_glow(); _light(7 - left)
	if left == 0: finish()
	elif left == 2: HUD.now("The land falls away where it starts to come right.", 4.0)

func _glow() -> void:
	var g: float = [2.2, 1.3, 0.8, 0.5][best]
	for t in tiles:
		for m in [t.board, t.land]:
			if is_instance_valid(m): create_tween().tween_method(func(v: float): if is_instance_valid(m): m.set_instance_shader_parameter("glow", v), m.get_instance_shader_parameter("glow") if m.get_instance_shader_parameter("glow") != null else 0.0, g, 2.0)

## Drop the land until this much of it has gone, the side facing you first
func _shed(part: float) -> void:
	var on := tiles.filter(func(t): return t.cover != null)
	var score := func(t) -> float: return -(blocks[t.block].basis * Vector3(t.side)).z + fmod(t.cell.x * 0.37 + t.cell.y * 0.71 + t.k * 0.29, 0.9)
	on.sort_custom(func(a, b): return score.call(a) < score.call(b))
	var n := int(ceil(tiles.size() * part)) - (tiles.size() - on.size())
	for q in n:
		var t: Dictionary = on[q]; var c: Node3D = t.cover
		t.cover = null; t.land.set_instance_shader_parameter("mark", 0.0); t.land = t.board
		var go: Vector3 = (centre.basis * blocks[t.block].basis * Vector3(t.side)).normalized()
		var wait := q * 1.6 / maxf(n, 1)
		get_tree().create_timer(wait, false).timeout.connect(func():
			var at := c.global_transform; c.reparent(self); c.global_transform = at
			if q % 5 == 0: Sfx.play("rumble", -6.0, 1.1)
			var out := Vector3(go.x, 0, go.z) * 11.0 + Vector3(sin(q * 2.4), 0, cos(q * 2.4)) * 3.0; var spin := Vector3(go.z, 0.3 * sin(q * 1.0), -go.x).normalized()
			var tw := create_tween()
			tw.tween_method(func(s: float): c.global_transform = Transform3D(Basis(spin, 0.05 * s * s) * at.basis, at.origin + go * minf(s * 3.0, 3.0) + out * s + Vector3(0, -11.0 * s * s, 0)), 0.0, 6.5, 6.5)
			tw.tween_callback(c.queue_free))

# ---------------------------------------------------------------- the end

## It turns the right way up if it has to, sinks into the skull, and everything wakes
func finish() -> void:
	if won: return
	won = true; best = 0; busy = true
	_beams(); _stow()
	_shed(1.0); _glow(); _light(7)
	await get_tree().create_timer(4.0, false).timeout
	var turned_: Basis = CubeRules.ways[state[-1]]
	if not turned_.is_equal_approx(Basis()):                               # clear of the skull first, as its corners stick out further this way
		var to := Quaternion(turned_.inverse())
		Sfx.play("groan", -2.0, 0.7); Sfx.play("rumble", 0.0, 0.7)
		var tw := create_tween()
		tw.tween_property(centre, "position:y", 205.0, 4.5).set_trans(Tween.TRANS_SINE)
		tw.tween_method(func(u: float): centre.basis = Basis(Quaternion().slerp(to, u)), 0.0, 1.0, 5.0).set_trans(Tween.TRANS_SINE)
		await tw.finished
	Sfx.play("rumble", 2.0, 0.6); Sfx.play("groan", 0.0, 0.5); player.shake(0.5)
	var down := create_tween()
	down.tween_property(centre, "position:y", -106.0, 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while down.is_running():
		_spin += get_process_delta_time() * 0.7
		await get_tree().process_frame
	Sfx.play("dock", 5.0, 0.7); Sfx.play("rumble", 2.0, 0.7); player.shake(1.3)
	var top := StaticBody3D.new(); add_child(top)                            # the top of it is a floor now
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(212, 4, 212); cs.shape = bs; cs.position.y = -2.0; top.add_child(cs)
	for q in arms.size():
		var arm: Node3D = arms[q][0]; arm.visible = true
		var tw := create_tween(); tw.tween_interval(0.9 + 0.12 * q)
		tw.tween_property(arm, "position:z", -PIT + 23.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(func(): arms[q][1].disabled = false; Sfx.play("clang", -7.0, 0.5 + 0.04 * (q % 3)); player.shake(0.3))
	await get_tree().create_timer(3.4, false).timeout
	vista.reveal(player, null, 0.0)
	await get_tree().create_timer(15.0, false).timeout
	Ground.beam_to(self, chin, 1.4)
	HUD.now("The cloud is going. Follow the line of light to the edge, and look down.", 7.0)

## For trying things out: F2 gives you every piece, F3 solves it.
func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or moving or won or busy: return
	if e.physical_keycode == KEY_F2: skip(1)
	elif e.physical_keycode == KEY_F3: skip(2)

func skip(n: int) -> void:
	for c in carried: c[1].queue_free()
	carried.clear(); _stow()
	for k in 3:
		if not ghosts[k].visible: continue
		for q in bodies:
			if q[0] == lost[k] and is_instance_valid(q[1]): q[1].queue_free()
		if is_instance_valid(pieces[k]): pieces[k].set_meta("got", true); pieces[k].queue_free()
		_home(k); sent += 1
	_beams()
	player.velocity = Vector3.ZERO
	player.global_position = DESK + Vector3(0, HIGH + 0.1, 2.6)
	if n < 2: return
	state = CubeRules.solved()
	for i in blocks.size(): blocks[i].transform = place(i)
	finish()
