class_name Outside extends Node3D
## The two houses, the fallen rocks, the cloud sea and the far hill.
var g
var west_piece: Node3D
var ridge_pieces := {}
var clouds: Array = []
var shore: Array = []
var far: Valley
var rockfall: Node3D
var peaks: Node3D

static func build(game: Node3D) -> Outside:
	var o := Outside.new()
	o.g = game
	game.add_child(o)
	o._houses()
	o._edges()
	o._far()
	return o

func _hut(p: Vector2, front: Vector2, w: float, d: float, h: float, key: String) -> Node3D:
	var n := Node3D.new()
	var y := -99.0
	for k in 9: y = maxf(y, Valley.height(p.x + (k % 3 - 1) * w * 0.45, p.y + (k / 3 - 1) * d * 0.45))
	n.position = Vector3(p.x, y + 0.05, p.y)
	n.rotation.y = atan2(front.x, front.y)
	add_child(n)
	var l := [[Vector3(w + 1.4, 4, d + 1.4), Vector3(0, -2, 0)], [Vector3(w, h, 0.7), Vector3(0, h / 2, -d / 2)],
		[Vector3(0.7, h, d), Vector3(-w / 2, h / 2, 0)], [Vector3(0.7, h, d), Vector3(w / 2, h / 2, 0)],
		[Vector3(w / 2 - 1.4, h, 0.7), Vector3(-w / 4 - 0.7, h / 2, d / 2)], [Vector3(w / 2 - 1.4, h, 0.7), Vector3(w / 4 + 0.7, h / 2, d / 2)],
		[Vector3(3.6, h - 3.1, 0.8), Vector3(0, 3.1 + (h - 3.1) / 2, d / 2)]]
	# a ramp from the ground up to the door
	var c1 := Vector3(0, 0, d / 2 + 0.7)
	var c0 := Vector3(0, 0, d / 2 + 6.5)
	var gp := n.transform * c0
	c0.y = Valley.height(gp.x, gp.z) - n.position.y - 0.12
	var bs := Basis.looking_at((c1 - c0).normalized())
	l.append([Vector3(4, 0.6, c0.distance_to(c1)), (c0 + c1) / 2 - bs.y * 0.3, bs.get_euler()])
	g.real.blocks(n, key, l)
	g.real.built(n, key + "skin", func(q: Mason): q.hut(w, d, h), 31)
	Kit.lamp(n, Vector3(0, h - 0.8, 0), Color(1, 0.72, 0.42), 2.0, 11.0)
	Kit.ball(n, 0.16, Vector3(0, h - 0.7, 0), Kit.mat(Color(1, 0.72, 0.4), 1, 0, 3.0))
	return n

func _houses() -> void:
	var wood := Kit.stone(Color(0.32, 0.22, 0.15), 0.9, 0.7, 0.0, false, Vector2.ZERO, 0.02, 0.9)
	# winding house
	var a := _hut(Vector2(-80, 34), Vector2(0.78, 0.62), 8, 7, 5, "winding")
	_cog(a, Vector3(-1.95, 0, -2.98))
	_cog(a, Vector3(1.3, 0, -2.98), 1.85, 8, 0.0, 0.05, 0.14)          # the great one, behind the bench
	_cog(a, Vector3(-3.48, 0, 0.3), 0.72, 5, PI / 2, 0.3, 0.2)
	_cog(a, Vector3(3.48, 0, 0.9), 0.85, 5, -PI / 2, 0.1, 0.2)
	_cog(a, Vector3(0.28, 0, -1.6), 0.42, 4, -PI / 2, 0.0, 0.25)       # against the end of the bench
	_cog_flat(a, Vector3(-2.65, 0.095, 2.2), 0.68, 5, 0.4)
	_cog_flat(a, Vector3(-2.5, 0.26, 2.12), 0.38, 4, 1.1, 0.05)
	_cog_flat(a, Vector3(2.6, 0.085, 2.35), 0.5, 4, 0.9)
	Kit.box(a, Vector3(1.8, 0.9, 1.0), Vector3(1.2, 0.45, -1.6), wood)
	west_piece = piece("west")
	west_piece.position = Vector3(1.2, 1.02, -1.4)
	west_piece.rotation.y = 0.5
	a.add_child(west_piece)
	Kit.use(a, Vector3(1.8, 0.9, 1.4), Vector3(1.2, 1.2, -1.6), func(): return "" if Save.s.west > 0 else "Take the west ridge", g.take.bind("west"))
	# East House
	var e := _hut(Vector2(80, -32), Vector2(-0.95, 0.31), 10, 8, 5.4, "easthouse")
	Kit.box(e, Vector3(1.1, 0.95, 5.6), Vector3(-4.0, 0.47, -0.4), wood)
	for k in 4:
		var i: int = [2, 0, 3, 1][k]
		var r := piece("r%d" % i)
		r.position = Vector3(-3.55, 1.06, -2.8 + k * 1.35)
		r.rotation.y = PI / 2
		e.add_child(r)
		ridge_pieces[i] = r
		Kit.use(e, Vector3(1.3, 0.8, 1.1), Vector3(-4.0, 1.3, -2.8 + k * 1.35), func(): return "" if Save.s.ridge[i] > 0 else "Take the ridge with " + Valley.NAMES[i], g.take.bind("r%d" % i))
	_painting(e)
	_signs()
	Kit.note(e, Vector3(4.6, 1.7, -0.6), -PI / 2, "NARROW SLANTING WRITING", "Finish the table. Whatever you find, finish it.\n\nThere is less time than it looks.")
	# somebody's house in the Hollow
	var o := Valley.at(-34, 24)
	var hb := Basis(Vector3.UP, 0.2)
	Kit.note(self, o + hb * Vector3(2.2, 1.3, -3.05), 0.2, "A SLATE, IN ROUND CAREFUL LETTERS", "A pebble in the jar each time the ground knocks.\n\nLast year: four.\nThis year: nineteen, and it is only spring.")
	var jar := Kit.mat(Color(0.5, 0.28, 0.17), 0.7)
	Kit.cyl(self, 0.2, 0.3, 0.6, o + hb * Vector3(1.2, 0.5, -2.8), jar, false)
	for k in 19: Kit.ball(self, 0.05, o + hb * Vector3(1.0 + 0.06 * (k % 5), 0.84 + 0.02 * (k % 3), -2.9 + 0.05 * (k % 4)), Valley.pale)
	var hh := Valley.houses()
	for k in hh.size():       # cups and pots left by the hearths
		var h: Array = hh[k]
		var p := Valley.at(h[0], h[1])
		var b := Basis(Vector3.UP, h[4])
		for j in 3: Kit.cyl(self, 0.09 + 0.05 * j, 0.07 + 0.04 * j, 0.16 + 0.1 * j, p + b * Vector3(-h[2] * 0.2 + (j - 1) * 0.45, 0.68, -h[3] / 2 + 1.0), jar, false)
		if k % 3 == 0: Kit.box(self, Vector3(0.5, 0.35, 0.9), p + b * Vector3(h[2] * 0.2, 0.25, 0.4), wood, false, Vector3(0, 0.5 + k, 0))

## Spare cogs. `r` is to the tips of the teeth; the smaller the cog, the finer it is made.
func _cog_mesh(r: float, spokes: int) -> ArrayMesh:
	var b := Batch.new()
	var flat := Vector3(PI / 2, 0, 0)
	var s := sqrt(r / 1.12)
	var teeth := roundi(r * 17.9 / s)
	var rim := PackedVector3Array()
	for k in 49: rim.append(Vector3(cos(k * TAU / 48), sin(k * TAU / 48), 0) * (r - 0.26 * s))
	for z in [-0.045 * s, 0.045 * s]: b.add(Kit.tube(rim, 0.085 * s, 12), Transform3D(Basis(), Vector3(0, 0, z)), Valley.iron)
	for k in teeth:
		var t := k * TAU / teeth
		b.box(Vector3(0.15, 0.2, 0.17) * s, Vector3(-sin(t), cos(t), 0) * (r - 0.1 * s), Valley.iron, Vector3(0, 0, t))
	var hub := 0.24 * s
	var reach := r - 0.26 * s
	for k in spokes:
		var t := k * TAU / spokes + 0.2
		b.box(Vector3(0.11 * s, reach - hub * 0.6, 0.09 * s), Vector3(-sin(t), cos(t), 0) * (reach + hub * 0.6) / 2, Valley.iron, Vector3(0, 0, t))
	b.cyl(hub, hub, 0.24 * s, Vector3.ZERO, Valley.iron, flat, 28)
	b.cyl(hub * 0.54, hub * 0.54, 0.27 * s, Vector3.ZERO, Kit.mat(Color(0.05, 0.045, 0.04), 0.9), flat, 20)          # the hole for its axle
	return b.commit()

## One stood on the floor and leaning back. `foot` is where what it leans on meets the floor; `turn` is the way it faces.
func _cog(p: Node3D, foot: Vector3, r := 1.12, spokes := 6, turn := 0.0, roll := 0.08, lean := 0.17) -> void:
	var h := Node3D.new()
	h.position = foot; h.rotation.y = turn
	var thin := 0.12 * sqrt(r / 1.12)
	p.add_child(h)
	var n := Kit.shape(h, _cog_mesh(r, spokes), Vector3(0, r * cos(lean) + thin * sin(lean), r * sin(lean) + thin * cos(lean)), null)
	n.rotation = Vector3(-lean, 0, roll)
	var deep := 2.0 * r * sin(lean) + 0.2
	Kit.blocker(h, Vector3(r * 1.9, r * 2.0, deep), Vector3(0, r, deep / 2))

## One lying on the floor, or on another. `tip` tilts it where something is under one side.
func _cog_flat(p: Node3D, at: Vector3, r: float, spokes: int, turn: float, tip := 0.0) -> void:
	var n := Kit.shape(p, _cog_mesh(r, spokes), at, null)
	n.basis = Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -PI / 2 + tip)
	Kit.blocker(p, Vector3(r * 1.5, 0.3, r * 1.5), Vector3(at.x, 0.15, at.z))

## Boards at the foot of the workshop steps, pointing the two ways out.
func _signs() -> void:
	var wood := Kit.stone(Color(0.32, 0.22, 0.15), 0.9, 0.7, 0.0, true, Vector2.ZERO, 0.02, 0.9)
	var o := Valley.at(-24.6, 72.2)
	Kit.box(self, Vector3(0.14, 3.0, 0.14), o + Vector3(0, 1.3, 0), wood, false)
	for q in [["WEST: winding house", 2.45, Vector2(-48, -33)], ["EAST HOUSE: across the Hollow", 2.0, Vector2(90, -90)]]:
		var d: Vector2 = q[2].normalized()
		var n := Node3D.new()
		n.position = o + Vector3(d.x * 1.28, q[1], d.y * 1.28)
		n.rotation.y = atan2(-d.y, d.x)
		add_child(n)
		Kit.box(n, Vector3(2.3, 0.34, 0.05), Vector3.ZERO, wood, false)
		for s in [0.0, PI]: Kit.text(n, q[0], Vector3(0, 0, 0.03 if s == 0.0 else -0.03), Vector3(0, s, 0), 0.0022, Color(0.92, 0.82, 0.6))

func piece(id: String) -> Node3D:
	var n := Node3D.new()
	var v: Valley = g.shop.mini
	var c: Node3D
	if id == "west":
		c = Node3D.new()
		v.hold(c, 4)
	elif id == "core":
		c = Node3D.new()
		v.core_into(c)
	else:
		c = v.ridge(int(id.right(1)), true)[0]
	c.position = Vector3.ZERO
	c.scale = Vector3.ONE * Valley.TINY
	n.add_child(c)
	if id == "core": Kit.box(n, Vector3(0.265, 0.03, 0.23), Vector3(0, -0.032, -0.033), Kit.mat(Color(0.13, 0.14, 0.15), 0.4), false)
	else:
		var l: float = (Valley.TL[0] if id == "west" else Valley.LEN[int(id.right(1))]) * Valley.TINY
		c.position.y = 0.09
		Kit.box(n, Vector3(0.2, 0.05, l * 0.85), Vector3(0, -0.02, -l / 2), Kit.mat(Color(0.13, 0.14, 0.15), 0.4), false)
		if id != "west":
			for q in Workshop.KEYS[int(id.right(1))]: Kit.box(n, Vector3(q[1] - q[0] - 0.006, 0.05, 0.06), Vector3((q[0] + q[1]) / 2, -0.02, -l * 0.075 + 0.028), Valley.pale, false)
	return n

func _painting(e: Node3D) -> void:
	var n := Node3D.new()
	n.position = Vector3(0.6, 2.6, -3.62)
	e.add_child(n)
	var wood := Kit.stone(Color(0.32, 0.22, 0.15), 0.9, 0.7, 0.0, false, Vector2.ZERO, 0.02, 0.9)
	Kit.box(n, Vector3(6.7, 3.9, 0.06), Vector3(0, 0, -0.03), wood, false)
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://act_one/assets/baked/painting.png"); m.roughness = 0.95
	var q := QuadMesh.new()
	q.size = Vector2(6.4, 3.6)
	Kit.shape(n, q, Vector3(0, 0, 0.022), m)
	Kit.lamp(n, Vector3(0, 1.1, 2.2), Color(1, 0.86, 0.66), 2.4, 6.5)

func _edges() -> void:
	# fallen rock closes the eastern way round
	var l := []
	for k in 46:
		var s := 4.0 + 3.6 * absf(sin(k * 5.1))
		var x := 40.0 + fmod(k * 13.7, 56.0)
		l.append([Vector3(s, s * 0.9, s * 1.1), Valley.at(x, 57 + 5.5 * sin(k * 2.9), s * 0.22 + 1.8 * absf(sin(k * 1.7))), Vector3(k * 1.1, k * 2.3, k * 0.7), Valley.masonry if k % 4 == 0 else Valley.land])
	rockfall = g.real.blocks(self, "rockfall", l)
	Valley.rubble = l
	Kit.blocker(self, Vector3(62, 60, 3), Vector3(71, 20, 57))
	# a causeway from the rim onto the first ridge
	var c0 := Valley.at(66, -75, 0.03)
	var c1 := Vector3(66, 10.03, -92)
	var cb := Basis.looking_at((c1 - c0).normalized())
	g.real.blocks(self, "causeway", [[Vector3(5, 1.6, c0.distance_to(c1)), (c0 + c1) / 2 - cb.y * 0.8, cb.get_euler()]])
	# an old wall behind the workshop
	var w := []
	for k in 13: w.append([Vector3(8.2, 9 + 2.5 * sin(k * 2.2), 2.4), Vector3(-48 + k * 8, 17 + sin(k * 2.2), 117), Vector3(0, 0, 0.02 * sin(k * 3.0))])
	g.real.blocks(self, "oldwall", w)
	Kit.blocker(self, Vector3(200, 80, 2), Vector3(0, 30, 115.5))
	# the shoreline: closed while there is water in the Hollow
	var pts := []
	for k in 90:
		var a := k * TAU / 90
		var r := 20.0
		while r < 130.0:
			var x := cos(a) * r
			var z := -4 + sin(a) * r
			if Valley.height(x, z) > Valley.WATER - 0.5 or Valley.edge(x, z) > -2.0: break
			r += 0.5
		pts.append(Vector3(cos(a) * r, 8, -4 + sin(a) * r))
	for k in 90:
		var p: Vector3 = pts[k]
		var q: Vector3 = pts[(k + 1) % 90]
		var b := Kit.blocker(self, Vector3(0.6, 16, p.distance_to(q) + 0.5), (p + q) / 2)
		b.basis = Basis.looking_at((q - p).normalized())
		shore.append(b)
	for q in [[-19.0, 1.0, 0.3, 0.003], [-15.5, 0.75, 0.45, 0.005]]:
		clouds.append(Mist.add(self, q[0], 7000, Color(0.8, 0.79, 0.77), q[1], q[2], q[3]))
	# mountains beyond the cloud
	var rock := Kit.stone(Color(0.4, 0.42, 0.46), 0.002, 1.0, 0.0, false, Vector2.ZERO, 0.02, 0.6)
	peaks = Kit.shape(self, load("res://act_one/assets/baked/mountains.res"), Vector3.ZERO, rock)

## The mountain ring. Too fine to work out at every start: tests/bake_mountains.gd keeps the result in assets/baked.
static func mountains() -> ArrayMesh:
	var fn := FastNoiseLite.new()
	fn.frequency = 0.0011; fn.fractal_octaves = 5; fn.fractal_type = FastNoiseLite.FRACTAL_RIDGED; fn.seed = 4
	var bend := FastNoiseLite.new()
	bend.frequency = 0.0035; bend.fractal_octaves = 4; bend.seed = 8
	var fine := FastNoiseLite.new()
	fine.frequency = 0.012; fine.fractal_octaves = 4; fine.fractal_type = FastNoiseLite.FRACTAL_RIDGED; fine.seed = 15
	const W := 2160
	const H := 112
	var m := Valley.grid(W + 1, H, func(i: int, j: int):
		var a: float = (i % W) * TAU / W
		var r := 1900.0 + j * 1875.0 / (H - 1)
		var x := cos(a) * r
		var z := sin(a) * r
		var k := sin(j / float(H - 1) * PI)
		var bx := x + bend.get_noise_2d(x, z) * 90.0
		var bz := z + bend.get_noise_2d(x + 4000, z) * 90.0
		var n := 0.0             # a few samples side by side, so that a summit is a summit and not a needle
		for o in [Vector2(22, 0), Vector2(-22, 0), Vector2(0, 22), Vector2(0, -22)]: n += fn.get_noise_2d(bx + o.x, bz + o.y) * 0.25
		var up := maxf(0.0, n * 0.5 + 0.55 + 0.25 * sin(a * 3.0 + 1.0))
		return Vector3(x, -120 + k * (120 + 620 * up + 26.0 * up * fine.get_noise_2d(bx, bz)), z))
	var arr := m.surface_get_arrays(0)
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	for j in H:           # the ring closes here
		var q := (n[j * (W + 1)] + n[j * (W + 1) + W]).normalized()
		n[j * (W + 1)] = q; n[j * (W + 1) + W] = q
	arr[Mesh.ARRAY_NORMAL] = n
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am

func _far() -> void:
	far = Valley.make("far")
	far.curl = [1.0, 0.97, 1.0, 0.96]
	far.fold = 1.0
	far.apply()
	far.position = Vector3(590, -78, -800)
	far.rotation.y = -0.25
	far.scale = Vector3(-2.1, 2.1, 2.1)
	add_child(far)

func flooded(on: bool) -> void:
	for b in shore: b.collision_layer = 8 if on else 0
