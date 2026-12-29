class_name Works extends Node3D
## The tower with the high door, the long passage, and the Deep Works under the workshop.
const Y := -44.0
const TX := -98.0
const TZ := -110.0
const DOOR := 33.4
const WELL := 1.7                    # half the width of the light well in the ceiling
const ORDER := [2, 0, 3, 1]          # which line hangs on which hook, left to right

var g
var shaft: Lift
var hooks: Array = []                # per line: {node, cable, home, anchor}
var held := -1
var drum: Node3D
var great: Array = []
var lights: Array = []
var pedestal: Node3D
var core_piece: Node3D
var gate: Node3D
var gate_block: StaticBody3D
var spin := 0.0
var hall_lamps: Array = []
var spot: SpotLight3D
var shaft_of_light: MeshInstance3D
var shutters: Array = []
var well_glow: StandardMaterial3D
var runs: Array = []                 # per socket: the cable on the floor, from it to the plate

static func build(game: Node3D) -> Works:
	var w := Works.new()
	w.g = game
	game.add_child(w)
	w._tower()
	w._passage()
	w._hall()
	w.process_priority = 10          # after the player has moved
	return w

## Is this place inside the rooms below ground? Depth alone is not enough: someone falling off the valley gets just as low.
static func holds(p: Vector3) -> bool:
	if p.y > 5.0 or p.y < -60.0: return false
	if absf(p.x) < 34 and p.z > -20 and p.y < -8 or p.z > 80 and absf(p.x - 5) < 3 or absf(p.x - TX) < 5 and absf(p.z - TZ) < 5: return true
	if p.y > -30.0: return false
	var q := Vector2(p.x, p.z)
	return Rect2(-41, -25, 82, 116).has_point(q) or Rect2(TX - 9, TZ - 7, 23, 30).has_point(q) \
		or q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2(TX, -101), Vector2(-14, -17))) < 7.0

func _tower() -> void:
	var l := []
	var y0 := -52.0
	var y1 := 47.0
	var W := func(ax, ay, az, bx, by, bz): l.append([Vector3(absf(bx - ax), absf(by - ay), absf(bz - az)), Vector3(ax + bx, ay + by, az + bz) / 2])
	W.call(TX - 7, y0, TZ - 7, TX + 7, y1, TZ - 3)                     # north
	W.call(TX - 7, y0, TZ - 3, TX - 3, y1, TZ + 3)                     # west
	W.call(TX - 7, Y + 4, TZ + 3, TX + 7, y1, TZ + 7)                  # south, above the way out
	W.call(TX - 7, y0, TZ + 3, TX - 1.8, Y + 4, TZ + 7); W.call(TX + 1.8, y0, TZ + 3, TX + 7, Y + 4, TZ + 7)
	W.call(TX + 3, y0, TZ - 3, TX + 7, DOOR, TZ + 3)                   # east, below and above the door
	W.call(TX + 3, DOOR + 3.6, TZ - 3, TX + 7, y1, TZ + 3)
	W.call(TX + 3, DOOR, TZ - 3, TX + 7, DOOR + 3.6, TZ - 1.8); W.call(TX + 3, DOOR, TZ + 1.8, TX + 7, DOOR + 3.6, TZ + 3)
	W.call(TX + 6.8, DOOR - 0.8, TZ - 2.2, TX + 12.2, DOOR, TZ + 2.2)  # doorstep
	W.call(TX - 8, y1, TZ - 8, TX + 8, y1 + 1.4, TZ + 8)
	W.call(TX - 7, y0, TZ - 7, TX + 7, Y - 0.5, TZ + 7)
	for k in 6: W.call(TX - 7.4, -20 + k * 11, TZ - 7.4, TX + 7.4, -19.2 + k * 11, TZ - 3)
	g.real.blocks(self, "tower", l)
	g.real.built(self, "towerskin", func(q: Mason): q.shaft(DOOR), 41).position = Vector3(TX, 0, TZ)
	var amber := Color(1.0, 0.7, 0.36)
	Kit.lamp(self, Vector3(TX + 8, DOOR + 4.4, TZ), amber, 4.0, 16.0)
	Kit.box(self, Vector3(0.5, 0.3, 2.6), Vector3(TX + 7.2, DOOR + 4.0, TZ), Kit.mat(amber, 1, 0, 5.0), false)
	for k in 7: Kit.lamp(self, Vector3(TX - 2.6, DOOR - 6 - k * 11, TZ - 2.6), amber, 1.2, 10.0)
	shaft = Lift.make(self, Vector3(TX, 0, TZ), 6.0, Y, DOOR, Vector3(0, 0, 1), Vector3(1, 0, 0), true, Valley.iron, [Vector3(TX + 2.15, Y, TZ + 7.75), Vector3(TX + 7.7, DOOR, TZ + 1.85)])

func _passage() -> void:
	var m := Valley.masonry
	var l := []
	# landing at the foot of the shaft
	var cx := TX
	var cz := -101.0
	var W := func(ax, ay, az, bx, by, bz, mm = m): l.append([Vector3(absf(bx - ax), absf(by - ay), absf(bz - az)), Vector3(ax + bx, ay + by, az + bz) / 2, Vector3.ZERO, mm])
	W.call(cx - 8, Y - 1, -107, cx + 12, Y, cz + 12)
	W.call(cx - 8, Y + 4.4, -103, cx + 12, Y + 6, cz + 12)
	W.call(cx - 8, Y, -104, cx - 6, Y + 4.4, cz + 6); W.call(cx - 8, Y, cz + 6, cx + 1.7, Y + 4.4, cz + 8)
	W.call(cx + 6, Y, -104, cx + 8, Y + 4.4, cz + 1.7); W.call(cx + 1.6, Y, -104.5, cx + 8, Y + 4.4, -102.9); W.call(cx - 8, Y, -104.5, cx - 1.6, Y + 4.4, -102.9)
	g.real.blocks(self, "landing", l)
	Kit.lamp(self, Vector3(cx, Y + 3.4, cz), Color(1, 0.75, 0.48), 4.5, 15.0)
	Kit.ball(self, 0.16, Vector3(cx, Y + 3.7, cz), Kit.mat(Color(1, 0.72, 0.4), 1, 0, 4.0))
	# the passage itself, laid along its own -z
	var n := Node3D.new()
	n.position = Vector3(cx, Y, cz)
	n.basis = Basis.looking_at(Vector3(1, 0, 1).normalized())
	add_child(n)
	var p := []
	var a := 5.4
	var b := 115.0
	var mid := -(a + b) / 2
	var len := b - a
	var on := 3.5                 # floor and roof run on into the hall wall, so there is no gap at the join
	p.append([Vector3(9, 1, len + on), Vector3(0, -0.5, mid - on / 2)])
	p.append([Vector3(9, 1.5, len + on), Vector3(0, 5.0, mid - on / 2)])
	for s in [-1.0, 1.0]: p.append([Vector3(2, 6, len + (3.2 if s < 0 else 0.0)), Vector3(3.5 * s, 2, mid - (1.6 if s < 0 else 0.0))])
	for k in 14:
		var z := -a - 4 - k * 8.0
		for s in [-1.0, 1.0]: p.append([Vector3(0.7, 4.4, 0.9), Vector3(2.4 * s, 2.1, z), Vector3.ZERO, Valley.pale])
		p.append([Vector3(5, 0.6, 0.9), Vector3(0, 4.05, z), Vector3.ZERO, Valley.pale])
	g.real.blocks(n, "passage", p)
	_pipes(n, -7.2, -111.3)
	for s in [-1.0, 1.0]: Kit.ball(n, 0.17, Vector3(2.0 * s, 3.3, -a - 3.2), Kit.mat(Color(1, 0.72, 0.4), 1, 0, 5.0))      # the way in, plain to see
	Kit.lamp(n, Vector3(0, 3.2, -a - 2.6), Color(1, 0.72, 0.42), 4.0, 14.0)
	for k in 10:
		var z := -a - 12 - k * 11.0
		Kit.ball(n, 0.13, Vector3(2.1, 3.1, z), Kit.mat(Color(1, 0.72, 0.4), 1, 0, 3.0))
		Kit.lamp(n, Vector3(1.4, 3.0, z), Color(1, 0.74, 0.46), 2.6, 12.0)

## Four pipes along the left wall of the passage. Each turns into the wall at both ends, through a plate bolted to the stone.
func _pipes(n: Node3D, z0: float, z1: float) -> void:
	const X := -1.65
	const WALL := -2.5
	const BEND := 0.5
	var b := Batch.new()
	var side := Vector3(0, 0, PI / 2)
	var bolt := Kit.mat(Color(0.34, 0.29, 0.24), 0.5, 0.75)
	for k in 4:
		var y := 3.4 - k * 0.62
		var q := PackedVector3Array([Vector3(WALL - 0.2, y, z0)])
		for i in 9:
			var a := i * PI / 16
			q.append(Vector3(X - BEND + sin(a) * BEND, y, z0 - BEND + cos(a) * BEND))
		for i in 9:
			var a := i * PI / 16
			q.append(Vector3(X - BEND + cos(a) * BEND, y, z1 + BEND - sin(a) * BEND))
		q.append(Vector3(WALL - 0.2, y, z1))
		b.add(Kit.tube(q, 0.24, 28), Transform3D(), Valley.iron)
		for z in [z0, z1]:
			b.cyl(0.29, 0.29, 0.16, Vector3(WALL + 0.17, y, z), Valley.iron, side, 28)           # where it goes in
			for j in 6: b.cyl(0.032, 0.032, 0.05, Vector3(WALL + 0.26, y + cos(j * TAU / 6) * 0.265, z + sin(j * TAU / 6) * 0.265), bolt, side, 6)
		for z in [z0 - BEND - 0.06, z1 + BEND + 0.06]: b.cyl(0.285, 0.285, 0.12, Vector3(X, y, z), Valley.iron, Vector3(PI / 2, 0, 0), 28)
		for j in 6: b.cyl(0.285, 0.285, 0.2, Vector3(X, y, -21.4 - j * 16.0), Valley.iron, Vector3(PI / 2, 0, 0), 28)      # joints
	for z in [z0, z1]:
		b.box(Vector3(0.12, 2.66, 0.86), Vector3(WALL + 0.05, 2.47, z), Valley.iron)
		for y in [1.24, 3.7]:
			for s in [-1.0, 1.0]: b.cyl(0.05, 0.05, 0.06, Vector3(WALL + 0.13, y, z + 0.34 * s), bolt, side, 6)
	for k in 13: b.box(Vector3(0.26, 2.3, 0.14), Vector3(-1.97, 2.47, -9.4 - k * 8.0), Valley.iron)         # held off each pillar
	Kit.shape(n, b.commit(), Vector3.ZERO, null)

## The end of a line: a clamp round the cable and a forged hook. The hook faces +z, with its bowl round (0, 0, 0.35).
func _hook(p: Node3D) -> void:
	var steel := Kit.mat(Color(0.33, 0.31, 0.29), 0.42, 0.85)
	var bronze := Kit.mat(Color(0.42, 0.29, 0.16), 0.45, 0.85)
	var along := Vector3(PI / 2, 0, 0)
	var b := Batch.new()
	b.cyl(0.1, 0.085, 0.26, Vector3(0, 0, -0.17), steel, along, 20)
	for z in [-0.27, -0.17, -0.07]: b.cyl(0.115, 0.115, 0.035, Vector3(0, 0, z), bronze, along, 20)
	b.cyl(0.06, 0.1, 0.07, Vector3(0, 0, -0.01), steel, along, 20)
	var q := PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0.01, 0.08), Vector3(0, 0.05, 0.16)])
	var r := [0.045, 0.045, 0.046]
	for i in 17:
		var a := deg_to_rad(145.0 - i * 18.0)
		q.append(Vector3(0, sin(a), cos(a)) * 0.135 + Vector3(0, 0, 0.35))
		r.append(0.046 if i < 11 else lerpf(0.046, 0.022, (i - 10) / 6.0))
	q.append(Vector3(0, -0.13, 0.19)); r.append(0.016)            # the tip turns out a little
	b.add(Kit.tube(q, r, 16), Transform3D(), steel)
	Kit.shape(p, b.commit(), Vector3.ZERO, null)

## Two cheeks and a bar for a hook to go round. The bar lies along x at the origin; the cheeks run from it to `foot`.
func _bar(b: Batch, xf: Transform3D, foot: Vector3) -> void:
	var steel := Kit.mat(Color(0.4, 0.37, 0.33), 0.35, 0.85)
	b.add(Kit.tube(PackedVector3Array([xf * Vector3(-0.27, 0, 0), xf * Vector3(0.27, 0, 0)]), 0.05, 16), Transform3D(), steel)
	for s in [-1.0, 1.0]:
		var size := foot.abs() + Vector3(0.06, 0.2, 0.2)
		size.x = 0.06
		var bm := BoxMesh.new()
		bm.size = size
		b.add(bm, xf * Transform3D(Basis(), foot / 2 + Vector3(0.2 * s, 0, 0)), Valley.iron)
		b.add(Kit.tube(PackedVector3Array([xf * Vector3(0.23 * s, 0, 0), xf * Vector3(0.285 * s, 0, 0)]), 0.085, 6), Transform3D(), steel)

func _mark(p: Node3D, i: int, m: Material) -> void:
	var B := func(w: float, h: float, x: float, y: float, r := 0.0): Kit.box(p, Vector3(w, h, 0.05), Vector3(x, y, 0), m, false, Vector3(0, 0, r))
	match i:
		0: B.call(0.44, 0.7, 0, -0.05); B.call(0.14, 0.24, -0.15, 0.42); B.call(0.12, 0.12, 0.14, 0.36)
		1: B.call(0.14, 0.72, -0.26, -0.05); B.call(0.14, 0.72, 0.26, -0.05); B.call(0.74, 0.16, 0, 0.36)
		2: B.call(0.12, 0.45, 0, -0.2); B.call(0.7, 0.2, 0, 0.1); B.call(0.5, 0.2, 0, 0.28); B.call(0.28, 0.16, 0, 0.44)
		3: B.call(0.17, 0.8, -0.19, 0, 0.05); B.call(0.17, 0.86, 0.19, 0.03, -0.05)

func _socket(i: int) -> Vector3: return Vector3([-9.0, -3.0, 3.0, 9.0][i], Y + 1.55, 13.0)

func _hall() -> void:
	var l := []
	var W := func(ax, ay, az, bx, by, bz, mm = Valley.masonry): l.append([Vector3(absf(bx - ax), absf(by - ay), absf(bz - az)), Vector3(ax + bx, ay + by, az + bz) / 2, Vector3.ZERO, mm])
	var top := -10.0
	W.call(-36, Y - 2, -20, 36, Y, 56)
	# the ceiling, with a square well in it above the plate
	W.call(-36, top, -20, -WELL, top + 3, 56, Valley.iron); W.call(WELL, top, -20, 36, top + 3, 56, Valley.iron)
	W.call(-WELL, top, -20, WELL, top + 3, 6 - WELL, Valley.iron); W.call(-WELL, top, 6 + WELL, WELL, top + 3, 56, Valley.iron)
	W.call(-40, Y - 2, -20, -34, top, 56); W.call(34, Y - 2, -20, 40, top, 56)
	W.call(-36, Y, -20, -21.5, top, -14); W.call(-6.5, Y, -20, 36, top, -14); W.call(-21.5, Y + 5, -20, -6.5, top, -14)
	W.call(-12.6, Y - 2, -24, -5.5, Y + 7, -19.8)          # shuts the corner where the passage comes in at a slant
	W.call(-36, Y, 54, 3, top, 60); W.call(7, Y, 54, 36, top, 60); W.call(3, Y + 4, 54, 7, top, 60)
	for x in [-27.0, 27.0]:
		for z in [0.0, 18.0, 36.0]:
			W.call(x - 2.2, Y, z - 2.2, x + 2.2, top, z + 2.2, Valley.pale)
			W.call(x - 3.2, Y, z - 3.2, x + 3.2, Y + 1.6, z + 3.2)
			W.call(x - 3.4, top - 3, z - 3.4, x + 3.4, top, z + 3.4)
	for z in [0.0, 18.0, 36.0]: W.call(-34, top - 2.6, z - 1.6, 34, top, z + 1.6, Valley.iron)
	# drum cradle
	for s in [-1.0, 1.0]:
		W.call(19 * s, Y, 27, 22.5 * s, Y + 13, 39, Valley.masonry)
		W.call(19 * s, Y + 13, 29.5, 22.5 * s, Y + 19, 36.5, Valley.iron)
	# the way to the lift
	W.call(1, Y - 1, 56, 9, Y, 90); W.call(1, Y + 4, 56, 9, Y + 5.4, 83.6)
	W.call(1, Y, 60, 3, Y + 4, 84); W.call(7, Y, 60, 9, Y + 4, 84)
	W.call(1, Y, 84, 3, 13.8, 90); W.call(7, Y, 84, 9, 13.8, 90); W.call(3, Y, 88, 7, 13.8, 90); W.call(1, Y + 4, 82, 9, 13.8, 84)
	g.real.blocks(self, "hall", l)

	drum = Node3D.new()
	drum.position = Vector3(0, Y + 16, 33)
	add_child(drum)
	var b := Batch.new()
	b.cyl(9.5, 9.5, 36, Vector3.ZERO, Valley.iron, Vector3(0, 0, PI / 2), 64)
	for x in [-18.0, -9.0, 0.0, 9.0, 18.0]: b.cyl(11.2, 11.2, 1.1, Vector3(x, 0, 0), Valley.masonry, Vector3(0, 0, PI / 2), 64)
	for k in 20:
		var a := k * TAU / 20
		b.box(Vector3(36, 0.9, 1.3), Vector3(0, cos(a) * 9.6, sin(a) * 9.6), Valley.iron, Vector3(a, 0, 0))
	# rope wound on between the hoops, teeth on the outer hoops
	for x in [-13.5, -4.5, 4.5, 13.5]:
		for k in 9:
			var tm := TorusMesh.new()
			tm.inner_radius = 9.75; tm.outer_radius = 10.6; tm.rings = 64; tm.ring_segments = 8
			b.add(tm, Transform3D(Basis.from_euler(Vector3(0, 0, PI / 2)), Vector3(x + (k - 4) * 0.8, 0, 0)), Valley.iron)
	for x in [-18.0, 18.0]:
		for k in 56:
			var a := k * TAU / 56
			b.box(Vector3(1.0, 0.7, 0.62), Vector3(x, cos(a) * 11.4, sin(a) * 11.4), Valley.iron, Vector3(a, 0, 0))
	b.cyl(2.4, 2.4, 46, Vector3.ZERO, Valley.iron, Vector3(0, 0, PI / 2), 32)
	Kit.shape(drum, b.commit(), Vector3.ZERO, null)
	Kit.cyl(self, 11, 11, 36, drum.position, null, true, Vector3(0, 0, PI / 2)).visible = false

	var amber := Color(1.0, 0.68, 0.34)
	for i in 4:
		# the great cables, slack until their line is home
		var gc := MeshInstance3D.new()
		gc.material_override = Valley.iron
		add_child(gc)
		great.append(gc)
		_great(i, 0.0)
		# a socket on its own plinth in front of the drum
		var s := _socket(i)
		Kit.box(self, Vector3(1.5, 1.2, 1.1), Vector3(s.x, Y + 0.6, s.z + 0.3), Valley.masonry)
		var gm := Kit.mat(Color(0.3, 0.16, 0.06), 0.15)                 # dark glass until its line is home
		gm.emission_enabled = true; gm.emission = amber; gm.emission_energy_multiplier = 0.0
		_receiver(s, gm)
		_gland(Vector3(great_x(i), Y + 27, -14), gm)
		# a cable over the floor from each socket to the plate: it lights with its line
		var rim := (Vector3(s.x, 0, 12.4) - Vector3(0, 0, 6.0)).normalized() * 1.62 + Vector3(0, Y + 0.1, 6.0)
		var way := Vector3(rim.x - s.x, 0, rim.z - 12.3)
		var off := way.cross(Vector3.UP).normalized() * (0.55 if i % 2 else -0.55)
		var run := Cable.add(self, 0.085)
		var from := Vector3(s.x, Y + 0.09, 12.25)
		var q := [Vector3(s.x, Y + 0.72, 12.72), Vector3(s.x, Y + 0.68, 12.52), Vector3(s.x, Y + 0.35, 12.44), from, from + way * 0.3 + off, from + way * 0.68 - off * 0.7, rim]
		run.lay(Cable.through(q))
		runs.append(run)
		for u in [0.3, 0.68]:         # held down by iron staples
			var at: Vector3 = from + way * u + (off if u < 0.5 else -off * 0.7)
			var st := Kit.box(self, Vector3(0.34, 0.1, 0.09), Vector3(at.x, Y + 0.16, at.z), Valley.iron, false)
			st.rotation.y = atan2(way.x, way.z)
		lights.append([gm, Kit.lamp(self, s + Vector3(0, 1.2, -1.2), amber, 0.0, 7.0)])
		Kit.use(self, Vector3(1.8, 2.0, 1.6), s, g.socket_prompt.bind(i), g.socket_use.bind(i))
	for q in [["WEST", -11.6], ["EAST", 11.6]]:
		Kit.box(self, Vector3(1.9, 1.7, 0.3), Vector3(q[1], Y + 0.85, 13.2), Valley.pale)
		Kit.text(self, q[0], Vector3(q[1], Y + 1.1, 13.03), Vector3(0, PI, 0), 0.0075, Color(0.18, 0.13, 0.08))
	# four loose lines on the east wall, in sight of the way in
	for k in 4:
		var i: int = ORDER[k]
		var z := 3.9 + k * 3.4
		var home := Vector3(33.0, Y + 1.5, z + 0.7)          # the line hangs beside its sign, not across it
		Kit.box(self, Vector3(0.3, 3.8, 2.7), Vector3(33.9, Y + 2.1, z), Valley.iron)
		var pl := Node3D.new()
		pl.position = Vector3(33.7, Y + 3.0, z - 0.4)
		pl.rotation.y = -PI / 2
		pl.scale = Vector3.ONE * 1.5
		add_child(pl)
		_mark(pl, i, Kit.mat(amber, 1, 0, 2.6))
		Kit.lamp(self, Vector3(32.0, Y + 3.0, z), amber, 1.8, 7.0)
		var hk := Node3D.new()
		add_child(hk)
		hk.position = home
		hk.rotation.y = PI / 2
		_hook(hk)
		var peg := Batch.new()                                  # and what it hangs from
		_bar(peg, Transform3D(Basis(Vector3.UP, PI / 2), home + Vector3(0.35, 0, 0)), Vector3(0, 0, 0.36))
		Kit.shape(self, peg.commit(), Vector3.ZERO, null)
		var c := Cable.add(self, 0.07)
		var wound := Cable.material(0.07, TAU * 0.6, false)
		hooks.append({"id": i, "node": hk, "cable": c, "wound": wound, "home": home, "anchor": Vector3(32.75 - 0.62, Y + 6.3, z + 0.6), "spool": _spool(Vector3(32.75, Y + 6.3, z), wound), "bow": home, "hold": Transform3D()})
		Kit.use(self, Vector3(1.6, 2.6, 2.6), Vector3(33.2, Y + 1.7, z), g.hook_prompt.bind(i), g.hook_use.bind(i))
	# where the centre piece comes up
	pedestal = Node3D.new()
	pedestal.position = Vector3(0, Y - 1.4, 6.0)
	add_child(pedestal)
	Kit.cyl(pedestal, 0.55, 0.7, 1.2, Vector3(0, 0.6, 0), Valley.pale)
	Kit.cyl(self, 1.5, 1.6, 0.12, Vector3(0, Y + 0.04, 6), Valley.iron, false)
	core_piece = g.out.piece("core")
	core_piece.position = Vector3(0, 1.42, 0.0)
	core_piece.rotation.x = 0.5; core_piece.scale = Vector3.ONE * 1.9
	pedestal.add_child(core_piece)
	Kit.lamp(pedestal, Vector3(0, 2.2, 0), Color(1, 0.85, 0.6), 2.0, 5.0)
	# the light comes down a well in the ceiling, behind two iron shutters
	var up := -10.0
	well_glow = Kit.mat(Color(1, 0.9, 0.7), 1, 0, 0.001)
	Kit.box(self, Vector3(WELL * 2 + 0.2, 0.2, WELL * 2 + 0.2), Vector3(0, up + 2.95, 6), well_glow, false).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 4:
		var d := Vector3(1, 0, 0).rotated(Vector3.UP, k * PI / 2)
		Kit.box(self, Vector3(0.5, 0.7, WELL * 2 + 1.0 - 0.02 * (k % 2)), Vector3(0, up - 0.2, 6) + d * (WELL + 0.25), Valley.iron, false, Vector3(0, k * PI / 2, 0))
	for k in [-1.0, 1.0]:
		var leaf := Kit.box(self, Vector3(WELL + 0.02, 0.16, WELL * 2 + 0.6), Vector3(k * WELL * 0.5, up - 0.66, 6), Valley.iron, false)
		for r in [-1.0, 1.0]: Kit.box(self, Vector3(WELL * 4 + 1.6, 0.14, 0.14), Vector3(0, up - 0.81 - 0.02 * k, 6 + r * (WELL + 0.42)), Valley.iron, false)
		shutters.append([leaf, k])
	spot = SpotLight3D.new()
	spot.position = Vector3(0, up + 2.6, 6); spot.rotation.x = -PI / 2
	spot.spot_range = 60; spot.spot_angle = 3.7; spot.light_color = Color(1, 0.88, 0.66); spot.light_energy = 0.0; spot.shadow_enabled = true
	add_child(spot)
	var beam := ShaderMaterial.new()
	beam.shader = load("res://act_one/places/beam.gdshader")
	beam.set_shader_parameter("power", 0.0); beam.set_shader_parameter("tall", up + 2.8 - Y)
	shaft_of_light = Kit.cyl(self, 1.0, 2.2, up + 2.8 - Y, Vector3(0, (up + 2.8 + Y) / 2, 6), beam, false) as MeshInstance3D
	shaft_of_light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Kit.compass(self, Vector3(-10.5, Y + 0.03, -7.5), 1.5)
	Kit.use(pedestal, Vector3(1.2, 1.0, 1.2), Vector3(0, 1.3, 0), func(): return "Take the centre piece" if Save.s.core == 1 and not g.busy else "", g.take_core)

	for q in [[-20, -4], [20, 6], [-20, 22], [20, 26], [-20, 46], [20, 48]]:
		hall_lamps.append(Kit.lamp(self, Vector3(q[0] - 1.4 * signf(q[0]), Y + 5, q[1]), amber, 7.5, 28.0))
		Kit.box(self, Vector3(0.5, 1.2, 0.5), Vector3(q[0], Y + 5, q[1]), Kit.mat(amber, 1, 0, 4.0), false)
		Kit.box(self, Vector3(0.12, 28, 0.12), Vector3(q[0], Y + 19.5, q[1]), Valley.iron, false)
	Kit.lamp(self, Vector3(0, -15, 8), Color(0.55, 0.7, 0.9), 13.0, 50.0)
	Kit.lamp(self, Vector3(0, -15, 46), Color(0.55, 0.7, 0.9), 9.0, 44.0)
	Kit.lamp(self, Vector3(5, Y + 3.2, 70), amber, 1.6, 12.0)
	Kit.note(self, Vector3(-4.6, Y + 1.7, -13.9), 0.0, "CHALKED ON THE WALL IN NARROW SLANTING WRITING", "The drum takes its lines in the order the ridges lie.\n\nIt spits out any that are wrong. You'll hear it when one is right. So will everyone.")
	Kit.note(self, Vector3(-3.0, Y + 1.5, 7.0), PI + 0.5, "NARROW SLANTING WRITING, PRESSED HARD", "Leave the centre piece where it is.\n\nI have seen what finishing does.")
	Kit.box(self, Vector3(0.08, 1.6, 0.08), Vector3(-3.0, Y + 0.8, 7.08), Valley.iron, false)
	gate = Kit.box(self, Vector3(4, 4, 0.3), Vector3(5, Y + 2, 54.4), Valley.iron, false)
	gate_block = Kit.blocker(self, Vector3(4, 4, 0.5), Vector3(5, Y + 2, 54.4))
	g.shop.lift = Lift.make(self, Vector3(5, 0, 86), 4.0, Y, Workshop.CELLAR, Vector3(0, 0, -1), Vector3(0, 0, -1), true, Valley.iron, [Vector3(3.5, Y, 82.9), Vector3(3.5, Workshop.CELLAR, 82.9)])
	g.shop.lift.powered = false

## The hall dims and one light finds the plate in the floor, so nobody misses what rises there.
func beacon(on: bool, now := false) -> void:
	var tw := create_tween().set_parallel()
	var t := 0.01 if now else 1.6
	tw.tween_property(spot, "light_energy", 52.0 if on else 0.0, t)
	tw.tween_property(well_glow, "emission_energy_multiplier", 7.0 if on else 0.001, t)
	for q in shutters: tw.tween_property(q[0], "position:x", q[1] * WELL * (1.56 if on else 0.5), t).set_trans(Tween.TRANS_SINE)
	tw.tween_property(shaft_of_light.material_override, "shader_parameter/power", 0.9 if on else 0.0, t)
	for l in hall_lamps: tw.tween_property(l, "light_energy", 2.2 if on else 7.5, t)

## A wound spool on brackets, high on the wall. Returns the part that turns.
func _spool(at: Vector3, wound: Material) -> Node3D:
	var wood := Kit.stone(Color(0.32, 0.22, 0.15), 0.9, 0.7, 0.0, false, Vector2.ZERO, 0.02, 0.9)
	for s in [-1.0, 1.0]:
		Kit.box(self, Vector3(1.9, 0.2, 0.18), at + Vector3(0.55, 0, 1.0 * s), Valley.iron, false)
		Kit.box(self, Vector3(1.7, 0.16, 0.16), at + Vector3(0.75, -0.62, 1.0 * s), Valley.iron, false, Vector3(0, 0, 0.75))
	var n := Node3D.new()
	n.position = at
	add_child(n)
	var b := Batch.new()
	var ax := Vector3(PI / 2, 0, 0)
	b.cyl(0.09, 0.09, 2.2, Vector3.ZERO, Valley.iron, ax, 12)
	b.cyl(0.42, 0.42, 1.5, Vector3.ZERO, wood, ax, 20)
	for s in [-1.0, 1.0]:
		b.cyl(0.95, 0.95, 0.12, Vector3(0, 0, 0.78 * s), wood, ax, 28)
		b.cyl(0.98, 0.98, 0.06, Vector3(0, 0, 0.86 * s), Valley.iron, ax, 28)
		for k in 6: b.box(Vector3(0.12, 1.7, 0.05), Vector3(0, 0, 0.90 * s), Valley.iron, Vector3(0, 0, k * PI / 6))
	for q in [[0.50, 10], [0.62, 9]]:
		for k in q[1]:
			var tm := TorusMesh.new()
			tm.inner_radius = q[0] - 0.07; tm.outer_radius = q[0] + 0.07; tm.rings = 28; tm.ring_segments = 8
			b.add(tm, Transform3D(Basis.from_euler(ax), Vector3(0, 0, (k - (q[1] - 1) / 2.0) * 0.143)), wound)
	Kit.shape(n, b.commit(), Vector3.ZERO, null)
	return n

## What a line hooks on to: a bar between two cheeks on an iron bed, a round housing behind it, and a lamp that lights when it is right.
func _receiver(s: Vector3, glass: Material) -> void:
	var bronze := Kit.mat(Color(0.42, 0.29, 0.16), 0.45, 0.85)
	var along := Vector3(PI / 2, 0, 0)
	var top := Vector3(s.x, Y + 1.2, s.z)
	var b := Batch.new()
	b.box(Vector3(1.24, 0.1, 0.94), top + Vector3(0, 0.03, 0.32), Valley.iron)
	for x in [-0.53, 0.53]:
		for z in [-0.06, 0.70]: b.cyl(0.04, 0.04, 0.05, top + Vector3(x, 0.1, z), bronze, Vector3.ZERO, 6)
	_bar(b, Transform3D(Basis(), s), Vector3(0, -0.3, 0))
	b.box(Vector3(0.46, 0.14, 0.24), top + Vector3(0, 0.12, 0.24), Valley.iron)
	b.cyl(0.27, 0.27, 0.42, s + Vector3(0, 0.02, 0.5), Valley.iron, along, 32)
	for z in [0.31, 0.68]: b.cyl(0.31, 0.31, 0.07, s + Vector3(0, 0.02, z), bronze, along, 32)
	for k in 8: b.cyl(0.025, 0.025, 0.04, s + Vector3(cos(k * TAU / 8) * 0.23, 0.02 + sin(k * TAU / 8) * 0.23, 0.26), bronze, along, 6)
	# the lamp, in its cage
	var l := s + Vector3(0, 0.31, 0.5)
	b.cyl(0.13, 0.15, 0.08, l, bronze, Vector3.ZERO, 20)
	b.cyl(0.075, 0.09, 0.24, l + Vector3(0, 0.15, 0), glass, Vector3.ZERO, 20)
	for k in 4: b.cyl(0.011, 0.011, 0.27, l + Vector3(cos(k * TAU / 4 + 0.78) * 0.115, 0.16, sin(k * TAU / 4 + 0.78) * 0.115), bronze, Vector3.ZERO, 6)
	b.cyl(0.13, 0.13, 0.03, l + Vector3(0, 0.30, 0), bronze, Vector3.ZERO, 20)
	# where the cable to the plate comes out
	b.cyl(0.2, 0.2, 0.06, Vector3(s.x, Y + 0.72, 12.72), Valley.iron, along, 24)
	b.cyl(0.115, 0.14, 0.12, Vector3(s.x, Y + 0.72, 12.65), bronze, along, 20)
	Kit.shape(self, b.commit(), Vector3.ZERO, null)

## Where a great cable goes through the north wall: a bolted plate, a heavy collar, and a ball in it that turns as the cable swings.
func _gland(at: Vector3, glass: Material) -> void:
	var bronze := Kit.mat(Color(0.42, 0.29, 0.16), 0.45, 0.8)
	var along := Vector3(PI / 2, 0, 0)
	var b := Batch.new()
	b.box(Vector3(5.8, 5.8, 0.6), at + Vector3(0, 0, 0.2), Valley.iron)
	b.cyl(2.45, 2.6, 0.5, at + Vector3(0, 0, 0.7), Valley.masonry, along, 48)
	var tm := TorusMesh.new()
	tm.inner_radius = 1.5; tm.outer_radius = 2.2; tm.rings = 48; tm.ring_segments = 16
	b.add(tm, Transform3D(Basis.from_euler(along), at + Vector3(0, 0, 1.0)), bronze)
	var sm := SphereMesh.new()
	sm.radius = 1.6; sm.height = 3.2
	b.add(sm, Transform3D(Basis(), at + Vector3(0, 0, 0.5)), Valley.iron)
	for k in 12: b.cyl(0.13, 0.13, 0.2, at + Vector3(cos(k * TAU / 12) * 2.32, sin(k * TAU / 12) * 2.32, 1.02), bronze, along, 6)
	for x in [-2.5, 2.5]:
		for y in [-2.5, 2.5]: b.cyl(0.2, 0.2, 0.24, at + Vector3(x, y, 0.6), bronze, along, 6)
	for x in [-2.35, 2.35]: b.cyl(0.16, 0.16, 1.3, at + Vector3(x, 0, 0.62), glass, Vector3.ZERO, 16)
	Kit.shape(self, b.commit(), Vector3.ZERO, null)

static func great_x(i: int) -> float: return [-13.5, -4.5, 4.5, 13.5][i]

func _great(i: int, k: float) -> void:
	var x := great_x(i)
	var a := Vector3(x, Y + 27, -14)
	var c := Vector3(x, Y + 25.7, 33)
	var b := Batch.new()
	for s in 16:
		var u := s / 16.0
		var v := (s + 1) / 16.0
		var sag := lerpf(9.0, 0.0, k)
		var p := a.lerp(c, u) - Vector3(0, sin(u * PI) * sag, 0)
		var q := a.lerp(c, v) - Vector3(0, sin(v * PI) * sag, 0)
		var y := (q - p).normalized()
		var cm := CylinderMesh.new()
		cm.top_radius = 1.15; cm.bottom_radius = 1.15; cm.height = p.distance_to(q) + 0.5; cm.radial_segments = 20; cm.rings = 1
		b.add(cm, Transform3D(Basis(Vector3.RIGHT, y, Vector3.RIGHT.cross(y)), (p + q) / 2), Valley.iron)
	great[i].mesh = b.commit()

func lit(i: int, now := false) -> void:
	var h: Dictionary = hooks.filter(func(q): return q.id == i)[0]
	var glow := func(k: float) -> void:
		for m in [runs[i].wire, h.cable.wire]: m.set_shader_parameter("glow", k)
		h.wound.set_shader_parameter("glow", k * 0.5)
	if now:
		_great(i, 1.0); lights[i][0].emission_energy_multiplier = 4.0; lights[i][1].light_energy = 2.0
		glow.call(1.0)
		return
	var tw := create_tween()
	tw.tween_method(func(k): _great(i, k), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lights[i][0], "emission_energy_multiplier", 4.0, 0.6)
	tw.parallel().tween_property(lights[i][1], "light_energy", 2.0, 0.6)
	tw.parallel().tween_method(glow, 0.0, 1.0, 1.2)

func open_gate(now := false) -> void:
	gate_block.collision_layer = 0
	g.shop.lift.powered = true
	if now: gate.position.y = Y + 6.2
	else: create_tween().tween_property(gate, "position:y", Y + 6.2, 3.0)

const HOLD := Vector3(0.45, -0.4, -1.0)
static var GRIP := Basis.looking_at(Vector3(0.5, -0.45, 0.62), Vector3.UP)       # hook forwards, line leaving low and to the right

func _process(dt: float) -> void:
	if absf(spin) > 0.001: drum.rotation.x += spin * dt
	var k := 1.0 - exp(-dt * 16.0)
	for h in hooks:
		var n: Node3D = h.node
		var bow: Vector3
		var fixed: bool = Save.s.hooks[h.id] or h.has("at")
		if held == h.id:
			# kept in the hand's own space, so that nothing the player does can shake it
			var c: Transform3D = g.player.cam.global_transform
			if not h.get("held", false): h.hold = c.affine_inverse() * n.global_transform
			h.hold = h.hold.interpolate_with(Transform3D(GRIP, HOLD), k)
			n.global_transform = c * h.hold
			h.held = true
		else:
			h.held = false
			var goal := Transform3D(Basis(Vector3.UP, PI / 2), h.home)
			if Save.s.hooks[h.id]: goal = Transform3D(Basis(), _socket(h.id) - Vector3(0, 0, 0.35))
			elif h.has("at"): goal = Transform3D(Basis(), h.at)
			n.global_transform = n.global_transform.interpolate_with(goal, k)
		var p: Vector3 = n.global_transform * Vector3(0, 0, -0.25)
		var a: Vector3 = h.anchor
		# one that is hooked on comes in from the front, clear of the other plinths
		bow = Vector3(p.x, Y, 8.2) if fixed else (a + p) / 2
		h.bow = h.bow.lerp(bow, 1.0 - exp(-dt * 5.0))
		if h.get("last", Vector3.INF).distance_to(p) < 0.0005 and h.get("was", Vector3.INF).distance_to(h.bow) < 0.002: continue
		h.last = p; h.was = h.bow
		h.spool.rotation.z = (a.distance_to(p) - 4.8) / 0.62          # it pays out as the line is pulled
		h.cable.lay(_hang(a, p, h.bow, h.id, -n.global_basis.z))

## The way a line lies: down from its spool, along the floor, and up to its hook. A short one simply hangs.
func _hang(a: Vector3, p: Vector3, bow: Vector3, id: int, back: Vector3) -> PackedVector3Array:
	var far := Vector2(a.x - p.x, a.z - p.z).length()
	var ground := Y + 0.075 + 0.03 * id
	var slack := smoothstep(1.5, 7.0, far)
	var down := minf(5.0, far * 0.5)
	var rise := minf(2.6, far * 0.4)
	var out := PackedVector3Array()
	for i in Cable.N:
		var u := i / (Cable.N - 1.0)
		var x := lerpf(u, u * u * (3.0 - 2.0 * u), 0.75)            # more points where it bends, at the two ends
		var q := a * (1 - x) * (1 - x) + bow * 2.0 * x * (1 - x) + p * x * x
		var line := lerpf(a.y, p.y, x)
		var low := ground + (a.y - ground) * pow(maxf(0.0, 1.0 - x * far / maxf(down, 0.01)), 2.0) + maxf(0.0, p.y - ground) * pow(maxf(0.0, 1.0 - (1.0 - x) * far / maxf(rise, 0.01)), 2.0)
		var wave := sin(x * PI) * slack * 0.22 * sin(x * far * 0.55 + id * 2.0)
		var s := (1.0 - x) * a.distance_to(p)
		out.append(Vector3(q.x, lerpf(line, minf(line, low), slack), q.z + wave) + back * s * exp(-s * 2.5))          # it leaves the hook straight
	return out
